import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raffle/features/raffles/domain/entities/raffle.dart';
import 'package:raffle/features/raffles/domain/entities/ticket.dart';
import 'package:raffle/features/raffles/presentation/widgets/ticket_info_modal.dart';

import '../helpers/l10n.dart';

Raffle buildRaffle() {
  final date = DateTime(2026, 12, 31);
  return Raffle(
    id: 1,
    name: 'Rifa Moto',
    lotteryNumber: '',
    priceMinor: 1000000,
    totalTickets: 100,
    status: 'active',
    createdAt: date,
    updatedAt: date,
    date: date,
    gameType: 'app',
    digitCount: 2,
  );
}

void main() {
  testWidgets('al liberar, la vista previa ya no muestra al comprador anterior',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    Ticket? edited;
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: TicketInfoModal(
          ticket: Ticket(
            id: 8,
            raffleId: 1,
            number: 7,
            status: 'sold',
            buyerName: 'Ana Ruiz',
            buyerContact: '3001234567',
          ),
          raffle: buildRaffle(),
          onClose: () {},
          onEdit: (t) => edited = t,
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining('Ana Ruiz'), findsWidgets);

    await tester.tap(find.text('Estado del Ticket').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('DISPONIBLE'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Liberar Ticket'));
    await tester.pumpAndSettle();

    expect(edited?.status, 'available');
    expect(edited?.buyerName, isNull);
    expect(edited?.buyerContact, isNull);
    expect(find.textContaining('Ana Ruiz'), findsNothing);
    expect(find.textContaining('3001234567'), findsNothing);
  });
}
