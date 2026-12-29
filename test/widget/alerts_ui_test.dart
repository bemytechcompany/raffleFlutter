import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:raffle/features/alerts/data/alert_settings_store.dart';
import 'package:raffle/features/alerts/data/notification_scheduler.dart';
import 'package:raffle/features/alerts/domain/alert_data.dart';
import 'package:raffle/features/alerts/domain/app_alert.dart';
import 'package:raffle/features/alerts/presentation/alert_navigator.dart';
import 'package:raffle/features/alerts/presentation/alerts_cubit.dart';
import 'package:raffle/features/alerts/presentation/pages/alerts_page.dart';
import 'package:raffle/features/alerts/presentation/widgets/alert_indicators.dart';
import 'package:raffle/features/help/presentation/help_page.dart';
import 'package:raffle/features/raffles/presentation/pages/settings_page.dart';
import 'package:raffle/features/tutorials/data/youtube_playlist_feed.dart';
import 'package:raffle/core/l10n/locale_cubit.dart';

import '../helpers/l10n.dart';
import '../alerts/alert_fakes.dart';

/// Monta [child] con un `AlertsCubit` que lee datos en memoria.
///
/// Nada de base real: `testWidgets` corre con reloj falso y la E/S real nunca
/// resolvería.
Future<AlertsCubit> pumpWithAlerts(
  WidgetTester tester,
  Widget child, {
  AlertData data = const AlertData(),
  NotificationScheduler? scheduler,
}) async {
  final cubit = AlertsCubit(
    source: FakeAlertSource(data),
    store: AlertSettingsStore(),
    scheduler: scheduler,
    clock: () => fixedNow,
  );
  addTearDown(cubit.close);
  await cubit.refresh();

  await tester.pumpWidget(MaterialApp(
    locale: const Locale('es'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: MultiBlocProvider(
      providers: [
        BlocProvider.value(value: cubit),
        BlocProvider(create: (_) => LocaleCubit(LanguageStore())),
      ],
      child: child,
    ),
  ));
  await tester.pumpAndSettle();
  return cubit;
}

AppAlert chipAlert(AlertType type, {int? count}) => AppAlert(
      id: type.index,
      type: type,
      target: const AlertTarget.raffle(1),
      title: type.label(l10nEs),
      body: '',
      fireAt: fixedNow,
      raffleId: 1,
      count: count,
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('centro de avisos', () {
    testWidgets('lista los avisos y cada botón hace lo suyo', (tester) async {
      final opened = <AlertTarget>[];
      final finished = <int>[];
      var settingsOpened = false;

      await pumpWithAlerts(
        tester,
        AlertsPage(
          onOpen: opened.add,
          onMarkFinished: finished.add,
          onOpenSettings: () => settingsOpened = true,
        ),
        data: AlertData(
          raffles: [
            raffleInfo(
              buildAlertRaffle(name: 'Rifa TV', date: DateTime(2026, 12, 15)),
              reserved: 0,
            ),
          ],
          giveaways: [
            GiveawayAlertInfo(
              id: 7,
              name: 'Navidad',
              drawDate: DateTime(2026, 12, 17),
              status: 'pending',
              participants: 24,
            ),
          ],
        ),
      );

      expect(find.text('Avisos'), findsOneWidget);
      expect(find.text('Rifa sin número ganador: Rifa TV'), findsOneWidget);
      expect(find.textContaining('se jugó el 15 de diciembre'), findsOneWidget);
      // El tipo va escrito, no solo en el color del borde.
      expect(find.text('Rifa vencida sin ganador'), findsOneWidget);
      expect(find.text('Hoy es el sorteo «Navidad»: 24 participantes.'),
          findsOneWidget);

      await tester.tap(find.text('Abrir rifa'));
      expect(opened, [const AlertTarget.raffle(1)]);

      await tester.tap(find.text('Abrir sorteo'));
      expect(opened.last, const AlertTarget.giveaway(7));

      await tester.tap(find.text('Marcar como finalizada'));
      await tester.pumpAndSettle();
      expect(finished, [1]);
      expect(
          find.text('La rifa quedó marcada como finalizada.'), findsOneWidget);

      await tester.tap(find.byTooltip('Ajustes'));
      expect(settingsOpened, isTrue);
    });

    testWidgets('«Ver tutoriales» abre Ayuda y verlos apaga el aviso',
        (tester) async {
      final video = TutorialVideo(
        id: 'abc',
        title: 'Cómo vender',
        published: DateTime.utc(2026, 12, 16),
      );
      final cubit = AlertsCubit(
        source: FakeAlertSource(),
        store: AlertSettingsStore(),
        loadTutorials: () async => [video],
        clock: () => fixedNow,
      );
      addTearDown(cubit.close);
      await cubit.start();

      // El navigator lee el cubit desde la raíz, como en la app.
      final navigator = AlertNavigator(
        navigatorKey: GlobalKey<NavigatorState>(),
        loadGiveaway: (_) async => null,
        loadTutorials: () async => [video],
      );
      await tester.pumpWidget(BlocProvider.value(
        value: cubit,
        child: MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          navigatorKey: navigator.navigatorKey,
          home: AlertsPage(
            onOpen: navigator.openTarget,
            onMarkFinished: (_) {},
          ),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Hay un video nuevo en «Ayuda»: «Cómo vender».'),
          findsOneWidget);

      await tester.tap(find.text('Ver tutoriales'));
      await tester.pumpAndSettle();

      expect(find.byType(HelpPage), findsOneWidget);
      expect(find.text('Cómo vender'), findsOneWidget);
      expect(
        cubit.state.active.where((a) => a.type == AlertType.newTutorial),
        isEmpty,
      );
    });

    testWidgets('sin avisos lo dice', (tester) async {
      await pumpWithAlerts(
        tester,
        AlertsPage(onOpen: (_) {}, onMarkFinished: (_) {}),
      );

      expect(find.text('No tienes avisos pendientes.'), findsOneWidget);
      expect(find.byTooltip('Ajustes'), findsNothing);
    });
  });

  group('ajustes', () {
    testWidgets('muestra cada tipo con su descripción y guarda al apagarlo',
        (tester) async {
      final cubit = await pumpWithAlerts(tester, const SettingsPage());

      expect(find.text('Ajustes'), findsOneWidget);
      expect(find.text('Notificaciones del teléfono'), findsOneWidget);
      expect(find.text('Hora del recordatorio'), findsOneWidget);
      expect(find.text('9:00'), findsOneWidget);
      expect(find.text(AlertType.drawTomorrow.description(l10nEs)),
          findsOneWidget);

      final soldOut = find.text(AlertType.soldOut.label(l10nEs));
      await tester.scrollUntilVisible(soldOut, 200);
      await tester.pumpAndSettle();
      await tester.tap(soldOut);
      await tester.pumpAndSettle();

      expect(cubit.state.settings.isEnabled(AlertType.soldOut), isFalse);
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getStringList(AlertSettingsStore.disabledTypesKey),
        ['sold_out'],
      );
    });

    testWidgets('si el sistema niega el permiso, explica cómo activarlo',
        (tester) async {
      SharedPreferences.setMockInitialValues({
        AlertSettingsStore.phoneEnabledKey: false,
      });
      final gateway = FakeNotificationGateway(granted: false);
      final cubit = await pumpWithAlerts(
        tester,
        const SettingsPage(),
        scheduler: NotificationScheduler(gateway),
      );

      await tester.tap(find.text('Notificaciones del teléfono'));
      await tester.pumpAndSettle();

      expect(gateway.permissionRequests, 1);
      expect(cubit.state.settings.phoneEnabled, isFalse);
      expect(find.textContaining('permite las notificaciones'), findsOneWidget);

      await tester.tap(find.text('Abrir ajustes'));
      await tester.pumpAndSettle();
      expect(gateway.calls, contains('settings'));
    });

    testWidgets('apagar el interruptor general cancela lo programado',
        (tester) async {
      final gateway = FakeNotificationGateway();
      final cubit = await pumpWithAlerts(
        tester,
        const SettingsPage(),
        data: AlertData(raffles: [
          raffleInfo(buildAlertRaffle(date: DateTime(2026, 12, 20))),
        ]),
        scheduler: NotificationScheduler(gateway),
      );
      await cubit.sync();
      expect(gateway.pending, isNotEmpty);

      await tester.tap(find.text('Notificaciones del teléfono'));
      await tester.pumpAndSettle();

      expect(cubit.state.settings.phoneEnabled, isFalse);
      expect(gateway.pending, isEmpty);
    });
  });

  group('indicadores', () {
    testWidgets('banner de rifas vencidas', (tester) async {
      var viewed = 0;
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: OverdueBanner(count: 2, onView: () => viewed++),
        ),
      ));

      expect(find.text('2 rifas esperan su número ganador'), findsOneWidget);
      await tester.tap(find.text('Ver'));
      expect(viewed, 1);

      await tester.pumpWidget(MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: OverdueBanner(count: 1, onView: () {})),
      ));
      expect(find.text('1 rifa espera su número ganador'), findsOneWidget);

      await tester.pumpWidget(MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: OverdueBanner(count: 0, onView: () {})),
      ));
      expect(find.textContaining('número ganador'), findsNothing);
    });

    testWidgets('etiquetas de la tarjeta con texto', (tester) async {
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: RaffleAlertChips(alerts: [
            chipAlert(AlertType.drawToday),
            chipAlert(AlertType.unpaidReservations, count: 5),
            chipAlert(AlertType.soldOut), // sin etiqueta
          ]),
        ),
      ));

      expect(find.text('Sorteo hoy'), findsOneWidget);
      expect(find.text('5 reservas sin pagar'), findsOneWidget);
      expect(find.text('Rifa agotada'), findsNothing);

      expect(raffleChipLabel(l10nEs, chipAlert(AlertType.drawTomorrow)),
          'Sorteo mañana');
      expect(raffleChipLabel(l10nEs, chipAlert(AlertType.drawOverdue)),
          'Vencida sin ganador');
      expect(
        raffleChipLabel(
            l10nEs, chipAlert(AlertType.unpaidReservations, count: 1)),
        '1 reserva sin pagar',
      );
    });

    testWidgets('campana con tooltip y la cifra en frase', (tester) async {
      final semantics = tester.ensureSemantics();
      var pressed = false;
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          appBar: AppBar(actions: [
            AlertBellButton(count: 3, onPressed: () => pressed = true),
          ]),
        ),
      ));

      expect(find.byTooltip('Avisos'), findsOneWidget);
      expect(find.bySemanticsLabel('3 avisos pendientes'), findsOneWidget);

      await tester.tap(find.byTooltip('Avisos'));
      expect(pressed, isTrue);
      semantics.dispose();
    });
  });
}
