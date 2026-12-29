import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raffle/core/l10n/locale_cubit.dart';
import 'package:raffle/features/alerts/data/alert_settings_store.dart';
import 'package:raffle/features/alerts/data/notification_scheduler.dart';
import 'package:raffle/features/alerts/domain/alert_data.dart';
import 'package:raffle/features/alerts/presentation/alerts_cubit.dart';
import 'package:raffle/features/raffles/presentation/pages/settings_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../alerts/alert_fakes.dart';
import '../helpers/l10n.dart';

/// Ajustes con la misma configuración de idioma que `MyApp`.
Future<LocaleCubit> pumpSettings(
  WidgetTester tester, {
  required List<Locale> phone,
}) async {
  tester.platformDispatcher.localesTestValue = phone;
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  final locale = LocaleCubit(
    LanguageStore(),
    initial: await LanguageStore().load(),
  );
  final alerts = AlertsCubit(
    source: FakeAlertSource(),
    store: AlertSettingsStore(),
  );
  addTearDown(locale.close);
  addTearDown(alerts.close);

  await tester.pumpWidget(MultiBlocProvider(
    providers: [
      BlocProvider.value(value: locale),
      BlocProvider.value(value: alerts),
    ],
    child: Builder(
      builder: (context) => MaterialApp(
        locale: context.watch<LocaleCubit>().state.locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const SettingsPage(),
      ),
    ),
  ));
  await tester.pumpAndSettle();
  return locale;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('idioma del teléfono', () {
    testWidgets('inglés de cualquier país', (tester) async {
      await pumpSettings(tester, phone: const [Locale('en', 'GB')]);
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Automatic (English)'), findsOneWidget);
    });

    testWidgets('español de cualquier país', (tester) async {
      await pumpSettings(tester, phone: const [Locale('es', 'CO')]);
      expect(find.text('Ajustes'), findsOneWidget);
      expect(find.text('Automático (Español)'), findsOneWidget);
    });

    testWidgets('otro idioma usa el segundo de la lista del teléfono',
        (tester) async {
      await pumpSettings(tester,
          phone: const [Locale('fr', 'FR'), Locale('en', 'US')]);
      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('si no hay ninguno de los dos, español', (tester) async {
      await pumpSettings(tester, phone: const [Locale('fr', 'FR')]);
      expect(find.text('Ajustes'), findsOneWidget);
    });
  });

  testWidgets('elegir un idioma lo cambia al momento y lo guarda',
      (tester) async {
    await pumpSettings(tester, phone: const [Locale('es', 'CO')]);

    await tester.tap(find.text('Automático (Español)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(await LanguageStore().load(), AppLanguage.english);

    // Volver a automático: manda otra vez el teléfono.
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Automatic'));
    await tester.pumpAndSettle();

    expect(find.text('Ajustes'), findsOneWidget);
    expect(await LanguageStore().load(), AppLanguage.system);
  });

  testWidgets('lo elegido manda sobre el teléfono al volver a abrir',
      (tester) async {
    SharedPreferences.setMockInitialValues({LanguageStore.languageKey: 'en'});
    await pumpSettings(tester, phone: const [Locale('es', 'CO')]);
    expect(find.text('Settings'), findsOneWidget);
  });

  test('un idioma guardado que ya no existe vuelve a automático', () async {
    SharedPreferences.setMockInitialValues({LanguageStore.languageKey: 'xx'});
    expect(await LanguageStore().load(), AppLanguage.system);
  });

  test('cambiar el idioma reescribe las notificaciones programadas', () async {
    final gateway = FakeNotificationGateway();
    final cubit = AlertsCubit(
      source: FakeAlertSource(AlertData(raffles: [
        raffleInfo(buildAlertRaffle(date: DateTime(2026, 12, 20))),
      ])),
      store: AlertSettingsStore(),
      scheduler: NotificationScheduler(gateway),
      clock: () => fixedNow,
    );
    addTearDown(cubit.close);
    await cubit.sync();
    final before = gateway.pending.keys.toSet();
    expect(gateway.pending.values.map((n) => n.title),
        contains('Sorteo hoy: Rifa Moto'));

    await cubit.setLocalizations(l10nEn);

    expect(gateway.channelsLocale, 'en');
    expect(gateway.pending.keys.toSet(), before);
    expect(gateway.pending.values.map((n) => n.title),
        contains('Draw today: Rifa Moto'));
  });
}
