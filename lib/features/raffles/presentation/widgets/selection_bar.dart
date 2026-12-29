import 'package:flutter/material.dart';
import 'package:raffle/core/money/money.dart';
import 'package:raffle/core/theme/app_colors.dart';
import 'package:raffle/core/l10n/l10n.dart';

import '../../domain/entities/raffle.dart';
import '../../domain/entities/ticket.dart';
import '../selection/number_list_parser.dart';
import '../selection/ticket_selection.dart';

/// La barra fija de abajo en modo selección.
///
/// Una sola barra, con los números elegidos en resumen, el total y como
/// mucho tres acciones: las que tienen sentido para lo seleccionado. Nada de
/// botones dentro de las celdas ni menús flotantes, para que la cuadrícula
/// siga siendo legible.
class SelectionBar extends StatelessWidget {
  final Raffle raffle;

  /// Boletos seleccionados, ordenados por número.
  final List<Ticket> tickets;

  final VoidCallback onAssign;
  final VoidCallback onRelease;
  final VoidCallback onMarkPaid;
  final VoidCallback onSendTicket;

  const SelectionBar({
    super.key,
    required this.raffle,
    required this.tickets,
    required this.onAssign,
    required this.onRelease,
    required this.onMarkPaid,
    required this.onSendTicket,
  });

  @override
  Widget build(BuildContext context) {
    final count = tickets.length;
    final numbers = tickets.map((t) => t.number).toList();
    final format = raffle.formatTicketNumber;
    // Una venta nueva va al precio actual; lo ya vendido o apartado, al suyo.
    final prices = tickets.map(raffle.priceOf).toList();
    final total = prices.fold<int>(0, (sum, price) => sum + price);
    final unitPrice = prices.toSet().length == 1 ? prices.first : null;
    final l10n = context.l10n;
    final noun = l10n.numberCount(count);

    final summary = count == 0
        ? l10n.selectionHint
        : shortNumberList(l10n, numbers, format);
    final totalText = unitPrice == null
        ? l10n.selectionTotalMixed(noun, Money.format(total))
        : l10n.selectionTotal(
            noun, Money.format(unitPrice), Money.format(total));
    // Lo que anuncia TalkBack cada vez que cambia la selección: «40 a 45» se
    // entiende mejor hablado que «40–45».
    final spoken = count == 0
        ? summary
        : l10n.selectionSemantics(
            l10n.selectionTitle(count),
            shortNumberList(l10n, numbers, format,
                separator: ' ${l10n.rangeTo} '),
            Money.format(total),
          );

    return Material(
      color: AppColors.backgroundCard,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.borderLight)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                liveRegion: true,
                container: true,
                label: spoken,
                excludeSemantics: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.text,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (count > 0)
                      Text(
                        totalText,
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                  ],
                ),
              ),
              if (count > 0) ...[
                const SizedBox(height: 10),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  runSpacing: 8,
                  children: _actions(l10n),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _actions(AppLocalizations l10n) {
    switch (classifySelection(tickets)) {
      case SelectionKind.empty:
        return const [];
      case SelectionKind.allAvailable:
        return [_primary(l10n.selectionAssign, Icons.person_add, onAssign)];
      case SelectionKind.sameBuyer:
        return [
          _primary(l10n.selectionSendTicket, Icons.send, onSendTicket),
          if (tickets.any((t) => t.status == 'reserved'))
            _secondary(l10n.selectionMarkPaid, Icons.paid, onMarkPaid),
          _secondary(l10n.selectionRelease, Icons.remove_circle_outline, onRelease),
        ];
      case SelectionKind.mixed:
        return [
          _primary(l10n.selectionAssign, Icons.person_add, onAssign),
          _secondary(l10n.selectionRelease, Icons.remove_circle_outline, onRelease),
        ];
    }
  }

  /// Verde con texto negro: el blanco sobre `greenAccent` no se lee.
  Widget _primary(String label, IconData icon, VoidCallback onPressed) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.buttonGreenBackground,
        foregroundColor: AppColors.buttonGreenForeground,
        side: const BorderSide(color: AppColors.buttonGreenBorder),
      ),
    );
  }

  /// Sobre el fondo oscuro de la barra, texto y borde blancos.
  Widget _secondary(String label, IconData icon, VoidCallback onPressed) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.text,
        side: const BorderSide(color: AppColors.textSecondary),
      ),
    );
  }
}
