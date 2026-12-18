import 'package:sqflite/sqflite.dart';

import 'package:raffle/core/db/app_database.dart';
import 'package:raffle/features/raffles/data/models/raffle_model.dart';
import 'package:raffle/features/raffles/domain/entities/ticket_counts.dart';

import '../domain/alert_data.dart';

/// De dónde salen los datos de los avisos.
///
/// Es una interfaz para que las pruebas de pantalla usen datos en memoria:
/// con el reloj falso de `testWidgets` la E/S real nunca termina.
abstract class AlertSource {
  Future<AlertData> load();
}

/// Lee de SQLite lo justo para calcular los avisos.
///
/// Cuatro consultas pequeñas, todas resueltas por la base: los contadores de
/// boletos salen de un `GROUP BY` igual que en el listado, sin cargar boletos.
class AlertLocalDatasource implements AlertSource {
  AlertLocalDatasource({DatabaseProvider? databaseProvider})
      : _databaseProvider =
            databaseProvider ?? (() => AppDatabase.instance.database);

  final DatabaseProvider _databaseProvider;

  @override
  Future<AlertData> load() async {
    final db = await _databaseProvider();
    return AlertData(
      raffles: await _openRaffles(db),
      trash: await _trash(db),
      giveaways: await _pendingGiveaways(db),
    );
  }

  /// Rifas que todavía esperan algo: fuera de la papelera, sin cerrar y sin
  /// ganador. Las demás no generan avisos de sorteo.
  Future<List<RaffleAlertInfo>> _openRaffles(Database db) async {
    const open = "r.deleted_at IS NULL AND r.status <> 'expired' "
        "AND (r.winning_number IS NULL OR r.winning_number = '')";

    final rows = await db.rawQuery('''
      SELECT r.*,
             COALESCE(SUM(CASE WHEN t.status = 'sold'      THEN 1 ELSE 0 END), 0) AS sold_count,
             COALESCE(SUM(CASE WHEN t.status = 'reserved'  THEN 1 ELSE 0 END), 0) AS reserved_count,
             COALESCE(SUM(CASE WHEN t.status = 'available' THEN 1 ELSE 0 END), 0) AS available_count
      FROM raffles r
      LEFT JOIN tickets t ON t.raffle_id = r.id
      WHERE $open
      GROUP BY r.id
    ''');

    final reservations = await db.rawQuery('''
      SELECT t.raffle_id, t.reserved_at
      FROM tickets t
      JOIN raffles r ON r.id = t.raffle_id
      WHERE t.status = 'reserved' AND t.reserved_at IS NOT NULL AND $open
    ''');
    final reservedAt = <int, List<DateTime>>{};
    for (final row in reservations) {
      reservedAt
          .putIfAbsent(row['raffle_id'] as int, () => [])
          .add(parseDbDate(row['reserved_at'] as String));
    }

    return [
      for (final row in rows)
        RaffleAlertInfo(
          raffle: RaffleModel.fromMap(row),
          counts: TicketCounts(
            sold: row['sold_count'] as int,
            reserved: row['reserved_count'] as int,
            available: row['available_count'] as int,
          ),
          reservedAt: reservedAt[row['id'] as int] ?? const [],
        ),
    ];
  }

  Future<List<TrashedRaffleInfo>> _trash(Database db) async {
    final rows = await db.rawQuery(
      'SELECT id, name, deleted_at FROM raffles WHERE deleted_at IS NOT NULL',
    );
    return [
      for (final row in rows)
        TrashedRaffleInfo(
          id: row['id'] as int,
          name: row['name'] as String,
          deletedAt: parseDbDate(row['deleted_at'] as String),
        ),
    ];
  }

  Future<List<GiveawayAlertInfo>> _pendingGiveaways(Database db) async {
    final rows = await db.rawQuery('''
      SELECT g.id, g.name, g.draw_date, g.status, COUNT(p.id) AS participants
      FROM giveaways g
      LEFT JOIN participants p ON p.giveaway_id = g.id
      WHERE g.deleted_at IS NULL AND g.status = 'pending'
      GROUP BY g.id
    ''');
    return [
      for (final row in rows)
        GiveawayAlertInfo(
          id: row['id'] as int,
          name: row['name'] as String,
          drawDate: parseDbDate(row['draw_date'] as String),
          status: row['status'] as String,
          participants: row['participants'] as int,
        ),
    ];
  }
}
