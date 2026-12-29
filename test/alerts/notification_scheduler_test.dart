import 'package:flutter_test/flutter_test.dart';

import 'package:raffle/features/alerts/data/notification_scheduler.dart';
import 'package:raffle/features/alerts/domain/app_alert.dart';

import '../helpers/l10n.dart';
import 'alert_fakes.dart';

AppAlert alertAt(
  int id,
  DateTime fireAt, {
  AlertType type = AlertType.drawToday,
  AlertTarget target = const AlertTarget.raffle(1),
}) {
  return AppAlert(
    id: id,
    type: type,
    target: target,
    title: 'Aviso $id',
    body: 'Texto $id',
    fireAt: fireAt,
  );
}

void main() {
  late FakeNotificationGateway gateway;
  late NotificationScheduler scheduler;

  setUp(() {
    gateway = FakeNotificationGateway();
    scheduler = NotificationScheduler(gateway);
  });

  tearDown(() => scheduler.dispose());

  test('programa solo los avisos futuros que van al teléfono', () async {
    final scheduled = await scheduler.syncAll([
      alertAt(10, fixedNow.subtract(const Duration(hours: 1))),
      alertAt(11, DateTime(2026, 12, 18, 9)),
      alertAt(
        18,
        DateTime(2026, 12, 18, 9),
        type: AlertType.soldOut, // solo en la app
      ),
    ], now: fixedNow, l10n: l10nEs);

    expect(scheduled.map((n) => n.id), [11]);
    final notification = gateway.pending[11]!;
    expect(notification.payload, 'raffle:1');
    expect(notification.channel, AlertChannel.draws);
    expect(notification.title, 'Aviso 11');
    expect(notification.fireAt, DateTime(2026, 12, 18, 9));
  });

  test('como máximo 60, y los más próximos', () async {
    final alerts = [
      for (var i = 70; i >= 1; i--)
        alertAt(i * 10, fixedNow.add(Duration(hours: i))),
    ];

    final scheduled =
        await scheduler.syncAll(alerts, now: fixedNow, l10n: l10nEs);

    expect(scheduled, hasLength(NotificationScheduler.maxPending));
    expect(gateway.pending, hasLength(60));
    expect(scheduled.first.id, 10);
    expect(scheduled.last.id, 600);
    expect(gateway.pending.containsKey(610), isFalse);
  });

  test('cancela antes de programar y repetir no duplica', () async {
    final alerts = [
      alertAt(11, DateTime(2026, 12, 18, 9)),
      alertAt(12, DateTime(2026, 12, 19, 9), type: AlertType.drawOverdue),
    ];

    await scheduler.syncAll(alerts, now: fixedNow, l10n: l10nEs);
    await scheduler.syncAll(alerts, now: fixedNow, l10n: l10nEs);

    expect(gateway.calls, [
      'initialize',
      'cancel',
      'schedule:11',
      'schedule:12',
      'cancel',
      'schedule:11',
      'schedule:12',
    ]);
    expect(gateway.pending.keys, [11, 12]);

    // Si la rifa ya tiene ganador, su aviso desaparece al sincronizar.
    await scheduler.syncAll([alerts.first], now: fixedNow, l10n: l10nEs);
    expect(gateway.pending.keys, [11]);
  });

  test('con el mismo id se queda el más próximo', () async {
    final scheduled = await scheduler.syncAll([
      alertAt(12, DateTime(2026, 12, 21, 9), type: AlertType.drawOverdue),
      alertAt(12, DateTime(2026, 12, 18, 9), type: AlertType.drawOverdue),
    ], now: fixedNow, l10n: l10nEs);

    expect(scheduled.single.fireAt, DateTime(2026, 12, 18, 9));
  });

  test('una notificación rechazada no impide programar las demás', () async {
    gateway.failingIds = {11};

    await scheduler.syncAll([
      alertAt(11, DateTime(2026, 12, 18, 9)),
      alertAt(21, DateTime(2026, 12, 18, 10)),
    ], now: fixedNow, l10n: l10nEs);

    expect(gateway.pending.keys, [21]);
  });

  test('una lista vacía cancela todo lo pendiente', () async {
    await scheduler.syncAll(
      [alertAt(11, DateTime(2026, 12, 18, 9))],
      now: fixedNow,
      l10n: l10nEs,
    );
    await scheduler.syncAll(const [], now: fixedNow, l10n: l10nEs);

    expect(gateway.pending, isEmpty);
  });

  test('tocar una notificación entrega su destino', () async {
    await scheduler.initialize();
    final next = scheduler.taps.first;

    gateway.onTap!('payload-desconocido'); // se ignora
    gateway.onTap!('giveaway:3');

    expect(await next, const AlertTarget.giveaway(3));
  });

  test('con la app cerrada, el destino sale de los detalles de arranque',
      () async {
    gateway.launch = 'trash';
    expect(await scheduler.launchTarget(), const AlertTarget.trash());

    gateway.launch = null;
    expect(await scheduler.launchTarget(), isNull);
  });
}
