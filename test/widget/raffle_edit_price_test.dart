import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:raffle/core/money/money.dart';
import 'package:raffle/core/pagination/paged.dart';
import 'package:raffle/features/raffles/domain/entities/raffle.dart';
import 'package:raffle/features/raffles/domain/entities/raffle_summary.dart';
import 'package:raffle/features/raffles/domain/entities/ticket_counts.dart';
import 'package:raffle/features/raffles/domain/repositories/raffle_repository.dart';
import 'package:raffle/features/raffles/presentation/bloc/raffle_bloc.dart';
import 'package:raffle/features/raffles/presentation/bloc/raffle_event.dart';
import 'package:raffle/features/raffles/presentation/pages/raffle_edit_page.dart';

import '../helpers/l10n.dart';

const diezMil = 1000000;
const doceMil = 1200000;

/// Lo justo para editar una rifa, en memoria: con el reloj falso de
/// `testWidgets` la base real nunca respondería.
class EditRepository implements RaffleRepository {
  EditRepository({required this.raffle, required this.committed});

  Raffle raffle;
  final CommittedPrices committed;
  final saved = <({Raffle raffle, bool reprice})>[];
  var committedQueries = 0;

  @override
  Future<Paged<RaffleSummary>> getRaffleSummaries({
    String? search,
    String? status,
    int page = 0,
    int pageSize = 20,
  }) async =>
      Paged(
        items: [RaffleSummary(raffle: raffle, counts: TicketCounts.empty)],
        total: 1,
        page: 0,
        pageSize: pageSize,
      );

  @override
  Future<CommittedPrices> getCommittedPrices(int raffleId) async {
    committedQueries++;
    return committed;
  }

  @override
  Future<void> updateRaffle(
    Raffle raffle, {
    bool repriceCommittedTickets = false,
  }) async {
    saved.add((raffle: raffle, reprice: repriceCommittedTickets));
    this.raffle = raffle;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} no se usa aquí');
}

Raffle buildRaffle() {
  final date = DateTime(2027, 1, 1);
  return Raffle(
    id: 1,
    name: 'Rifa de prueba',
    lotteryNumber: '',
    priceMinor: diezMil,
    totalTickets: 10,
    status: 'active',
    createdAt: date,
    updatedAt: date,
    date: date,
    gameType: 'app',
    digitCount: 2,
  );
}

/// Abre la edición encima de otra pantalla, como en la app, para poder ver
/// que se cierra al guardar.
Future<EditRepository> openEditPage(
  WidgetTester tester, {
  CommittedPrices committed = CommittedPrices.none,
}) async {
  final repository =
      EditRepository(raffle: buildRaffle(), committed: committed);

  // El bloc lo crea y lo cierra el árbol: con `addTearDown(bloc.close)` el
  // cierre esperaba al reloj falso y la prueba no terminaba.
  // Sin `lazy: false` el listado se cargaría recién al guardar, y el bloc
  // ignora la edición de una rifa que todavía no tiene cargada.
  await tester.pumpWidget(BlocProvider(
    lazy: false,
    create: (_) => RaffleBloc(repository)..add(const LoadRaffles()),
    child: MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RaffleEditPage(raffle: repository.raffle),
                ),
              ),
              child: const Text('Abrir'),
            ),
          ),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('Abrir'));
  await tester.pumpAndSettle();
  return repository;
}

Future<void> savePrice(WidgetTester tester, String price) async {
  final field = find.widgetWithText(TextFormField, 'Precio por Boleto');
  await tester.ensureVisible(field);
  await tester.enterText(field, price);
  final save = find.text('Guardar Cambios');
  await tester.ensureVisible(save);
  await tester.tap(save);
  await tester.pumpAndSettle();
}

