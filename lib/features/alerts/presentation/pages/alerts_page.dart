import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:raffle/core/theme/app_colors.dart';
import 'package:raffle/core/l10n/l10n.dart';

import '../../domain/app_alert.dart';
import '../alerts_cubit.dart';

/// Centro de avisos: lo que está pendiente ahora, cada uno con su acción.
///
/// Las acciones llegan por parámetro para que la pantalla no sepa de rutas ni
/// de blocs de rifas, y se pueda probar sola.
class AlertsPage extends StatefulWidget {
  const AlertsPage({
    super.key,
    required this.onOpen,
    required this.onMarkFinished,
    this.onOpenSettings,
  });

  /// Abre la rifa, el sorteo, la papelera o «Ayuda».
  final ValueChanged<AlertTarget> onOpen;

  /// Marca como finalizada una rifa vencida (recibe su id).
  final ValueChanged<int> onMarkFinished;

  final VoidCallback? onOpenSettings;

  @override
  State<AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsPage> {
  @override
  void initState() {
    super.initState();
    // La hora pudo cruzar un recordatorio desde la última lectura.
    context.read<AlertsCubit>().refresh();
  }

  void _markFinished(AppAlert alert) {
    widget.onMarkFinished(alert.raffleId!);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.alertsMarkedFinished)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.alerts),
        actions: [
          if (widget.onOpenSettings != null)
            IconButton(
              icon: const Icon(Icons.settings_outlined),
              tooltip: context.l10n.settings,
              onPressed: widget.onOpenSettings,
            ),
        ],
      ),
      body: BlocBuilder<AlertsCubit, AlertsState>(
        builder: (context, state) {
          if (!state.loaded) {
            return Center(
              child:
                  CircularProgressIndicator(semanticsLabel: context.l10n.alertsLoading),
            );
          }
          if (state.active.isEmpty) return const _EmptyAlerts();

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: state.active.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final alert = state.active[index];
              final canFinish =
                  alert.type == AlertType.drawOverdue && alert.raffleId != null;
              return _AlertCard(
                key: ValueKey(alert.id),
                alert: alert,
                onOpen: () => widget.onOpen(alert.target),
                onMarkFinished: canFinish ? () => _markFinished(alert) : null,
              );
            },
          );
        },
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({
    super.key,
    required this.alert,
    required this.onOpen,
    this.onMarkFinished,
  });

  final AppAlert alert;
  final VoidCallback onOpen;
  final VoidCallback? onMarkFinished;

  @override
  Widget build(BuildContext context) {
    final accent = _accent(alert.type);

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: accent),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // El tipo va en texto y no solo en el color del borde, para que
            // se entienda sin distinguir colores y con TalkBack.
            Row(
              children: [
                Icon(_icon(alert.type), color: accent, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    alert.type.label(context.l10n),
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Semantics(
              header: true,
              child: Text(
                alert.title,
                style: const TextStyle(
                  color: AppColors.text,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              alert.body,
              style: const TextStyle(color: AppColors.text, fontSize: 14),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton(
                  onPressed: onOpen,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonGreenBackground,
                    foregroundColor: AppColors.buttonGreenForeground,
                  ),
                  child: Text(_actionLabel(context.l10n, alert.target)),
                ),
                if (onMarkFinished != null)
                  OutlinedButton(
                    onPressed: onMarkFinished,
                    child: Text(context.l10n.alertsMarkFinished),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _actionLabel(AppLocalizations l10n, AlertTarget target) => switch (target.kind) {
        AlertTargetKind.raffle => l10n.alertsOpenRaffle,
        AlertTargetKind.giveaway => l10n.alertsOpenGiveaway,
        AlertTargetKind.trash => l10n.alertsGoToTrash,
        AlertTargetKind.help => l10n.alertsViewTutorials,
      };

  static IconData _icon(AlertType type) => switch (type) {
        AlertType.drawTomorrow => Icons.event,
        AlertType.drawToday => Icons.today,
        AlertType.drawOverdue => Icons.warning_amber_rounded,
        AlertType.unpaidReservations => Icons.payments_outlined,
        AlertType.giveawayToday => Icons.card_giftcard,
        AlertType.trashExpiring => Icons.delete_outline,
        AlertType.soldOut => Icons.celebration_outlined,
        AlertType.newTutorial => Icons.ondemand_video,
      };

  static Color _accent(AlertType type) => switch (type.priority) {
        AlertPriority.high =>
          type == AlertType.drawOverdue ? AppColors.error : AppColors.primary,
        AlertPriority.normal => AppColors.warning,
        AlertPriority.low => AppColors.info,
      };
}

class _EmptyAlerts extends StatelessWidget {
  const _EmptyAlerts();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.notifications_none, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              context.l10n.alertsEmptyTitle,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: AppColors.text),
            ),
            SizedBox(height: 8),
            Text(
              context.l10n.alertsEmptyBody,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
