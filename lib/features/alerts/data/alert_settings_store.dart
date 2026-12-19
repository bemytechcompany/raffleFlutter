import 'package:shared_preferences/shared_preferences.dart';

import '../domain/alert_settings.dart';
import '../domain/app_alert.dart';

/// Guarda los ajustes de avisos en `shared_preferences`.
///
/// No van en SQLite porque son preferencias del teléfono, no datos de rifas:
/// «Borrar todo» no debe apagar los avisos ni volver a pedir el permiso.
class AlertSettingsStore {
  AlertSettingsStore({Future<SharedPreferences> Function()? preferences})
      : _preferences = preferences ?? SharedPreferences.getInstance;

  final Future<SharedPreferences> Function() _preferences;

  static const String phoneEnabledKey = 'alerts.phone_enabled';
  static const String disabledTypesKey = 'alerts.disabled_types';
  static const String reminderHourKey = 'alerts.reminder_hour';
  static const String reminderMinuteKey = 'alerts.reminder_minute';
  static const String permissionAskedKey = 'alerts.permission_asked';
  static const String lastSeenTutorialKey = 'alerts.last_seen_tutorial';

  Future<AlertSettings> load() async {
    final prefs = await _preferences();
    const defaults = AlertSettings.defaults;

    // Las claves que no reconoce (de una versión futura o borradas) se
    // ignoran en vez de romper la lectura.
    final disabledKeys = prefs.getStringList(disabledTypesKey) ?? const [];
    final disabled = {
      for (final type in AlertType.values)
        if (disabledKeys.contains(type.key)) type,
    };

    return AlertSettings(
      phoneEnabled: prefs.getBool(phoneEnabledKey) ?? defaults.phoneEnabled,
      disabledTypes: disabled,
      reminderHour:
          (prefs.getInt(reminderHourKey) ?? defaults.reminderHour).clamp(0, 23),
      reminderMinute:
          (prefs.getInt(reminderMinuteKey) ?? defaults.reminderMinute)
              .clamp(0, 59),
    );
  }

  Future<void> save(AlertSettings settings) async {
    final prefs = await _preferences();
    await prefs.setBool(phoneEnabledKey, settings.phoneEnabled);
    await prefs.setStringList(
      disabledTypesKey,
      [for (final type in settings.disabledTypes) type.key]..sort(),
    );
    await prefs.setInt(reminderHourKey, settings.reminderHour);
    await prefs.setInt(reminderMinuteKey, settings.reminderMinute);
  }

  /// Si ya se mostró la explicación previa al permiso del sistema. Se pide
  /// una sola vez: insistir hace que la gente niegue por cansancio.
  Future<bool> wasPermissionAsked() async =>
      (await _preferences()).getBool(permissionAskedKey) ?? false;

  Future<void> markPermissionAsked() async {
    await (await _preferences()).setBool(permissionAskedKey, true);
  }

  Future<String?> lastSeenTutorialId() async =>
      (await _preferences()).getString(lastSeenTutorialKey);

  Future<void> setLastSeenTutorialId(String videoId) async {
    await (await _preferences()).setString(lastSeenTutorialKey, videoId);
  }
}
