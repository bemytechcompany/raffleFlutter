import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:raffle/features/raffles/domain/entities/raffle.dart';
import 'package:raffle/features/raffles/domain/entities/ticket.dart';
import 'package:raffle/features/raffles/presentation/pages/buyers_list_page.dart';

import '../helpers/l10n.dart';

Raffle buildRaffle() {
  final date = DateTime(2026, 1, 1);
  return Raffle(
    id: 1,
    name: 'Rifa de prueba',
    lotteryNumber: 'Lotería de prueba',
    priceMinor: 1000000,
    totalTickets: 5,
    status: 'active',
    createdAt: date,
    updatedAt: date,
    date: date,
    gameType: 'lottery',
    digitCount: 2,
  );
}

Ticket ticket(int number, String status, {String? name, String? contact}) =>
    Ticket(
      id: number + 1,
      raffleId: 1,
      number: number,
      status: status,
      buyerName: name,
      buyerContact: contact,
    );

final allTickets = [
  ticket(0, 'sold', name: 'Ana Gómez', contact: '300 123 4567'),
  ticket(1, 'available'),
  ticket(2, 'reserved', name: 'Luis Pérez', contact: '310 987 6543'),
  ticket(3, 'available'),
  ticket(4, 'available'),
];

void main() {
  late int loads;

  Future<void> pumpPage(WidgetTester tester) async {
    loads = 0;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BuyersListPage(
          raffle: buildRaffle(),
          tickets: allTickets.where((t) => t.buyerName != null).toList(),
          loadAllTickets: () async {
            loads++;
            return allTickets;
          },
        ),
      ),
    );
  }

  testWidgets(
      'el botón de exportar tiene nombre para TalkBack y ofrece PDF, Excel y CSV',
      (tester) async {
    await pumpPage(tester);

    expect(find.byTooltip('Exportar lista'), findsOneWidget);

    await tester.tap(find.byTooltip('Exportar lista'));
    await tester.pumpAndSettle();

    expect(find.text('Exportar PDF'), findsOneWidget);
    expect(find.text('Exportar Excel'), findsOneWidget);
    expect(find.text('Exportar CSV'), findsOneWidget);
  });

  testWidgets('abre con los compradores y con el número como en la cuadrícula',
      (tester) async {
    await pumpPage(tester);

    expect(find.text('Ana Gómez'), findsOneWidget);
    expect(find.text('Luis Pérez'), findsOneWidget);
    expect(find.text('00'), findsOneWidget);
    expect(find.text('Sin comprador'), findsNothing);
    expect(loads, 0,
        reason: 'los disponibles no se piden hasta elegir el filtro');
  });

  testWidgets('el filtro Disponibles carga y muestra solo los números libres',
      (tester) async {
    await pumpPage(tester);

    await tester.tap(find.text('Disponibles'));
    await tester.pumpAndSettle();

    expect(loads, 1);
    expect(find.text('Sin comprador'), findsNWidgets(3));
    expect(find.text('01'), findsOneWidget);
    expect(find.text('03'), findsOneWidget);
    expect(find.text('04'), findsOneWidget);
    expect(find.text('Ana Gómez'), findsNothing);

    // Volver y elegirlo otra vez no vuelve a consultar la base.
    await tester.tap(find.text('Vendidos'));
    await tester.pumpAndSettle();
    expect(find.text('Ana Gómez'), findsOneWidget);
    expect(find.text('Luis Pérez'), findsNothing);

    await tester.tap(find.text('Disponibles'));
    await tester.pumpAndSettle();
    expect(loads, 1);
  });

  testWidgets('sin resultados, exportar avisa en vez de crear un archivo vacío',
      (tester) async {
    await pumpPage(tester);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();
    expect(find.text('Sin resultados para la búsqueda'), findsOneWidget);

    await tester.tap(find.byTooltip('Exportar lista'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Exportar CSV'));
    await tester.pumpAndSettle();

    expect(find.text('No hay números para exportar con este filtro'),
        findsOneWidget);
  });
}
