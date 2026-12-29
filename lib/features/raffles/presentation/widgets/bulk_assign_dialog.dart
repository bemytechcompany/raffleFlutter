import 'package:flutter/material.dart';
import 'package:raffle/core/money/money.dart';
import 'package:raffle/core/theme/app_colors.dart';
import 'package:raffle/core/l10n/l10n.dart';

import '../../domain/buyer_identity.dart';
import '../../domain/entities/raffle.dart';
import '../selection/number_list_parser.dart';
import 'buyer_name_field.dart';

/// Lo que se eligió en «Asignar a comprador».
class BulkAssignResult {
  /// `reserved` o `sold`.
  final String status;
  final String name;
  final String contact;

  const BulkAssignResult({
    required this.status,
    required this.name,
    required this.contact,
  });
}

/// El formulario de siempre (estado, nombre y contacto) para varios números
/// a la vez, con el total a cobrar.
///
/// No guarda nada: devuelve lo elegido y la pantalla decide, porque antes de
/// escribir puede tener que preguntar por los números que ya son de otro.
class BulkAssignDialog extends StatefulWidget {
  final Raffle raffle;
  final List<int> numbers;
  final List<BuyerGroup> knownBuyers;

  const BulkAssignDialog({
    super.key,
    required this.raffle,
    required this.numbers,
    this.knownBuyers = const [],
  });

  @override
  State<BulkAssignDialog> createState() => _BulkAssignDialogState();
}

class _BulkAssignDialogState extends State<BulkAssignDialog> {
  final _nameCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _nameFocus = FocusNode();
  String _status = 'sold';
  String? _nameError;
  String? _contactError;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _contactCtrl.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameCtrl.text.trim();
    final contact = _contactCtrl.text.trim();
    // Las mismas reglas que la ficha de un número: sin nombre ni contacto
    // después no hay a quién cobrarle ni a quién mandarle el boleto.
    setState(() {
      _nameError =
          name.isEmpty ? context.l10n.buyerNameRequired : null;
      _contactError =
          contact.isEmpty ? context.l10n.buyerContactRequired : null;
    });
    if (_nameError != null || _contactError != null) return;

    Navigator.pop(
      context,
      BulkAssignResult(status: _status, name: name, contact: contact),
    );
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.numbers.length;
    final price = widget.raffle.priceMinor;

    return AlertDialog(
      title: Text(context.l10n.selectionAssign),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.assignSummary(
                count,
                shortNumberList(
                  context.l10n,
                  widget.numbers,
                  widget.raffle.formatTicketNumber,
                ),
              ),
              style: const TextStyle(color: AppColors.text),
            ),
            const SizedBox(height: 16),
            // El segmento elegido lleva una marca, no solo otro color.
            SegmentedButton<String>(
              segments: [
                ButtonSegment(
                  value: 'reserved',
                  label: Text(context.l10n.statusReserved),
                  icon: Icon(Icons.bookmark),
                ),
                ButtonSegment(
                  value: 'sold',
                  label: Text(context.l10n.statusSold),
                  icon: Icon(Icons.paid),
                ),
              ],
              selected: {_status},
              onSelectionChanged: (value) =>
                  setState(() => _status = value.first),
            ),
            const SizedBox(height: 16),
            BuyerNameField(
              controller: _nameCtrl,
              focusNode: _nameFocus,
              knownBuyers: widget.knownBuyers,
              onSelected: (buyer) => setState(() {
                _contactCtrl.text = buyer.contact;
                _contactError = null;
              }),
              decoration: InputDecoration(
                labelText: context.l10n.buyerName,
                errorText: _nameError,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _contactCtrl,
              decoration: InputDecoration(
                labelText: context.l10n.buyerContact,
                errorText: _contactError,
              ),
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.selectionTotal(
                context.l10n.numberCount(count),
                Money.format(price),
                Money.format(price * count),
              ),
              style: const TextStyle(
                color: AppColors.text,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.cancel),
        ),
        ElevatedButton(
          onPressed: _save,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.buttonGreenBackground,
            foregroundColor: AppColors.buttonGreenForeground,
            side: const BorderSide(color: AppColors.buttonGreenBorder),
          ),
          child: Text(context.l10n.save),
        ),
      ],
    );
  }
}
