import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:raffle/core/money/money.dart';

void main() {
  group('Money.tryParse', () {
    test('convierte a unidades mínimas', () {
      expect(Money.tryParse('1000'), 100000);
      expect(Money.tryParse('1000.50'), 100050);
    });

    test('acepta coma como separador decimal', () {
      expect(Money.tryParse('1000,50'), 100050);
    });

    for (final locale in ['es', 'en']) {
      test('tres cifras tras el separador son miles ($locale)', () {
        final previous = Intl.defaultLocale;
        addTearDown(() => Intl.defaultLocale = previous);
        Intl.defaultLocale = locale;

        expect(Money.tryParse('10.000'), 1000000);
        expect(Money.tryParse('10,000'), 1000000);
        expect(Money.tryParse('1.000.000'), 100000000);
        expect(Money.tryParse('1,000,000'), 100000000);
        expect(Money.tryParse('1.500,50'), 150050);
        expect(Money.tryParse('1,500.50'), 150050);
      });
    }

    test('con menos de tres cifras sigue siendo decimal', () {
      expect(Money.tryParse('10.5'), 1050);
      expect(Money.tryParse('10,50'), 1050);
      expect(Money.tryParse('0.500'), 50);
    });

    test('devuelve null si los miles están mal agrupados', () {
      expect(Money.tryParse('10.00.000'), isNull);
      expect(Money.tryParse('1.000,000'), isNull);
    });

    test('ignora espacios alrededor', () {
      expect(Money.tryParse('  250 '), 25000);
    });

    test('devuelve null si no es un número', () {
      expect(Money.tryParse(''), isNull);
      expect(Money.tryParse('abc'), isNull);
    });
  });

  group('Money.toEditableString', () {
    test('omite los decimales cuando no los hay', () {
      expect(Money.toEditableString(100000), '1000');
    });

    test('los conserva cuando los hay', () {
      expect(Money.toEditableString(100050), '1000.50');
    });
  });

  test('sumar miles de boletos no acumula error de redondeo', () {
    // Con double, 0.1 sumado 10.000 veces no da exactamente 1000.
    // Este es el motivo de guardar el dinero como entero.
    const priceMinor = 10; // $0,10
    const ticketCount = 10000;

    expect(priceMinor * ticketCount, 100000); // exactamente $1.000,00
  });
}
