import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:raffle/features/raffles/domain/entities/raffle.dart';
import 'package:raffle/features/raffles/domain/entities/ticket.dart';
import 'package:raffle/features/raffles/presentation/bloc/details/raffle_details_bloc.dart';
import 'package:raffle/features/raffles/presentation/pages/raffle_details_page.dart';
import 'package:raffle/features/raffles/presentation/widgets/ticket_export_widget.dart';

import '../helpers/l10n.dart';
import 'ticket_grid_draw_test.dart' show InMemoryRaffleRepository;

Raffle buildRaffle({
  int totalTickets = 10,
  int digitCount = 2,
  String status = 'active',
  String? winningNumber,
}) {
  final date = DateTime(2026, 1, 1);
  return Raffle(
    id: 1,
    name: 'Rifa de prueba',
    lotteryNumber: 'Lotería de prueba',
    priceMinor: 1000000,
    totalTickets: totalTickets,
    status: status,
    createdAt: date,
    updatedAt: date,
    date: date,
    gameType: 'lottery',
    digitCount: digitCount,
    winningNumber: winningNumber,
  );
}

/// Boletos del 0 al [count] - 1; [owners] dice quién tiene cada número.
List<Ticket> buildTickets(
  int count, {
  Map<int, (String status, String name, String contact)> owners = const {},
}) {
  return [
    for (var n = 0; n < count; n++)
      Ticket(
        id: n + 1,
        raffleId: 1,
        number: n,
        status: owners[n]?.$1 ?? 'available',
        buyerName: owners[n]?.$2,
        buyerContact: owners[n]?.$3,
      ),
  ];
}

