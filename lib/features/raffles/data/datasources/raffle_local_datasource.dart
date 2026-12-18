import 'dart:math' as math;

import 'package:sqflite/sqflite.dart';

import 'package:raffle/core/db/app_database.dart';
import '../models/raffle_model.dart';
import '../models/ticket_model.dart';

/// Filtro reutilizable para las consultas del listado.
typedef _Filter = ({String where, List<Object?> args});

/// Consultas sobre las tablas `raffles` y `tickets`.
///
/// Todo lo que puede resolver SQLite (contar, filtrar, ordenar, paginar) se
/// resuelve en SQL: la app puede tener rifas de diez mil boletos y traerlos a
/// memoria para contarlos no escala.
///
/// Las rifas se borran de forma suave: `deleted_at` marca las que están en la
/// papelera.
class RaffleLocalDatasource {
  final DatabaseProvider _databaseProvider;

  RaffleLocalDatasource({DatabaseProvider? databaseProvider})
      : _databaseProvider =
            databaseProvider ?? (() => AppDatabase.instance.database);

  static final RaffleLocalDatasource instance = RaffleLocalDatasource();

  Future<Database> get _db => _databaseProvider();

  // --------------------------------------------------------------------
  // Listado
  // --------------------------------------------------------------------

  /// Rifas con sus contadores de boletos resueltos por SQLite.
  ///
  /// Devuelve una fila por rifa con cuántos boletos hay vendidos, reservados y
  /// disponibles, sin traer ni un solo boleto a memoria.
  Future<List<Map<String, dynamic>>> getRaffleSummaries({
    bool inTrash = false,
    String? search,
    String? status,
    int? limit,
    int? offset,
  }) async {
    final db = await _db;
    final filter = _raffleFilter(
      inTrash: inTrash,
      search: search,
      status: status,
    );
    final orderColumn = inTrash ? 'r.deleted_at' : 'r.created_at';

    return db.rawQuery(
      '''
      SELECT r.*,
             COALESCE(SUM(CASE WHEN t.status = 'sold'      THEN 1 ELSE 0 END), 0) AS sold_count,
             COALESCE(SUM(CASE WHEN t.status = 'reserved'  THEN 1 ELSE 0 END), 0) AS reserved_count,
             COALESCE(SUM(CASE WHEN t.status = 'available' THEN 1 ELSE 0 END), 0) AS available_count
      FROM raffles r
      LEFT JOIN tickets t ON t.raffle_id = r.id
      WHERE ${filter.where}
      GROUP BY r.id
      ORDER BY $orderColumn DESC
      ${limit == null ? '' : 'LIMIT ? OFFSET ?'}
      ''',
      [...filter.args, if (limit != null) limit, if (limit != null) offset ?? 0],
    );
  }

