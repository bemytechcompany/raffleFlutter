import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raffle/core/money/money.dart';
import 'package:raffle/features/raffles/domain/entities/raffle.dart';
import 'package:raffle/features/raffles/domain/entities/ticket_counts.dart';
import 'package:raffle/features/raffles/presentation/widgets/financial_summary.dart';

import 'helpers/l10n.dart';

/// Rifa de prueba con los campos mínimos que exige la entidad.
Raffle buildRaffle({required int totalTickets}) {
  final date = DateTime(2026, 1, 1);
  return Raffle(
    id: 1,
    name: 'Rifa de prueba',
    lotteryNumber: 'Lotería de prueba',
    priceMinor: 100000, // $1.000,00
    totalTickets: totalTickets,
    status: 'active',
    createdAt: date,
    updatedAt: date,
    date: date,
    gameType: 'app',
    digitCount: 2,
  );
}

Widget wrap(Widget child) => MaterialApp(
    locale: const Locale('es'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child));

void main() {
  group('FinancialSummary', () {
    testWidgets('no revienta cuando la rifa no tiene boletos', (tester) async {
      // Regresión: con cero boletos los porcentajes daban NaN y
      // `Expanded(flex: NaN.round())` lanzaba UnsupportedError.
      await tester.pumpWidget(
        wrap(FinancialSummary(
          raffle: buildRaffle(totalTickets: 1),
          counts: TicketCounts.empty,
        )),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Resumen Financiero'), findsOneWidget);
    });

    testWidgets('reparte los porcentajes entre los estados de los boletos',
        (tester) async {
      await tester.pumpWidget(
        wrap(FinancialSummary(
          raffle: buildRaffle(totalTickets: 4),
          counts: const TicketCounts(sold: 2, reserved: 1, available: 1),
        )),
      );

      expect(tester.takeException(), isNull);
      // 2 vendidos + 1 reservado sobre 4 boletos = 75 % comprometido.
      expect(find.textContaining('75'), findsWidgets);
    });
  });

  group('TicketCounts', () {
    test('sin boletos las proporciones son cero, no NaN', () {
      const counts = TicketCounts.empty;

      expect(counts.total, 0);
      expect(counts.soldRatio, 0);
      expect(counts.committedRatio, 0);
      expect(counts.soldRatio.isNaN, isFalse);
    });

    test('las proporciones suman uno', () {
      const counts = TicketCounts(sold: 2, reserved: 1, available: 1);

      expect(counts.total, 4);
      expect(
        counts.soldRatio + counts.reservedRatio + counts.availableRatio,
        closeTo(1.0, 1e-9),
      );
      expect(counts.committedRatio, 0.75);
    });

    test('los importes se calculan con aritmética entera', () {
      // Vendidos y apartados a 100; la rifa ya cuesta 150.
      const counts = TicketCounts(
        sold: 3,
        reserved: 2,
        available: 5,
        soldMinor: 300,
        reservedMinor: 200,
      );

      expect(counts.soldMinor, 300, reason: 'no se recalcula con 150');
      expect(counts.reservedMinor, 200);
      expect(counts.remainingMinor(150), 750);
      expect(counts.goalMinor(150), 300 + 200 + 750,
          reason: 'la meta cuadra con las tres cifras');
    });

    test('los importes cuentan para la igualdad', () {
      expect(
        const TicketCounts(sold: 1, soldMinor: 100),
        isNot(const TicketCounts(sold: 1, soldMinor: 120)),
      );
    });
  });

  group('FinancialSummary tras cambiar el precio', () {
    testWidgets('lo cobrado sigue al precio de la venta', (tester) async {
      // 5 vendidos a $10.000, 3 disponibles, y la rifa pasó a $12.000.
      final raffle = Raffle(
        id: 1,
        name: 'Rifa',
        lotteryNumber: '',
        priceMinor: 1200000,
        totalTickets: 8,
        status: 'active',
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
        date: DateTime(2026, 1, 1),
        gameType: 'app',
        digitCount: 2,
      );
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(wrap(FinancialSummary(
        raffle: raffle,
        counts: const TicketCounts(sold: 5, available: 3, soldMinor: 5000000),
      )));

      final collected = Money.format(5000000); // 5 × 10.000
      final remaining = Money.format(3600000); // 3 × 12.000
      final goal = Money.format(8600000); // la suma de las dos
      expect(find.text(collected), findsOneWidget);
      expect(find.text(Money.format(6000000)), findsNothing,
          reason: 'el error era cobrar 5 × 12.000 = 60.000');
      expect(find.text(goal), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp(
          'Meta de ventas: ${RegExp.escape(goal)}\\. '
          'Cobrado: ${RegExp.escape(collected)}, .*'
          'Pendiente: ${RegExp.escape(remaining)}, ',
        )),
        findsOneWidget,
      );
      handle.dispose();
    });
  });
}
