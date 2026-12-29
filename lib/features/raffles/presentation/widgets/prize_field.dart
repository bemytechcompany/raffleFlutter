import 'package:flutter/material.dart';
import 'package:raffle/core/l10n/l10n.dart';

/// Largo máximo del premio: con más, la línea no cabe en el boleto que se
/// comparte por WhatsApp.
const int kPrizeMaxLength = 80;

/// Campo «Premio» de las pantallas de crear y editar rifa.
///
/// Es opcional: una rifa sin premio se ve igual que antes de existir el
/// campo.
class PrizeField extends StatelessWidget {
  final TextEditingController controller;

  /// El borde de la pantalla que lo usa, para que combine con sus campos.
  final InputBorder? border;

  const PrizeField({super.key, required this.controller, this.border});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLength: kPrizeMaxLength,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        labelText: context.l10n.prizeOptional,
        hintText: context.l10n.prizeHint,
        // Corto a propósito: con el contador «0/80» al lado, un texto más
        // largo se cortaba en pantallas de 1080 px como la del Galaxy M31.
        helperText: context.l10n.prizeHelper,
        prefixIcon: const Icon(Icons.card_giftcard),
        border: border,
      ),
    );
  }
}
