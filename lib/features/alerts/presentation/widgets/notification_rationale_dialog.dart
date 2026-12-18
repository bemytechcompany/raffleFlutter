import 'package:flutter/material.dart';

import 'package:raffle/core/theme/app_colors.dart';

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
      title: const Text('¿Te avisamos el día del sorteo?'),
      content: const Text(
        'Te recordamos el día anterior y el día del sorteo, las reservas sin '
        'pagar y las rifas que se queden sin número ganador. Puedes '
        'cambiarlo cuando quieras en Ajustes.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Ahora no'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.buttonGreenBackground,
            foregroundColor: AppColors.buttonGreenForeground,
          ),
          child: const Text('Activar'),
        ),
      ],
    ),
  );
  return accepted ?? false;
}