/// Monta la pantalla de detalle de verdad, con su bloc y un repositorio en
/// memoria. La pantalla es alta para que toda la cuadrícula quepa sin
/// desplazarse.
Future<InMemoryRaffleRepository> pumpPage(
  WidgetTester tester, {
  Raffle? raffle,
  List<Ticket>? tickets,
}) async {
  tester.view.physicalSize = const Size(800, 2600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final repository = InMemoryRaffleRepository(
    raffle: raffle ?? buildRaffle(),
    tickets: tickets ?? buildTickets(10),
  );
  final bloc = RaffleDetailsBloc(repository);
  addTearDown(bloc.close);

  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider.value(
        value: bloc,
        child: const RaffleDetailsPage(raffleId: 1),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}

Finder cell(String number) => find.descendant(
      of: find.byType(GridView),
      matching: find.text(number),
    );

Ticket ticketOf(InMemoryRaffleRepository repository, int number) =>
    repository.tickets.firstWhere((t) => t.number == number);

void main() {
  group('entrar y salir', () {
    testWidgets('«Seleccionar varios», marcar y salir con la X',
        (tester) async {
      final handle = tester.ensureSemantics();
      await pumpPage(tester);

      await tester.tap(find.text('Seleccionar varios'));
      await tester.pumpAndSettle();
      expect(find.text('Selecciona números'), findsOneWidget);
      expect(find.text('Toca los números para seleccionarlos'), findsOneWidget);

      await tester.tap(cell('03'));
      await tester.tap(cell('07'));
      await tester.pumpAndSettle();

      expect(find.text('2 seleccionados'), findsOneWidget);
      expect(find.text('03, 07'), findsOneWidget);
      // La celda dice que está seleccionada, también con el flag.
      expect(find.bySemanticsLabel('Número 03, disponible, seleccionado'),
          findsOneWidget);
      expect(
        tester.getSemantics(
            find.bySemanticsLabel('Número 03, disponible, seleccionado')),
        isSemantics(isSelected: true),
      );

      // Tocar otra vez desmarca.
      await tester.tap(cell('07'));
      await tester.pumpAndSettle();
      expect(find.text('1 seleccionado'), findsOneWidget);

      await tester.tap(find.byTooltip('Salir de la selección'));
      await tester.pumpAndSettle();
      expect(find.text('Seleccionar varios'), findsOneWidget);
      expect(find.textContaining('seleccionado'), findsNothing);
      handle.dispose();
    });

    testWidgets('mantener presionado entra con ese número marcado',
        (tester) async {
      await pumpPage(tester);

      await tester.longPress(cell('04'));
      await tester.pumpAndSettle();

      expect(find.text('1 seleccionado'), findsOneWidget);
      expect(find.text('04'), findsNWidgets(2),
          reason: 'la celda y el resumen de la barra');
    });

    testWidgets('atrás sale de la selección y no de la rifa', (tester) async {
      await pumpPage(tester);
      await tester.tap(find.text('Seleccionar varios'));
      await tester.pumpAndSettle();
      await tester.tap(cell('01'));
      await tester.pumpAndSettle();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('1 seleccionado'), findsNothing);
      expect(find.text('Seleccionar varios'), findsOneWidget);
    });

    testWidgets('sin modo selección si la rifa ya tiene ganador',
        (tester) async {
      await pumpPage(
        tester,
        raffle: buildRaffle(status: 'expired', winningNumber: '03'),
      );

      expect(find.text('Seleccionar varios'), findsNothing);
      await tester.longPress(cell('04'));
      await tester.pumpAndSettle();
      expect(find.text('1 seleccionado'), findsNothing);
    });
  });

  group('acciones según lo seleccionado', () {
    final owners = {
      0: ('sold', 'Ana', '3101112233'),
      1: ('reserved', 'Pedro', '3001234567'),
      2: ('reserved', 'pedro ', '300 123 4567'),
    };

    Future<void> select(WidgetTester tester, List<String> numbers) async {
      await tester.tap(find.text('Seleccionar varios'));
      await tester.pumpAndSettle();
      for (final n in numbers) {
        await tester.tap(cell(n));
      }
      await tester.pumpAndSettle();
    }

    testWidgets('todos disponibles: solo asignar', (tester) async {
      await pumpPage(tester, tickets: buildTickets(10, owners: owners));
      await select(tester, ['05', '06']);

      expect(find.text('Asignar a comprador'), findsOneWidget);
      expect(find.text('Liberar'), findsNothing);
      expect(find.text('Enviar boleto'), findsNothing);
    });

    testWidgets('misma persona: enviar boleto, marcar pagados y liberar',
        (tester) async {
      await pumpPage(tester, tickets: buildTickets(10, owners: owners));
      await select(tester, ['01', '02']);

      expect(find.text('Enviar boleto'), findsOneWidget);
      expect(find.text('Marcar pagados'), findsOneWidget);
      expect(find.text('Liberar'), findsOneWidget);
      expect(find.text('Asignar a comprador'), findsNothing);

      await tester.tap(find.text('Enviar boleto'));
      await tester.pumpAndSettle();
      expect(find.text('Boleto de Pedro'), findsOneWidget);
      expect(find.text('Enviar como texto'), findsOneWidget);
    });

    testWidgets('mezcla: asignar y liberar', (tester) async {
      await pumpPage(tester, tickets: buildTickets(10, owners: owners));
      await select(tester, ['00', '05']);

      expect(find.text('Asignar a comprador'), findsOneWidget);
      expect(find.text('Liberar'), findsOneWidget);
      expect(find.text('Marcar pagados'), findsNothing);
    });

    testWidgets('marcar pagados conserva el nombre de cada reserva',
        (tester) async {
      final repository =
          await pumpPage(tester, tickets: buildTickets(10, owners: owners));
      await select(tester, ['01', '02']);

      await tester.tap(find.text('Marcar pagados'));
      await tester.pumpAndSettle();

      expect(ticketOf(repository, 1).status, 'sold');
      expect(ticketOf(repository, 2).status, 'sold');
      expect(ticketOf(repository, 2).buyerName, 'pedro ');
      expect(find.text('2 números marcados como pagados'), findsOneWidget);
    });
  });

  group('asignar a comprador', () {
    Future<void> fillAssignForm(WidgetTester tester, String name) async {
      await tester.tap(find.text('Asignar a comprador'));
      await tester.pumpAndSettle();
      await tester.enterText(
          find.widgetWithText(TextField, 'Nombre del comprador'), name);
      await tester.enterText(
          find.widgetWithText(TextField, 'Información de contacto'),
          '3001234567');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();
    }

    testWidgets('guarda todos juntos, avisa y se puede deshacer',
        (tester) async {
      final repository = await pumpPage(tester);
      await tester.tap(find.text('Seleccionar varios'));
      await tester.pumpAndSettle();
      await tester.tap(cell('02'));
      await tester.tap(cell('05'));
      await tester.pumpAndSettle();

      await fillAssignForm(tester, 'Pedro');

      expect(ticketOf(repository, 2).status, 'sold');
      expect(ticketOf(repository, 5).buyerName, 'Pedro');
      expect(find.text('2 números vendidos a Pedro'), findsOneWidget);
      expect(find.text('Enviar boleto'), findsOneWidget,
          reason: 'el aviso ofrece mandar el boleto ahí mismo');
      expect(find.text('Seleccionar varios'), findsOneWidget,
          reason: 'al guardar se sale del modo selección');

      await tester.tap(find.text('Deshacer'));
      await tester.pumpAndSettle();
      expect(ticketOf(repository, 2).status, 'available');
      expect(ticketOf(repository, 5).buyerName, isNull);
    });

    testWidgets('pregunta antes de reemplazar números de otra persona',
        (tester) async {
      final repository = await pumpPage(
        tester,
        tickets: buildTickets(10, owners: {0: ('sold', 'Ana', '3101112233')}),
      );
      await tester.tap(find.text('Seleccionar varios'));
      await tester.pumpAndSettle();
      await tester.tap(cell('00'));
      await tester.tap(cell('01'));
      await tester.pumpAndSettle();

      await fillAssignForm(tester, 'Pedro');
      expect(find.text('Estos números ya tienen comprador'), findsOneWidget);
      expect(find.textContaining('00 es de Ana'), findsOneWidget);
      expect(find.textContaining('¿Reemplazarlos por Pedro?'), findsOneWidget);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(ticketOf(repository, 0).buyerName, 'Ana');
      expect(ticketOf(repository, 1).status, 'available',
          reason: 'cancelar no guarda ninguno');
      expect(find.text('2 seleccionados'), findsOneWidget);

      await fillAssignForm(tester, 'Pedro');
      await tester.tap(find.text('Reemplazar'));
      await tester.pumpAndSettle();
      expect(ticketOf(repository, 0).buyerName, 'Pedro');
      expect(ticketOf(repository, 1).buyerName, 'Pedro');
    });

    testWidgets('sugiere compradores de la rifa y llena el contacto',
        (tester) async {
      await pumpPage(
        tester,
        tickets:
            buildTickets(10, owners: {0: ('sold', 'Ana Gómez', '3101112233')}),
      );
      await tester.tap(find.text('Seleccionar varios'));
      await tester.pumpAndSettle();
      await tester.tap(cell('04'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Asignar a comprador'));
      await tester.pumpAndSettle();

      await tester.enterText(
          find.widgetWithText(TextField, 'Nombre del comprador'), 'ana');
      await tester.pumpAndSettle();
      await tester.tap(find.text('3101112233, 1 número'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(TextField, 'Ana Gómez'), findsOneWidget);
      expect(find.widgetWithText(TextField, '3101112233'), findsOneWidget);
    });

    testWidgets('liberar siempre pide confirmación', (tester) async {
      final repository = await pumpPage(
        tester,
        tickets: buildTickets(10, owners: {3: ('sold', 'Luis', '3007778899')}),
      );
      await tester.tap(find.text('Seleccionar varios'));
      await tester.pumpAndSettle();
      await tester.tap(cell('03'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Liberar'));
      await tester.pumpAndSettle();
      expect(find.text('Liberar 1 número'), findsOneWidget);
      expect(ticketOf(repository, 3).status, 'sold',
          reason: 'nada cambia antes de confirmar');

      await tester.tap(find.widgetWithText(ElevatedButton, 'Liberar'));
      await tester.pumpAndSettle();
      expect(ticketOf(repository, 3).status, 'available');
      expect(ticketOf(repository, 3).buyerName, isNull);
      expect(find.text('1 número liberado'), findsOneWidget);
    });
  });

  testWidgets('«Agregar por número» selecciona números de otras páginas',
      (tester) async {
    await pumpPage(
      tester,
      raffle: buildRaffle(totalTickets: 250, digitCount: 3),
      tickets: buildTickets(250),
    );
    await tester.tap(find.text('Seleccionar varios'));
    await tester.pumpAndSettle();
    expect(find.text('Buscar número'), findsNothing);

    await tester.tap(find.text('Agregar por número'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '5, 150, 240-241, 999');
    await tester.tap(find.text('Agregar'));
    await tester.pumpAndSettle();

    expect(find.text('4 seleccionados'), findsOneWidget);
    expect(find.text('005, 150, 240–241'), findsOneWidget);
    expect(
      find.text('4 números agregados: 005, 150, 240–241\n'
          'El 999 no está en esta rifa'),
      findsOneWidget,
    );
  });

  testWidgets('la ficha muestra los demás números del comprador',
      (tester) async {
    await pumpPage(
      tester,
      tickets: buildTickets(10, owners: {
        1: ('sold', 'Pedro', '3001234567'),
        3: ('reserved', 'pedro', '300 123 4567'),
        5: ('sold', 'Pedro', '3001234567'),
        7: ('sold', 'Ana', '3101112233'),
      }),
    );

    await tester.tap(cell('01'));
    await tester.pumpAndSettle();

    expect(find.text('Pedro tiene 3 números: 01, 03, 05'), findsOneWidget);
    expect(find.text('Enviar boleto con los 3'), findsOneWidget);

    await tester.tap(find.text('Seleccionarlos'));
    await tester.pumpAndSettle();

    expect(find.text('3 seleccionados'), findsOneWidget);
    expect(find.text('01, 03, 05'), findsOneWidget);
    expect(find.text('Enviar boleto'), findsOneWidget);
  });

  testWidgets('el boleto con varios números lleva todo lo del comprador',
      (tester) async {
    final handle = tester.ensureSemantics();
    final raffle = buildRaffle();
    final tickets = buildTickets(10, owners: {
      2: ('sold', 'Pedro', '3001234567'),
      5: ('sold', 'Pedro', '3001234567'),
      7: ('reserved', 'Pedro', '3001234567'),
    }).where((t) => t.status != 'available').toList();

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: TicketExportWidget.forBuyer(tickets: tickets, raffle: raffle),
        ),
      ),
    ));

    expect(find.text('Pedro'), findsOneWidget);
    expect(find.text('3 números'), findsOneWidget);
    for (final n in ['02', '05', '07']) {
      expect(find.text(n), findsOneWidget);
    }
    expect(find.bySemanticsLabel('07, reservado'), findsOneWidget);
    expect(find.bySemanticsLabel('05, pagado'), findsOneWidget);
    expect(find.text('Pagado (2)'), findsOneWidget);
    expect(find.text('Pendiente (1)'), findsOneWidget);
    expect(find.text('Enviar como texto'), findsOneWidget);
    handle.dispose();
  });
}
