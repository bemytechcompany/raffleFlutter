import 'dart:convert';
import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:raffle/core/money/money.dart';
import 'package:raffle/features/raffles/domain/entities/raffle.dart';
import 'package:raffle/features/raffles/domain/entities/ticket.dart';

/// Nombre del estado de un boleto tal como se muestra y se exporta.
String ticketStatusLabel(String status) {
  switch (status) {
    case 'sold':
      return 'Vendido';
    case 'reserved':
      return 'Reservado';
    case 'available':
      return 'Disponible';
    default:
      return status;
  }
}

/// Los boletos de la lista de compradores como una tabla de texto, la misma
/// para PDF, Excel y CSV.
///
/// Los números van como texto para conservar los ceros a la izquierda de las
/// rifas de lotería ("07"), igual que en la cuadrícula.
class TicketExportTable {
  final List<String> headers;
  final List<List<String>> rows;

  const TicketExportTable({required this.headers, required this.rows});

  /// Con [onlyAvailable] ningún boleto tiene comprador: nombre y contacto
  /// saldrían vacíos en todas las filas, así que solo van número y estado.
  factory TicketExportTable.fromTickets(
    Raffle raffle,
    List<Ticket> tickets, {
    required bool onlyAvailable,
  }) {
    if (onlyAvailable) {
      return TicketExportTable(
        headers: const ['Número', 'Estado'],
        rows: [
          for (final t in tickets)
            [raffle.formatTicketNumber(t.number), ticketStatusLabel(t.status)],
        ],
      );
    }
    return TicketExportTable(
      headers: const ['Número', 'Nombre', 'Contacto', 'Estado'],
      rows: [
        for (final t in tickets)
          [
            raffle.formatTicketNumber(t.number),
            t.buyerName ?? '',
            t.buyerContact ?? '',
            ticketStatusLabel(t.status),
          ],
      ],
    );
  }

  /// CSV separado por comas (RFC 4180), con saltos de línea `\r\n`.
  String toCsv() {
    final buffer = StringBuffer();
    for (final row in [headers, ...rows]) {
      buffer
        ..write(row.map(_csvField).join(','))
        ..write('\r\n');
    }
    return buffer.toString();
  }

  static String _csvField(String value) {
    final needsQuotes = value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r');
    if (!needsQuotes) return value;
    return '"${value.replaceAll('"', '""')}"';
  }
}

/// Bytes del archivo CSV.
///
/// Lleva BOM de UTF-8: sin él, Excel abre el archivo como si fuera Latin-1 y
/// "Número" o "Gómez" salen con caracteres rotos.
Uint8List encodeCsvFile(String csv) =>
    Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode(csv)]);

/// Libro de Excel con una sola hoja.
Uint8List buildTicketsExcel(TicketExportTable table,
    {required String sheetName}) {
  final excel = Excel.createExcel();
  final sheet = excel[sheetName];

  for (var c = 0; c < table.headers.length; c++) {
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: 0)).value =
        TextCellValue(table.headers[c]);
  }
  for (var r = 0; r < table.rows.length; r++) {
    final row = table.rows[r];
    for (var c = 0; c < row.length; c++) {
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r + 1))
          .value = TextCellValue(row[c]);
    }
  }

  const widths = {
    'Número': 15.0,
    'Nombre': 30.0,
    'Contacto': 30.0,
    'Estado': 20.0
  };
  for (var c = 0; c < table.headers.length; c++) {
    sheet.setColumnWidth(c, widths[table.headers[c]] ?? 20);
  }

  if (sheetName != 'Sheet1' && excel.sheets.containsKey('Sheet1')) {
    excel.delete('Sheet1');
  }
  return Uint8List.fromList(excel.encode()!);
}

/// Cuántos números van por fila en el PDF de disponibles.
const int _availablePerRow = 10;

/// PDF de la lista. Usa varias páginas: con una sola, a partir de unas quince
/// filas la tabla no cabía en la hoja.
Future<Uint8List> buildTicketsPdf({
  required Raffle raffle,
  required List<Ticket> tickets,
  required bool onlyAvailable,
  required DateTime now,
}) {
  final table = TicketExportTable.fromTickets(raffle, tickets,
      onlyAvailable: onlyAvailable);
  final title = onlyAvailable ? 'Números disponibles' : 'Lista de Compradores';
  final date = DateFormat('dd/MM/yyyy HH:mm').format(now);
  final soldTickets = tickets.where((t) => t.status == 'sold');
  final sold = soldTickets.length;
  final reserved = tickets.where((t) => t.status == 'reserved').length;
  // Cada venta a su precio: si la rifa cambió de precio, lo vendido antes no.
  final soldMinor =
      soldTickets.fold<int>(0, (sum, t) => sum + raffle.priceOf(t));

  final doc = pw.Document(title: '$title - ${raffle.name}');
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      // Una lotería de cuatro cifras son diez mil boletos.
      maxPages: 1000,
      build: (context) => [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(title,
                    style: pw.TextStyle(
                        fontSize: 24, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 5),
                pw.Text(raffle.name, style: const pw.TextStyle(fontSize: 16)),
                if (raffle.hasPrize) ...[
                  pw.SizedBox(height: 3),
                  pw.Text('Premio: ${raffle.prize!.trim()}',
                      style: const pw.TextStyle(fontSize: 12)),
                ],
              ],
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text('Fecha: $date',
                    style: const pw.TextStyle(fontSize: 12)),
                pw.SizedBox(height: 5),
                pw.Text(
                  onlyAvailable
                      ? 'Disponibles: ${tickets.length}'
                      : 'Total boletas: ${tickets.length}',
                  style: const pw.TextStyle(fontSize: 12),
                ),
              ],
            ),
          ],
        ),
        pw.SizedBox(height: 20),
        if (onlyAvailable)
          pw.TableHelper.fromTextArray(
            headers: null,
            headerCount: 0,
            data: [
              for (var i = 0; i < table.rows.length; i += _availablePerRow)
                [
                  for (var j = i; j < i + _availablePerRow; j++)
                    j < table.rows.length ? table.rows[j][0] : '',
                ],
            ],
            border: pw.TableBorder.all(color: PdfColors.grey600),
            cellAlignment: pw.Alignment.center,
            cellStyle: const pw.TextStyle(fontSize: 11),
            cellHeight: 22,
          )
        else
          pw.TableHelper.fromTextArray(
            headers: table.headers,
            data: table.rows,
            border: pw.TableBorder.all(color: PdfColors.black),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
            headerHeight: 25,
            cellHeight: 24,
            cellAlignments: {
              0: pw.Alignment.center,
              1: pw.Alignment.centerLeft,
              2: pw.Alignment.centerLeft,
              3: pw.Alignment.center,
            },
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            cellStyle: const pw.TextStyle(fontSize: 10),
          ),
        pw.SizedBox(height: 20),
        if (onlyAvailable)
          pw.Text('Total disponibles: ${tickets.length}',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold))
        else
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Resumen:',
                      style: pw.TextStyle(
                          fontSize: 14, fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 5),
                  pw.Text('Vendidas: $sold',
                      style: const pw.TextStyle(fontSize: 12)),
                  pw.Text('Reservadas: $reserved',
                      style: const pw.TextStyle(fontSize: 12)),
                ],
              ),
              pw.Text(
                'Valor total: ${Money.format(soldMinor)}',
                style:
                    pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
              ),
            ],
          ),
      ],
    ),
  );
  return doc.save();
}
