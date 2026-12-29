import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:raffle/core/l10n/l10n.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../domain/app_alert.dart';
import 'notification_scheduler.dart';

/// [NotificationGateway] sobre `flutter_local_notifications`.
class FlutterLocalNotificationsGateway implements NotificationGateway {
  FlutterLocalNotificationsGateway({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  /// Icono monocromo de `android/app/src/main/res/drawable`. Está listado en
  /// `res/raw/keep.xml`: solo se referencia por nombre desde Dart y, sin eso,
  /// la reducción de recursos del build de release lo borraría y las
  /// notificaciones fallarían sin dar error.
  static const String androidIcon = 'ic_stat_notification';

  final FlutterLocalNotificationsPlugin _plugin;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  IOSFlutterLocalNotificationsPlugin? get _ios =>
      _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();

  @override
  Future<void> initialize({
    required void Function(String? payload) onTap,
  }) async {
    tz_data.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (_) {
      // Sin zona conocida se queda en UTC. Cada aviso se programa como un
      // instante absoluto, así que igual sale a su hora.
    }

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(androidIcon),
        // El permiso no se pide al arrancar sino en contexto, cuando hay algo
        // que avisar (ver `showNotificationRationale`).
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) => onTap(response.payload),
    );
  }

  @override
  Future<void> createChannels(AppLocalizations l10n) async {
    // Se crean todos los canales de una vez para que aparezcan en los ajustes
    // de Android aunque todavía no haya salido ninguna notificación de ese
    // tipo.
    final android = _android;
    if (android != null) {
      for (final channel in AlertChannel.values) {
        await android.createNotificationChannel(AndroidNotificationChannel(
          channel.id,
          channel.label(l10n),
          description: channel.description(l10n),
          importance: _importance(channel),
        ));
      }
    }
  }

  @override
  Future<String?> launchPayload() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    return details.notificationResponse?.payload;
  }

  @override
  Future<bool> requestPermission() async {
    final android = _android;
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    final ios = _ios;
    if (ios != null) {
      return await ios.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }
    return false;
  }

  @override
  Future<void> openSystemSettings() async {
    await _plugin.openAppNotificationSettings();
  }

  @override
  Future<void> cancelPending() => _plugin.cancelAllPendingNotifications();

  @override
  Future<void> schedule(
    ScheduledNotification notification,
    AppLocalizations l10n,
  ) {
    final channel = notification.channel;
    return _plugin.zonedSchedule(
      id: notification.id,
      title: notification.title,
      body: notification.body,
      payload: notification.payload,
      scheduledDate: tz.TZDateTime.from(notification.fireAt, tz.local),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channel.id,
          channel.label(l10n),
          channelDescription: channel.description(l10n),
          importance: _importance(channel),
          priority: channel == AlertChannel.draws
              ? Priority.high
              : Priority.defaultPriority,
          category: AndroidNotificationCategory.reminder,
          // El texto completo, no cortado en una línea: TalkBack lo lee
          // entero y lleva el nombre de la rifa y las cifras.
          styleInformation: BigTextStyleInformation(notification.body),
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      // Inexacta a propósito: no necesita el permiso de alarmas exactas, que
      // Play restringe, y unos minutos de margen no importan en un
      // recordatorio de las 9:00.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  static Importance _importance(AlertChannel channel) =>
      channel == AlertChannel.draws
          ? Importance.high
          : Importance.defaultImportance;
}
