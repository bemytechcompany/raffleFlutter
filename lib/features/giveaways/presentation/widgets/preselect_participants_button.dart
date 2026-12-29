import 'package:flutter/material.dart';
import 'package:raffle/core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/keyboard_dismissible.dart';

class PreselectParticipantsButton extends StatelessWidget {
  final void Function(int count) onPreselect;

  const PreselectParticipantsButton({super.key, required this.onPreselect});

  void _showPreselectDialog(BuildContext context) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(context.l10n.giveawayPreselectTitle),
        scrollable: true,
        content: KeyboardDismissible(
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: context.l10n.giveawayPreselectCount,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              final count = int.tryParse(controller.text.trim());
              if (count != null && count > 0) {
                Navigator.pop(context);
                onPreselect(count);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.buttonGreenBackground,
              foregroundColor: AppColors.buttonGreenForeground,
              side: const BorderSide(color: AppColors.buttonGreenBorder),
            ),
            child: Text(context.l10n.giveawayPreselect),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () => _showPreselectDialog(context),
      icon: const Icon(Icons.how_to_reg),
      label: Text(context.l10n.giveawayPreselect),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.buttonGreenBackground,
        foregroundColor: AppColors.buttonGreenForeground,
        side: const BorderSide(color: AppColors.buttonGreenBorder),
      ),
    );
  }
}
