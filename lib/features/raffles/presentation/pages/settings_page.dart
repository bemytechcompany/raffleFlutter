import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:raffle/core/theme/app_colors.dart';
import 'package:raffle/features/alerts/domain/alert_settings.dart';
import 'package:raffle/features/alerts/domain/app_alert.dart';
import 'package:raffle/features/alerts/presentation/alerts_cubit.dart';

/// Ajustes de la app. Por ahora, qué avisos recibir y a qué hora.
///
/// Cada cambio se guarda al momento y reprograma las notificaciones: no hay
/// botón de «Guardar» que olvidar.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _setPhoneEnabled(BuildContext context, bool enabled) async {
    final cubit = context.read<AlertsCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final applied = await cubit.setPhoneEnabled(enabled);
    if (applied) return;

    // El sistema negó el permiso: la única salida es sus propios ajustes.
    messenger.showSnackBar(
      SnackBar(
        content: const Text(
          'Para recibir avisos, permite las notificaciones de Raffle en los '
          'ajustes del teléfono.',
        ),
        action: SnackBarAction(
          label: 'Abrir ajustes',
          onPressed: cubit.openSystemSettings,
        ),
      ),
    );
  }

  Future<void> _pickTime(BuildContext context, AlertSettings settings) async {
    final cubit = context.read<AlertsCubit>();
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: settings.reminderHour,
        minute: settings.reminderMinute,
      ),
      helpText: 'Hora del recordatorio',
      cancelText: 'Cancelar',
      confirmText: 'Guardar',
    );
    if (picked == null) return;
    await cubit.updateSettings(cubit.state.settings.copyWith(
      reminderHour: picked.hour,
      reminderMinute: picked.minute,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: BlocBuilder<AlertsCubit, AlertsState>(
        buildWhen: (previous, current) =>
            previous.settings != current.settings,
        builder: (context, state) {
          final settings = state.settings;
          final time = MaterialLocalizations.of(context).formatTimeOfDay(
            TimeOfDay(
              hour: settings.reminderHour,
              minute: settings.reminderMinute,
            ),
          );

          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              const _SectionHeader('Notificaciones'),
              SwitchListTile(
                secondary: const Icon(Icons.notifications_outlined),
                title: const Text('Notificaciones del teléfono'),
                subtitle: const Text(
                  'Recordatorios aunque la app esté cerrada.',
                ),
                value: settings.phoneEnabled,
                onChanged: (value) => _setPhoneEnabled(context, value),
              ),
              ListTile(
                leading: const Icon(Icons.schedule),
                title: const Text('Hora del recordatorio'),
                subtitle: Text(time),
                enabled: settings.phoneEnabled,
                onTap: () => _pickTime(context, settings),
              ),
              const Divider(),
              const _SectionHeader('Qué avisos recibir'),
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  'También deciden lo que se ve en la campana de avisos.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
              for (final type in AlertType.values)
                SwitchListTile(
                  title: Text(type.label),
                  subtitle: Text(type.description),
                  value: settings.isEnabled(type),
                  onChanged: (enabled) => context
                      .read<AlertsCubit>()
                      .updateSettings(
                        settings.withType(type, enabled: enabled),
                      ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Semantics(
        header: true,
        child: Text(
          title,
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
