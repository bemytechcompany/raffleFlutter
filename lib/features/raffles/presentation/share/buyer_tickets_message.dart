import 'package:intl/intl.dart';
import 'package:raffle/core/money/money.dart';
import 'package:raffle/features/raffles/domain/entities/raffle.dart';
import 'package:raffle/features/raffles/domain/entities/ticket.dart';

import 'available_numbers_message.dart';

/// Cuánto lleva pagado y cuánto debe un comprador, en unidades mínimas.
///
/// Vendido cuenta como pagado y reservado como pendiente: es lo que la app
/// ya da a entender en el resumen financiero.
///
/// Cada número suma el precio al que se vendió o apartó: si la rifa cambió
/// de precio después, lo que debe el comprador no cambia.
class BuyerTicketTotals {
  final int count;
  final int paidCount;
  final int reservedCount;
  final int totalMinor;
  final int paidMinor;
  final int pendingMinor;

  /// El precio de cada número si todos costaron lo mismo; `null` si se
  /// vendieron a precios distintos y no hay uno solo que mostrar.
  final int? unitPriceMinor;

  const BuyerTicketTotals({
    required this.count,
    required this.paidCount,
    required this.reservedCount,
    required this.totalMinor,
    required this.paidMinor,
    required this.pendingMinor,
    this.unitPriceMinor,
  });

  factory BuyerTicketTotals.of(Raffle raffle, List<Ticket> tickets) {
    var paid = 0, reserved = 0, total = 0, paidMinor = 0, pendingMinor = 0;
    final prices = <int>{};
    for (final ticket in tickets) {
      final price = raffle.priceOf(ticket);
      prices.add(price);
      total += price;
      if (ticket.status == 'sold') {
        paid++;
        paidMinor += price;
      } else if (ticket.status == 'reserved') {
        reserved++;
        pendingMinor += price;
      }
    }
    return BuyerTicketTotals(
      count: tickets.length,
      paidCount: paid,
      reservedCount: reserved,
      totalMinor: total,
      paidMinor: paidMinor,
      pendingMinor: pendingMinor,
      unitPriceMinor: prices.isEmpty
          ? raffle.priceMinor
          : (prices.length == 1 ? prices.single : null),
    );
  }
}

/// Una pastilla del boleto: un número, o un tramo si son muchos.
class NumberPill {
  final String label;

  /// Vendido (pagado). Si no, reservado y pendiente de pago.
  final bool paid;

  /// Cuántos números representa la pastilla.
  final int count;

  const NumberPill({
    required this.label,
    required this.paid,
    required this.count,
  });
}

/// Las pastillas del boleto, ordenadas por número.
///
/// Con [compress] los tramos de tres o más números seguidos con el mismo
/// estado se juntan en una sola pastilla («40–45»): con cien números sueltos
/// la imagen no cabe en un chat.
List<NumberPill> buildNumberPills(
  List<Ticket> tickets,
  String Function(int) format, {
  bool compress = false,
}) {
  final sorted = [...tickets]..sort((a, b) => a.number.compareTo(b.number));
  final pills = <NumberPill>[];
  var i = 0;
  while (i < sorted.length) {
    var j = i;
    final paid = sorted[i].status == 'sold';
    while (compress &&
        j + 1 < sorted.length &&
        sorted[j + 1].number == sorted[j].number + 1 &&
        (sorted[j + 1].status == 'sold') == paid) {
      j++;
    }
    if (j - i >= 2) {
      pills.add(NumberPill(
        label: '${format(sorted[i].number)}–${format(sorted[j].number)}',
        paid: paid,
        count: j - i + 1,
      ));
      i = j + 1;
    } else {
      pills.add(NumberPill(
        label: format(sorted[i].number),
        paid: paid,
        count: 1,
      ));
      i++;
    }
  }
  return pills;
}

/// El boleto como texto, para WhatsApp.
///
/// Más liviano que la imagen y TalkBack lo lee entero; sin emojis porque los
/// pronuncia uno por uno.
String buildBuyerTicketsMessage(Raffle raffle, List<Ticket> tickets) {
  final sorted = [...tickets]..sort((a, b) => a.number.compareTo(b.number));
  final totals = BuyerTicketTotals.of(raffle, sorted);
  final format = raffle.formatTicketNumber;
  List<int> numbersWhere(bool Function(Ticket) test) =>
      sorted.where(test).map((t) => t.number).toList();

  final buyer = sorted
      .map((t) => (t.buyerName ?? '').trim())
      .firstWhere((n) => n.isNotEmpty, orElse: () => '');
  final lottery = raffle.lotteryNumber.trim();
  final paid = numbersWhere((t) => t.status == 'sold');
  final reserved = numbersWhere((t) => t.status == 'reserved');

  final lines = <String>[
    'Boleto de la rifa: ${raffle.name}',
    if (raffle.hasPrize) 'Premio: ${raffle.prize!.trim()}',
    if (raffle.gameType == 'lottery' && lottery.isNotEmpty)
      'Juega con: $lottery',
    'Fecha del sorteo: ${DateFormat('dd/MM/yyyy').format(raffle.date)}',
    if (buyer.isNotEmpty) 'Comprador: $buyer',
    '',
    'Números (${totals.count}): '
        '${compressNumberRanges(sorted.map((t) => t.number).toList(), format)}',
    if (paid.isNotEmpty && reserved.isNotEmpty) ...[
      'Pagados (${paid.length}): ${compressNumberRanges(paid, format)}',
      'Reservados, pendientes de pago (${reserved.length}): '
          '${compressNumberRanges(reserved, format)}',
    ] else if (reserved.isNotEmpty)
      'Todos reservados, pendientes de pago.'
    else
      'Todos pagados.',
    '',
    if (totals.unitPriceMinor != null)
      'Valor por número: ${Money.format(totals.unitPriceMinor!)}',
    'Total: ${Money.format(totals.totalMinor)}',
    'Pagado: ${Money.format(totals.paidMinor)}',
    if (totals.pendingMinor > 0)
      'Pendiente: ${Money.format(totals.pendingMinor)}',
    '',
    '¡Gracias por participar!',
  ];
  return lines.join('\n');
}
