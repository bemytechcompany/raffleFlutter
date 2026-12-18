import 'package:flutter/material.dart';

import 'package:raffle/core/theme/app_colors.dart';

import '../../domain/app_alert.dart';

/// Campana de la barra superior con el número de avisos pendientes.
class AlertBellButton extends StatelessWidget {
  const AlertBellButton({
    super.key,
    required this.count,
    required this.onPressed,
  });

  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final description = switch (count) {
      0 => 'Sin avisos pendientes',
      1 => '1 aviso pendiente',
      _ => '$count avisos pendientes',
    };

    return IconButton(
      tooltip: 'Avisos',
      onPressed: onPressed,
      // TalkBack lee la cifra en frase («3 avisos pendientes») y no el «3»
      // suelto del círculo rojo.
      icon: Semantics(
        label: description,
        child: ExcludeSemantics(
          child: Badge(
            isLabelVisible: count > 0,
            label: Text(count > 99 ? '99+' : '$count'),
            child: Icon(
              count > 0
                  ? Icons.notifications_active_outlined
                  : Icons.notifications_none,
            ),
          ),
        ),
      ),
    );
  }
}

/// Banner del listado: «2 rifas esperan su número ganador · Ver».
class OverdueBanner extends StatelessWidget {
  const OverdueBanner({super.key, required this.count, required this.onView});

  final int count;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    if (count == 0) return const SizedBox.shrink();

    final message = count == 1
        ? '1 rifa espera su número ganador'
        : '$count rifas esperan su número ganador';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Material(
        color: AppColors.backgroundModal,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.warning),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
          child: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: AppColors.warning),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton(
                onPressed: onView,
                // «Ver» suelto no dice qué abre.
                child: const Text('Ver', semanticsLabel: 'Ver avisos'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Texto de la etiqueta de una tarjeta de rifa, o `null` si ese aviso no
/// lleva etiqueta.
String? raffleChipLabel(AppAlert alert) {
  switch (alert.type) {
    case AlertType.drawToday:
      return 'Sorteo hoy';
    case AlertType.drawTomorrow:
      return 'Sorteo mañana';
    case AlertType.drawOverdue:
      return 'Vencida sin ganador';
    case AlertType.unpaidReservations:
      final count = alert.count ?? 0;
      if (count == 0) return null;
      return count == 1 ? '1 reserva sin pagar' : '$count reservas sin pagar';
    case AlertType.giveawayToday:
    case AlertType.trashExpiring:
    case AlertType.soldOut:
    case AlertType.newTutorial:
      return null;
  }
}

/// Etiquetas de una tarjeta de rifa («Sorteo hoy», «5 reservas sin pagar»).
///
/// Salen de los mismos avisos que la campana, así que nunca dicen algo
/// distinto. Siempre con texto: el color solo acompaña.
class RaffleAlertChips extends StatelessWidget {
  const RaffleAlertChips({super.key, required this.alerts});

  final List<AppAlert> alerts;

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[];
    final seen = <String>{};
    for (final alert in alerts) {
      final label = raffleChipLabel(alert);
      if (label == null || !seen.add(label)) continue;
      chips.add(_AlertChip(label: label, type: alert.type));
    }
    if (chips.isEmpty) return const SizedBox.shrink();

    return Wrap(spacing: 6, runSpacing: 4, children: chips);
  }
}

class _AlertChip extends StatelessWidget {
  const _AlertChip({required this.label, required this.type});

  final String label;
  final AlertType type;

  @override
  Widget build(BuildContext context) {
    // Fondos con contraste suficiente para su texto: negro sobre los claros,
    // blanco sobre el rojo oscuro.
    final (background, foreground, icon) = switch (type) {
      AlertType.drawOverdue => (
          const Color(0xFFB71C1C),
          Colors.white,
          Icons.warning_amber_rounded,
        ),
      AlertType.drawToday => (
          AppColors.buttonGreenBackground,
          AppColors.buttonGreenForeground,
          Icons.today,
        ),
      AlertType.unpaidReservations => (
          AppColors.statusReserved,
          Colors.black,
          Icons.payments_outlined,
        ),
      _ => (Colors.lightBlueAccent, Colors.black, Icons.event),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: foreground),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: foreground,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
