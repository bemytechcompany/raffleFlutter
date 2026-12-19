import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:raffle/core/db/app_database.dart';
import 'package:raffle/features/alerts/data/alert_local_datasource.dart';
import 'package:raffle/features/giveaways/data/datasources/giveaway_local_datasource.dart';
import 'package:raffle/features/giveaways/data/models/giveaway_model.dart';
import 'package:raffle/features/raffles/data/datasources/raffle_local_datasource.dart';
import 'package:raffle/features/raffles/data/models/raffle_model.dart';
import 'package:raffle/features/raffles/data/models/ticket_model.dart';

RaffleModel buildRaffle({
  String name = 'Rifa de prueba',
  String status = 'active',
  String? winningNumber,
  DateTime? deletedAt,
}) {
  final date = DateTime(2026, 12, 20);
  return RaffleModel(
    id: null,
    name: name,
    lotteryNumber: '',
    priceMinor: 100000,
    totalTickets: 5,
    status: status,
    createdAt: date,
    updatedAt: date,
    date: date,
    gameType: 'app',
    digitCount: 2,
    winningNumber: winningNumber,
    deletedAt: deletedAt,
  );
}

List<TicketModel> buildTickets(int count, {String status = 'available'}) {
  return List.generate(
    count,
    (i) => TicketModel(
      id: null,
      raffleId: 0,
      number: i + 1,
      status: status,
    ),
  );
}

Future<Database> openCurrentSchema() {
  return databaseFactoryFfi.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(
      version: AppSchema.version,
      onConfigure: AppSchema.onConfigure,
      onCreate: AppSchema.onCreate,
      onUpgrade: AppSchema.onUpgrade,
    ),
  );
}

