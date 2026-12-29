import 'package:flutter_test/flutter_test.dart';

import 'package:raffle/features/raffles/domain/buyer_identity.dart';
import 'package:raffle/features/raffles/domain/entities/ticket.dart';
import 'package:raffle/features/raffles/presentation/selection/ticket_selection.dart';

import '../helpers/l10n.dart';

String twoDigits(int n) => n.toString().padLeft(2, '0');

Ticket ticket(
  int number, {
  String status = 'sold',
  String? name,
  String? contact,
}) {
  return Ticket(
    id: number + 1,
    raffleId: 1,
    number: number,
    status: status,
    buyerName: status == 'available' ? null : name,
    buyerContact: status == 'available' ? null : contact,
  );
}

void main() {
  group('normalización', () {
    test('el nombre ignora espacios, mayúsculas y tildes', () {
      expect(normalizeBuyerName('  Pédro   PÉREZ '), 'pedro perez');
      expect(normalizeBuyerName('Ñoño'), 'nono');
      expect(normalizeBuyerName(null), '');
    });

    test('un teléfono cuenta solo por sus cifras', () {
      expect(normalizeBuyerContact('300 123-4567'), '3001234567');
      expect(normalizeBuyerContact('(300) 1234567'), '3001234567');
    });

    test('un contacto que no es teléfono se compara como texto', () {
      expect(normalizeBuyerContact(' @Pedro.Rifas '), '@pedro.rifas');
      expect(normalizeBuyerContact('Pedro@Mail.com'), 'pedro@mail.com');
    });

    test('la clave usa el contacto si hay y si no el nombre', () {
      expect(buyerKey(name: 'Pedro', contact: '300 123 4567'), 'c:3001234567');
      expect(buyerKey(name: ' pedro ', contact: ''), 'n:pedro');
      expect(buyerKey(name: '', contact: null), isNull);
    });
  });

  group('groupBuyers', () {
    test('«Pedro», «pedro » y «Pédro» sin contacto son la misma persona', () {
      final groups = groupBuyers([
        ticket(5, name: 'Pedro'),
        ticket(12, name: 'pedro ', status: 'reserved'),
        ticket(47, name: 'Pédro'),
      ]);
      expect(groups, hasLength(1));
      expect(groups.single.name, 'Pedro');
      expect(groups.single.tickets.map((t) => t.number), [5, 12, 47]);
    });

    test('el mismo teléfono escrito distinto es la misma persona', () {
      final groups = groupBuyers([
        ticket(1, name: 'Pedro', contact: '300 123 4567'),
        ticket(2, name: 'Pedro Pérez', contact: '3001234567'),
      ]);
      expect(groups, hasLength(1));
      expect(groups.single.contact, '300 123 4567');
    });

    test('dos Pedros con teléfonos distintos son dos personas', () {
      final groups = groupBuyers([
        ticket(1, name: 'Pedro', contact: '3001111111'),
        ticket(2, name: 'Pedro', contact: '3002222222'),
      ]);
      expect(groups, hasLength(2));
    });

    test('los disponibles no tienen comprador', () {
      expect(groupBuyers([ticket(1, status: 'available')]), isEmpty);
    });
  });

  group('filterBuyers', () {
    final buyers = groupBuyers([
      ticket(1, name: 'Ana Gómez', contact: '3101112233'),
      ticket(2, name: 'Mariana', contact: '3204445566'),
      ticket(3, name: 'Luis', contact: '3007778899'),
    ]);

    test('primero los que empiezan por lo escrito, sin tildes', () {
      expect(filterBuyers(buyers, 'an').map((b) => b.name),
          ['Ana Gómez', 'Mariana']);
      expect(filterBuyers(buyers, 'GOMEZ').map((b) => b.name), ['Ana Gómez']);
    });

    test('también encuentra por las cifras del teléfono', () {
      expect(filterBuyers(buyers, '777').map((b) => b.name), ['Luis']);
    });

    test('sin texto no sugiere nada', () {
      expect(filterBuyers(buyers, '  '), isEmpty);
    });
  });

  group('classifySelection', () {
    test('vacía, todos disponibles, misma persona o mezcla', () {
      expect(classifySelection(const []), SelectionKind.empty);
      expect(
        classifySelection([
          ticket(1, status: 'available'),
          ticket(2, status: 'available'),
        ]),
        SelectionKind.allAvailable,
      );
      expect(
        classifySelection([
          ticket(1, name: 'Pedro', contact: '3001234567'),
          ticket(2, name: 'pedro', contact: '300 123 4567', status: 'reserved'),
        ]),
        SelectionKind.sameBuyer,
      );
      expect(
        classifySelection([
          ticket(1, name: 'Pedro'),
          ticket(2, status: 'available'),
        ]),
        SelectionKind.mixed,
      );
      expect(
        classifySelection([ticket(1, name: 'Pedro'), ticket(2, name: 'Ana')]),
        SelectionKind.mixed,
      );
    });
  });

  group('conflictos al asignar', () {
    final selected = [
      ticket(5, status: 'available'),
      ticket(12, name: 'Ana', contact: '3101112233'),
      ticket(47, name: 'Luis', contact: '3007778899'),
      ticket(48, name: 'luis', contact: '300 777 8899', status: 'reserved'),
      ticket(60, name: 'Pedro', contact: '3001234567'),
    ];

    test('solo cuentan los que son de otra persona', () {
      final conflicts = ticketsOwnedByOthers(
        selected,
        name: 'Pedro',
        contact: '300-123-4567',
      );
      expect(conflicts.map((t) => t.number), [12, 47, 48]);
    });

    test('el aviso dice de quién es cada número', () {
      final conflicts =
          ticketsOwnedByOthers(selected, name: 'Pedro', contact: '3001234567');
      expect(
        describeConflicts(l10nEs, conflicts, twoDigits),
        '12 es de Ana\n47–48 son de Luis',
      );
    });
  });

  group('TicketSelection', () {
    test('marca, desmarca y conserva el orden por número', () {
      final selection = TicketSelection();
      addTearDown(selection.dispose);

      selection.start([ticket(40)]);
      selection.toggle(ticket(5));
      selection.addAll([ticket(12), ticket(40)]);
      expect(selection.active, isTrue);
      expect(selection.numbers, [5, 12, 40]);

      selection.toggle(ticket(12));
      expect(selection.numbers, [5, 40]);

      selection.exit();
      expect(selection.active, isFalse);
      expect(selection.isEmpty, isTrue);
    });

    test('el título cuenta los seleccionados', () {
      expect(l10nEs.selectionTitle(0), 'Selecciona números');
      expect(l10nEs.selectionTitle(1), '1 seleccionado');
      expect(l10nEs.selectionTitle(3), '3 seleccionados');
    });
  });
}
