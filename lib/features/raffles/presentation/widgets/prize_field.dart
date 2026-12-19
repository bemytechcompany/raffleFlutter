import 'package:flutter/material.dart';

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
        labelText: 'Premio (opcional)',
        hintText: 'Ej.: Moto Yamaha FZ 2025',
        // Corto a propósito: con el contador «0/80» al lado, un texto más
        // largo se cortaba en pantallas de 1080 px como la del Galaxy M31.
        helperText: 'Sale en el boleto y en los mensajes.',
        prefixIcon: const Icon(Icons.card_giftcard),
        border: border,
      ),
    );
  }
}
