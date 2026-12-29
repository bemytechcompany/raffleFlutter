import 'package:flutter_test/flutter_test.dart';

import 'package:raffle/core/money/money.dart';
import 'package:raffle/features/raffles/domain/entities/raffle.dart';
import 'package:raffle/features/raffles/domain/entities/ticket.dart';
import 'package:raffle/features/raffles/presentation/share/buyer_tickets_message.dart';

import '../helpers/l10n.dart';

Raffle buildRaffle() {
  final date = DateTime(2026, 12, 24);
  return Raffle(
    id: 1,
    name: 'Rifa de Navidad',
    lotteryNumber: 'Lotería de Boyacá',
    priceMinor: 1000000,
    totalTickets: 100,
    status: 'active',
    createdAt: date,
    updatedAt: date,
    date: date,
    gameType: 'lottery',
    digitCount: 2,
  );
}

Ticket ticket(int number, String status) => Ticket(
      id: number + 1,
      raffleId: 1,
      number: number,
      status: status,
      buyerName: 'Pedro',
      buyerContact: '3001234567',
    );

void main() {
  final raffle = buildRaffle();
  final tickets = [
    ticket(47, 'reserved'),
    ticket(5, 'sold'),
    ticket(12, 'sold'),
  ];

  test('los totales separan lo pagado de lo pendiente', () {
    final totals = BuyerTicketTotals.of(raffle, tickets);
    expect(totals.count, 3);
    expect(totals.paidCount, 2);
    expect(totals.reservedCount, 1);
    expect(totals.totalMinor, 3000000);
    expect(totals.paidMinor, 2000000);
    expect(totals.pendingMinor, 1000000);
  });

  test('el mensaje de texto lista números, estados y totales', () {
    final message = buildBuyerTicketsMessage(l10nEs, raffle, tickets);
    expect(message, contains('Boleto de la rifa: Rifa de Navidad'));
    expect(message, contains('Juega con: Lotería de Boyacá'));
    expect(message, contains('Fecha del sorteo: 24/12/2026'));
    expect(message, contains('Comprador: Pedro'));
    expect(message, contains('Números (3): 05, 12, 47'));
    expect(message, contains('Pagados (2): 05, 12'));
    expect(message, contains('Reservados, pendientes de pago (1): 47'));
    expect(message, contains('Total: ${Money.format(3000000)}'));
    expect(message, contains('Pendiente: ${Money.format(1000000)}'));
  });

  test('cada número cuenta al precio al que se vendió', () {
    // La rifa ya cuesta $10.000, pero el 5 se vendió a $8.000 y el 47 se
    // apartó a $9.000.
    final mixed = [
      ticket(5, 'sold').copyWith(priceMinor: 800000),
      ticket(12, 'sold'), // sin precio guardado: vale el actual
      ticket(47, 'reserved').copyWith(priceMinor: 900000),
    ];

    final totals = BuyerTicketTotals.of(raffle, mixed);
    expect(totals.paidMinor, 800000 + 1000000);
    expect(totals.pendingMinor, 900000);
    expect(totals.totalMinor, 2700000);
    expect(totals.unitPriceMinor, isNull);

    final message = buildBuyerTicketsMessage(l10nEs, raffle, mixed);
    expect(message, contains('Total: ${Money.format(2700000)}'));
    expect(message, isNot(contains('Valor por número')),
        reason: 'no hay un único precio que dar');
  });

  test('con todos al mismo precio lo dice, aunque la rifa ya cueste otro', () {
    final old = [
      ticket(1, 'sold').copyWith(priceMinor: 800000),
      ticket(2, 'sold').copyWith(priceMinor: 800000),
    ];
    expect(BuyerTicketTotals.of(raffle, old).unitPriceMinor, 800000);
    expect(buildBuyerTicketsMessage(l10nEs, raffle, old),
        contains('Valor por número: ${Money.format(800000)}'));
  });

  test('si todo está pagado no habla de pendientes', () {
    final message = buildBuyerTicketsMessage(
        l10nEs, raffle, [ticket(1, 'sold'), ticket(2, 'sold')]);
    expect(message, contains('Todos pagados.'));
    expect(message, isNot(contains('Pendiente')));
  });

  test('las pastillas van en orden y agrupan tramos si se pide', () {
    String format(int n) => n.toString().padLeft(2, '0');
    final many = [
      for (var n = 40; n <= 45; n++) ticket(n, 'sold'),
      ticket(46, 'reserved'),
      ticket(3, 'sold'),
    ];

    final loose = buildNumberPills(many, format);
    expect(loose.map((p) => p.label).first, '03');
    expect(loose, hasLength(8));

    final grouped = buildNumberPills(many, format, compress: true);
    expect(grouped.map((p) => p.label), ['03', '40–45', '46']);
    expect(grouped.map((p) => p.paid), [true, true, false]);
    expect(grouped[1].count, 6);
  });
}
