import 'package:flutter/material.dart';
import 'package:raffle/core/theme/app_colors.dart';

import '../../domain/entities/raffle.dart';
import '../../domain/entities/ticket.dart';
import 'ticket_export_widget.dart';

/// Abre el boleto con todos los números de un comprador, listo para
/// mandarlo como imagen o como texto.
Future<void> showBuyerTicketDialog(
  BuildContext context, {
  required Raffle raffle,
  required List<Ticket> tickets,
}) {
  final buyer = tickets
      .map((t) => (t.buyerName ?? '').trim())
      .firstWhere((n) => n.isNotEmpty, orElse: () => '');

  return showDialog<void>(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: AppColors.backgroundCard,
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 4, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    buyer.isEmpty ? 'Boleto' : 'Boleto de $buyer',
                    style: const TextStyle(
                      color: AppColors.text,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  tooltip: 'Cerrar',
                  icon: const Icon(Icons.close, color: AppColors.text),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
              child: TicketExportWidget.forBuyer(
                tickets: tickets,
                raffle: raffle,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
