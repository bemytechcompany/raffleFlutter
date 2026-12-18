import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:raffle/features/alerts/data/alert_settings_store.dart';
import 'package:raffle/features/alerts/domain/alert_settings.dart';
import 'package:raffle/features/alerts/domain/app_alert.dart';

void main() {
  late AlertSettingsStore store;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    store = AlertSettingsStore();
  });

  test('sin nada guardado: teléfono encendido, todo activo, a las 9:00',
      () async {
    final settings = await store.load();

    expect(settings, AlertSettings.defaults);
    expect(settings.phoneEnabled, isTrue);
    expect(settings.reminderHour, 9);
    expect(settings.reminderMinute, 0);
    for (final type in AlertType.values) {
      expect(settings.isEnabled(type), isTrue, reason: type.name);
    }
  });

  test('guarda y vuelve a leer lo mismo', () async {
    final settings = AlertSettings.defaults
        .copyWith(phoneEnabled: false, reminderHour: 18, reminderMinute: 30)
        .withType(AlertType.soldOut, enabled: false)
        .withType(AlertType.drawToday, enabled: false);

    await store.save(settings);

    expect(await AlertSettingsStore().load(), settings);
    final prefs = await SharedPreferences.getInstance();
    // Se guardan las claves estables, no los nombres de Dart.
    expect(
      prefs.getStringList(AlertSettingsStore.disabledTypesKey),
      ['draw_today', 'sold_out'],
    );
  });

  test('volver a encender un tipo lo quita de los apagados', () async {
    await store.save(
      AlertSettings.defaults.withType(AlertType.soldOut, enabled: false),
    );
    final loaded = await store.load();
    await store.save(loaded.withType(AlertType.soldOut, enabled: true));

    expect((await store.load()).disabledTypes, isEmpty);
  });

  test('ignora claves desconocidas y valores fuera de rango', () async {
    SharedPreferences.setMockInitialValues({
      AlertSettingsStore.disabledTypesKey: ['sold_out', 'tipo_de_otra_version'],
      AlertSettingsStore.reminderHourKey: 40,
      AlertSettingsStore.reminderMinuteKey: -5,
    });

    final settings = await AlertSettingsStore().load();

    expect(settings.disabledTypes, {AlertType.soldOut});
    expect(settings.reminderHour, 23);
    expect(settings.reminderMinute, 0);
  });

  test('recuerda si ya se pidió el permiso y el último tutorial visto',
      () async {
    expect(await store.wasPermissionAsked(), isFalse);
    expect(await store.lastSeenTutorialId(), isNull);

    await store.markPermissionAsked();
    await store.setLastSeenTutorialId('abc123');

    expect(await store.wasPermissionAsked(), isTrue);
    expect(await store.lastSeenTutorialId(), 'abc123');
  });
}