void main() {
  sqfliteFfiInit();

  group('migración a la versión 2', () {
    test('agrega reserved_at y deja las reservas existentes en NULL', () async {
      final dir = await Directory.systemTemp.createTemp('raffle_migration');
      addTearDown(() => dir.delete(recursive: true));
      final path = p.join(dir.path, 'raffle_app.db');

      // Una base de la versión 1: `tickets` todavía sin `reserved_at`. La
      // rifa sí tenía precio desde la versión 1, y la migración a la 3 lo usa.
      var db = await databaseFactoryFfi.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 1,
          onConfigure: AppSchema.onConfigure,
          onCreate: (db, _) async {
            await db.execute(
              'CREATE TABLE raffles '
              '(id INTEGER PRIMARY KEY, name TEXT, price_minor INTEGER)',
            );
            await db.execute('''
              CREATE TABLE tickets (
                id            INTEGER PRIMARY KEY AUTOINCREMENT,
                raffle_id     INTEGER NOT NULL REFERENCES raffles (id),
                number        INTEGER NOT NULL,
                status        TEXT    NOT NULL DEFAULT 'available',
                buyer_name    TEXT,
                buyer_contact TEXT
              )
            ''');
          },
        ),
      );
      await db.insert(
          'raffles', {'id': 1, 'name': 'Vieja', 'price_minor': 100000});
      await db.insert('tickets', {
        'raffle_id': 1,
        'number': 7,
        'status': 'reserved',
        'buyer_name': 'Ana',
      });
      await db.close();

      db = await databaseFactoryFfi.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: AppSchema.version,
          onConfigure: AppSchema.onConfigure,
          onCreate: AppSchema.onCreate,
          onUpgrade: AppSchema.onUpgrade,
        ),
      );
      addTearDown(db.close);

      final columns = await db.rawQuery('PRAGMA table_info(tickets)');
      expect(columns.map((c) => c['name']), contains('reserved_at'));

      final ticket = (await db.query('tickets')).single;
      expect(ticket['status'], 'reserved');
      expect(ticket['buyer_name'], 'Ana');
      expect(ticket['reserved_at'], isNull,
          reason: 'no se sabe desde cuándo estaba reservado');
    });
  });

  group('reserved_at al cambiar un boleto', () {
    late Database db;
    late RaffleLocalDatasource datasource;

    setUp(() async {
      db = await openCurrentSchema();
      datasource = RaffleLocalDatasource(databaseProvider: () async => db);
    });

    tearDown(() async => db.close());

    Future<Map<String, Object?>> ticketRow(int id) async =>
        (await db.query('tickets', where: 'id = ?', whereArgs: [id])).single;

    test('reservar guarda la fecha en UTC; vender o liberar la borra',
        () async {
      final raffleId = await datasource.insertRaffleWithTickets(
        buildRaffle(),
        buildTickets(2),
      );
      final ticketId =
          (await datasource.getTickets(raffleId)).first['id'] as int;

      final before = DateTime.now().subtract(const Duration(seconds: 1));
      await datasource.updateTicket(
        ticketId: ticketId,
        status: 'reserved',
        buyerName: 'Ana',
      );
      final after = DateTime.now().add(const Duration(seconds: 1));

      final reservedAt = (await ticketRow(ticketId))['reserved_at'] as String;
      expect(reservedAt, endsWith('Z'), reason: 'como las demás fechas');
      final parsed = DateTime.parse(reservedAt);
      expect(parsed.isAfter(before) && parsed.isBefore(after), isTrue);

      await datasource.updateTicket(
        ticketId: ticketId,
        status: 'sold',
        buyerName: 'Ana',
      );
      expect((await ticketRow(ticketId))['reserved_at'], isNull);

      await datasource.updateTicket(
        ticketId: ticketId,
        status: 'reserved',
        buyerName: 'Ana',
      );
      await datasource.updateTicket(ticketId: ticketId, status: 'available');
      final released = await ticketRow(ticketId);
      expect(released['reserved_at'], isNull);
      expect(released['buyer_name'], isNull);
    });

    test('seguir reservado conserva la fecha original', () async {
      final raffleId = await datasource.insertRaffleWithTickets(
        buildRaffle(),
        buildTickets(1),
      );
      final ticketId =
          (await datasource.getTickets(raffleId)).first['id'] as int;
      await datasource.updateTicket(
        ticketId: ticketId,
        status: 'reserved',
        buyerName: 'Ana',
      );
      const original = '2026-12-01T15:00:00.000Z';
      await db.update(
        'tickets',
        {'reserved_at': original},
        where: 'id = ?',
        whereArgs: [ticketId],
      );

      // Solo se corrige el nombre: la reserva no empieza de nuevo.
      await datasource.updateTicket(
        ticketId: ticketId,
        status: 'reserved',
        buyerName: 'Ana María',
      );

      final row = await ticketRow(ticketId);
      expect(row['reserved_at'], original);
      expect(row['buyer_name'], 'Ana María');
    });

    test('una reserva antigua sin fecha sigue sin fecha', () async {
      final raffleId = await datasource.insertRaffleWithTickets(
        buildRaffle(),
        buildTickets(1, status: 'reserved'),
      );
      final ticketId =
          (await datasource.getTickets(raffleId)).first['id'] as int;

      await datasource.updateTicket(
        ticketId: ticketId,
        status: 'reserved',
        buyerName: 'Luis',
      );

      expect((await ticketRow(ticketId))['reserved_at'], isNull);
    });

    test('releaseTickets también borra la fecha', () async {
      final raffleId = await datasource.insertRaffleWithTickets(
        buildRaffle(),
        buildTickets(2),
      );
      for (final row in await datasource.getTickets(raffleId)) {
        await datasource.updateTicket(
          ticketId: row['id'] as int,
          status: 'reserved',
          buyerName: 'Ana',
        );
      }

      await datasource.releaseTickets(raffleId);

      final rows = await datasource.getTickets(raffleId);
      expect(rows.map((r) => r['reserved_at']), everyElement(isNull));
    });

    test('el modelo expone la fecha de reserva', () async {
      final raffleId = await datasource.insertRaffleWithTickets(
        buildRaffle(),
        buildTickets(1),
      );
      final ticketId =
          (await datasource.getTickets(raffleId)).first['id'] as int;
      await datasource.updateTicket(
        ticketId: ticketId,
        status: 'reserved',
        buyerName: 'Ana',
      );

      final ticket =
          TicketModel.fromMap((await datasource.getTickets(raffleId)).first)
              .toEntity();
      expect(ticket.reservedAt, isNotNull);
      expect(ticket.reservedAt!.isUtc, isFalse, reason: 'en hora local');
    });
  });

  group('AlertLocalDatasource', () {
    late Database db;

    setUp(() async => db = await openCurrentSchema());
    tearDown(() async => db.close());

    test('lee rifas abiertas, papelera y sorteos pendientes', () async {
      final raffles = RaffleLocalDatasource(databaseProvider: () async => db);
      final giveaways =
          GiveawayLocalDatasource(databaseProvider: () async => db);

      final openId = await raffles.insertRaffleWithTickets(
        buildRaffle(name: 'Abierta'),
        buildTickets(5),
      );
      final tickets = await raffles.getTickets(openId);
      // Una reserva con fecha, una legada sin fecha y una venta.
      await raffles.updateTicket(
        ticketId: tickets[0]['id'] as int,
        status: 'reserved',
        buyerName: 'Ana',
      );
      await db.update(
        'tickets',
        {'status': 'reserved', 'buyer_name': 'Luis'},
        where: 'id = ?',
        whereArgs: [tickets[1]['id']],
      );
      await raffles.updateTicket(
        ticketId: tickets[2]['id'] as int,
        status: 'sold',
        buyerName: 'Eva',
      );

      await raffles.insertRaffleWithTickets(
        buildRaffle(name: 'Cerrada', status: 'expired'),
        buildTickets(1),
      );
      await raffles.insertRaffleWithTickets(
        buildRaffle(name: 'Con ganador', winningNumber: '3'),
        buildTickets(1),
      );
      final trashedId = await raffles.insertRaffleWithTickets(
        buildRaffle(name: 'En papelera'),
        buildTickets(1),
      );
      await raffles.moveToTrash(trashedId);

      final created = DateTime(2026, 12, 1);
      final pendingId = await giveaways.insertGiveaway(GiveawayModel(
        id: null,
        name: 'Navidad',
        description: '',
        drawDate: DateTime(2026, 12, 24),
        status: 'pending',
        createdAt: created,
        updatedAt: created,
      ));
      await giveaways.insertGiveaway(GiveawayModel(
        id: null,
        name: 'Ya hecho',
        description: '',
        drawDate: DateTime(2026, 12, 1),
        status: 'completed',
        createdAt: created,
        updatedAt: created,
      ));
      for (final name in ['Ana', 'Luis']) {
        await db.insert('participants', {
          'giveaway_id': pendingId,
          'name': name,
          'created_at': created.toDbString(),
          'updated_at': created.toDbString(),
        });
      }

      final data =
          await AlertLocalDatasource(databaseProvider: () async => db).load();

      final open = data.raffles.single;
      expect(open.raffle.name, 'Abierta');
      expect(open.counts.reserved, 2);
      expect(open.counts.sold, 1);
      expect(open.counts.available, 2);
      expect(open.reservedAt, hasLength(1),
          reason: 'la reserva legada no tiene fecha');

      expect(data.trash.single.id, trashedId);
      expect(data.trash.single.name, 'En papelera');

      final giveaway = data.giveaways.single;
      expect(giveaway.name, 'Navidad');
      expect(giveaway.participants, 2);
    });
  });
}
