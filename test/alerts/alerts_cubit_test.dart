import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:raffle/features/alerts/data/alert_settings_store.dart';
import 'package:raffle/features/alerts/data/notification_scheduler.dart';
import 'package:raffle/features/alerts/domain/alert_data.dart';
import 'package:raffle/features/alerts/domain/app_alert.dart';
import 'package:raffle/features/alerts/presentation/alerts_cubit.dart';
import 'package:raffle/features/tutorials/data/youtube_playlist_feed.dart';

import 'alert_fakes.dart';

void main() {
  late FakeNotificationGateway gateway;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    gateway = FakeNotificationGateway();
  });

  AlertsCubit buildCubit(
    AlertData data, {
    Future<List<TutorialVideo>> Function()? loadTutorials,
  }) {
    return AlertsCubit(
      source: FakeAlertSource(data),
      store: AlertSettingsStore(),
      scheduler: NotificationScheduler(gateway),
      loadTutorials: loadTutorials,
      clock: () => fixedNow,
    );
  }

  /// Una rifa vencida (campana) y otra el 20 (avisos futuros).
  final data = AlertData(raffles: [
    raffleInfo(buildAlertRaffle(id: 1, date: DateTime(2026, 12, 15))),
    raffleInfo(buildAlertRaffle(id: 2, date: DateTime(2026, 12, 20))),
  ]);

  test('sync deja la campana al día y programa el teléfono', () async {
    final cubit = buildCubit(data);
    addTearDown(cubit.close);

    await cubit.sync();

    expect(cubit.state.loaded, isTrue);
    expect(cubit.state.overdueCount, 1);
    expect(cubit.state.alertsForRaffle(1).map((a) => a.type),
        contains(AlertType.drawOverdue));
    expect(gateway.pending, isNotEmpty);
    expect(gateway.pending.keys, containsAll([20, 21]));
  });

  test('apagar el teléfono cancela lo programado pero deja la campana',
      () async {
    final cubit = buildCubit(data);
    addTearDown(cubit.close);
    await cubit.sync();

    await cubit.updateSettings(
      cubit.state.settings.copyWith(phoneEnabled: false),
    );

    expect(gateway.pending, isEmpty);
    expect(cubit.state.count, greaterThan(0));
  });

  test('apagar un tipo lo quita de la campana y del teléfono', () async {
    final cubit = buildCubit(data);
    addTearDown(cubit.close);
    await cubit.sync();

    await cubit.updateSettings(
        cubit.state.settings.withType(AlertType.drawOverdue, enabled: false));

    expect(cubit.state.overdueCount, 0);
    expect(
      gateway.pending.values.where(
        (n) => n.id == 22 || n.id == 23, // vencida de la rifa 2
      ),
      isEmpty,
    );
    expect(gateway.pending.keys, contains(21)); // el día del sorteo sigue
  });

  test('la explicación del permiso se muestra una sola vez', () async {
    final cubit = buildCubit(data);
    addTearDown(cubit.close);
    await cubit.sync();

    expect(await cubit.shouldAskPermission(), isTrue);

    await cubit.answerPermissionPrompt(accepted: false);

    expect(await cubit.shouldAskPermission(), isFalse);
    // «Ahora no» deja el interruptor apagado, sin pedir nada al sistema.
    expect(cubit.state.settings.phoneEnabled, isFalse);
    expect(gateway.permissionRequests, 0);
    expect(gateway.pending, isEmpty);
  });

  test('sin nada que programar no se pregunta', () async {
    final cubit = buildCubit(const AlertData());
    addTearDown(cubit.close);
    await cubit.sync();

    expect(await cubit.shouldAskPermission(), isFalse);
  });

  test('«Activar» pide el permiso del sistema', () async {
    final cubit = buildCubit(data);
    addTearDown(cubit.close);
    await cubit.sync();

    await cubit.answerPermissionPrompt(accepted: true);

    expect(gateway.permissionRequests, 1);
    expect(cubit.state.settings.phoneEnabled, isTrue);
  });

  test('si el sistema niega el permiso, el interruptor queda apagado',
      () async {
    gateway.granted = false;
    SharedPreferences.setMockInitialValues({
      AlertSettingsStore.phoneEnabledKey: false,
    });
    final cubit = buildCubit(data);
    addTearDown(cubit.close);
    await cubit.sync();

    expect(await cubit.setPhoneEnabled(true), isFalse);
    expect(cubit.state.settings.phoneEnabled, isFalse);
  });

  test('el aviso de tutorial nuevo se va al ver los tutoriales', () async {
    final videos = [
      TutorialVideo(
        id: 'viejo',
        title: 'Primer video',
        published: DateTime(2026, 10, 1),
      ),
      TutorialVideo(
        id: 'nuevo',
        title: 'Avisos y notificaciones',
        published: DateTime(2026, 12, 16),
      ),
    ];
    final cubit = buildCubit(
      const AlertData(),
      loadTutorials: () async => videos,
    );
    addTearDown(cubit.close);

    await cubit.start();
    await pumpEventQueue();

    final tutorial =
        cubit.state.active.where((a) => a.type == AlertType.newTutorial).single;
    // El más reciente por fecha, no el primero de la lista.
    expect(tutorial.body, contains('«Avisos y notificaciones»'));

    await cubit.markTutorialsSeen(videos);

    expect(
      cubit.state.active.where((a) => a.type == AlertType.newTutorial),
      isEmpty,
    );
  });
}
