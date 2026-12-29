import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:raffle/core/db/app_database.dart';
import 'package:raffle/features/raffles/data/datasources/raffle_local_datasource.dart';
import 'package:raffle/features/raffles/data/models/raffle_model.dart';
import 'package:raffle/features/raffles/data/repositories/raffle_repository_impl.dart';
import 'package:raffle/features/raffles/domain/entities/raffle.dart';
import 'package:raffle/features/raffles/domain/entities/ticket.dart';
import 'package:raffle/features/raffles/presentation/share/available_numbers_message.dart';
import 'package:raffle/features/raffles/presentation/share/buyer_tickets_message.dart';

import '../helpers/l10n.dart';

Raffle buildRaffle({String name = 'Rifa de diciembre', String? prize}) {
  final date = DateTime(2026, 12, 31);
  return Raffle(
    id: null,
    name: name,
    lotteryNumber: '',
    priceMinor: 1000000,
    totalTickets: 10,
    status: 'active',
    createdAt: date,
    updatedAt: date,
    date: date,
    gameType: 'app',
    digitCount: 2,
    prize: prize,
  );
}

List<Ticket> buildTickets(int count) => List.generate(
      count,
      (i) => Ticket(id: null, raffleId: 0, number: i + 1, status: 'available'),
    );

OpenDatabaseOptions currentSchema() => OpenDatabaseOptions(
      version: AppSchema.version,
      onConfigure: AppSchema.onConfigure,
      onCreate: AppSchema.onCreate,
      onUpgrade: AppSchema.onUpgrade,
    );

/// El premio dice qué se rifa: lo escribe quien organiza y lo ven el
/// boleto y los mensajes que recibe el comprador.
void main() {
  sqfliteFfiInit();

  group('migración a la versión 4', () {
    test(
        'una base de la versión 3 gana la columna y sus rifas quedan sin '
        'premio', () async {
      final dir = await Directory.systemTemp.createTemp('raffle_v4');
      addTearDown(() => dir.delete(recursive: true));
      final path = p.join(dir.path, 'raffle_app.db');

      var db = await databaseFactoryFfi.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 3,
          onCreate: (db, _) => db.execute(
              'CREATE TABLE raffles (id INTEGER PRIMARY KEY, name TEXT)'),
        ),
      );
      await db.insert('raffles', {'id': 1, 'name': 'Rifa vieja'});
      await db.close();

      db =
          await databaseFactoryFfi.openDatabase(path, options: currentSchema());
      addTearDown(db.close);

      expect(await db.getVersion(), 4);
      final columns = await db.rawQuery('PRAGMA table_info(raffles)');
      expect(columns.map((c) => c['name']), contains('prize'));
      final row = (await db.query('raffles')).single;
      expect(row['name'], 'Rifa vieja');
      expect(row['prize'], isNull);
    });

    test('una instalación nueva crea la columna', () async {
      final db = await databaseFactoryFfi.openDatabase(
        inMemoryDatabasePath,
        options: currentSchema(),
      );
      addTearDown(db.close);
      final columns = await db.rawQuery('PRAGMA table_info(raffles)');
      expect(columns.map((c) => c['name']), contains('prize'));
    });
  });

  test('prizeColumn guarda NULL para vacío o solo espacios', () {
    expect(RaffleModel.prizeColumn(null), isNull);
    expect(RaffleModel.prizeColumn(''), isNull);
    expect(RaffleModel.prizeColumn('   '), isNull);
    expect(RaffleModel.prizeColumn('  Moto  '), 'Moto');
  });

  group('con el repositorio', () {
    late Database db;
    late RaffleRepositoryImpl repository;

    setUp(() async {
      db = await databaseFactoryFfi.openDatabase(
        inMemoryDatabasePath,
        options: currentSchema(),
      );
      repository = RaffleRepositoryImpl(
        raffleLocalDatasource:
            RaffleLocalDatasource(databaseProvider: () async => db),
      );
    });

    tearDown(() async => db.close());

    Future<Raffle> onlyRaffle() async =>
        (await repository.getRaffleSummaries()).items.single.raffle;

    test('crear con premio lo guarda sin espacios sobrantes', () async {
      await repository.createRaffleWithTickets(
        buildRaffle(prize: '  Moto Yamaha FZ 2025  '),
        buildTickets(3),
      );

      final raffle = await onlyRaffle();
      expect(raffle.prize, 'Moto Yamaha FZ 2025');
      expect(raffle.hasPrize, isTrue);

      final details = await repository.getRaffleDetails(raffle.id!);
      expect(details!.raffle.prize, 'Moto Yamaha FZ 2025');
    });

    test('sin premio la rifa queda como antes', () async {
      await repository.createRaffleWithTickets(
          buildRaffle(prize: '   '), buildTickets(3));

      final raffle = await onlyRaffle();
      expect(raffle.prize, isNull);
      expect(raffle.hasPrize, isFalse);
    });

    test('editar cambia el premio y dejarlo vacío lo borra', () async {
      await repository.createRaffleWithTickets(
          buildRaffle(prize: 'Moto'), buildTickets(3));
      var raffle = await onlyRaffle();

      await repository.updateRaffle(raffle.copyWith(prize: 'Televisor 55"'));
      raffle = await onlyRaffle();
      expect(raffle.prize, 'Televisor 55"');

      // Así lo manda la pantalla de editar al borrar el campo.
      await repository.updateRaffle(raffle.copyWith(prize: ''));
      raffle = await onlyRaffle();
      expect(raffle.prize, isNull);
      expect(raffle.hasPrize, isFalse);
    });

    test('la búsqueda también mira el premio', () async {
      await repository.createRaffleWithTickets(
          buildRaffle(name: 'Rifa de diciembre', prize: 'Moto Yamaha'),
          buildTickets(3));
      await repository.createRaffleWithTickets(
          buildRaffle(name: 'Rifa del celular'), buildTickets(3));

      final found = await repository.getRaffleSummaries(search: 'moto');
      expect(found.items.map((s) => s.raffle.name), ['Rifa de diciembre']);

      final byName = await repository.getRaffleSummaries(search: 'celular');
      expect(byName.items.map((s) => s.raffle.name), ['Rifa del celular']);
    });
  });

  group('mensajes de texto', () {
    final sold = Ticket(
      id: 1,
      raffleId: 1,
      number: 7,
      status: 'sold',
      buyerName: 'Ana',
    );

    test('el boleto del comprador dice el premio bajo el nombre', () {
      final lines = buildBuyerTicketsMessage(
          l10nEs, buildRaffle(prize: 'Moto Yamaha FZ'), [sold]).split('\n');
      expect(lines[0], 'Boleto de la rifa: Rifa de diciembre');
      expect(lines[1], 'Premio: Moto Yamaha FZ');
    });

    test('sin premio el boleto no tiene esa línea', () {
      final message = buildBuyerTicketsMessage(l10nEs, buildRaffle(), [sold]);
      expect(message, isNot(contains('Premio')));
    });

    test('los números disponibles dicen el premio bajo el nombre', () {
      final lines = buildAvailableNumbersMessage(
        l10nEs,
        buildRaffle(prize: 'Moto Yamaha FZ'),
        [
          sold,
          Ticket(id: 2, raffleId: 1, number: 8, status: 'available'),
        ],
      ).split('\n');
      expect(lines[0], 'Rifa: Rifa de diciembre');
      expect(lines[1], 'Premio: Moto Yamaha FZ');
    });
  });
}
