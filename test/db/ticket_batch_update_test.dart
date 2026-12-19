import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:raffle/core/db/app_database.dart';
import 'package:raffle/features/raffles/data/datasources/raffle_local_datasource.dart';
import 'package:raffle/features/raffles/data/models/raffle_model.dart';
import 'package:raffle/features/raffles/data/models/ticket_model.dart';

RaffleModel buildRaffle({int totalTickets = 10}) {
  final date = DateTime(2026, 12, 20);
  return RaffleModel(
    id: null,
    name: 'Rifa de prueba',
    lotteryNumber: '',
    priceMinor: 100000,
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

/// Cambios en bloque: asignar, liberar, marcar pagados y deshacer.
void main() {
  sqfliteFfiInit();

  late Database db;
  late RaffleLocalDatasource datasource;
  late int raffleId;

  Future<Map<int, TicketModel>> byNumber([int? id]) async {
    final rows = await datasource.getTickets(id ?? raffleId);
    return {
      for (final row in rows) row['number'] as int: TicketModel.fromMap(row),
    };
  }

  Future<List<int>> idsOf(List<int> numbers) async {
    final tickets = await byNumber();
    return [for (final n in numbers) tickets[n]!.id!];
  }

  setUp(() async {
    db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: AppSchema.version,
        onConfigure: AppSchema.onConfigure,
        onCreate: AppSchema.onCreate,
      ),
    );
    datasource = RaffleLocalDatasource(databaseProvider: () async => db);
    raffleId = await datasource.insertRaffleWithTickets(
        buildRaffle(), buildTickets(10));
  });

  tearDown(() async => db.close());

  test('asigna varios boletos al mismo comprador y no toca los demás',
      () async {
    await datasource.updateTickets(
      raffleId: raffleId,
      ticketIds: await idsOf([2, 5, 7]),
      status: 'sold',
      buyerName: 'Pedro',
      buyerContact: '3001234567',
    );

    final tickets = await byNumber();
    for (final n in [2, 5, 7]) {
      expect(tickets[n]!.status, 'sold');
      expect(tickets[n]!.buyerName, 'Pedro');
      expect(tickets[n]!.buyerContact, '3001234567');
    }
    expect(tickets[1]!.status, 'available');
    expect(tickets[1]!.buyerName, isNull);
  });

  test('reserved_at sigue la regla de updateTicket fila por fila', () async {
    // El 1 ya estaba reservado con una fecha vieja: tiene que conservarla.
    final old = DateTime.utc(2026, 12, 1, 10);
    await db.update(
      'tickets',
      {
        'status': 'reserved',
        'buyer_name': 'Ana',
        'buyer_contact': '1',
        'reserved_at': old.toDbString(),
      },
      where: 'raffle_id = ? AND number = 1',
      whereArgs: [raffleId],
    );

    final before = DateTime.now().subtract(const Duration(seconds: 1));
    await datasource.updateTickets(
      raffleId: raffleId,
      ticketIds: await idsOf([1, 2]),
      status: 'reserved',
      buyerName: 'Ana',
      buyerContact: '1',
    );
    var tickets = await byNumber();
    expect(tickets[1]!.reservedAt, old.toLocal(),
        reason: 'una reserva que sigue reservada conserva su fecha');
    expect(tickets[2]!.reservedAt, isNotNull);
    expect(tickets[2]!.reservedAt!.isAfter(before), isTrue,
        reason: 'una reserva nueva toma la fecha de hoy');

    await datasource.updateTickets(
      raffleId: raffleId,
      ticketIds: await idsOf([1, 2]),
      status: 'sold',
    );
    tickets = await byNumber();
    expect(tickets[1]!.reservedAt, isNull,
        reason: 'al venderse deja de ser una reserva pendiente');
    expect(tickets[2]!.reservedAt, isNull);
  });

  test('marcar pagados sin nombre conserva el comprador de cada boleto',
      () async {
    await datasource.updateTickets(
      raffleId: raffleId,
      ticketIds: await idsOf([3]),
      status: 'reserved',
      buyerName: 'Pedro',
      buyerContact: '300 123 4567',
    );
    await datasource.updateTickets(
      raffleId: raffleId,
      ticketIds: await idsOf([4]),
      status: 'reserved',
      buyerName: 'pedro ',
      buyerContact: '3001234567',
    );

    await datasource.updateTickets(
      raffleId: raffleId,
      ticketIds: await idsOf([3, 4]),
      status: 'sold',
    );

    final tickets = await byNumber();
    expect(tickets[3]!.status, 'sold');
    expect(tickets[3]!.buyerName, 'Pedro');
    expect(tickets[3]!.buyerContact, '300 123 4567');
    expect(tickets[4]!.buyerName, 'pedro ');
  });

  test('liberar borra comprador, contacto y fecha de reserva', () async {
    final ids = await idsOf([6, 8]);
    await datasource.updateTickets(
      raffleId: raffleId,
      ticketIds: ids,
      status: 'reserved',
      buyerName: 'Luis',
      buyerContact: '2',
    );
    await datasource.updateTickets(
      raffleId: raffleId,
      ticketIds: ids,
      status: 'available',
      buyerName: 'esto se ignora',
    );

    final tickets = await byNumber();
    for (final n in [6, 8]) {
      expect(tickets[n]!.status, 'available');
      expect(tickets[n]!.buyerName, isNull);
      expect(tickets[n]!.buyerContact, isNull);
      expect(tickets[n]!.reservedAt, isNull);
    }
  });

  test('no toca boletos de otra rifa aunque se cuele su id', () async {
    final otherId = await datasource.insertRaffleWithTickets(
        buildRaffle(), buildTickets(3));
    final otherTicket = (await byNumber(otherId))[1]!;

    await datasource.updateTickets(
      raffleId: raffleId,
      ticketIds: [
        ...await idsOf([1]),
        otherTicket.id!
      ],
      status: 'sold',
      buyerName: 'Pedro',
      buyerContact: '1',
    );

    expect((await byNumber(otherId))[1]!.status, 'available');
    expect((await byNumber())[1]!.status, 'sold');
  });

  test('una selección de miles de boletos se guarda entera', () async {
    final bigId = await datasource.insertRaffleWithTickets(
        buildRaffle(totalTickets: 1200), buildTickets(1200));
    final rows = await datasource.getTickets(bigId);

    await datasource.updateTickets(
      raffleId: bigId,
      ticketIds: [for (final r in rows) r['id'] as int],
      status: 'sold',
      buyerName: 'Todo',
      buyerContact: '1',
    );

    final sold = await datasource.getTicketStatusCounts(bigId);
    expect(sold['sold'], 1200);
  });

  test('deshacer deja cada fila exactamente como estaba', () async {
    final old = DateTime.utc(2026, 11, 30, 8);
    await db.update(
      'tickets',
      {
        'status': 'reserved',
        'buyer_name': 'Ana',
        'buyer_contact': '1',
        'reserved_at': old.toDbString(),
      },
      where: 'raffle_id = ? AND number = 1',
      whereArgs: [raffleId],
    );
    final ids = await idsOf([1, 2]);
    final snapshot = (await datasource.getTicketsByNumbers(raffleId, [1, 2]))
        .map(TicketModel.fromMap)
        .toList();

    await datasource.updateTickets(
      raffleId: raffleId,
      ticketIds: ids,
      status: 'sold',
      buyerName: 'Pedro',
      buyerContact: '9',
    );
    await datasource.restoreTickets(snapshot);

    final tickets = await byNumber();
    expect(tickets[1]!.status, 'reserved');
    expect(tickets[1]!.buyerName, 'Ana');
    expect(tickets[1]!.buyerContact, '1');
    expect(tickets[1]!.reservedAt, old.toLocal(),
        reason: 'deshacer no puede reiniciar la fecha de la reserva');
    expect(tickets[2]!.status, 'available');
    expect(tickets[2]!.buyerName, isNull);
  });

  test('deshacer es todo o nada', () async {
    final tickets = await byNumber();
    final good = TicketModel.fromEntity(
        tickets[1]!.copyWith(status: 'sold', buyerName: 'Pedro'));
    final bad = TicketModel.fromEntity(tickets[2]!.copyWith(status: 'roto'));

    await expectLater(
      datasource.restoreTickets([good, bad]),
      throwsA(isA<DatabaseException>()),
    );
    expect((await byNumber())[1]!.status, 'available',
        reason: 'si una fila falla no se aplica ninguna');
  });

  test('getTicketsByNumbers trae solo los que existen, en orden', () async {
    final rows = await datasource.getTicketsByNumbers(raffleId, [9, 3, 3, 120]);
    expect(rows.map((r) => r['number']), [3, 9]);
  });
}
