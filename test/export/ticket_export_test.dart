import 'dart:convert';

import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raffle/features/raffles/domain/entities/raffle.dart';
import 'package:raffle/features/raffles/domain/entities/ticket.dart';
import 'package:raffle/features/raffles/presentation/export/ticket_export.dart';

import '../helpers/l10n.dart';

Raffle buildRaffle({String gameType = 'lottery', int digitCount = 2}) {
  final date = DateTime(2026, 1, 1);
  return Raffle(
    id: 1,
    name: 'Rifa de prueba',
    lotteryNumber: 'Lotería de prueba',
    priceMinor: 1000000,
    totalTickets: 100,
    status: 'active',
    createdAt: date,
    updatedAt: date,
    date: date,
    gameType: gameType,
    digitCount: digitCount,
  );
}

Ticket ticket(int number, String status, {String? name, String? contact}) =>
    Ticket(
      id: number + 1,
      raffleId: 1,
      number: number,
      status: status,
      buyerName: name,
      buyerContact: contact,
    );

void main() {
  group('Raffle.formatTicketNumber', () {
    test('la lotería conserva los ceros a la izquierda', () {
      expect(buildRaffle(digitCount: 2).formatTicketNumber(7), '07');
      expect(buildRaffle(digitCount: 4).formatTicketNumber(42), '0042');
    });

    test('la rifa en la app muestra el número tal cual', () {
      expect(buildRaffle(gameType: 'app').formatTicketNumber(7), '7');
    });
  });

  group('TicketExportTable', () {
    final raffle = buildRaffle();
    final buyers = [
      ticket(0, 'sold', name: 'Ana Gómez', contact: '300 123 4567'),
      ticket(2, 'reserved', name: 'Luis Pérez', contact: '310 987 6543'),
    ];

    test('compradores: número, nombre, contacto y estado', () {
      final table = TicketExportTable.fromTickets(l10nEs, raffle, buyers,
          onlyAvailable: false);

      expect(table.headers, ['Número', 'Nombre', 'Contacto', 'Estado']);
      expect(table.rows, [
        ['00', 'Ana Gómez', '300 123 4567', 'Vendido'],
        ['02', 'Luis Pérez', '310 987 6543', 'Reservado'],
      ]);
    });

    test('disponibles: solo número y estado', () {
      final table = TicketExportTable.fromTickets(
        l10nEs,
        raffle,
        [ticket(1, 'available'), ticket(3, 'available')],
        onlyAvailable: true,
      );

      expect(table.headers, ['Número', 'Estado']);
      expect(table.rows, [
        ['01', 'Disponible'],
        ['03', 'Disponible'],
      ]);
    });

    test('CSV con encabezado y saltos \\r\\n', () {
      final csv = TicketExportTable.fromTickets(l10nEs, raffle, buyers,
              onlyAvailable: false)
          .toCsv();

      expect(
        csv,
        'Número,Nombre,Contacto,Estado\r\n'
        '00,Ana Gómez,300 123 4567,Vendido\r\n'
        '02,Luis Pérez,310 987 6543,Reservado\r\n',
      );
    });

    test('CSV entrecomilla comas, comillas y saltos de línea', () {
      final csv = TicketExportTable.fromTickets(
        l10nEs,
        raffle,
        [
          ticket(5, 'sold',
              name: 'Gómez, Ana "La Rápida"', contact: 'línea 1\nlínea 2')
        ],
        onlyAvailable: false,
      ).toCsv();

      expect(
        csv.split('\r\n')[1],
        '05,"Gómez, Ana ""La Rápida""","línea 1\nlínea 2",Vendido',
      );
    });

    test('el archivo CSV empieza con BOM de UTF-8 y conserva las tildes', () {
      final bytes = encodeCsvFile('Número\r\n');

      expect(bytes.take(3), [0xEF, 0xBB, 0xBF]);
      expect(utf8.decode(bytes.sublist(3)), 'Número\r\n');
    });
  });

  test('Excel: una hoja con el nombre pedido y los números como texto', () {
    final table = TicketExportTable.fromTickets(
      l10nEs,
      buildRaffle(),
      [ticket(7, 'available')],
      onlyAvailable: true,
    );

    final excel =
        Excel.decodeBytes(buildTicketsExcel(table, sheetName: 'Disponibles'));

    expect(excel.tables.keys, ['Disponibles']);
    final rows = excel.tables['Disponibles']!.rows;
    expect(rows[0].map((c) => c?.value.toString()), ['Número', 'Estado']);
    expect(rows[1].map((c) => c?.value.toString()), ['07', 'Disponible']);
  });

  group('PDF', () {
    test('diez mil disponibles caben en un solo documento', () async {
      final raffle = buildRaffle(digitCount: 4);
      final tickets = List.generate(10000, (i) => ticket(i, 'available'));

      final bytes = await buildTicketsPdf(
        l10n: l10nEs,
        raffle: raffle,
        tickets: tickets,
        onlyAvailable: true,
        now: DateTime(2026, 12, 17, 18, 30),
      );

      expect(ascii.decode(bytes.sublist(0, 4)), '%PDF');
    });

    test('una lista larga de compradores pasa a varias páginas', () async {
      final tickets = List.generate(
        300,
        (i) => ticket(i, i.isEven ? 'sold' : 'reserved',
            name: 'Comprador $i', contact: '300 $i'),
      );

      final bytes = await buildTicketsPdf(
        l10n: l10nEs,
        raffle: buildRaffle(digitCount: 3),
        tickets: tickets,
        onlyAvailable: false,
        now: DateTime(2026, 12, 17, 18, 30),
      );

      expect(ascii.decode(bytes.sublist(0, 4)), '%PDF');
      final pages =
          RegExp(r'/Type\s*/Page\b').allMatches(latin1.decode(bytes)).length;
      expect(pages, greaterThan(1));
    });
  });
}
