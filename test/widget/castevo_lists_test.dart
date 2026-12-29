import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:raffle/core/pagination/paged.dart';
import 'package:raffle/features/alerts/data/alert_settings_store.dart';
import 'package:raffle/features/alerts/domain/alert_data.dart';
import 'package:raffle/features/alerts/presentation/alert_navigator.dart';
import 'package:raffle/features/alerts/presentation/alerts_cubit.dart';
import 'package:raffle/features/alerts/presentation/widgets/alert_indicators.dart';
import 'package:raffle/features/giveaways/domain/entities/giveaway.dart';
import 'package:raffle/features/giveaways/domain/repositories/giveaway_repository.dart';
import 'package:raffle/features/giveaways/domain/use_cases/giveaway_use_cases.dart';
import 'package:raffle/features/giveaways/presentation/bloc/giveaway_bloc.dart';
import 'package:raffle/features/giveaways/presentation/pages/giveaway_list_page.dart';
import 'package:raffle/features/help/presentation/help_page.dart';
import 'package:raffle/features/promo/castevo_banner.dart';
import 'package:raffle/features/raffles/domain/entities/raffle_summary.dart';
import 'package:raffle/features/raffles/domain/entities/ticket_counts.dart';
import 'package:raffle/features/raffles/domain/repositories/raffle_repository.dart';
import 'package:raffle/features/raffles/presentation/bloc/raffle_bloc.dart';
import 'package:raffle/features/raffles/presentation/bloc/trash/trash_bloc.dart';
import 'package:raffle/features/raffles/presentation/pages/raffle_list_page.dart';
import 'package:raffle/layout/main_layout.dart';

import '../helpers/l10n.dart';
import '../alerts/alert_fakes.dart';
import 'castevo_banner_test.dart' show giveawaysUrl, rafflesUrl;

/// Rifas en memoria: con el reloj falso de `testWidgets` la base real nunca
/// respondería. Solo contesta lo que piden los listados; cualquier otra
/// llamada falla a propósito.
class FakeRaffleRepository implements RaffleRepository {
  FakeRaffleRepository([this.raffles = const []]);

  final List<RaffleSummary> raffles;

  @override
  Future<Paged<RaffleSummary>> getRaffleSummaries({
    String? search,
    String? status,
    int page = 0,
    int pageSize = 20,
  }) async =>
      Paged(
        items: raffles,
        total: raffles.length,
        page: 0,
        pageSize: pageSize,
      );

  @override
  Future<Paged<RaffleSummary>> getTrashedRaffles({
    int page = 0,
    int pageSize = 20,
  }) async =>
      const Paged.empty();

