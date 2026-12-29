import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:raffle/features/raffles/domain/entities/raffle.dart';
import 'package:raffle/features/raffles/domain/entities/ticket_counts.dart';
import 'package:raffle/features/raffles/presentation/bloc/raffle_bloc.dart';
import 'package:raffle/features/raffles/presentation/bloc/raffle_event.dart';
import 'package:raffle/features/raffles/presentation/widgets/price_change_dialog.dart';
import 'package:raffle/features/raffles/presentation/widgets/prize_field.dart';
import '../../../../core/theme/app_colors.dart';
import 'package:raffle/core/money/money.dart';
import 'package:raffle/core/l10n/l10n.dart';
import '../../../../core/widgets/keyboard_dismissible.dart';

class RaffleEditPage extends StatefulWidget {
  final Raffle raffle;

  const RaffleEditPage({
    super.key,
    required this.raffle,
  });

  @override
  State<RaffleEditPage> createState() => _RaffleEditPageState();
}

class _RaffleEditPageState extends State<RaffleEditPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _lotteryNumberController;
  late TextEditingController _priceController;
  late TextEditingController _prizeController;
  late DateTime _drawDate;
  File? _selectedImage;
  late String _gameType;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.raffle.name);
    _lotteryNumberController = TextEditingController(text: widget.raffle.lotteryNumber);
    _priceController = TextEditingController(
        text: Money.toEditableString(widget.raffle.priceMinor));
    _prizeController = TextEditingController(text: widget.raffle.prize ?? '');
    _drawDate = widget.raffle.date;
    _gameType = widget.raffle.gameType;
    if (widget.raffle.imagePath != null) {
      _selectedImage = File(widget.raffle.imagePath!);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _lotteryNumberController.dispose();
    _priceController.dispose();
    _prizeController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _selectedImage = File(picked.path);
      });
    }
  }

  /// Evita abrir dos veces la pregunta del precio con un doble toque.
  bool _submitting = false;

  Future<void> _submit() async {
    if (_submitting || !(_formKey.currentState?.validate() ?? false)) return;
    _submitting = true;
    try {
      // El validador ya garantizó que el precio se puede convertir.
      final priceMinor = Money.tryParse(_priceController.text)!;
      final bloc = context.read<RaffleBloc>();

      final reprice = await _askRepriceIfNeeded(bloc, priceMinor);
      if (reprice == null || !mounted) return;

      bloc.add(
        UpdateRaffle(
          raffleId: widget.raffle.id!,
          name: _nameController.text.trim(),
          lotteryNumber: _gameType == 'lottery' ? _lotteryNumberController.text.trim() : '',
          priceMinor: priceMinor,
          drawDate: _drawDate,
          imagePath: _selectedImage?.path,
          repriceCommittedTickets: reprice,
          prize: _prizeController.text.trim(),
        ),
      );
      Navigator.pop(context);
    } finally {
      _submitting = false;
    }
  }

  /// Si el precio cambia y ya hay números vendidos o apartados a otro precio,
  /// pregunta cuál les queda. Sin preguntar, cambiar el precio cambiaba
  /// también lo ya cobrado.
  ///
  /// Devuelve si hay que pasarlos al precio nuevo, o `null` si se canceló o
  /// no se pudo consultar: entonces no se guarda nada.
  Future<bool?> _askRepriceIfNeeded(RaffleBloc bloc, int priceMinor) async {
    if (priceMinor == widget.raffle.priceMinor) return false;

    final CommittedPrices committed;
    try {
      committed = await bloc.repository.getCommittedPrices(widget.raffle.id!);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.raffleSoldCheckError('$e'))),
        );
      }
      return null;
    }
    if (!committed.anyPricedOtherThan(priceMinor)) return false;
    if (!mounted) return null;

    final choice = await showPriceChangeDialog(
      context,
      committed: committed,
      newPriceMinor: priceMinor,
    );
    if (choice == null) return null;
    return choice == PriceChangeChoice.repriceAll;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.raffleEditTitle),
        centerTitle: true,
        elevation: 2,
      ),
      body: KeyboardDismissible(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    height: 200,
                    decoration: BoxDecoration(
                      color: Colors.grey[850],
                      borderRadius: BorderRadius.circular(12),
                      image: _selectedImage != null
                          ? DecorationImage(
                              image: FileImage(_selectedImage!),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: _selectedImage == null
                        ? const Icon(
                            Icons.add_photo_alternate,
                            size: 50,
                            color: Colors.white54,
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 24),
                
                // Información del tipo de rifa
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Theme.of(context).primaryColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _gameType == 'lottery' ? Icons.confirmation_number : Icons.casino,
                        color: Theme.of(context).primaryColor,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        context.l10n.raffleTypeIs(_gameType == 'lottery'
                            ? context.l10n.raffleTypeLottery
                            : context.l10n.raffleTypeApp),
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: context.l10n.raffleName,
                    prefixIcon: Icon(Icons.edit),
                  ),
                  validator: (value) {
                    if (value?.isEmpty ?? true) {
                      return context.l10n.raffleNameRequired;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                PrizeField(controller: _prizeController),
                const SizedBox(height: 16),
                if (_gameType == 'lottery') ...[
                  TextFormField(
                    controller: _lotteryNumberController,
                    decoration: InputDecoration(
                      labelText: context.l10n.raffleLotteryName,
                      prefixIcon: Icon(Icons.description),
                    ),
                    validator: (value) {
                      if (value?.isEmpty ?? true) {
                        return context.l10n.raffleLotteryNameRequired;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                ],
                TextFormField(
                  controller: _priceController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: context.l10n.raffleTicketPrice,
                    prefixIcon: Icon(Icons.attach_money),
                  ),
                  validator: (value) {
                    if (value?.isEmpty ?? true) {
                      return context.l10n.rafflePriceRequired;
                    }
                    final price = Money.tryParse(value!);
                    if (price == null || price <= 0) {
                      return context.l10n.rafflePriceInvalid;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: Text(context.l10n.drawDate),
                  subtitle: Text(
                    context.l10n.formatDate(_drawDate),
                  ),
                  onTap: () async {
                    // Sin esto, al cerrar el calendario el foco volvía al
                    // último campo y el teclado se abría solo.
                    FocusManager.instance.primaryFocus?.unfocus();
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _drawDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setState(() => _drawDate = date);
                    }
                  },
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonGreenBackground,
                    foregroundColor: AppColors.buttonGreenForeground,
                    side: const BorderSide(color: AppColors.buttonGreenBorder),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    context.l10n.saveChanges,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
} 