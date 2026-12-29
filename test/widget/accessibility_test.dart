import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:raffle/core/pagination/paged.dart';
import 'package:raffle/features/raffles/domain/entities/raffle.dart';
import 'package:raffle/features/raffles/domain/entities/ticket.dart';
import 'package:raffle/features/raffles/domain/entities/ticket_counts.dart';
import 'package:raffle/features/raffles/presentation/bloc/details/raffle_details_bloc.dart';
import 'package:raffle/features/raffles/presentation/bloc/details/raffle_details_event.dart';
import 'package:raffle/features/raffles/presentation/bloc/details/raffle_details_state.dart';
import 'package:raffle/features/raffles/presentation/widgets/buyers_summary.dart';
import 'package:raffle/features/raffles/presentation/widgets/financial_summary.dart';
import 'package:raffle/features/raffles/presentation/widgets/ticket_grid.dart';

import '../helpers/l10n.dart';
import 'ticket_grid_draw_test.dart' show InMemoryRaffleRepository;

/// Lo que TalkBack anuncia en las pantallas de una rifa.
Raffle buildRaffle({String status = 'active', String? winningNumber}) {
  final date = DateTime(2026, 1, 1);
  return Raffle(
    id: 1,
    name: 'Rifa de prueba',
    lotteryNumber: 'Lotería de prueba',
    priceMinor: 1000000,
    totalTickets: 250,
    status: status,
    createdAt: date,
    updatedAt: date,
    date: date,
    gameType: 'lottery',
    digitCount: 3,
    winningNumber: winningNumber,
  );
}

final tickets = List.generate(
  250,
  (i) => Ticket(
    id: i + 1,
    raffleId: 1,
    number: i,
    status: i == 0 ? 'sold' : (i == 1 ? 'reserved' : 'available'),
    buyerName: i == 0 ? 'Ana Gómez' : (i == 1 ? 'Luis Pérez' : null),
  ),
);

/// Monta la cuadrícula en la primera de tres páginas y devuelve la lista de
/// boletos que se abrieron.
Future<List<Ticket>> pumpGrid(WidgetTester tester, Raffle raffle) async {
  final opened = <Ticket>[];
  final bloc = RaffleDetailsBloc(
    InMemoryRaffleRepository(raffle: raffle, tickets: tickets),
  );
  bloc.add(const LoadRaffleDetails(1));
  await bloc.stream.firstWhere((s) => s is RaffleDetailsLoaded);

  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider.value(
        value: bloc,
        child: Scaffold(
          body: SingleChildScrollView(
            child: TicketGrid(
              page: Paged(
                items: tickets.take(100).toList(),
                total: tickets.length,
                page: 0,
                pageSize: 100,
              ),
              raffle: raffle,
              onTap: opened.add,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return opened;
}

void main() {
  group('cuadrícula de números', () {
    testWidgets('cada número anuncia su estado y su comprador', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpGrid(tester, buildRaffle());

      expect(find.bySemanticsLabel('Número 000, vendido a Ana Gómez'),
          findsOneWidget);
      expect(find.bySemanticsLabel('Número 001, reservado para Luis Pérez'),
          findsOneWidget);
      expect(find.bySemanticsLabel('Número 002, disponible'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('el ganador se anuncia como tal', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpGrid(
        tester,
        buildRaffle(status: 'expired', winningNumber: '000'),
      );

      expect(find.bySemanticsLabel('Número 000, ganador, vendido a Ana Gómez'),
          findsOneWidget);
      handle.dispose();
    });

    testWidgets('todos los botones tienen nombre', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpGrid(tester, buildRaffle());

      expect(find.byTooltip('Primera página'), findsOneWidget);
      expect(find.byTooltip('Página anterior'), findsOneWidget);
      expect(find.byTooltip('Página siguiente'), findsOneWidget);
      expect(find.byTooltip('Última página'), findsOneWidget);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('Buscar número abre uno que no está en la página visible',
        (tester) async {
      final opened = await pumpGrid(tester, buildRaffle());

      await tester.tap(find.text('Buscar número'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '150');
      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();

      expect(opened.map((t) => t.number), [150]);
    });

    testWidgets('Buscar número avisa si el número no existe', (tester) async {
      final opened = await pumpGrid(tester, buildRaffle());

      await tester.tap(find.text('Buscar número'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '999');
      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();

      expect(opened, isEmpty);
      expect(find.text('El número 999 no está en esta rifa'), findsOneWidget);
    });
  });

  testWidgets('el resumen financiero se lee como frases', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: FinancialSummary(
            raffle: buildRaffle(),
            counts: const TicketCounts(sold: 1, reserved: 1, available: 248),
          ),
        ),
      ),
    );

    expect(
      find.bySemanticsLabel(RegExp(
          r'^Resumen financiero\. Meta de ventas: .+\. Cobrado: .+, .+\. '
          r'Reservado: .+\. Pendiente: .+\. Total ventas: .+\. 250 tickets\.$')),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('la tarjeta de compradores es un solo botón con sus cifras',
      (tester) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: BuyersSummary(
            buyers: const BuyerCounts(total: 2, sold: 1, reserved: 1),
            onTap: () => taps++,
          ),
        ),
      ),
    );

    final card = find.bySemanticsLabel(
        'Compradores. Total: 2. Vendidas: 1. Reservadas: 1. Ver lista');
    expect(card, findsOneWidget);
    await tester.tap(card);
    expect(taps, 1);
    handle.dispose();
  });
}
