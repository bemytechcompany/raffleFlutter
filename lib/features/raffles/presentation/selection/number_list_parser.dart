import 'dart:math' as math;

import 'package:raffle/features/raffles/domain/entities/raffle.dart';
import 'package:raffle/core/l10n/l10n.dart';

/// Cuántos números se pueden agregar de una vez escribiéndolos.
///
/// Un «0-9999» por error seleccionaría la rifa entera y la barra quedaría
/// ofreciendo liberar diez mil boletos; con este tope el error se ve antes.
const int maxNumbersPerEntry = 500;

/// Un tramo de números seguidos, con los dos extremos incluidos.
class NumberRange {
  final int start;
  final int end;

  const NumberRange(this.start, this.end);

  int get length => end - start + 1;

  @override
  bool operator ==(Object other) =>
      other is NumberRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => start == end ? '$start' : '$start-$end';
}

/// Lo que se entendió al leer «5, 12, 40-45».
class NumberListParse {
  /// Números de la rifa, ordenados y sin repetir. Vacío si [tooMany].
  final List<int> numbers;

  /// Tramos pedidos que no existen en la rifa.
  final List<NumberRange> outOfRange;

  /// Lo que no es ni un número ni un tramo («abc», «5-»).
  final List<String> invalid;

  /// Se pidieron más de [maxNumbersPerEntry] números: no se agrega ninguno.
  final bool tooMany;

  const NumberListParse({
    required this.numbers,
    required this.outOfRange,
    required this.invalid,
    required this.tooMany,
  });
}

/// Primer y último número de la rifa.
///
/// Las de lotería empiezan en 0 porque así sale el número en la lotería
/// (00–99) y las de la app en 1; es como los crea `RaffleBloc`.
({int min, int max}) ticketNumberRange(Raffle raffle) {
  final first = raffle.gameType == 'lottery' ? 0 : 1;
  return (min: first, max: first + raffle.totalTickets - 1);
}

/// Lee una lista de números y tramos: `5, 12, 40-45`.
///
/// Separan comas, punto y coma, espacios y las palabras «y» y «and»; los tramos
/// pueden escribirse `40-45`, `40 – 45`, `40 a 45` o `40 to 45` (así los
/// escribe el mensaje de números disponibles en cada idioma) y al revés (`45-40`). Los ceros a la izquierda dan
/// igual: `05` es `5`.
///
/// No genera listas enormes: los tramos se recortan contra [min] y [max] y se
/// cuentan antes de expandirlos, así que un «0-99999999» no se queda pensando.
NumberListParse parseNumberList(
  String input, {
  required int min,
  required int max,
  int maxCount = maxNumbersPerEntry,
}) {
  var text = input.replaceAll(RegExp('[\u2013\u2014]'), '-');
  text = text.replaceAllMapped(
    RegExp(r'(\d)\s+(?:al?|to)\s+(?=\d)', caseSensitive: false),
    (m) => '${m[1]}-',
  );
  text = text.replaceAll(RegExp(r'\s*-\s*'), '-');

  final single = RegExp(r'^\d{1,9}$');
  final range = RegExp(r'^(\d{1,9})-(\d{1,9})$');
  final requested = <NumberRange>[];
  final invalid = <String>[];

  for (final token in text.split(RegExp(r'[\s,;]+'))) {
    if (token.isEmpty || const {'y', 'and'}.contains(token.toLowerCase())) {
      continue;
    }
    if (single.hasMatch(token)) {
      final n = int.parse(token);
      requested.add(NumberRange(n, n));
      continue;
    }
    final match = range.firstMatch(token);
    if (match != null) {
      final a = int.parse(match[1]!);
      final b = int.parse(match[2]!);
      requested.add(NumberRange(math.min(a, b), math.max(a, b)));
      continue;
    }
    invalid.add(token);
  }

  final inside = <NumberRange>[];
  final outside = <NumberRange>[];
  for (final r in requested) {
    final lo = math.max(r.start, min);
    final hi = math.min(r.end, max);
    if (lo <= hi) inside.add(NumberRange(lo, hi));
    if (r.start < min) {
      outside.add(NumberRange(r.start, math.min(r.end, min - 1)));
    }
    if (r.end > max) {
      outside.add(NumberRange(math.max(r.start, max + 1), r.end));
    }
  }

  final merged = _merge(inside);
  final total = merged.fold<int>(0, (sum, r) => sum + r.length);
  final tooMany = total > maxCount;

  return NumberListParse(
    numbers: tooMany
        ? const []
        : [
            for (final r in merged)
              for (var n = r.start; n <= r.end; n++) n,
          ],
    outOfRange: _merge(outside),
    invalid: invalid,
    tooMany: tooMany,
  );
}

/// Une los tramos que se tocan o se solapan.
List<NumberRange> _merge(List<NumberRange> ranges) {
  if (ranges.isEmpty) return const [];
  final sorted = [...ranges]..sort((a, b) => a.start.compareTo(b.start));
  final merged = <NumberRange>[sorted.first];
  for (final r in sorted.skip(1)) {
    final last = merged.last;
    if (r.start <= last.end + 1) {
      merged[merged.length - 1] =
          NumberRange(last.start, math.max(last.end, r.end));
    } else {
      merged.add(r);
    }
  }
  return merged;
}

/// Tramos de números seguidos en una lista ordenada.
List<NumberRange> _runs(List<int> sorted) {
  final runs = <NumberRange>[];
  for (final n in sorted) {
    if (runs.isNotEmpty && n == runs.last.end + 1) {
      runs[runs.length - 1] = NumberRange(runs.last.start, n);
    } else if (runs.isEmpty || n != runs.last.end) {
      runs.add(NumberRange(n, n));
    }
  }
  return runs;
}

/// «05, 12, 40–45 y 37 más»: los números en pantalla, sin pasarse de largo.
///
/// Dos o más seguidos van como tramo. Más allá de [maxParts] piezas se
/// resume el resto, porque una selección de cientos de números no cabe en la
/// barra ni en un aviso. [separator] permite «40 a 45» para TalkBack.
String shortNumberList(
  AppLocalizations l10n,
  List<int> sorted,
  String Function(int) format, {
  int maxParts = 12,
  String separator = '–',
}) {
  final runs = _runs(sorted);
  String piece(NumberRange r) => r.length == 1
      ? format(r.start)
      : '${format(r.start)}$separator${format(r.end)}';

  if (runs.length <= maxParts) return runs.map(piece).join(', ');
  final shown = runs.take(maxParts).map(piece).join(', ');
  final rest = runs.skip(maxParts).fold<int>(0, (sum, r) => sum + r.length);
  return l10n.numbersAndMore(shown, rest);
}

/// «El 120 no está en esta rifa» o «No están en esta rifa: 100–105, 120».
String describeOutOfRange(
  AppLocalizations l10n,
  List<NumberRange> ranges,
  String Function(int) format,
) {
  if (ranges.isEmpty) return '';
  if (ranges.length == 1 && ranges.first.length == 1) {
    return l10n.numberNotInRaffle(format(ranges.first.start));
  }
  final pieces = ranges
      .map((r) => r.length == 1
          ? format(r.start)
          : '${format(r.start)}–${format(r.end)}')
      .join(', ');
  return l10n.numbersNotInRaffle(pieces);
}

/// «4 números agregados: 05, 12, 40–41».
String describeAddedNumbers(
  AppLocalizations l10n,
  List<int> sorted,
  String Function(int) format,
) =>
    l10n.numbersAdded(sorted.length, shortNumberList(l10n, sorted, format));
