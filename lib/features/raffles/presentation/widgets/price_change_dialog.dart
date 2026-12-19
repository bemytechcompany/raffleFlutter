import 'package:flutter/material.dart';
import 'package:raffle/core/money/money.dart';
import 'package:raffle/core/theme/app_colors.dart';

import '../../domain/entities/ticket_counts.dart';

/// Qué hacer con los números ya vendidos o apartados al cambiar el precio.
enum PriceChangeChoice {
  /// Conservan su precio; el nuevo solo vale para las ventas siguientes.
  keep,

  /// Pasan todos al precio nuevo, para cuando el anterior fue un error.
  repriceAll,
}

/// Pregunta qué precio les queda a los números ya vendidos o apartados.
///
/// Devuelve `null` si se cancela: entonces no se guarda nada y se sigue
/// editando.
Future<PriceChangeChoice?> showPriceChangeDialog(
  BuildContext context, {
  required CommittedPrices committed,
  required int newPriceMinor,
}) {
  return showDialog<PriceChangeChoice>(
    context: context,
    builder: (_) => PriceChangeDialog(
      committed: committed,
      newPriceMinor: newPriceMinor,
    ),
  );
}

class PriceChangeDialog extends StatelessWidget {
  final CommittedPrices committed;
  final int newPriceMinor;

  const PriceChangeDialog({
    super.key,
    required this.committed,
    required this.newPriceMinor,
  });

  @override
  Widget build(BuildContext context) {
    final count = committed.count;
    final oldPrice = committed.uniformPriceMinor;
    final newPrice = Money.format(newPriceMinor);
    final what = count == 1
        ? '1 número vendido o apartado'
        : '$count números vendidos o apartados';
    // Si ya se habían vendido a precios distintos no hay uno solo que citar.
    final question = oldPrice == null
        ? 'Ya hay $what a precios anteriores. ¿A qué precio quedan?'
        : 'Ya hay $what a ${Money.format(oldPrice)}. ¿A qué precio quedan?';

    return AlertDialog(
      title: const Text('Cambiar el precio'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(question),
            const SizedBox(height: 16),
            // La opción segura va primero y destacada: lo ya cobrado no
            // cambia.
            _OptionButton(
              primary: true,
              title: oldPrice == null
                  ? 'Mantener sus precios'
                  : 'Mantener ${Money.format(oldPrice)}',
              detail: 'Recomendado. Solo las ventas nuevas usan $newPrice.',
              onPressed: () => Navigator.pop(context, PriceChangeChoice.keep),
            ),
            const SizedBox(height: 8),
            _OptionButton(
              title:
                  count == 1 ? 'Pasarlo a $newPrice' : 'Pasar todos a $newPrice',
              detail: 'Si el precio anterior fue un error. '
                  'También cambia lo ya cobrado y apartado.',
              onPressed: () =>
                  Navigator.pop(context, PriceChangeChoice.repriceAll),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
      ],
    );
  }
}

/// Una opción con su explicación dentro del mismo botón, para que TalkBack
/// las lea juntas y no como un texto suelto después.
class _OptionButton extends StatelessWidget {
  final String title;
  final String detail;
  final VoidCallback onPressed;
  final bool primary;

  const _OptionButton({
    required this.title,
    required this.detail,
    required this.onPressed,
    this.primary = false,
  });

  @override
  Widget build(BuildContext context) {
    final child = Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(detail, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
    // Al menos 48 dp de alto y todo el ancho: fácil de tocar.
    const minimumSize = Size(double.infinity, 48);
    const alignment = Alignment.centerLeft;

    if (primary) {
      return ElevatedButton(
        onPressed: onPressed,
        autofocus: true,
        style: ElevatedButton.styleFrom(
          minimumSize: minimumSize,
          alignment: alignment,
          backgroundColor: AppColors.buttonGreenBackground,
          foregroundColor: AppColors.buttonGreenForeground,
          side: const BorderSide(color: AppColors.buttonGreenBorder),
        ),
        child: child,
      );
    }
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: minimumSize,
        alignment: alignment,
      ),
      child: child,
    );
  }
}
