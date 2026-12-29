import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:raffle/core/l10n/l10n.dart';
import 'package:raffle/core/l10n/locale_cubit.dart';
import 'package:raffle/core/theme/app_colors.dart';
import 'package:raffle/features/alerts/domain/alert_settings.dart';
import 'package:raffle/features/alerts/domain/app_alert.dart';
import 'package:raffle/features/alerts/presentation/alerts_cubit.dart';

/// Ajustes de la app: el idioma, qué avisos recibir y a qué hora.
///
/// Cada cambio se guarda al momento y reprograma las notificaciones: no hay
/// botón de «Guardar» que olvidar.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _setPhoneEnabled(BuildContext context, bool enabled) async {
    final cubit = context.read<AlertsCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final applied = await cubit.setPhoneEnabled(enabled);
    if (applied) return;

    // El sistema negó el permiso: la única salida es sus propios ajustes.
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.settingsNotificationsBlocked),
        action: SnackBarAction(
          label: l10n.settingsOpenSystem,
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
      helpText: context.l10n.settingsReminderTime,
      cancelText: context.l10n.cancel,
      confirmText: context.l10n.save,
    );
    if (picked == null) return;
    await cubit.updateSettings(cubit.state.settings.copyWith(
      reminderHour: picked.hour,
      reminderMinute: picked.minute,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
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
              _SectionHeader(l10n.settingsLanguage),
              const _LanguageTile(),
              const Divider(),
              _SectionHeader(l10n.settingsNotifications),
              SwitchListTile(
                secondary: const Icon(Icons.notifications_outlined),
                title: Text(l10n.settingsPhoneNotifications),
                subtitle: Text(l10n.settingsPhoneNotificationsHint),
                value: settings.phoneEnabled,
                onChanged: (value) => _setPhoneEnabled(context, value),
              ),
              ListTile(
                leading: const Icon(Icons.schedule),
                title: Text(l10n.settingsReminderTime),
                subtitle: Text(time),
                enabled: settings.phoneEnabled,
                onTap: () => _pickTime(context, settings),
              ),
              const Divider(),
              _SectionHeader(l10n.settingsWhichAlerts),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  l10n.settingsWhichAlertsHint,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ),
              for (final type in AlertType.values)
                SwitchListTile(
                  title: Text(type.label(l10n)),
                  subtitle: Text(type.description(l10n)),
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

/// Cada idioma se escribe en su propio idioma: quien cayó en uno que no
/// entiende tiene que poder reconocer el suyo.
String _nativeName(String languageCode) =>
    languageCode == 'en' ? 'English' : 'Español';

/// El idioma en uso; al tocarlo se elige otro.
class _LanguageTile extends StatelessWidget {
  const _LanguageTile();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final current = _nativeName(l10n.localeName);
    final language = context.watch<LocaleCubit>().state;

    return ListTile(
      leading: const Icon(Icons.language),
      title: Text(l10n.settingsLanguage),
      subtitle: Text(
        language == AppLanguage.system
            ? l10n.settingsLanguageSystemNow(current)
            : current,
      ),
      onTap: () => _pick(context),
    );
  }

  Future<void> _pick(BuildContext context) async {
    final cubit = context.read<LocaleCubit>();
    final picked = await showDialog<AppLanguage>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(dialogContext.l10n.settingsLanguage),
        children: [
          RadioGroup<AppLanguage>(
            groupValue: cubit.state,
            onChanged: (value) => Navigator.pop(dialogContext, value),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final language in AppLanguage.values)
                  RadioListTile<AppLanguage>(
                    value: language,
                    title: Text(switch (language.locale) {
                      null => dialogContext.l10n.settingsLanguageSystem,
                      final locale => _nativeName(locale.languageCode),
                    }),
                    subtitle: language == AppLanguage.system
                        ? Text(dialogContext.l10n.settingsLanguageSystemHint)
                        : null,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    if (picked != null) await cubit.select(picked);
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
