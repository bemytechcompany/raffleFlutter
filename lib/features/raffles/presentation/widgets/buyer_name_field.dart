import 'package:flutter/material.dart';
import 'package:raffle/core/theme/app_colors.dart';
import 'package:raffle/core/l10n/l10n.dart';

import '../../domain/buyer_identity.dart';

/// Campo del nombre del comprador que sugiere a los que ya tiene la rifa.
///
/// Elegir uno llena también el contacto ([onSelected]): así un segundo
/// número de Pedro queda a nombre de la misma persona, se agrupa con el
/// primero y sale en el mismo boleto, en vez de «Pedro» y «pedro ».
class BuyerNameField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final List<BuyerGroup> knownBuyers;
  final ValueChanged<BuyerGroup> onSelected;

  /// Sin decoración, lleva solo la etiqueta «Nombre del comprador».
  final InputDecoration? decoration;
  final TextStyle? style;

  /// Clave del `TextField` de dentro, para quien necesite reconstruirlo.
  final Key? fieldKey;

  const BuyerNameField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.knownBuyers,
    required this.onSelected,
    this.decoration,
    this.style,
    this.fieldKey,
  });

  @override
  Widget build(BuildContext context) {
    return RawAutocomplete<BuyerGroup>(
      textEditingController: controller,
      focusNode: focusNode,
      displayStringForOption: (buyer) => buyer.name,
      optionsBuilder: (value) => filterBuyers(knownBuyers, value.text),
      onSelected: onSelected,
      fieldViewBuilder: (context, fieldController, fieldFocus, onSubmitted) {
        return TextField(
          key: fieldKey,
          controller: fieldController,
          focusNode: fieldFocus,
          style: style,
          decoration:
              decoration ?? InputDecoration(labelText: context.l10n.buyerName),
          textCapitalization: TextCapitalization.words,
          onSubmitted: (_) => onSubmitted(),
        );
      },
      optionsViewBuilder: (context, select, options) {
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            color: AppColors.backgroundModal,
            elevation: 6,
            borderRadius: BorderRadius.circular(12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 240),
              child: ListView(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                children: [
                  for (final buyer in options)
                    ListTile(
                      leading: const Icon(Icons.person, color: AppColors.text),
                      title: Text(
                        buyer.name,
                        style: const TextStyle(color: AppColors.text),
                      ),
                      subtitle: Text(
                        _subtitle(context.l10n, buyer),
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                      onTap: () => select(buyer),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _subtitle(AppLocalizations l10n, BuyerGroup buyer) {
    final numbers = l10n.numberCount(buyer.tickets.length);
    // Coma y no «·»: TalkBack pronuncia el punto medio.
    return buyer.contact.isEmpty ? numbers : '${buyer.contact}, $numbers';
  }
}
