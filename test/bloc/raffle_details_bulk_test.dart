import 'package:flutter_test/flutter_test.dart';

import 'package:raffle/features/raffles/domain/entities/raffle.dart';
import 'package:raffle/features/raffles/domain/entities/ticket.dart';
import 'package:raffle/features/raffles/presentation/bloc/details/raffle_details_bloc.dart';
import 'package:raffle/features/raffles/presentation/bloc/details/raffle_details_event.dart';
import 'package:raffle/features/raffles/presentation/bloc/details/raffle_details_state.dart';

import '../widget/ticket_grid_draw_test.dart' show InMemoryRaffleRepository;

Raffle buildRaffle() {
  final date = DateTime(2026, 1, 1);
  return Raffle(
    id: 1,
    name: 'Rifa',
    lotteryNumber: '',
    priceMinor: 100000,
    totalTickets: 6,
    status: 'active',
    createdAt: date,
    updatedAt: date,
    date: date,
    gameType: 'app',
    digitCount: 2,
  );
}

List<Ticket> buildTickets() => [
      for (var n = 1; n <= 6; n++)
        Ticket(
          id: n,
          raffleId: 1,
          number: n,
          status: n == 1 ? 'reserved' : 'available',
          buyerName: n == 1 ? 'Ana' : null,
          buyerContact: n == 1 ? '3101112233' : null,
          reservedAt: n == 1 ? DateTime(2026, 11, 30) : null,
        ),
    ];

void main() {
  late InMemoryRaffleRepository repository;
  late RaffleDetailsBloc bloc;

  setUp(() async {
    repository = InMemoryRaffleRepository(
        raffle: buildRaffle(), tickets: buildTickets());
    bloc = RaffleDetailsBloc(repository);
    bloc.add(const LoadRaffleDetails(1));
    await bloc.stream.firstWhere((s) => s is RaffleDetailsLoaded);
  });

  tearDown(() => bloc.close());

  Ticket byNumber(int n) => repository.tickets.firstWhere((t) => t.number == n);

  test('EditTickets guarda todos y refresca contadores y página', () async {
    bloc.add(const EditTickets(
      ticketIds: [2, 3, 4],
      status: 'sold',
      buyerName: 'Pedro',
      buyerContact: '3001234567',
    ));
    final state = await bloc.stream.firstWhere((s) => s is RaffleDetailsLoaded)
        as RaffleDetailsLoaded;

    expect(state.counts.sold, 3);
    expect(
      state.tickets.items
          .where((t) => t.buyerName == 'Pedro')
          .map((t) => t.number),
      [2, 3, 4],
    );
  });

  test('RestoreTickets deshace dejando la fecha de la reserva', () async {
    final previous = await bloc.findTicketsByNumbers([1, 2]);

    bloc.add(const EditTickets(
      ticketIds: [1, 2],
      status: 'sold',
      buyerName: 'Pedro',
      buyerContact: '1',
    ));
    await bloc.stream.firstWhere((s) => s is RaffleDetailsLoaded);
    expect(byNumber(1).buyerName, 'Pedro');

    bloc.add(RestoreTickets(previous));
    await bloc.stream.firstWhere((s) => s is RaffleDetailsLoaded);

    expect(byNumber(1).status, 'reserved');
    expect(byNumber(1).buyerName, 'Ana');
    expect(byNumber(1).reservedAt, DateTime(2026, 11, 30));
    expect(byNumber(2).status, 'available');
  });

  test('busca por números, por comprador y sugiere compradores', () async {
    expect(
      (await bloc.findTicketsByNumbers([6, 2, 99])).map((t) => t.number),
      [2, 6],
    );
    expect(
      (await bloc.findTicketsOfBuyer(
              buyerName: 'ana', buyerContact: '310 111 2233'))
          .map((t) => t.number),
      [1],
    );
    final buyers = await bloc.loadKnownBuyers();
    expect(buyers.single.name, 'Ana');
  });
}
