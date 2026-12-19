import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:raffle/core/db/app_database.dart';
import 'package:raffle/features/alerts/data/alert_local_datasource.dart';
import 'package:raffle/features/raffles/data/datasources/raffle_local_datasource.dart';
import 'package:raffle/features/raffles/data/models/raffle_model.dart';
import 'package:raffle/features/raffles/data/models/ticket_model.dart';
import 'package:raffle/features/raffles/data/repositories/raffle_repository_impl.dart';
import 'package:raffle/features/raffles/domain/entities/ticket_counts.dart';

/// $10.000 y $12.000 en unidades mínimas.
const diezMil = 1000000;
const doceMil = 1200000;

RaffleModel buildRaffle({int priceMinor = diezMil, int totalTickets = 10}) {
  final date = DateTime(2026, 12, 20);
  return RaffleModel(
    id: null,
    name: 'Rifa de prueba',
    lotteryNumber: '',
    priceMinor: priceMinor,
    totalTickets: totalTickets,
    status: 'active',
    createdAt: date,
    updatedAt: date,
    date: date,
    gameType: 'app',
    digitCount: 2,
  );
}

List<TicketModel> buildTickets(int count) => List.generate(
      count,
      (i) => TicketModel(
        id: null,
        raffleId: 0,
        number: i + 1,
        status: 'available',
      ),
    );

OpenDatabaseOptions currentSchema() => OpenDatabaseOptions(
      version: AppSchema.version,
      onConfigure: AppSchema.onConfigure,
      onCreate: AppSchema.onCreate,
      onUpgrade: AppSchema.onUpgrade,
    );

