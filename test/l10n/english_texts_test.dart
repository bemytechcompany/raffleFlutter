import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:raffle/core/money/money.dart';
import 'package:raffle/features/alerts/domain/alert_data.dart';
import 'package:raffle/features/alerts/domain/alert_rules.dart';
import 'package:raffle/features/alerts/domain/alert_settings.dart';
import 'package:raffle/features/raffles/domain/entities/ticket.dart';
import 'package:raffle/features/raffles/presentation/export/ticket_export.dart';
import 'package:raffle/features/raffles/presentation/selection/number_list_parser.dart';
import 'package:raffle/features/raffles/presentation/share/available_numbers_message.dart';
import 'package:raffle/features/raffles/presentation/share/buyer_tickets_message.dart';

import '../alerts/alert_fakes.dart';
import '../helpers/l10n.dart';

void main() {
  group('fechas', () {
    final date = DateTime(2026, 4, 3, 15, 30);

    test('en español como hasta ahora', () {
      expect(l10nEs.formatDate(date), '03/04/2026');
      expect(l10nEs.formatDateTime(date), '03/04/2026 15:30');
      expect(l10nEs.formatLongDate(date), '3 de abril de 2026');
    });

    test('en inglés el mes va en letras para no confundirlo con el día', () {
      expect(l10nEn.formatDate(date), 'Apr 3, 2026');
      expect(l10nEn.formatDateTime(date), startsWith('Apr 3, 2026 3:30'));
      expect(l10nEn.formatLongDate(date), 'April 3, 2026');
      expect(l10nEn.formatDayMonth(date), 'April 3');
    });
  });

  group('dinero', () {
    tearDown(() => Intl.defaultLocale = null);

    test('se muestra con el formato de cada idioma', () {
      expect(Money.format(150000), startsWith('1.500,00'));
      Intl.defaultLocale = 'en';
      expect(Money.format(150000), r'$1,500.00');
    });

    test('en inglés la coma de miles no se lee como decimal', () {
      Intl.defaultLocale = 'en';
      expect(Money.tryParse('1,500'), 150000);
      expect(Money.tryParse('1,234,567.50'), 123456750);
      expect(Money.tryParse('10,50'), 1050);
      expect(Money.tryParse('1500'), 150000);
    });

    test('en español la coma sigue siendo decimal', () {
      expect(Money.tryParse('1000,50'), 100050);
    });
  });

  group('mensajes', () {
    setUp(() => Intl.defaultLocale = 'en');
    tearDown(() => Intl.defaultLocale = null);

    final raffle = buildAlertRaffle(
      name: 'Bike raffle',
      date: DateTime(2026, 12, 20),
    );
    Ticket ticket(int number, String status) => Ticket(
          id: number,
          raffleId: 1,
          number: number,
          status: status,
          buyerName: status == 'available' ? null : 'Ana',
        );

    test('números disponibles, y la app entiende la lista que escribe', () {
      final message = buildAvailableNumbersMessage(l10nEn, raffle, [
        for (var n = 1; n <= 5; n++) ticket(n, 'available'),
        ticket(6, 'sold'),
      ]);
      expect(message, contains('Raffle: Bike raffle'));
      expect(message, contains('Draw date: Dec 20, 2026'));
      expect(message, contains('5 numbers left:'));

      final list = message.split('\n').last;
      final parsed = parseNumberList(list, min: 1, max: 100);
      expect(parsed.numbers, [1, 2, 3, 4, 5]);
      expect(parseNumberList('7 and 9', min: 1, max: 100).numbers, [7, 9]);
    });

    test('boleto del comprador', () {
      final message = buildBuyerTicketsMessage(
          l10nEn, raffle, [ticket(1, 'sold'), ticket(2, 'reserved')]);
      expect(message, contains('Buyer: Ana'));
      expect(message, contains('Paid (1): '));
      expect(message, contains(r'Total: $2,000.00'));
      expect(message, contains('Thanks for taking part!'));
    });

    test('exportación: títulos y estados', () {
      final table = TicketExportTable.fromTickets(
          l10nEn, raffle, [ticket(1, 'sold')],
          onlyAvailable: false);
      expect(table.headers, ['Number', 'Name', 'Contact', 'Status']);
      expect(table.rows.single.last, 'Sold');
    });
  });

  test('avisos', () {
    final alerts = buildAlerts(
      now: fixedNow,
      data: AlertData(raffles: [
        raffleInfo(buildAlertRaffle(date: DateTime(2026, 12, 18)),
            available: 1, reserved: 2),
        raffleInfo(buildAlertRaffle(id: 2, date: DateTime(2026, 12, 15))),
      ]),
      settings: AlertSettings.defaults,
      l10n: l10nEn,
    );
    final bodies = alerts.map((a) => a.body);
    expect(
      bodies,
      contains('The draw for “Rifa Moto” is tomorrow. '
          'There is 1 number left and 2 unpaid reservations.'),
    );
    expect(
      bodies,
      contains('The draw for “Rifa Moto” was on December 15 and it still has '
          'no winning number.'),
    );
  });
}
