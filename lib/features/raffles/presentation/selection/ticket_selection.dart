import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../../domain/buyer_identity.dart';
import '../../domain/entities/ticket.dart';
import 'number_list_parser.dart';

/// Qué hay seleccionado, para decidir qué acciones ofrece la barra.
enum SelectionKind { empty, allAvailable, sameBuyer, mixed }

/// El modo selección de la cuadrícula: si está activo y qué números lleva.
///
/// Es estado de la pantalla y no se guarda. Vive en la página y no en el
/// grid porque lo leen también la barra de arriba («3 seleccionados»), la
/// barra de acciones de abajo y la ficha de un boleto («Seleccionarlos»).
///
/// Se guarda una copia de cada boleto y no solo su número: la selección
/// sobrevive al cambio de página, y la barra necesita saber el estado y el
/// comprador de números que ya no están en pantalla.
class TicketSelection extends ChangeNotifier {
  bool _active = false;
  final SplayTreeMap<int, Ticket> _byNumber = SplayTreeMap();

  bool get active => _active;
  int get count => _byNumber.length;
  bool get isEmpty => _byNumber.isEmpty;

  /// Números seleccionados, de menor a mayor.
  List<int> get numbers => _byNumber.keys.toList(growable: false);

  /// Boletos seleccionados, ordenados por número.
  List<Ticket> get tickets => _byNumber.values.toList(growable: false);

  bool contains(int number) => _byNumber.containsKey(number);

  /// Entra en modo selección, opcionalmente con algunos boletos ya marcados.
  void start([Iterable<Ticket> initial = const []]) {
    _active = true;
    _byNumber.clear();
    for (final ticket in initial) {
      _byNumber[ticket.number] = ticket;
    }
    notifyListeners();
  }

  /// Sale del modo selección y olvida lo seleccionado.
  void exit() {
    if (!_active && _byNumber.isEmpty) return;
    _active = false;
    _byNumber.clear();
    notifyListeners();
  }

  /// Marca o desmarca un boleto.
  void toggle(Ticket ticket) {
    if (_byNumber.remove(ticket.number) == null) {
      _byNumber[ticket.number] = ticket;
    }
    notifyListeners();
  }

  /// Agrega boletos sin quitar ninguno; los que ya estaban se actualizan.
  void addAll(Iterable<Ticket> tickets) {
    for (final ticket in tickets) {
      _byNumber[ticket.number] = ticket;
    }
    notifyListeners();
  }
}

/// Todos disponibles, todos de la misma persona o una mezcla.
SelectionKind classifySelection(List<Ticket> tickets) {
  if (tickets.isEmpty) return SelectionKind.empty;
  if (tickets.every((t) => t.status == 'available')) {
    return SelectionKind.allAvailable;
  }
  final keys = tickets.map(buyerKeyOf).toSet();
  if (keys.length == 1 && keys.first != null) return SelectionKind.sameBuyer;
  return SelectionKind.mixed;
}

/// Boletos de la selección que ya son de otra persona que el comprador nuevo.
///
/// Los que ya son suyos no cuentan: reasignarle sus propios números (por
/// ejemplo para pasarlos de reservados a vendidos) no reemplaza a nadie.
List<Ticket> ticketsOwnedByOthers(
  List<Ticket> tickets, {
  required String name,
  required String contact,
}) {
  final newKey = buyerKey(name: name, contact: contact);
  return tickets.where((t) {
    final key = buyerKeyOf(t);
    return key != null && key != newKey;
  }).toList();
}

/// «12 es de Ana» y «47–48 son de Luis», una persona por línea.
///
/// Sin viñetas ni emojis: TalkBack los pronuncia y el diálogo se alarga.
String describeConflicts(
  List<Ticket> conflicts,
  String Function(int) format,
) {
  const maxPeople = 5;
  final groups = groupBuyers(conflicts);
  final lines = <String>[];
  for (final group in groups.take(maxPeople)) {
    final numbers = group.tickets.map((t) => t.number).toList();
    final who = group.name.isEmpty ? 'otra persona' : group.name;
    final verb = numbers.length == 1 ? 'es' : 'son';
    lines.add('${shortNumberList(numbers, format, maxParts: 6)} $verb de $who');
  }
  if (groups.length > maxPeople) {
    final rest =
        groups.skip(maxPeople).fold<int>(0, (sum, g) => sum + g.tickets.length);
    lines.add('y $rest ${rest == 1 ? 'número' : 'números'} de otras personas');
  }
  return lines.join('\n');
}

/// Título de la barra de arriba en modo selección.
String selectionTitle(int count) => switch (count) {
      0 => 'Selecciona números',
      1 => '1 seleccionado',
      _ => '$count seleccionados',
    };