void main() {
  const fiveAtTenThousand = CommittedPrices(
    count: 5,
    minPriceMinor: diezMil,
    maxPriceMinor: diezMil,
  );
  final keepLabel = 'Mantener ${Money.format(diezMil)}';
  final repriceLabel = 'Pasar todos a ${Money.format(doceMil)}';

  testWidgets('con números vendidos pregunta qué precio les queda',
      (tester) async {
    await openEditPage(tester, committed: fiveAtTenThousand);
    await savePrice(tester, '12000');

    expect(find.text('Cambiar el precio'), findsOneWidget);
    expect(
      find.text('Ya hay 5 números vendidos o apartados a '
          '${Money.format(diezMil)}. ¿A qué precio quedan?'),
      findsOneWidget,
    );
    expect(find.text(keepLabel), findsOneWidget);
    expect(find.text(repriceLabel), findsOneWidget);
    expect(find.text('Cancelar'), findsOneWidget);
  });

  testWidgets('«Mantener» guarda el precio nuevo sin tocar lo vendido',
      (tester) async {
    final repository = await openEditPage(tester, committed: fiveAtTenThousand);
    await savePrice(tester, '12000');

    await tester.tap(find.text(keepLabel));
    await tester.pumpAndSettle();

    final saved = repository.saved.single;
    expect(saved.raffle.priceMinor, doceMil);
    expect(saved.reprice, isFalse);
    expect(find.text('Abrir'), findsOneWidget, reason: 'la edición se cierra');
  });

  testWidgets('«Pasar todos» guarda el precio nuevo y lo aplica a lo vendido',
      (tester) async {
    final repository = await openEditPage(tester, committed: fiveAtTenThousand);
    await savePrice(tester, '12000');

    await tester.tap(find.text(repriceLabel));
    await tester.pumpAndSettle();

    final saved = repository.saved.single;
    expect(saved.raffle.priceMinor, doceMil);
    expect(saved.reprice, isTrue);
    expect(find.text('Abrir'), findsOneWidget);
  });

  testWidgets('«Cancelar» no guarda nada y sigue en la edición',
      (tester) async {
    final repository = await openEditPage(tester, committed: fiveAtTenThousand);
    await savePrice(tester, '12000');

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(repository.saved, isEmpty);
    expect(find.text('Cambiar el precio'), findsNothing);
    expect(find.text('Guardar Cambios'), findsOneWidget);
  });

  testWidgets('sin números vendidos ni apartados no pregunta', (tester) async {
    final repository = await openEditPage(tester);
    await savePrice(tester, '12000');

    expect(find.text('Cambiar el precio'), findsNothing);
    expect(repository.saved.single.raffle.priceMinor, doceMil);
    expect(repository.saved.single.reprice, isFalse);
  });

  testWidgets('si el precio no cambia ni siquiera consulta', (tester) async {
    final repository = await openEditPage(tester, committed: fiveAtTenThousand);
    await savePrice(tester, '10000');

    expect(repository.committedQueries, 0);
    expect(find.text('Cambiar el precio'), findsNothing);
    expect(repository.saved.single.reprice, isFalse);
  });

  testWidgets('con un solo número habla en singular', (tester) async {
    await openEditPage(
      tester,
      committed: const CommittedPrices(
        count: 1,
        minPriceMinor: 1100000,
        maxPriceMinor: 1100000,
      ),
    );
    await savePrice(tester, '12000');

    expect(
      find.text('Ya hay 1 número vendido o apartado a '
          '${Money.format(1100000)}. ¿A qué precio quedan?'),
      findsOneWidget,
    );
    expect(find.text('Mantener ${Money.format(1100000)}'), findsOneWidget);
    expect(find.text('Pasarlo a ${Money.format(doceMil)}'), findsOneWidget);
  });

  testWidgets('12.000 con punto de miles son doce mil', (tester) async {
    await openEditPage(tester, committed: fiveAtTenThousand);
    await savePrice(tester, '12.000');

    expect(find.text(repriceLabel), findsOneWidget);
  });

  testWidgets('con precios distintos ofrece mantener los suyos',
      (tester) async {
    await openEditPage(
      tester,
      committed: const CommittedPrices(
        count: 3,
        minPriceMinor: diezMil,
        maxPriceMinor: 1100000,
      ),
    );
    await savePrice(tester, '12000');
    expect(
      find.text('Ya hay 3 números vendidos o apartados a precios '
          'anteriores. ¿A qué precio quedan?'),
      findsOneWidget,
    );
    expect(find.text('Mantener sus precios'), findsOneWidget);
  });

  testWidgets(
      'las opciones son botones de al menos 48 dp que TalkBack lee '
      'con su explicación', (tester) async {
    final handle = tester.ensureSemantics();
    await openEditPage(tester, committed: fiveAtTenThousand);
    await savePrice(tester, '12000');

    for (final label in [keepLabel, repriceLabel]) {
      final button = find.ancestor(
        of: find.text(label),
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      );
      expect(button, findsOneWidget);
      expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
    }
    expect(
      find.bySemanticsLabel(RegExp(
          '^${RegExp.escape(keepLabel)}\\nRecomendado\\. Solo las ventas '
          'nuevas usan')),
      findsOneWidget,
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    handle.dispose();
  });
}