  /// Cuántas rifas cumplen el filtro. Necesario para paginar sin cargarlas.
  Future<int> countRaffles({
    bool inTrash = false,
    String? search,
    String? status,
  }) async {
    final db = await _db;
    final filter = _raffleFilter(
      inTrash: inTrash,
      search: search,
      status: status,
    );

    final rows = await db.rawQuery(
      'SELECT COUNT(*) FROM raffles r WHERE ${filter.where}',
      filter.args,
    );
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  /// Construye el `WHERE` del listado con parámetros, nunca interpolando lo
  /// que escribe la persona usuaria.
  _Filter _raffleFilter({
    required bool inTrash,
    String? search,
    String? status,
  }) {
    final clauses = <String>[
      inTrash ? 'r.deleted_at IS NOT NULL' : 'r.deleted_at IS NULL',
    ];
    final args = <Object?>[];

    final term = search?.trim().toLowerCase();
    if (term != null && term.isNotEmpty) {
      // LOWER() para que el filtro se comporte igual que el `toLowerCase()`
      // que hacía la lista en Dart.
      clauses.add(
        r"(LOWER(r.name) LIKE ? ESCAPE '\' "
        r"OR LOWER(r.lottery_number) LIKE ? ESCAPE '\')",
      );
      final pattern = '%${_escapeLike(term)}%';
      args
        ..add(pattern)
        ..add(pattern);
    }

    if (status != null && status != 'all') {
      clauses.add('r.status = ?');
      args.add(status);
    }

    return (where: clauses.join(' AND '), args: args);
  }

  /// Neutraliza los comodines de `LIKE` en lo que escribe la persona usuaria,
  /// para que buscar "50%" no devuelva media base.
  static String _escapeLike(String value) => value
      .replaceAll(r'\', r'\\')
      .replaceAll('%', r'\%')
      .replaceAll('_', r'\_');

  // --------------------------------------------------------------------
  // Detalle y boletos
  // --------------------------------------------------------------------

  Future<Map<String, dynamic>?> getRaffleById(int id) async {
    final db = await _db;
    final rows = await db.query('raffles', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : rows.first;
  }

  /// Una página de boletos, ordenados por número.
  ///
  /// Sin `limit` devuelve todos: lo usan la exportación y el compartir, que sí
  /// necesitan la lista completa.
  Future<List<Map<String, dynamic>>> getTickets(
    int raffleId, {
    int? limit,
    int? offset,
    String? status,
  }) async {
    final db = await _db;
    final hasStatus = status != null && status != 'all';

    return db.query(
      'tickets',
      where: hasStatus ? 'raffle_id = ? AND status = ?' : 'raffle_id = ?',
      whereArgs: [raffleId, if (hasStatus) status],
      orderBy: 'number ASC',
      limit: limit,
      offset: limit == null ? null : (offset ?? 0),
    );
  }

  /// Cuántos boletos hay en cada estado, contados por SQLite.
  Future<Map<String, int>> getTicketStatusCounts(int raffleId) async {
    final db = await _db;
    final rows = await db.rawQuery(
      'SELECT status, COUNT(*) AS total FROM tickets '
      'WHERE raffle_id = ? GROUP BY status',
      [raffleId],
    );

    final counts = {'available': 0, 'reserved': 0, 'sold': 0};
    for (final row in rows) {
      counts[row['status'] as String] = row['total'] as int;
    }
    return counts;
  }

  /// Cuántos boletos tienen comprador asignado, por estado.
  ///
  /// Lo necesita el resumen de compradores del detalle, que antes recorría los
  /// diez mil boletos en Dart para contarlos.
  Future<Map<String, int>> getBuyerCounts(int raffleId) async {
    final db = await _db;
    final rows = await db.rawQuery(
      '''
      SELECT
        COUNT(*) AS total,
        COALESCE(SUM(CASE WHEN status = 'sold'     THEN 1 ELSE 0 END), 0) AS sold,
        COALESCE(SUM(CASE WHEN status = 'reserved' THEN 1 ELSE 0 END), 0) AS reserved
      FROM tickets
      WHERE raffle_id = ? AND buyer_name IS NOT NULL AND TRIM(buyer_name) <> ''
      ''',
      [raffleId],
    );

    final row = rows.first;
    return {
      'total': row['total'] as int,
      'sold': row['sold'] as int,
      'reserved': row['reserved'] as int,
    };
  }

  /// Un boleto disponible al azar, elegido por SQLite.
  ///
  /// Se sortea en la base y no en Dart: la pantalla solo tiene cargada una
  /// página de boletos, así que elegir en memoria sortearía entre cien de diez
  /// mil.
  Future<Map<String, dynamic>?> pickWinningTicket(int raffleId) async {
    final db = await _db;

    // Si hay boletos vendidos el ganador sale de ellos: sortear entre los
    // disponibles garantizaba que ganase un número que nadie compró, justo lo
    // contrario de lo que hace una rifa.
    final sold = await db.rawQuery(
      "SELECT * FROM tickets WHERE raffle_id = ? AND status = 'sold' "
      'ORDER BY RANDOM() LIMIT 1',
      [raffleId],
    );
    if (sold.isNotEmpty) return sold.first;

    // Sin ventas todavía entran todos, para poder probar el sorteo antes de
    // vender nada.
    final any = await db.rawQuery(
      'SELECT * FROM tickets WHERE raffle_id = ? ORDER BY RANDOM() LIMIT 1',
      [raffleId],
    );
    return any.isEmpty ? null : any.first;
  }

  /// Solo los boletos que tienen comprador, para la lista de compradores.
  Future<List<Map<String, dynamic>>> getTicketsWithBuyers(int raffleId) async {
    final db = await _db;
    return db.query(
      'tickets',
      where: "raffle_id = ? AND buyer_name IS NOT NULL AND TRIM(buyer_name) <> ''",
      whereArgs: [raffleId],
      orderBy: 'number ASC',
    );
  }

  /// Un boleto por su número, para abrirlo sin recorrer la cuadrícula.
  Future<Map<String, dynamic>?> getTicketByNumber(
    int raffleId,
    int number,
  ) async {
    final db = await _db;
    final rows = await db.query(
      'tickets',
      where: 'raffle_id = ? AND number = ?',
      whereArgs: [raffleId, number],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  /// Los boletos de la rifa con esos números, ordenados. Los que no existen
  /// simplemente no aparecen: así quien llama sabe cuáles no son de la rifa.
  Future<List<Map<String, dynamic>>> getTicketsByNumbers(
    int raffleId,
    List<int> numbers,
  ) async {
    if (numbers.isEmpty) return const [];
    final db = await _db;
    final rows = <Map<String, dynamic>>[];
    for (final chunk in _chunks(numbers.toSet().toList())) {
      rows.addAll(await db.query(
        'tickets',
        where: 'raffle_id = ? AND number IN (${_marks(chunk.length)})',
        whereArgs: [raffleId, ...chunk],
      ));
    }
    rows.sort((a, b) => (a['number'] as int).compareTo(b['number'] as int));
    return rows;
  }

  // --------------------------------------------------------------------
  // Escritura
  // --------------------------------------------------------------------

  /// Crea la rifa y sus boletos de forma atómica y devuelve el id asignado.
  ///
  /// Los boletos se insertan por lote: una lotería de cuatro dígitos son diez
  /// mil filas, y una a una tardaba segundos.
  Future<int> insertRaffleWithTickets(
    RaffleModel raffle,
    List<TicketModel> tickets,
  ) async {
    final db = await _db;

    return db.transaction((txn) async {
      final raffleId = await txn.insert('raffles', raffle.toColumns());

      if (tickets.isNotEmpty) {
        final batch = txn.batch();
        for (final ticket in tickets) {
          batch.insert('tickets', ticket.toColumns(raffleId: raffleId));
        }
        await batch.commit(noResult: true);
      }

      return raffleId;
    });
  }

  Future<void> updateTicket({
    required int ticketId,
    required String status,
    String? buyerName,
    String? buyerContact,
  }) async {
    final db = await _db;
    // Un boleto disponible no conserva comprador.
    final isAvailable = status == 'available';

    // `reserved_at` marca cuándo empezó la reserva, para avisar de las que
    // llevan días sin pagar. Si el boleto ya estaba reservado (por ejemplo,
    // solo se corrige el nombre) se conserva la fecha original, también si
    // era NULL; en cualquier otro estado se borra. En SQLite los valores del
    // lado derecho de un SET son los de la fila antes del cambio, así que
    // `status` aquí es el estado anterior.
    await db.rawUpdate(
      '''
      UPDATE tickets SET
        reserved_at = CASE
          WHEN ? <> 'reserved' THEN NULL
          WHEN status = 'reserved' THEN reserved_at
          ELSE ?
        END,
        status = ?,
        buyer_name = ?,
        buyer_contact = ?
      WHERE id = ?
      ''',
      [
        status,
        DateTime.now().toDbString(),
        status,
        isAvailable ? null : buyerName,
        isAvailable ? null : buyerContact,
        ticketId,
      ],
    );
  }

  /// Cambia varios boletos de la rifa a la vez, todos o ninguno.
  ///
  /// Aplica la misma regla de `reserved_at` que [updateTicket], fila por
  /// fila: el `CASE` mira el estado anterior de cada boleto, así que en un
  /// mismo lote uno que ya estaba reservado conserva su fecha y uno que se
  /// reserva ahora recibe la de hoy.
  ///
  /// Con un estado distinto de `available`, un [buyerName] o [buyerContact]
  /// `null` conserva el que ya tenía cada boleto. Es lo que necesita «Marcar
  /// pagados»: pasar a vendido sin pisar el nombre que se escribió en cada
  /// reserva. Al liberar se borran siempre.
  Future<void> updateTickets({
    required int raffleId,
    required List<int> ticketIds,
    required String status,
    String? buyerName,
    String? buyerContact,
  }) async {
    if (ticketIds.isEmpty) return;
    final db = await _db;
    final isAvailable = status == 'available';
    final now = DateTime.now().toDbString();

    await db.transaction((txn) async {
      // Por tramos: una selección puede tener los diez mil boletos de una
      // lotería de cuatro cifras y SQLite limita los parámetros por sentencia.
      for (final chunk in _chunks(ticketIds)) {
        await txn.rawUpdate(
          '''
          UPDATE tickets SET
            reserved_at = CASE
              WHEN ? <> 'reserved' THEN NULL
              WHEN status = 'reserved' THEN reserved_at
              ELSE ?
            END,
            status = ?,
            ${isAvailable ? 'buyer_name = NULL, buyer_contact = NULL' : 'buyer_name = COALESCE(?, buyer_name), buyer_contact = COALESCE(?, buyer_contact)'}
          WHERE raffle_id = ? AND id IN (${_marks(chunk.length)})
          ''',
          [
            status,
            now,
            status,
            if (!isAvailable) ...[buyerName, buyerContact],
            raffleId,
            ...chunk,
          ],
        );
      }
    });
  }

  /// Deja los boletos exactamente como estaban: estado, comprador, contacto y
  /// fecha de reserva. Es el «Deshacer» de [updateTickets].
  ///
  /// No aplica la regla de `reserved_at`: aquí la fecha que llega es la que
  /// tenía la fila, y recalcularla haría que una reserva de hace una semana
  /// pareciera de hoy y dejara de avisar.
  Future<void> restoreTickets(List<TicketModel> tickets) async {
    final rows = tickets.where((t) => t.id != null).toList();
    if (rows.isEmpty) return;
    final db = await _db;

    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final ticket in rows) {
        batch.update(
          'tickets',
          {
            'status': ticket.status,
            'buyer_name': ticket.buyerName,
            'buyer_contact': ticket.buyerContact,
            'reserved_at': ticket.reservedAt?.toDbString(),
          },
          where: 'id = ? AND raffle_id = ?',
          whereArgs: [ticket.id, ticket.raffleId],
        );
      }
      await batch.commit(noResult: true);
    });
  }

  /// Parte una lista en tramos que caben en un `IN (...)`.
  ///
  /// SQLite admite 999 parámetros por sentencia en las versiones de Android
  /// más viejas; 500 deja margen para los demás argumentos.
  static Iterable<List<int>> _chunks(List<int> values) sync* {
    const size = 500;
    for (var i = 0; i < values.length; i += size) {
      yield values.sublist(i, math.min(i + size, values.length));
    }
  }

  static String _marks(int count) => List.filled(count, '?').join(', ');

  /// Devuelve todos los boletos de una rifa al estado disponible.
  Future<void> releaseTickets(int raffleId) async {
    final db = await _db;
    await db.update(
      'tickets',
      {
        'status': 'available',
        'buyer_name': null,
        'buyer_contact': null,
        'reserved_at': null,
      },
      where: 'raffle_id = ?',
      whereArgs: [raffleId],
    );
  }

  Future<void> updateRaffleStatus(int raffleId, String newStatus) =>
      _touch(raffleId, {'status': newStatus});

  Future<void> updateRaffle({
    required int raffleId,
    required String name,
    required String lotteryNumber,
    required int priceMinor,
    required DateTime date,
    String? imagePath,
  }) {
    return _touch(raffleId, {
      'name': name,
      'lottery_number': lotteryNumber,
      'price_minor': priceMinor,
      'draw_date': date.toDbString(),
      'image_path': imagePath,
    });
  }

  /// Guarda el número ganador y, si la rifa se juega en la app, la da por
  /// terminada en la misma transacción.
  ///
  /// Para deshacerlo está [resetDraw]; pasar una cadena vacía aquí no reinicia
  /// nada, solo dejaría la rifa cerrada y sin ganador.
  Future<void> setWinningNumberAndFinishRaffle(
    int raffleId,
    String winningNumber,
  ) async {
    if (winningNumber.isEmpty) return resetDraw(raffleId);

    final db = await _db;

    await db.transaction((txn) async {
      final rows =
          await txn.query('raffles', where: 'id = ?', whereArgs: [raffleId]);
      if (rows.isEmpty) return;

      final gameType = rows.first['game_type'] as String;
      final values = <String, dynamic>{
        'winning_number': winningNumber,
        'updated_at': DateTime.now().toDbString(),
      };

      if (gameType == 'app') {
        values['status'] = 'expired';
      }

      await txn
          .update('raffles', values, where: 'id = ?', whereArgs: [raffleId]);
    });
  }

  /// Deshace el sorteo: borra el número ganador y reabre la rifa.
  ///
  /// Las dos cosas van juntas en una transacción. Limpiar solo el número
  /// dejaba la rifa en `expired` para siempre, sin forma de volver a sortear
  /// ni de vender, que era el reinicio anterior.
  Future<void> resetDraw(int raffleId) async {
    final db = await _db;
    await db.update(
      'raffles',
      {
        'winning_number': null,
        'status': 'active',
        'updated_at': DateTime.now().toDbString(),
      },
      where: 'id = ?',
      whereArgs: [raffleId],
    );
  }

  // --------------------------------------------------------------------
  // Papelera
  // --------------------------------------------------------------------

  /// Envía la rifa a la papelera. Los boletos se conservan intactos para poder
  /// restaurarla tal cual.
  Future<void> moveToTrash(int raffleId) =>
      _touch(raffleId, {'deleted_at': DateTime.now().toDbString()});

  Future<void> restoreFromTrash(int raffleId) =>
      _touch(raffleId, {'deleted_at': null});

  /// Borrado definitivo. Los boletos se van por `ON DELETE CASCADE`.
  Future<void> deleteForever(int raffleId) async {
    final db = await _db;
    await db.delete('raffles', where: 'id = ?', whereArgs: [raffleId]);
  }

  Future<void> emptyTrash() async {
    final db = await _db;
    await db.delete('raffles', where: 'deleted_at IS NOT NULL');
  }

  /// Elimina lo que lleve demasiado tiempo en la papelera.
  ///
  /// Devuelve cuántas rifas se borraron.
  Future<int> purgeTrashOlderThan(Duration retention) async {
    final db = await _db;
    final cutoff = DateTime.now().subtract(retention).toDbString();

    // Las fechas se guardan en UTC ISO-8601, que es comparable como texto.
    return db.delete(
      'raffles',
      where: 'deleted_at IS NOT NULL AND deleted_at < ?',
      whereArgs: [cutoff],
    );
  }

  /// Aplica cambios a una rifa refrescando siempre `updated_at`.
  Future<void> _touch(int raffleId, Map<String, dynamic> values) async {
    final db = await _db;
    await db.update(
      'raffles',
      {...values, 'updated_at': DateTime.now().toDbString()},
      where: 'id = ?',
      whereArgs: [raffleId],
    );
  }
}
