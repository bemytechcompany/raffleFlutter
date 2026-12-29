import 'package:flutter/material.dart';
import 'package:raffle/core/theme/app_colors.dart';
import 'package:raffle/features/raffles/domain/entities/ticket_counts.dart';
import 'package:raffle/core/l10n/l10n.dart';

/// Resumen de compradores de una rifa.
///
/// Recibe los contadores ya calculados por SQLite: antes recorría los diez mil
/// boletos en Dart para contarlos en cada reconstrucción.
class BuyersSummary extends StatelessWidget {
  final BuyerCounts buyers;
  final VoidCallback onTap;

  const BuyersSummary({
    super.key,
    required this.buyers,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final buyersCount = {
      'total': buyers.total,
      'sold': buyers.sold,
      'reserved': buyers.reserved,
    };

    // Un solo botón para TalkBack: suelto leía "2", "Total", "1"... sin decir
    // que la tarjeta abre la lista.
    return Semantics(
      button: true,
      label: context.l10n.buyersSemantics(
          buyers.total, buyers.sold, buyers.reserved),
      excludeSemantics: true,
      onTap: onTap,
      child: _buildCard(context, buyersCount),
    );
  }

  Widget _buildCard(BuildContext context, Map<String, int> buyersCount) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    context.l10n.buyers,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Theme.of(context).primaryColor.withValues(alpha: 0.3),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Blanco y no el negro de los botones verdes: este
                        // fondo es verde al 10 % sobre gris oscuro, y el
                        // negro quedaba en 1,6:1; el blanco da ~13:1.
                        Text(
                          context.l10n.buyersViewList,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.list_alt,
                          size: 16,
                          color: Theme.of(context).primaryColor,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _CounterItem(
                    label: context.l10n.total,
                    count: buyersCount['total']!,
                    color: Colors.blue,
                  ),
                  _CounterItem(
                    label: context.l10n.buyersSold,
                    count: buyersCount['sold']!,
                    color: Colors.green,
                  ),
                  _CounterItem(
                    label: context.l10n.buyersReserved,
                    count: buyersCount['reserved']!,
                    color: Colors.orange,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CounterItem extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _CounterItem({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          count.toString(),
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}
