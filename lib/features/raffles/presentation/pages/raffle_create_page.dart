import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:raffle/features/raffles/presentation/bloc/raffle_bloc.dart';
import 'package:raffle/features/raffles/presentation/bloc/raffle_event.dart';
import 'package:raffle/features/raffles/presentation/bloc/raffle_state.dart';
import 'package:raffle/features/raffles/presentation/widgets/prize_field.dart';
import 'package:raffle/core/money/money.dart';
import 'package:raffle/core/l10n/app_error.dart';
import 'package:raffle/core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/keyboard_dismissible.dart';
import 'dart:math';

class RaffleCreatePage extends StatefulWidget {
  const RaffleCreatePage({super.key});

  @override
  State<RaffleCreatePage> createState() => _RaffleCreatePageState();
}

class _RaffleCreatePageState extends State<RaffleCreatePage> {
  /// Tope de boletos: coincide con la lotería de 4 dígitos (0000-9999).
  static const int _maxTickets = 10000;

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _lotteryNumberController = TextEditingController();
  final _priceController = TextEditingController();
  final _totalTicketsController = TextEditingController();
  final _prizeController = TextEditingController();

  DateTime? _drawDate;
  File? _selectedImage;
  String _gameType = 'app';
  int _digitCount = 2;

  /// Hay una creación en curso a la espera de respuesta del bloc.
  bool _submitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _lotteryNumberController.dispose();
    _priceController.dispose();
    _totalTicketsController.dispose();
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

  void _submit() {
    if (_drawDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.raffleSelectDateError)),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    // El validador ya garantizó que el precio se puede convertir.
    final priceMinor = Money.tryParse(_priceController.text)!;

    setState(() => _submitting = true);

    context.read<RaffleBloc>().add(
          CreateRaffle(
            name: _nameController.text.trim(),
            lotteryNumber: _lotteryNumberController.text.trim(),
            priceMinor: priceMinor,
            totalTickets: int.parse(_totalTicketsController.text),
            drawDate: _drawDate!,
            imagePath: _selectedImage?.path,
            gameType: _gameType,
            digitCount: _digitCount,
            prize: _prizeController.text.trim(),
          ),
        );
  }

  /// Cierra la pantalla solo cuando el bloc confirma que la rifa se guardó, y
  /// muestra el error si algo falló. Antes se hacía `pop` inmediato y los
  /// fallos pasaban desapercibidos.
  void _onRaffleStateChanged(BuildContext context, RaffleState state) {
    if (!_submitting) return;

    if (state is RaffleError) {
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.raffleCreateError(
            describeError(context.l10n, state.message),
          )),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (state is RaffleLoaded) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<RaffleBloc, RaffleState>(
      listener: _onRaffleStateChanged,
      child: KeyboardDismissible(
        child: Scaffold(
        appBar: AppBar(
          title: Text(
            context.l10n.raffleCreateTitle,
            style: TextStyle(color: AppColors.text),
          ),
          backgroundColor: AppColors.primary,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Imagen de la rifa
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: InkWell(
                    onTap: _pickImage,
                    child: Container(
                      height: 200,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        color: Colors.grey[200],
                        image: _selectedImage != null
                            ? DecorationImage(
                                image: FileImage(_selectedImage!),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: _selectedImage == null
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_a_photo, size: 50 ,color: AppColors.background,),
                                SizedBox(height: 8),
                                Text(context.l10n.raffleAddImage, style: TextStyle(color: AppColors.textBlack)),
                              ],
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Nombre de la rifa
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.raffleBasicInfo,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: context.l10n.raffleName,
                            prefixIcon: const Icon(Icons.edit),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return context.l10n.raffleNameRequired;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        PrizeField(
                          controller: _prizeController,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _priceController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: context.l10n.raffleTicketPrice,
                            prefixIcon: const Icon(Icons.attach_money),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return context.l10n.rafflePriceRequired;
                            }
                            final priceMinor = Money.tryParse(value);
                            if (priceMinor == null) {
                              return context.l10n.raffleNumberInvalid;
                            }
                            if (priceMinor <= 0) {
                              return context.l10n.rafflePricePositive;
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Configuración del sorteo
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.raffleDrawSettings,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          initialValue: _gameType,
                          decoration: InputDecoration(
                            labelText: context.l10n.raffleDrawType,
                            prefixIcon: const Icon(Icons.casino),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          items: [
                            DropdownMenuItem(
                              value: 'app',
                              child: Text(context.l10n.raffleTypeApp),
                            ),
                            DropdownMenuItem(
                              value: 'lottery',
                              child: Text(context.l10n.raffleTypeLottery),
                            ),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _gameType = value!;
                              if (_gameType == 'lottery') {
                                _totalTicketsController.text =
                                    (pow(10, _digitCount) as int).toString();
                              }
                            });
                          },
                        ),
                        const SizedBox(height: 16),
                        if (_gameType == 'lottery') ...[
                          DropdownButtonFormField<int>(
                            initialValue: _digitCount,
                            decoration: InputDecoration(
                              labelText: context.l10n.raffleDigitCount,
                              prefixIcon: const Icon(Icons.format_list_numbered),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            items: [
                              DropdownMenuItem(
                                value: 2,
                                child: Text(context.l10n.raffleDigitOption(2, '00-99')),
                              ),
                              DropdownMenuItem(
                                value: 3,
                                child: Text(context.l10n.raffleDigitOption(3, '000-999')),
                              ),
                              DropdownMenuItem(
                                value: 4,
                                child: Text(context.l10n.raffleDigitOption(4, '0000-9999')),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _digitCount = value!;
                                _totalTicketsController.text =
                                    (pow(10, _digitCount) as int).toString();
                              });
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _lotteryNumberController,
                            decoration: InputDecoration(
                              labelText: context.l10n.raffleLotteryName,
                              prefixIcon: const Icon(Icons.confirmation_number),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return context.l10n.raffleLotteryNameRequired;
                              }
                              return null;
                            },
                          ),
                        ] else ...[
                          TextFormField(
                            controller: _totalTicketsController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: context.l10n.raffleTotalTickets,
                              prefixIcon: const Icon(Icons.confirmation_number),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return context.l10n.raffleTotalTicketsRequired;
                              }
                              final total = int.tryParse(value);
                              if (total == null) {
                                return context.l10n.raffleNumberInvalid;
                              }
                              if (total <= 0) {
                                return context.l10n.raffleMinTickets;
                              }
                              if (total > _maxTickets) {
                                return context.l10n.raffleMaxTickets(_maxTickets);
                              }
                              return null;
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Fecha del sorteo
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.calendar_today),
                    title: Text(
                      _drawDate == null
                          ? context.l10n.raffleSelectDrawDate
                          : context.l10n.dateIs(context.l10n.formatDate(_drawDate!)),
                    ),
                    onTap: () async {
                      // Sin esto, al cerrar el calendario el foco volvía al
                      // último campo y el teclado se abría solo.
                      FocusManager.instance.primaryFocus?.unfocus();
                      final date = await showDatePicker(
                        context: context,
                        initialDate: _drawDate ?? DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (date != null) {
                        setState(() => _drawDate = date);
                      }
                    },
                  ),
                ),
                const SizedBox(height: 32),

                // Botón de crear
                ElevatedButton(
                  onPressed: _submitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonGreenBackground,
                    foregroundColor: AppColors.buttonGreenForeground,
                    side: const BorderSide(color: AppColors.buttonGreenBorder),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    _submitting ? context.l10n.raffleCreating : context.l10n.raffleCreate,
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        ),
      ),
    );
  }
}
