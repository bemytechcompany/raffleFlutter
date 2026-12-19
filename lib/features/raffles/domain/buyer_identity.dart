import 'entities/ticket.dart';

/// Quién es «la misma persona» entre los boletos de una rifa.
///
/// No hay tabla de compradores: cada boleto guarda el nombre y el contacto
/// escritos a mano, y «Pedro», «pedro » y «Pédro» tienen que contar como uno
/// solo. Se agrupa por el contacto, que es lo que de verdad distingue a dos
/// personas con el mismo nombre, y por el nombre cuando no hay contacto.

const _accents = {
  'á': 'a', 'à': 'a', 'ä': 'a', 'â': 'a', 'ã': 'a', //
  'é': 'e', 'è': 'e', 'ë': 'e', 'ê': 'e', //
  'í': 'i', 'ì': 'i', 'ï': 'i', 'î': 'i', //
  'ó': 'o', 'ò': 'o', 'ö': 'o', 'ô': 'o', 'õ': 'o', //
  'ú': 'u', 'ù': 'u', 'ü': 'u', 'û': 'u', //
  'ñ': 'n', 'ç': 'c',
};

/// Texto en minúsculas, sin tildes y con un solo espacio entre palabras.
String _normalizeText(String? text) {
  final lower = (text ?? '').trim().toLowerCase();
  final buffer = StringBuffer();
  for (final rune in lower.runes) {
    final char = String.fromCharCode(rune);
    buffer.write(_accents[char] ?? char);
  }
  return buffer.toString().replaceAll(RegExp(r'\s+'), ' ');
}

/// Nombre para comparar: «  Pédro   Pérez » y «pedro perez» son iguales.
String normalizeBuyerName(String? name) => _normalizeText(name);

/// Contacto para comparar.
///
/// Si parece un teléfono (siete cifras o más) cuentan solo los dígitos, para
/// que «300 123 4567» y «300-1234567» sean el mismo. Si no (un correo, un
/// usuario de Instagram) se compara el texto sin espacios ni mayúsculas.
String normalizeBuyerContact(String? contact) {
  final digits = (contact ?? '').replaceAll(RegExp(r'\D'), '');
  if (digits.length >= 7) return digits;
  return _normalizeText(contact).replaceAll(' ', '');
}

/// Clave que identifica a un comprador, o `null` si no hay ni nombre ni
/// contacto.
String? buyerKey({String? name, String? contact}) {
  final normalizedContact = normalizeBuyerContact(contact);
  if (normalizedContact.isNotEmpty) return 'c:$normalizedContact';
  final normalizedName = normalizeBuyerName(name);
  if (normalizedName.isNotEmpty) return 'n:$normalizedName';
  return null;
}

/// Clave del comprador de un boleto; los disponibles no tienen.
String? buyerKeyOf(Ticket ticket) => ticket.status == 'available'
    ? null
    : buyerKey(name: ticket.buyerName, contact: ticket.buyerContact);

/// Un comprador de la rifa con sus boletos.
class BuyerGroup {
  final String key;

  /// Nombre y contacto tal como se escribieron en su primer boleto.
  final String name;
  final String contact;
  final List<Ticket> tickets;

  const BuyerGroup({
    required this.key,
    required this.name,
    required this.contact,
    required this.tickets,
  });
}

/// Agrupa los boletos con comprador por persona, ordenados por nombre.
List<BuyerGroup> groupBuyers(Iterable<Ticket> tickets) {
  final byKey = <String, List<Ticket>>{};
  for (final ticket in tickets) {
    final key = buyerKeyOf(ticket);
    if (key == null) continue;
    byKey.putIfAbsent(key, () => []).add(ticket);
  }

  final groups = byKey.entries.map((entry) {
    final sorted = [...entry.value]
      ..sort((a, b) => a.number.compareTo(b.number));
    String firstNonEmpty(String? Function(Ticket) field) => sorted
        .map((t) => (field(t) ?? '').trim())
        .firstWhere((v) => v.isNotEmpty, orElse: () => '');
    return BuyerGroup(
      key: entry.key,
      name: firstNonEmpty((t) => t.buyerName),
      contact: firstNonEmpty((t) => t.buyerContact),
      tickets: sorted,
    );
  }).toList()
    ..sort((a, b) =>
        normalizeBuyerName(a.name).compareTo(normalizeBuyerName(b.name)));
  return groups;
}

/// Compradores que coinciden con lo que se va escribiendo en el nombre.
///
/// Primero los que empiezan por el texto y luego los que lo contienen en
/// otra palabra; un contacto con esas cifras también cuenta.
List<BuyerGroup> filterBuyers(
  List<BuyerGroup> buyers,
  String query, {
  int limit = 5,
}) {
  final needle = normalizeBuyerName(query);
  if (needle.isEmpty) return const [];
  final digits = query.replaceAll(RegExp(r'\D'), '');

  final starts = <BuyerGroup>[];
  final contains = <BuyerGroup>[];
  for (final buyer in buyers) {
    final name = normalizeBuyerName(buyer.name);
    if (name.startsWith(needle)) {
      starts.add(buyer);
    } else if (name.contains(needle) ||
        (digits.length >= 3 &&
            normalizeBuyerContact(buyer.contact).contains(digits))) {
      contains.add(buyer);
    }
  }
  return [...starts, ...contains].take(limit).toList();
}
