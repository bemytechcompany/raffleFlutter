import 'package:flutter_test/flutter_test.dart';

import 'package:raffle/features/raffles/domain/entities/raffle.dart';
import 'package:raffle/features/raffles/presentation/selection/number_list_parser.dart';

import '../helpers/l10n.dart';

String twoDigits(int n) => n.toString().padLeft(2, '0');

Raffle buildRaffle({String gameType = 'lottery', int totalTickets = 100}) {
  final date = DateTime(2026, 1, 1);
  return Raffle(
    id: 1,
    name: 'Rifa',
    lotteryNumber: '',
    priceMinor: 100000,
    totalTickets: totalTickets,
    status: 'active',
    createdAt: date,
    updatedAt: date,
    date: date,
    gameType: gameType,
    digitCount: 2,
  );
}

void main() {
  group('parseNumberList', () {
    NumberListParse parse(String text, {int min = 0, int max = 99}) =>
        parseNumberList(text, min: min, max: max);

    test('lee números sueltos y rangos separados por comas', () {
      expect(parse('5, 12, 40-45').numbers, [5, 12, 40, 41, 42, 43, 44, 45]);
    });

    test('acepta espacios, punto y coma y la palabra «y» como separador', () {
      expect(parse('5 12;40  y 7').numbers, [5, 7, 12, 40]);
    });

    test('los ceros a la izquierda dan igual', () {
      expect(parse('05, 007, 0').numbers, [0, 5, 7]);
    });

    test('rangos con espacios, raya, «a», «al» o al revés', () {
      expect(parse('40 - 42').numbers, [40, 41, 42]);
      expect(parse('40–42').numbers, [40, 41, 42]);
      expect(parse('40 a 42').numbers, [40, 41, 42]);
      expect(parse('40 al 42').numbers, [40, 41, 42]);
      expect(parse('42-40').numbers, [40, 41, 42]);
    });

    test('quita repetidos y ordena', () {
      expect(parse('9, 3, 3, 1-4').numbers, [1, 2, 3, 4, 9]);
    });

    test('lo que no existe en la rifa se informa aparte', () {
      final result = parse('5, 120, 95-105');
      expect(result.numbers, [5, 95, 96, 97, 98, 99]);
      expect(result.outOfRange, const [
        NumberRange(100, 105),
        NumberRange(120, 120),
      ]);
    });

    test('respeta el rango real: las rifas de la app empiezan en 1', () {
      final result = parse('0, 1, 10', min: 1, max: 10);
      expect(result.numbers, [1, 10]);
      expect(result.outOfRange, const [NumberRange(0, 0)]);
    });

    test('lo que no es número se informa sin perder lo demás', () {
      final result = parse('5, abc, 7-, 9');
      expect(result.numbers, [5, 9]);
      expect(result.invalid, ['abc', '7-']);
    });

    test('más del tope no agrega nada y no expande el rango', () {
      final result = parseNumberList('0-99999999', min: 0, max: 9999);
      expect(result.tooMany, isTrue);
      expect(result.numbers, isEmpty);
      expect(result.outOfRange, const [NumberRange(10000, 99999999)]);
    });

    test('justo el tope sí se acepta', () {
      final result = parseNumberList('1-500', min: 0, max: 9999);
      expect(result.tooMany, isFalse);
      expect(result.numbers.length, maxNumbersPerEntry);
    });

    test('texto vacío no da nada', () {
      final result = parse('  , ; ');
      expect(result.numbers, isEmpty);
      expect(result.invalid, isEmpty);
      expect(result.outOfRange, isEmpty);
    });
  });

  group('ticketNumberRange', () {
    test('la lotería va de 0 a N-1 y la app de 1 a N', () {
      expect(ticketNumberRange(buildRaffle()), (min: 0, max: 99));
      expect(
        ticketNumberRange(buildRaffle(gameType: 'app', totalTickets: 50)),
        (min: 1, max: 50),
      );
    });
  });

  group('mensajes', () {
    test('un solo número fuera de la rifa', () {
      expect(
        describeOutOfRange(l10nEs, const [NumberRange(120, 120)], twoDigits),
        'El 120 no está en esta rifa',
      );
    });

    test('varios fuera de la rifa, con rangos', () {
      expect(
        describeOutOfRange(
          l10nEs,
          const [NumberRange(100, 105), NumberRange(120, 120)],
          twoDigits,
        ),
        'No están en esta rifa: 100–105, 120',
      );
    });

    test('lo agregado se resume con rangos', () {
      expect(
        describeAddedNumbers(l10nEs, [5, 12, 40, 41], twoDigits),
        '4 números agregados: 05, 12, 40–41',
      );
      expect(describeAddedNumbers(l10nEs, [7], twoDigits),
          '1 número agregado: 07');
    });

    test('una lista larga se corta con «y N más»', () {
      final scattered = [for (var i = 0; i < 40; i += 2) i];
      expect(
        shortNumberList(l10nEs, scattered, twoDigits, maxParts: 3),
        '00, 02, 04 y 17 más',
      );
    });

    test('para TalkBack los rangos se dicen con «a»', () {
      expect(
        shortNumberList(l10nEs, [1, 2, 3, 9], twoDigits, separator: ' a '),
        '01 a 03, 09',
      );
    });
  });
}
