import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:raffle/features/raffles/domain/entities/raffle.dart';
import 'package:raffle/features/raffles/domain/entities/ticket.dart';
import 'package:raffle/features/raffles/presentation/bloc/details/raffle_details_bloc.dart';
import 'package:raffle/features/raffles/presentation/bloc/details/raffle_details_event.dart';
import 'package:raffle/features/raffles/presentation/bloc/details/raffle_details_state.dart';
import 'package:raffle/features/raffles/presentation/widgets/ticket_grid.dart';

import '../helpers/l10n.dart';
import 'ticket_grid_draw_test.dart' show InMemoryRaffleRepository;

/// En las rifas de lotería el ganador es el número que sale en la lotería:
/// antes no había dónde anotarlo.
Raffle lotteryRaffle({String? winningNumber}) {
  final date = DateTime(2026, 1, 1);
  return Raffle(
    id: 1,
    name: 'Rifa de lotería',
    lotteryNumber: 'Lotería de Medellín',
    priceMinor: 1000000,
    totalTickets: 10,
    status: 'active',
    createdAt: date,
    updatedAt: date,
    date: date,
    gameType: 'lottery',
    digitCount: 2,
    winningNumber: winningNumber,
  );
}

List<Ticket> buildTickets() => List.generate(
      10,
      (i) => Ticket(
        id: i + 1,
        raffleId: 1,
        number: i,
        status: i == 7 ? 'sold' : 'available',
        buyerName: i == 7 ? 'Ana Gómez' : null,
        buyerContact: i == 7 ? '300 123 4567' : null,
      ),
    );

Future<InMemoryRaffleRepository> pumpGrid(
  WidgetTester tester,
  Raffle raffle,
) async {
  final repository =
      InMemoryRaffleRepository(raffle: raffle, tickets: buildTickets());
  final bloc = RaffleDetailsBloc(repository);
  bloc.add(const LoadRaffleDetails(1));
  await bloc.stream.firstWhere((s) => s is RaffleDetailsLoaded);

  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider.value(
        value: bloc,
        child: Scaffold(
          body: BlocBuilder<RaffleDetailsBloc, RaffleDetailsState>(
            builder: (context, state) {
              if (state is! RaffleDetailsLoaded) {
                return const SizedBox.shrink();
              }
              return SingleChildScrollView(
                child: TicketGrid(
                  page: state.tickets,
                  raffle: state.raffle,
                  onTap: (_) {},
                  showRandomButton: state.raffle.status == 'active',
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}

Future<void> enterWinner(WidgetTester tester, String text) async {
  await tester.tap(find.text('Registrar Número Ganador'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), text);
  await tester.tap(find.text('Continuar'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('una rifa de lotería ofrece registrar el ganador, no sortearlo',
      (tester) async {
    await pumpGrid(tester, lotteryRaffle());

    expect(find.text('Registrar Número Ganador'), findsOneWidget);
    expect(find.text('Seleccionar Número Ganador'), findsNothing);
  });

  testWidgets('anota el número de la lotería y muestra a quién le tocó',
      (tester) async {
    final repository = await pumpGrid(tester, lotteryRaffle());

    await enterWinner(tester, '7');

    expect(find.text('¿Este es el número que salió en la lotería?'),
        findsOneWidget);
    expect(find.text('Vendido a Ana Gómez'), findsOneWidget);

    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();

    expect(repository.raffle.winningNumber, '07');
    expect(find.text('Ver Número Ganador'), findsOneWidget);
    expect(find.text('Número ganador: 07'), findsOneWidget);
  });

  testWidgets('cancelar no anota nada', (tester) async {
    final repository = await pumpGrid(tester, lotteryRaffle());

    await enterWinner(tester, '3');
    expect(find.text('Este número no se vendió'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(repository.raffle.winningNumber, isNull);
  });

  testWidgets('rechaza lo que no es un número', (tester) async {
    final repository = await pumpGrid(tester, lotteryRaffle());

    await enterWinner(tester, 'ab');

    expect(find.text('Escribe un número de 2 cifras'), findsOneWidget);
    expect(repository.raffle.winningNumber, isNull);
  });

  testWidgets('avisa si el número no está en la rifa', (tester) async {
    final repository = await pumpGrid(tester, lotteryRaffle());

    await enterWinner(tester, '42');

    expect(find.text('El número 42 no está en esta rifa'), findsOneWidget);
    expect(repository.raffle.winningNumber, isNull);
  });

  testWidgets('Ver Número Ganador dice a quién le tocó', (tester) async {
    await pumpGrid(tester, lotteryRaffle(winningNumber: '07'));

    await tester.tap(find.text('Ver Número Ganador'));
    await tester.pumpAndSettle();

    expect(find.text('El número ganador es:'), findsOneWidget);
    expect(find.text('Vendido a Ana Gómez'), findsOneWidget);
    expect(find.text('300 123 4567'), findsOneWidget);
  });
}
