import 'package:raffle/core/money/money.dart';
import 'package:raffle/features/raffles/domain/entities/raffle.dart';
import 'package:raffle/features/raffles/domain/entities/ticket.dart';
import 'package:raffle/core/l10n/l10n.dart';

/// Mensaje de texto con los números libres de una rifa, listo para WhatsApp.
///
/// El póster es una imagen y un lector de pantalla no puede leerla; este
/// mensaje sí se lee entero, y tampoco lleva emojis porque TalkBack los
/// pronuncia uno por uno.
String buildAvailableNumbersMessage(
  AppLocalizations l10n,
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
    l10n.messageRaffle(raffle.name),
    if (raffle.hasPrize) l10n.prizeIs(raffle.prize!.trim()),
    if (raffle.gameType == 'lottery' && lottery.isNotEmpty)
      l10n.messagePlaysWith(lottery),
    l10n.drawDateIs(l10n.formatDate(raffle.date)),
    l10n.messagePricePerNumber(Money.format(raffle.priceMinor)),
    '',
    if (available.isEmpty)
      l10n.messageNoneAvailable
    else if (available.length == tickets.length)
      // Todos libres: el rango dice más que "100 de 100", y en las de lotería
      // arranca en 00, como sale el número en la lotería.
      l10n.messageAllAvailable(
        raffle.formatTicketNumber(available.first),
        raffle.formatTicketNumber(available.last),
      )
    else ...[
      // Solo los que quedan: "(93 de 100)" se leía como si 100 siguieran
      // libres.
      l10n.messageAvailableCount(available.length),
      compressNumberRanges(available, raffle.formatTicketNumber,
          separator: ' ${l10n.rangeThrough} '),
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
/// [separator] es lo que une los extremos del tramo (« a », « to ») y [minRun]
/// su largo mínimo.
String compressNumberRanges(
  List<int> sortedNumbers,
  String Function(int) format, {
  required String separator,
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
