import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:raffle/core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/keyboard_dismissible.dart';
import '../bloc/giveaway_bloc.dart';

class GiveawayCreatePage extends StatefulWidget {
  const GiveawayCreatePage({super.key});

  @override
  State<GiveawayCreatePage> createState() => _GiveawayCreatePageState();
}

class _GiveawayCreatePageState extends State<GiveawayCreatePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime? _drawDate;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<GiveawayBloc>().add(CreateGiveawayEvent(
            name: _nameController.text.trim(),
            description: _descriptionController.text.trim(),
            drawDate: _drawDate!,
            status: 'pending',
          ));

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.giveawayCreateTitle),
        centerTitle: true,
        elevation: 2,
      ),
      body: Center(
        child: Card(
          margin: const EdgeInsets.all(16),
          elevation: 12,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: KeyboardDismissible(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    Text(
                      context.l10n.giveawayNewHeading,
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    _buildTextField(
                      controller: _nameController,
                      label: context.l10n.giveawayName,
                      icon: Icons.card_giftcard,
                      validator: (value) => value == null || value.isEmpty
                          ? context.l10n.fieldRequired
                          : null,
                    ),
                    _buildTextField(
                      controller: _descriptionController,
                      label: context.l10n.description,
                      icon: Icons.description,
                      validator: (value) => value == null || value.isEmpty
                          ? context.l10n.fieldRequired
                          : null,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 20),
                    Text(context.l10n.giveawayDate,
                        style:
                            TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.date_range),
                      label: Text(_drawDate == null
                          ? context.l10n.selectDate : context.l10n.formatDate(_drawDate!)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.buttonGreenBackground,
                        foregroundColor: AppColors.buttonGreenForeground,
                        side: const BorderSide(color: AppColors.buttonGreenBorder),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30)),
                      ),
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton.icon(
                      onPressed: _submit,
                      icon: const Icon(Icons.check),
                      label: Text(context.l10n.giveawayCreate),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        validator: validator,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          filled: true,
          fillColor: Colors.greenAccent.shade100.withValues(alpha: 0.3),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    // Sin esto, al cerrar el calendario el foco volvía al último campo y el
    // teclado se abría solo.
    FocusManager.instance.primaryFocus?.unfocus();
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      setState(() {
        _drawDate = picked;
      });
    }
  }
}
