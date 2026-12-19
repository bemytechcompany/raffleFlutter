import 'package:equatable/equatable.dart';

import 'app_alert.dart';

/// Qué avisos quiere recibir la persona y a qué hora.
///
/// Se guardan los tipos **apagados** y no los encendidos: así un tipo de aviso
/// que se agregue en una versión futura llega encendido sin migrar nada.
class AlertSettings extends Equatable {
  const AlertSettings({
    this.phoneEnabled = true,
    this.disabledTypes = const {},
    this.reminderHour = 9,
    this.reminderMinute = 0,
  });

  static const AlertSettings defaults = AlertSettings();

  /// Interruptor general de las notificaciones del teléfono. Los avisos de la
  /// campana no dependen de él: solo de cada tipo.
  final bool phoneEnabled;

  final Set<AlertType> disabledTypes;

  /// Hora de los recordatorios del teléfono (9:00 por defecto).
  final int reminderHour;
  final int reminderMinute;

  bool isEnabled(AlertType type) => !disabledTypes.contains(type);

  AlertSettings withType(AlertType type, {required bool enabled}) {
    final types = {...disabledTypes};
    if (enabled) {
      types.remove(type);
    } else {
      types.add(type);
    }
    return copyWith(disabledTypes: types);
  }

  AlertSettings copyWith({
    bool? phoneEnabled,
    Set<AlertType>? disabledTypes,
    int? reminderHour,
    int? reminderMinute,
  }) {
    return AlertSettings(
      phoneEnabled: phoneEnabled ?? this.phoneEnabled,
      disabledTypes: disabledTypes ?? this.disabledTypes,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
    );
  }

  @override
  List<Object?> get props =>
      [phoneEnabled, disabledTypes, reminderHour, reminderMinute];
}
