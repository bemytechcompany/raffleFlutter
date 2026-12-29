import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:raffle/core/l10n/l10n.dart';

import '../domain/app_alert.dart';

/// Una notificación lista para programar en el teléfono.
class ScheduledNotification extends Equatable {
  const ScheduledNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.fireAt,
    required this.channel,
    required this.payload,
  });

  factory ScheduledNotification.fromAlert(AppAlert alert) {
    return ScheduledNotification(
      id: alert.id,
      title: alert.title,
      body: alert.body,
      fireAt: alert.fireAt,
      channel: alert.channel,
      payload: alert.target.toPayload(),
    );
  }

  final int id;
  final String title;
  final String body;
  final DateTime fireAt;
  final AlertChannel channel;
  final String payload;

  @override
  List<Object?> get props => [id, title, body, fireAt, channel, payload];
}

/// Lo único que la app necesita del plugin de notificaciones.
///
/// Interfaz propia para poder probar el programador con un falso: el plugin
/// real habla con Android e iOS por canales de plataforma.
abstract class NotificationGateway {
  /// Prepara el plugin y las zonas horarias. [onTap] recibe el payload de la
  /// notificación que se toque con la app abierta.
  Future<void> initialize({required void Function(String? payload) onTap});

  /// Payload de la notificación que abrió la app desde cerrada, si la hubo.
  Future<String?> launchPayload();

  /// Pide el permiso del sistema. Devuelve si quedó concedido.
  Future<bool> requestPermission();

  /// Abre los ajustes de notificaciones de la app en el sistema.
  Future<void> openSystemSettings();

  /// Cancela las programadas que aún no salieron. Las que ya están en la
  /// bandeja se quedan: sincronizar al reanudar la app no debe borrar un
  /// aviso que la persona todavía no leyó.
  Future<void> cancelPending();

  /// Crea los canales de Android con su nombre en el idioma de [l10n].
  /// Repetirlo con otro idioma los renombra y conserva los ajustes que la
  /// persona les haya puesto.
  Future<void> createChannels(AppLocalizations l10n);

  Future<void> schedule(
    ScheduledNotification notification,
    AppLocalizations l10n,
  );
}

/// Programa en el teléfono los avisos futuros.
///
/// No hay servidor ni tareas en segundo plano: los datos solo cambian con la
/// app abierta, así que basta con reprogramarlo todo cada vez que cambian o
/// cuando la app pasa a segundo plano.
class NotificationScheduler {
  NotificationScheduler(this._gateway);

  /// iOS conserva solo 64 notificaciones pendientes; se deja margen.
  static const int maxPending = 60;

  final NotificationGateway _gateway;
  final StreamController<AlertTarget> _taps =
      StreamController<AlertTarget>.broadcast();

  Future<void>? _initializing;

  /// Una sincronización a la vez: si la app se pausa y se reanuda muy rápido,
  /// dos `cancelAll` + programar entrelazados podrían dejar duplicados.
  Future<void> _queue = Future.value();

  /// Notificaciones tocadas con la app abierta o en segundo plano.
  Stream<AlertTarget> get taps => _taps.stream;

  Future<void> initialize() {
    return _initializing ??= _gateway.initialize(onTap: (payload) {
      final target = AlertTarget.fromPayload(payload);
      if (target != null) _taps.add(target);
    });
  }

  /// A dónde ir si la app se abrió desde cerrada tocando una notificación.
  Future<AlertTarget?> launchTarget() async {
    await initialize();
    return AlertTarget.fromPayload(await _gateway.launchPayload());
  }

  Future<bool> requestPermission() async {
    await initialize();
    return _gateway.requestPermission();
  }

  Future<void> openSystemSettings() async {
    await initialize();
    await _gateway.openSystemSettings();
  }

  /// Cancela todo lo programado y vuelve a programar los avisos futuros.
  ///
  /// Idempotente: los ids son estables, así que repetirla nunca duplica.
  /// Solo entran los tipos que van al teléfono y, de esos, los
  /// [maxPending] más próximos. Devuelve lo que quedó programado.
  Future<List<ScheduledNotification>> syncAll(
    Iterable<AppAlert> alerts, {
    required DateTime now,
    required AppLocalizations l10n,
  }) {
    final pending = upcomingNotifications(alerts, now: now);
    final run = _queue.then((_) async {
      await initialize();
      await _gateway.createChannels(l10n);
      await _gateway.cancelPending();
      for (final notification in pending) {
        try {
          await _gateway.schedule(notification, l10n);
        } catch (_) {
          // Una notificación que el sistema rechace no debe impedir programar
          // las demás.
        }
      }
      return pending;
    });
    _queue = run.then((_) {}, onError: (_) {});
    return run;
  }

  /// Qué se programaría con estos avisos, sin tocar el plugin.
  static List<ScheduledNotification> upcomingNotifications(
    Iterable<AppAlert> alerts, {
    required DateTime now,
  }) {
    final future = alerts
        .where((alert) => alert.type.phone && alert.fireAt.isAfter(now))
        .toList()
      ..sort((a, b) {
        final byDate = a.fireAt.compareTo(b.fireAt);
        return byDate != 0 ? byDate : a.id.compareTo(b.id);
      });

    final seen = <int>{};
    final selected = <ScheduledNotification>[];
    for (final alert in future) {
      if (selected.length == maxPending) break;
      // Con el mismo id el sistema reemplaza: se queda el más próximo.
      if (seen.add(alert.id)) {
        selected.add(ScheduledNotification.fromAlert(alert));
      }
    }
    return selected;
  }

  Future<void> dispose() => _taps.close();
}
