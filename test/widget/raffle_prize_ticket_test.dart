import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raffle/features/raffles/domain/entities/raffle.dart';
import 'package:raffle/features/raffles/domain/entities/ticket.dart';
import 'package:raffle/features/raffles/presentation/widgets/ticket_export_widget.dart';

import '../helpers/l10n.dart';

Raffle buildRaffle({String? prize, String gameType = 'app'}) {
  final date = DateTime(2026, 12, 31);
  return Raffle(
    id: 1,
    name: 'Rifa de diciembre',
    lotteryNumber: gameType == 'lottery' ? 'Lotería de Medellín' : '',
    priceMinor: 1000000,
    totalTickets: 100,
    status: 'active',
    createdAt: date,
    updatedAt: date,
    date: date,
    gameType: gameType,
    digitCount: 2,
    prize: prize,
  );
}

Ticket soldTicket(int number) => Ticket(
      id: number,
      raffleId: 1,
      number: number,
      status: 'sold',
      buyerName: 'Ana Ruiz',
      buyerContact: '3001234567',
    );

/// El boleto que se comparte dice qué se rifa.
void main() {
  Future<void> pump(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('el boleto de un número muestra el premio', (tester) async {
    await pump(
      tester,
      TicketExportWidget(
        ticket: soldTicket(7),
        raffle: buildRaffle(prize: 'Moto Yamaha FZ'),
      ),
    );
    expect(find.textContaining('Premio: Moto Yamaha FZ'), findsOneWidget);
  });

  testWidgets('el boleto de varios números muestra el premio', (tester) async {
    await pump(
      tester,
      TicketExportWidget.forBuyer(
        tickets: [soldTicket(7), soldTicket(8)],
        raffle: buildRaffle(prize: 'Moto Yamaha FZ'),
      ),
    );
    expect(find.textContaining('Premio: Moto Yamaha FZ'), findsOneWidget);
  });

  testWidgets('sin premio no aparece la franja', (tester) async {
    await pump(
      tester,
      TicketExportWidget(ticket: soldTicket(7), raffle: buildRaffle()),
    );
    expect(find.textContaining('Premio'), findsNothing);
  });

  testWidgets('en la lotería el número lleva sus ceros: #07', (tester) async {
    await pump(
      tester,
      TicketExportWidget(
        ticket: soldTicket(7),
        raffle: buildRaffle(gameType: 'lottery'),
      ),
    );
    expect(find.textContaining('#07'), findsOneWidget);
  });
}
