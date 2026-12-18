import 'package:intl/intl.dart';
import 'package:raffle/core/money/money.dart';
import 'package:raffle/features/raffles/domain/entities/raffle.dart';
import 'package:raffle/features/raffles/domain/entities/ticket.dart';

/// Mensaje de texto con los números libres de una rifa, listo para WhatsApp.
///
/// El póster es una imagen y un lector de pantalla no puede leerla; este
/// mensaje sí se lee entero, y tampoco lleva emojis porque TalkBack los
/// pronuncia uno por uno.
String buildAvailableNumbersMessage(
  Raffle raffle,
  List<Ticket> tickets, {
  String note = '',
}) {
  final available = tickets
      .where((t) => t.status == 'available')
      .map((t) => t.number)
      .toList()
    ..sort();
  final lottery = raffle.lotteryNumber.trim();

  final lines = <String>[
    'Rifa: ${raffle.name}',
    if (raffle.gameType == 'lottery' && lottery.isNotEmpty)
      'Juega con: $lottery',
    'Fecha del sorteo: ${DateFormat('dd/MM/yyyy').format(raffle.date)}',
    'Valor por número: ${Money.format(raffle.priceMinor)}',
    '',
    if (available.isEmpty)
      'Ya no quedan números disponibles.'
    else ...[
      'Números disponibles (${available.length} de ${tickets.length}):',
      compressNumberRanges(available, raffle.formatTicketNumber),
    ],
    if (note.trim().isNotEmpty) ...['', note.trim()],
  ];
  return lines.join('\n');
}

/// "01, 03, 05 a 09": los tramos de tres o más números seguidos se resumen.
///
/// En una rifa de diez mil números la lista completa no cabe en un mensaje,
/// y "05 a 09" se escucha mejor que cinco números seguidos.
///
/// En pantalla, donde el espacio es poco, la selección usa `40–41`:
/// [separator] cambia el " a " y [minRun] el largo mínimo del tramo.
String compressNumberRanges(
  List<int> sortedNumbers,
  String Function(int) format, {
  String separator = ' a ',
  int minRun = 3,
}) {
  final parts = <String>[];
  var i = 0;
  while (i < sortedNumbers.length) {
    var j = i;
    while (j + 1 < sortedNumbers.length &&
        sortedNumbers[j + 1] == sortedNumbers[j] + 1) {
      j++;
    }
    if (j - i + 1 >= minRun) {
      parts.add(
          '${format(sortedNumbers[i])}$separator${format(sortedNumbers[j])}');
    } else {
      for (var k = i; k <= j; k++) {
        parts.add(format(sortedNumbers[k]));
      }
    }
    i = j + 1;
  }
  return parts.join(', ');
}
