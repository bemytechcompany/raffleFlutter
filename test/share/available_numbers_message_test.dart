import 'package:flutter_test/flutter_test.dart';
import 'package:raffle/core/money/money.dart';
import 'package:raffle/features/raffles/domain/entities/raffle.dart';
import 'package:raffle/features/raffles/domain/entities/ticket.dart';
import 'package:raffle/features/raffles/presentation/share/available_numbers_message.dart';

Raffle buildRaffle({String gameType = 'lottery'}) {
  final date = DateTime(2026, 12, 24);
  return Raffle(
    id: 1,
    name: 'Moto',
    lotteryNumber: 'Lotería de Medellín',
    priceMinor: 1000000,
    totalTickets: 6,
    status: 'active',
    createdAt: date,
    updatedAt: date,
    date: date,
    gameType: gameType,
    digitCount: 2,
  );
}

Ticket ticket(int number, String status) =>
    Ticket(id: number + 1, raffleId: 1, number: number, status: status);

String twoDigits(int n) => n.toString().padLeft(2, '0');

void main() {
  group('compressNumberRanges', () {
    test('resume los tramos de tres o más números seguidos', () {
      expect(
        compressNumberRanges([1, 3, 5, 6, 7, 8, 9, 12], twoDigits),
        '01, 03, 05 a 09, 12',
      );
    });

    test('dos números seguidos no se resumen', () {
      expect(compressNumberRanges([1, 2, 4], twoDigits), '01, 02, 04');
    });

    test('sin números, texto vacío', () {
      expect(compressNumberRanges(const [], twoDigits), '');
    });
  });

  group('buildAvailableNumbersMessage', () {
    final tickets = [
      ticket(0, 'sold'),
      ticket(1, 'available'),
      ticket(2, 'available'),
      ticket(3, 'available'),
      ticket(4, 'available'),
      ticket(5, 'reserved'),
    ];

    test('rifa de lotería con números libres', () {
      final message = buildAvailableNumbersMessage(buildRaffle(), tickets);

      expect(
        message,
        'Rifa: Moto\n'
        'Juega con: Lotería de Medellín\n'
        'Fecha del sorteo: 24/12/2026\n'
        'Valor por número: ${Money.format(1000000)}\n'
        '\n'
        'Números disponibles (4 de 6):\n'
        '01 a 04',
      );
    });

    test('la rifa que se juega en la app no menciona lotería', () {
      final message =
          buildAvailableNumbersMessage(buildRaffle(gameType: 'app'), tickets);

      expect(message, isNot(contains('Juega con')));
      expect(message, endsWith('1 a 4'));
    });

    test('agrega el mensaje personalizado al final', () {
      final message = buildAvailableNumbersMessage(
        buildRaffle(),
        tickets,
        note: '  Escríbeme para apartar el tuyo  ',
      );

      expect(message, endsWith('01 a 04\n\nEscríbeme para apartar el tuyo'));
    });

    test('avisa cuando ya no quedan números', () {
      final message = buildAvailableNumbersMessage(
        buildRaffle(),
        [ticket(0, 'sold'), ticket(1, 'reserved')],
      );

      expect(message, endsWith('Ya no quedan números disponibles.'));
    });
  });
}
