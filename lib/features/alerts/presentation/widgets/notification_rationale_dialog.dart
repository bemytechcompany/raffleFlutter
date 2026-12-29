import 'package:flutter/material.dart';

import 'package:raffle/core/theme/app_colors.dart';
import 'package:raffle/core/l10n/l10n.dart';

/// Explicación previa al permiso de notificaciones del sistema.
///
/// Se muestra una sola vez y en contexto (cuando ya hay una rifa con fecha
/// que avisar), no al abrir la app por primera vez: sin saber para qué sirve,
/// la mayoría niega el permiso y Android no deja volver a pedirlo.
///
/// Devuelve `true` si la persona eligió «Activar».
Future<bool> showNotificationRationale(BuildContext context) async {
  final accepted = await showDialog<bool>(
    context: context,
    // Sin cerrar tocando fuera: se pregunta una vez y la respuesta cuenta.
    barrierDismissible: false,
    builder: (dialogContext) => AlertDialog(
      icon: const Icon(Icons.notifications_active_outlined),
      title: Text(context.l10n.alertRationaleTitle),
      content: Text(
        context.l10n.alertRationaleBody,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(context.l10n.alertRationaleLater),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.buttonGreenBackground,
            foregroundColor: AppColors.buttonGreenForeground,
          ),
          child: Text(context.l10n.alertRationaleEnable),
        ),
      ],
    ),
  );
  return accepted ?? false;
}