  @override
  Future<int> purgeTrashOlderThan(Duration retention) async => 0;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeGiveawayRepository implements GiveawayRepository {
  FakeGiveawayRepository([this.giveaways = const []]);

  final List<Giveaway> giveaways;

  @override
  Future<List<Giveaway>> getGiveaways() async => giveaways;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

List<RaffleSummary> raffles(int count) => [
      for (var i = 1; i <= count; i++)
        RaffleSummary(
          raffle: buildAlertRaffle(
            id: i,
            name: 'Rifa $i',
            date: DateTime(2026, 12, 30),
          ),
          counts: const TicketCounts(available: 100, reserved: 0, sold: 0),
        ),
    ];

List<Giveaway> giveaways(int count) => [
      for (var i = 1; i <= count; i++)
        Giveaway(
          id: i,
          name: 'Sorteo $i',
          description: '',
          drawDate: DateTime(2026, 12, 24),
          status: 'pending',
          createdAt: DateTime(2026, 12, 1),
          updatedAt: DateTime(2026, 12, 1),
        ),
    ];

/// Una rifa que ya se jugó sin número ganador: enciende el aviso de vencidas.
final overdueData = AlertData(raffles: [
  raffleInfo(
    buildAlertRaffle(id: 99, name: 'Rifa TV', date: DateTime(2026, 12, 15)),
    reserved: 0,
  ),
]);

Future<AlertsCubit> makeAlerts(AlertData data) async {
  final cubit = AlertsCubit(
    source: FakeAlertSource(data),
    store: AlertSettingsStore(),
    clock: () => fixedNow,
  );
  addTearDown(cubit.close);
  await cubit.refresh();
  return cubit;
}

/// Monta la app con todo en memoria, como en `main.dart` pero sin base ni
/// red.
Future<void> pumpApp(
  WidgetTester tester,
  Widget home, {
  List<RaffleSummary> raffleList = const [],
  List<Giveaway> giveawayList = const [],
  AlertData alertData = const AlertData(),
}) async {
  final repository = FakeRaffleRepository(raffleList);
  final giveawayRepository = FakeGiveawayRepository(giveawayList);
  final alerts = await makeAlerts(alertData);
  final navigatorKey = GlobalKey<NavigatorState>();

  await tester.pumpWidget(
    RepositoryProvider(
      create: (_) => AlertNavigator(
        navigatorKey: navigatorKey,
        loadGiveaway: (_) async => null,
        loadTutorials: () async => const [],
      ),
      // Los blocs los crea y los cierra el árbol, como en `main.dart`. Con
      // `addTearDown(bloc.close)` la prueba no terminaba: el cierre esperaba
      // al reloj falso, que ya no avanza después de la prueba.
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => RaffleBloc(repository)),
          BlocProvider(create: (_) => TrashBloc(repository)),
          BlocProvider(
            create: (_) => GiveawayBloc(GiveawayUseCases(giveawayRepository)),
          ),
          BlocProvider.value(value: alerts),
        ],
        child: MaterialApp(
            locale: const Locale('es'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            navigatorKey: navigatorKey,
            home: home),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Arrastra la lista hacia arriba y comprueba que el banner no se movió.
Future<void> expectListScrollsUnderBanner(WidgetTester tester) async {
  final list = find.byType(ListView);
  // El banner no es parte de lo que se desplaza.
  expect(
    find.descendant(of: list, matching: find.byType(CastevoBanner)),
    findsNothing,
  );
  final bannerTop = tester.getTopLeft(find.byType(CastevoBanner));

  await tester.drag(list, const Offset(0, -300));
  await tester.pumpAndSettle();

  expect(
      tester
          .state<ScrollableState>(
            find.descendant(of: list, matching: find.byType(Scrollable)),
          )
          .position
          .pixels,
      greaterThan(0));
  expect(tester.getTopLeft(find.byType(CastevoBanner)), bannerTop);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    CastevoBannerSession.reset();
  });
  tearDown(CastevoBannerSession.reset);

  group('Rifas', () {
    testWidgets(
        'sin rifas el banner sale debajo de los filtros y encima del aviso de '
        'vencidas', (tester) async {
      await pumpApp(
        tester,
        RaffleListPage(openPromoUrl: (_) async => true),
        alertData: overdueData,
      );

      expect(find.text('No hay rifas creadas.'), findsOneWidget);
      expect(find.text('Gestiona todo tu negocio'), findsOneWidget);

      final banner = find.byType(CastevoBanner);
      expect(
        tester.getBottomLeft(find.text('Todas')).dy,
        lessThanOrEqualTo(tester.getTopLeft(banner).dy),
      );
      expect(
        tester.getBottomLeft(banner).dy,
        lessThanOrEqualTo(tester.getTopLeft(find.byType(OverdueBanner)).dy),
      );
      expect(find.text('1 rifa espera su número ganador'), findsOneWidget);
    });

    testWidgets('«Conocer» manda utm_content=rifas', (tester) async {
      final opened = <String>[];
      await pumpApp(
        tester,
        RaffleListPage(
          openPromoUrl: (url) async {
            opened.add(url.toString());
            return true;
          },
        ),
      );

      await tester.tap(find.text('Conocer'));
      await tester.pump();

      expect(opened, [rafflesUrl]);
    });

    testWidgets('la lista se desplaza y el banner se queda quieto',
        (tester) async {
      await pumpApp(
        tester,
        RaffleListPage(openPromoUrl: (_) async => true),
        raffleList: raffles(12),
      );

      expect(find.text('Rifa 1'), findsOneWidget);
      await expectListScrollsUnderBanner(tester);
    });
  });

  group('Sorteos', () {
    testWidgets('sin sorteos el banner va arriba', (tester) async {
      await pumpApp(
        tester,
        GiveawaysListPage(openPromoUrl: (_) async => true),
      );

      expect(find.text('No hay sorteos todavía.'), findsOneWidget);
      expect(
        tester.getBottomLeft(find.byType(CastevoBanner)).dy,
        lessThan(tester.getTopLeft(find.text('No hay sorteos todavía.')).dy),
      );
    });

    testWidgets('«Conocer» manda utm_content=sorteos', (tester) async {
      final opened = <String>[];
      await pumpApp(
        tester,
        GiveawaysListPage(
          openPromoUrl: (url) async {
            opened.add(url.toString());
            return true;
          },
        ),
      );

      await tester.tap(find.text('Conocer'));
      await tester.pump();

      expect(opened, [giveawaysUrl]);
    });

    testWidgets('la lista se desplaza y el banner se queda quieto',
        (tester) async {
      await pumpApp(
        tester,
        GiveawaysListPage(openPromoUrl: (_) async => true),
        giveawayList: giveaways(12),
      );

      expect(find.text('Sorteo 1'), findsOneWidget);
      await expectListScrollsUnderBanner(tester);
    });
  });

  group('Pantalla principal', () {
    testWidgets('tres íconos en la barra y «Ayuda» abre la pantalla de ayuda',
        (tester) async {
      await pumpApp(tester, const MainLayout());

      expect(find.byTooltip('Avisos'), findsOneWidget);
      expect(find.byTooltip('Ajustes'), findsOneWidget);
      expect(find.byTooltip('Ayuda'), findsOneWidget);
      expect(find.byTooltip('Acerca de'), findsNothing);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byType(IconButton),
        ),
        findsNWidgets(3),
      );

      await tester.tap(find.byTooltip('Ayuda'));
      await tester.pumpAndSettle();

      expect(find.byType(HelpPage), findsOneWidget);
      expect(find.text('Tutoriales en video'), findsOneWidget);
    });

    testWidgets(
        'cerrar el banner en Rifas lo quita también de Sorteos hasta la '
        'próxima sesión', (tester) async {
      await pumpApp(tester, const MainLayout());

      // Las dos pestañas están montadas; solo se ve la de Rifas.
      expect(find.byType(CastevoBanner, skipOffstage: false), findsNWidgets(2));
      expect(find.text('Gestiona todo tu negocio'), findsOneWidget);

      await tester.tap(find.byTooltip('Cerrar publicidad'));
      await tester.pump();

      expect(
        find.text('Gestiona todo tu negocio', skipOffstage: false),
        findsNothing,
      );

      await tester.tap(find.text('Sorteos'));
      await tester.pumpAndSettle();
      expect(find.text('No hay sorteos todavía.'), findsOneWidget);
      expect(find.text('Gestiona todo tu negocio'), findsNothing);

      // Abrir la app otra vez: la sesión empieza limpia y el banner vuelve.
      CastevoBannerSession.reset();
      await tester.pump();
      expect(find.text('Gestiona todo tu negocio'), findsOneWidget);
      expect(
        find.text('Gestiona todo tu negocio', skipOffstage: false),
        findsNWidgets(2),
      );
    });
  });
}