/// El precio de cada boleto se fija al venderlo o apartarlo: cambiar después
/// el de la rifa no puede cambiar lo ya cobrado.
void main() {
  sqfliteFfiInit();

  group('migración a la versión 3', () {
    test('los vendidos y apartados toman el precio de su rifa; '
        'los disponibles quedan en NULL', () async {
      final dir = await Directory.systemTemp.createTemp('raffle_v3');
      addTearDown(() => dir.delete(recursive: true));
      final path = p.join(dir.path, 'raffle_app.db');

      // Una base de la versión 2: `tickets` todavía sin `price_minor`.
      var db = await databaseFactoryFfi.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 2,
          onConfigure: AppSchema.onConfigure,
          onCreate: (db, _) async {
            await db.execute('CREATE TABLE raffles '
                '(id INTEGER PRIMARY KEY, name TEXT, price_minor INTEGER)');
            await db.execute('''
              CREATE TABLE tickets (
                id            INTEGER PRIMARY KEY AUTOINCREMENT,
                raffle_id     INTEGER NOT NULL REFERENCES raffles (id),
                number        INTEGER NOT NULL,
                status        TEXT    NOT NULL DEFAULT 'available',
                buyer_name    TEXT,
                buyer_contact TEXT,
                reserved_at   TEXT
              )
            ''');
          },
        ),
      );
      await db.insert('raffles', {'id': 1, 'name': 'A', 'price_minor': diezMil});
      await db.insert('raffles', {'id': 2, 'name': 'B', 'price_minor': 500000});
      for (final row in [
        [1, 1, 'sold'],
        [1, 2, 'reserved'],
        [1, 3, 'available'],
        [2, 1, 'sold'],
      ]) {
        await db.insert('tickets', {
          'raffle_id': row[0],
          'number': row[1],
          'status': row[2],
        });
      }
      await db.close();

      db = await databaseFactoryFfi.openDatabase(path, options: currentSchema());
      addTearDown(db.close);

      expect(await db.getVersion(), AppSchema.version);
      final columns = await db.rawQuery('PRAGMA table_info(tickets)');
      expect(columns.map((c) => c['name']), contains('price_minor'));

      final rows = await db.query('tickets', orderBy: 'raffle_id, number');
      expect(rows.map((r) => r['price_minor']), [diezMil, diezMil, null, 500000],
          reason: 'cada uno con el precio que la app ya mostraba');
    });

    test('una instalación nueva crea la columna y rechaza precios negativos',
        () async {
      final db = await databaseFactoryFfi.openDatabase(
        inMemoryDatabasePath,
        options: currentSchema(),
      );
      addTearDown(db.close);
      final datasource = RaffleLocalDatasource(databaseProvider: () async => db);
      final raffleId =
          await datasource.insertRaffleWithTickets(buildRaffle(), buildTickets(1));

      final ticket = (await datasource.getTickets(raffleId)).single;
      expect(ticket.containsKey('price_minor'), isTrue);
      expect(ticket['price_minor'], isNull);
      await expectLater(
        db.update('tickets', {'price_minor': -1}),
        throwsA(isA<DatabaseException>()),
      );
    });
  });

  group('con una rifa de diez boletos a \$10.000', () {
    late Database db;
    late RaffleLocalDatasource datasource;
    late int raffleId;

    setUp(() async {
      db = await databaseFactoryFfi.openDatabase(
        inMemoryDatabasePath,
        options: currentSchema(),
      );
      datasource = RaffleLocalDatasource(databaseProvider: () async => db);
      raffleId = await datasource.insertRaffleWithTickets(
          buildRaffle(), buildTickets(10));
    });

    tearDown(() async => db.close());

    Future<Map<int, TicketModel>> byNumber([int? id]) async => {
          for (final row in await datasource.getTickets(id ?? raffleId))
            row['number'] as int: TicketModel.fromMap(row),
        };

    Future<int> idOf(int number) async => (await byNumber())[number]!.id!;

    Future<List<int>> idsOf(List<int> numbers) async {
      final tickets = await byNumber();
      return [for (final n in numbers) tickets[n]!.id!];
    }

    Future<int?> priceOf(int number) async => (await byNumber())[number]!.priceMinor;

    /// Cambia el precio como lo hace la edición de la rifa.
    Future<void> setRafflePrice(int priceMinor, {bool reprice = false}) {
      return datasource.updateRaffle(
        raffleId: raffleId,
        name: 'Rifa de prueba',
        lotteryNumber: '',
        priceMinor: priceMinor,
        date: DateTime(2026, 12, 20),
        repriceCommittedTickets: reprice,
      );
    }

    Future<void> sell(int number, String status, {String name = 'Ana'}) async {
      await datasource.updateTicket(
        ticketId: await idOf(number),
        status: status,
        buyerName: name,
      );
    }

    group('un boleto', () {
      test('vender o apartar guarda el precio del momento', () async {
        await sell(1, 'sold');
        await sell(2, 'reserved');

        expect(await priceOf(1), diezMil);
        expect(await priceOf(2), diezMil);
        expect(await priceOf(3), isNull, reason: 'disponible: vale el de la rifa');
      });

      test('cambiar el precio de la rifa no toca lo ya vendido', () async {
        await sell(1, 'sold');
        await setRafflePrice(doceMil);
        await sell(2, 'sold');

        expect(await priceOf(1), diezMil);
        expect(await priceOf(2), doceMil, reason: 'la venta nueva, al nuevo');
      });

      test('de apartado a vendido conserva el precio acordado', () async {
        await sell(1, 'reserved');
        await setRafflePrice(doceMil);

        await sell(1, 'reserved', name: 'Ana María'); // solo corrige el nombre
        expect(await priceOf(1), diezMil);

        await sell(1, 'sold', name: 'Ana María');
        expect(await priceOf(1), diezMil,
            reason: 'el comprador se comprometió a ese precio');
      });

      test('liberar borra el precio y una venta nueva toma el actual',
          () async {
        await sell(1, 'sold');
        await datasource.updateTicket(
            ticketId: await idOf(1), status: 'available');
        expect(await priceOf(1), isNull);

        await setRafflePrice(doceMil);
        await sell(1, 'sold', name: 'Luis');
        expect(await priceOf(1), doceMil);
      });

      test('un vendido sin precio guardado vale el actual y lo toma al tocarlo',
          () async {
        // Como una fila que se saltó la migración.
        await db.update(
          'tickets',
          {'status': 'sold', 'buyer_name': 'Eva', 'price_minor': null},
          where: 'raffle_id = ? AND number = 1',
          whereArgs: [raffleId],
        );
        expect(
            (await datasource.getTicketStatusCounts(raffleId))['sold_minor'],
            diezMil);

        await sell(1, 'sold', name: 'Eva');
        expect(await priceOf(1), diezMil);
      });
    });

    group('en bloque', () {
      test('los nuevos toman el precio de hoy y los ya apartados el suyo',
          () async {
        await datasource.updateTickets(
          raffleId: raffleId,
          ticketIds: await idsOf([1]),
          status: 'reserved',
          buyerName: 'Pedro',
          buyerContact: '1',
        );
        await setRafflePrice(doceMil);

        await datasource.updateTickets(
          raffleId: raffleId,
          ticketIds: await idsOf([1, 2]),
          status: 'sold',
          buyerName: 'Pedro',
          buyerContact: '1',
        );

        expect(await priceOf(1), diezMil, reason: 'ya estaba apartado');
        expect(await priceOf(2), doceMil, reason: 'se vende hoy');
      });

      test('liberar en bloque borra los precios', () async {
        final ids = await idsOf([4, 5]);
        await datasource.updateTickets(
          raffleId: raffleId,
          ticketIds: ids,
          status: 'sold',
          buyerName: 'Luis',
          buyerContact: '2',
        );
        await datasource.updateTickets(
          raffleId: raffleId,
          ticketIds: ids,
          status: 'available',
        );

        expect(await priceOf(4), isNull);
        expect(await priceOf(5), isNull);
      });

      test('reiniciar la rifa borra todos los precios', () async {
        await sell(1, 'sold');
        await sell(2, 'reserved');

        await datasource.releaseTickets(raffleId);

        final tickets = await byNumber();
        expect(tickets.values.map((t) => t.priceMinor), everyElement(isNull));
      });

      test('deshacer devuelve el precio que tenía cada boleto', () async {
        await sell(1, 'reserved');
        final snapshot = (await datasource.getTicketsByNumbers(raffleId, [1, 2]))
            .map(TicketModel.fromMap)
            .toList();
        await setRafflePrice(doceMil, reprice: true);
        await datasource.updateTickets(
          raffleId: raffleId,
          ticketIds: await idsOf([1, 2]),
          status: 'sold',
          buyerName: 'Pedro',
          buyerContact: '9',
        );

        await datasource.restoreTickets(snapshot);

        final tickets = await byNumber();
        expect(tickets[1]!.status, 'reserved');
        expect(tickets[1]!.priceMinor, diezMil);
        expect(tickets[2]!.status, 'available');
        expect(tickets[2]!.priceMinor, isNull);
      });
    });

    group('importes', () {
      test('suman cada boleto a su precio en el detalle, el listado y los '
          'avisos', () async {
        await sell(1, 'sold');
        await setRafflePrice(doceMil);
        await sell(2, 'sold');
        await sell(3, 'reserved');

        final counts = await datasource.getTicketStatusCounts(raffleId);
        expect(counts['sold'], 2);
        expect(counts['sold_minor'], diezMil + doceMil);
        expect(counts['reserved_minor'], doceMil);

        final summary = (await datasource.getRaffleSummaries()).single;
        expect(summary['sold_minor'], diezMil + doceMil);
        expect(summary['reserved_minor'], doceMil);

        final alerts =
            await AlertLocalDatasource(databaseProvider: () async => db).load();
        final alertCounts = alerts.raffles.single.counts;
        expect(alertCounts.soldMinor, diezMil + doceMil);
        expect(alertCounts.reservedMinor, doceMil);
      });
    });

    group('cambiar el precio de la rifa', () {
      test('sin repreciar, vendidos y apartados conservan su precio', () async {
        await sell(1, 'sold');
        await sell(2, 'reserved');

        await setRafflePrice(doceMil);

        expect(await priceOf(1), diezMil);
        expect(await priceOf(2), diezMil);
        final raffle = await datasource.getRaffleById(raffleId);
        expect(raffle!['price_minor'], doceMil);
      });

      test('repreciando, vendidos y apartados pasan al precio nuevo; '
          'los disponibles siguen sin precio', () async {
        await sell(1, 'sold');
        await sell(2, 'reserved');

        await setRafflePrice(doceMil, reprice: true);

        expect(await priceOf(1), doceMil);
        expect(await priceOf(2), doceMil);
        expect(await priceOf(3), isNull);
      });

      test('repriceCommittedTickets solo toca los de esa rifa', () async {
        final otherId = await datasource.insertRaffleWithTickets(
            buildRaffle(), buildTickets(2));
        final other = (await byNumber(otherId))[1]!;
        await datasource.updateTicket(
            ticketId: other.id!, status: 'sold', buyerName: 'Otra');
        await sell(1, 'sold');
        await sell(2, 'reserved');

        final changed =
            await datasource.repriceCommittedTickets(raffleId, doceMil);

        expect(changed, 2);
        expect((await byNumber(otherId))[1]!.priceMinor, diezMil);
      });

      test('getCommittedPrices dice cuántos hay y entre qué precios', () async {
        expect(await datasource.getCommittedPrices(raffleId),
            {'total': 0, 'min_price': null, 'max_price': null});

        await sell(1, 'sold');
        await setRafflePrice(doceMil);
        await sell(2, 'reserved');

        expect(await datasource.getCommittedPrices(raffleId),
            {'total': 2, 'min_price': diezMil, 'max_price': doceMil});
      });
    });

    group('repositorio', () {
      late RaffleRepositoryImpl repository;

      setUp(() {
        repository = RaffleRepositoryImpl(raffleLocalDatasource: datasource);
      });

      test('con 5 vendidos a \$10.000, subir a \$12.000 no cambia lo cobrado',
          () async {
        for (var n = 1; n <= 5; n++) {
          await sell(n, 'sold');
        }
        var details = (await repository.getRaffleDetails(raffleId))!;
        expect(details.counts.soldMinor, 5 * diezMil);

        expect(
          await repository.getCommittedPrices(raffleId),
          const CommittedPrices(
              count: 5, minPriceMinor: diezMil, maxPriceMinor: diezMil),
        );

        await repository
            .updateRaffle(details.raffle.copyWith(priceMinor: doceMil));

        details = (await repository.getRaffleDetails(raffleId))!;
        expect(details.raffle.priceMinor, doceMil);
        expect(details.counts.soldMinor, 5 * diezMil,
            reason: 'antes daba 5 × 12.000 = 60.000');
        expect(details.counts.remainingMinor(doceMil), 5 * doceMil);
        expect(details.counts.goalMinor(doceMil), 5 * diezMil + 5 * doceMil);

        final summary = (await repository.getRaffleSummaries()).items.single;
        expect(summary.collectedMinor, 5 * diezMil);
      });

      test('pasar todos al precio nuevo sí cambia lo cobrado', () async {
        for (var n = 1; n <= 5; n++) {
          await sell(n, 'sold');
        }
        final raffle = (await repository.getRaffleDetails(raffleId))!.raffle;

        await repository.updateRaffle(
          raffle.copyWith(priceMinor: doceMil),
          repriceCommittedTickets: true,
        );

        final details = (await repository.getRaffleDetails(raffleId))!;
        expect(details.counts.soldMinor, 5 * doceMil);
        expect(
          (await repository.getCommittedPrices(raffleId)).uniformPriceMinor,
          doceMil,
        );
      });

      test('los boletos leídos traen su precio', () async {
        await sell(1, 'sold');
        await setRafflePrice(doceMil);

        final ticket = (await repository.getTicketByNumber(raffleId, 1))!;
        final raffle = (await repository.getRaffleDetails(raffleId))!.raffle;
        expect(ticket.priceMinor, diezMil);
        expect(raffle.priceOf(ticket), diezMil);
        expect(
          raffle.priceOf((await repository.getTicketByNumber(raffleId, 2))!),
          doceMil,
          reason: 'un disponible vale el precio actual',
        );
      });
    });
  });
}
