import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:raffle/features/raffles/domain/entities/ticket.dart';
import 'package:raffle/features/raffles/domain/entities/raffle.dart';
import 'package:raffle/core/theme/app_colors.dart';
import 'package:raffle/features/raffles/domain/buyer_identity.dart';
import 'package:raffle/features/raffles/presentation/selection/number_list_parser.dart';
import 'package:raffle/core/l10n/l10n.dart';
import 'buyer_name_field.dart';
import 'buyer_ticket_dialog.dart';
import 'ticket_export_widget.dart';

class TicketInfoModal extends StatefulWidget {
  const TicketInfoModal({
    super.key,
    required this.ticket,
    required this.raffle,
    required this.onClose,
    required this.onEdit,
    this.loadBuyerTickets,
    this.onSelectTickets,
    this.loadKnownBuyers,
  });
  final Ticket? ticket;
  final Raffle raffle;
  final VoidCallback onClose;
  final Function(Ticket) onEdit;

  /// Todos los boletos del comprador de este, para «Pedro tiene 3 números».
  final Future<List<Ticket>> Function(Ticket ticket)? loadBuyerTickets;

  /// «Seleccionarlos»: la pantalla cierra la ficha y entra en modo selección
  /// con esos números.
  final void Function(List<Ticket> tickets)? onSelectTickets;

  /// Compradores que ya tiene la rifa, para sugerirlos al escribir el nombre.
  final Future<List<BuyerGroup>> Function()? loadKnownBuyers;

  @override
  State<TicketInfoModal> createState() => _TicketInfoModalState();
}

class _TicketInfoModalState extends State<TicketInfoModal> with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late String _status;
  final _nameCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  Map<String, String> _errors = {};

  /// Ticket que se está mostrando, con los cambios ya aplicados.
  ///
  /// Al guardar no se cierra el modal: se pasa a la vista previa para poder
  /// compartir la boleta con el estado nuevo, y para eso la previa tiene que
  /// leer el ticket actualizado y no el que llegó por parámetro.
  Ticket? _ticket;

  /// Índice de la pestaña de vista previa.
  static const int _previewTab = 0;

  final _nameFocus = FocusNode();

  /// Los boletos de este comprador, incluido el que se está viendo.
  List<Ticket> _buyerTickets = const [];

  List<BuyerGroup> _knownBuyers = const [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _ticket = widget.ticket;
    final ticket = widget.ticket;
    if (ticket != null) _loadBuyerTickets(ticket);
    widget.loadKnownBuyers?.call().then((buyers) {
      if (mounted) setState(() => _knownBuyers = buyers);
    });
    _status = widget.ticket?.status ?? 'available';
    
    // Inicializar los controladores de texto de forma segura para iOS
    _nameCtrl.text = widget.ticket?.buyerName ?? '';
    _contactCtrl.text = widget.ticket?.buyerContact ?? '';
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    );
    _animationController.forward();
    
    // Asegurar que los datos se establezcan correctamente en iOS
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        // Debug para iOS
        if (kDebugMode) {
          print('🎫 TicketInfoModal - Ticket data:');
          print('  Status: ${widget.ticket?.status}');
          print('  Buyer Name: ${widget.ticket?.buyerName}');
          print('  Buyer Contact: ${widget.ticket?.buyerContact}');
          print('  Platform: $defaultTargetPlatform');
        }
        
        setState(() {
          _nameCtrl.text = widget.ticket?.buyerName ?? '';
          _contactCtrl.text = widget.ticket?.buyerContact ?? '';
        });
      }
    });
  }

  @override
  void didUpdateWidget(TicketInfoModal oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Actualizar los datos si el ticket cambió
    if (oldWidget.ticket != widget.ticket) {
      _ticket = widget.ticket;
      setState(() {
        _status = widget.ticket?.status ?? 'available';
        _nameCtrl.text = widget.ticket?.buyerName ?? '';
        _contactCtrl.text = widget.ticket?.buyerContact ?? '';
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _animationController.dispose();
    _nameCtrl.dispose();
    _contactCtrl.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  /// Busca los demás números de quien tiene [ticket].
  ///
  /// Tras guardar se llama con el boleto ya cambiado, pero el guardado va por
  /// el bloc y puede no haber llegado a la base todavía; por eso el boleto
  /// que se está viendo se reemplaza siempre por la versión de [ticket].
  Future<void> _loadBuyerTickets(Ticket ticket) async {
    final load = widget.loadBuyerTickets;
    final key = buyerKeyOf(ticket);
    if (load == null || key == null) {
      if (_buyerTickets.isNotEmpty) setState(() => _buyerTickets = const []);
      return;
    }
    final loaded = await load(ticket);
    if (!mounted) return;
    final merged = [
      ...loaded.where((t) => t.number != ticket.number && buyerKeyOf(t) == key),
      ticket,
    ]..sort((a, b) => a.number.compareTo(b.number));
    setState(() => _buyerTickets = merged);
  }

  /// «Pedro tiene 3 números: 05, 12, 47», con enviar el boleto de todos y
  /// seleccionarlos para cambiarlos de una vez.
  Widget _buildBuyerTicketsCard() {
    final tickets = _buyerTickets;
    final count = tickets.length;
    final name = (_ticket?.buyerName ?? '').trim();
    final numbers = shortNumberList(
      context.l10n,
      tickets.map((t) => t.number).toList(),
      widget.raffle.formatTicketNumber,
    );
    final onSelect = widget.onSelectTickets;

    return Container(
      margin: EdgeInsets.only(bottom: _getSpacing(context, 16)),
      padding: EdgeInsets.all(_getSpacing(context, 16)),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.ticketBuyerHas(
              name.isEmpty ? context.l10n.ticketThisBuyer : name,
              count,
              numbers,
            ),
            style: TextStyle(
              color: AppColors.text,
              fontWeight: FontWeight.bold,
              fontSize: _getFontSize(context, 15),
            ),
          ),
          SizedBox(height: _getSpacing(context, 12)),
          ElevatedButton.icon(
            onPressed: () => showBuyerTicketDialog(
              context,
              raffle: widget.raffle,
              tickets: tickets,
            ),
            icon: const Icon(Icons.confirmation_number),
            label: Text(context.l10n.ticketSendAll(count)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.buttonGreenBackground,
              foregroundColor: AppColors.buttonGreenForeground,
              side: const BorderSide(color: AppColors.buttonGreenBorder),
            ),
          ),
          // Seleccionarlos solo tiene sentido si la rifa admite cambios.
          if (onSelect != null && !widget.raffle.isLocked) ...[
            SizedBox(height: _getSpacing(context, 8)),
            OutlinedButton.icon(
              onPressed: () => onSelect(tickets),
              icon: const Icon(Icons.checklist),
              label: Text(context.l10n.ticketSelectAll),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.text,
                side: const BorderSide(color: AppColors.textSecondary),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // Función para obtener el factor de escala basado en el ancho de pantalla
  double _getScaleFactor(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth < 360) return 0.8;  // Pantallas muy pequeñas
    if (screenWidth < 480) return 0.9;  // Pantallas pequeñas
    if (screenWidth < 768) return 1.0;  // Pantallas medianas
    return 1.1; // Pantallas grandes
  }

  // Función para obtener tamaños de fuente escalados
  double _getFontSize(BuildContext context, double baseSize) {
    return baseSize * _getScaleFactor(context);
  }

  // Función para obtener espaciado escalado
  double _getSpacing(BuildContext context, double baseSpacing) {
    return baseSpacing * _getScaleFactor(context);
  }

  // Función para obtener altura de botones escalada
  double _getButtonHeight(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    if (screenHeight < 600) return 48; // Pantallas muy bajas
    if (screenHeight < 800) return 54; // Pantallas normales
    return 60; // Pantallas altas
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'sold':
        return const Color(0xFFE53E3E); // Rojo más vibrante
      case 'reserved':
        return const Color(0xFFFF8C00); // Naranja más rico
      case 'available':
        return const Color(0xFF38A169); // Verde más moderno
      default:
        return Colors.grey;
    }
  }

  Color _getStatusSecondaryColor(String status) {
    switch (status) {
      case 'sold':
        return const Color(0xFFFF6B6B);
      case 'reserved':
        return const Color(0xFFFFB347);
      case 'available':
        return const Color(0xFF68D391);
      default:
        return Colors.grey.shade400;
    }
  }

  bool _validate() {
    if (_status != 'available') {
      _errors = {};
      if (_nameCtrl.text.trim().isEmpty) {
        setState(() {
          _errors['name'] = context.l10n.buyerNameRequired;
        });
      }
      if (_contactCtrl.text.trim().isEmpty) {
        setState(() {
          _errors['contact'] = context.l10n.buyerContactRequired;
        });
      }
      return _errors.isEmpty;
    }
    return true;
  }

  void _save() {
    if (!_validate()) return;

    final isReleasing = _status == 'available';
    final current = (_ticket ?? widget.ticket)!;
    // Al liberar se arma el boleto de cero: `copyWith(buyerName: null)`
    // conserva el valor anterior, y la vista previa seguía mostrando al
    // comprador de antes aunque en la base ya estuviera libre.
    final updatedTicket = isReleasing
        ? Ticket(
            id: current.id,
            raffleId: current.raffleId,
            number: current.number,
            status: 'available',
          )
        : current.copyWith(
            status: _status,
            buyerName: _nameCtrl.text.trim(),
            buyerContact: _contactCtrl.text.trim(),
          );

    widget.onEdit(updatedTicket);

    // El modal se queda abierto y salta a la vista previa: tras marcar un
    // boleto como vendido o reservado lo normal es querer mandárselo al
    // comprador ahí mismo, con el estado ya actualizado.
    setState(() => _ticket = updatedTicket);
    _tabController.animateTo(_previewTab);
    _loadBuyerTickets(updatedTicket);

    // TalkBack lee el SnackBar: con número y comprador, quien no ve la
    // pantalla sabe exactamente qué quedó guardado.
    final number = widget.raffle.formatTicketNumber(updatedTicket.number);
    final buyer = updatedTicket.buyerName ?? '';
    final message = switch (_status) {
      'sold' => context.l10n.ticketSoldMessage(number, buyer),
      'reserved' =>
        context.l10n.ticketReservedMessage(number, buyer),
      _ => context.l10n.ticketReleasedMessage(number),
    };
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String _getButtonText() {
    switch (_status) {
      case 'sold':
        return context.l10n.ticketConfirmSale;
      case 'reserved':
        return context.l10n.ticketConfirmReservation;
      case 'available':
        return context.l10n.ticketRelease;
      default:
        return context.l10n.saveChanges;
    }
  }

  Widget _buildStatusButton(String value, String label, IconData icon, Color color) {
    final isSelected = _status == value;
    // Se mira `isLocked`, no solo el estado: una rifa de lotería con número
    // ganador ya fijado sigue en `active` y aun así no debe admitir ventas.
    final isDisabled =
        widget.raffle.isLocked && (value == 'sold' || value == 'reserved');
    
    return Padding(
      padding: EdgeInsets.only(bottom: _getSpacing(context, 12.0)),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        height: _getButtonHeight(context),
        decoration: BoxDecoration(
          gradient: isDisabled ? LinearGradient(
            colors: [
              Colors.grey[900]!,
              Colors.grey[800]!,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ) : isSelected ? LinearGradient(
            colors: [
              color.withValues(alpha: 0.8), 
              color,
              _getStatusSecondaryColor(value),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ) : LinearGradient(
            colors: [
              Colors.grey[800]!,
              Colors.grey[700]!,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: isSelected ? [
            BoxShadow(
              color: color.withValues(alpha: 0.4),
              blurRadius: 12,
              offset: const Offset(0, 6),
              spreadRadius: 2,
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ] : [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isDisabled ? null : () => setState(() => _status = value),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: _getSpacing(context, 16)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.all(_getSpacing(context, 6)),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: isSelected ? 0.2 : 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      icon,
                      color: isDisabled ? Colors.grey[600] : Colors.white,
                      size: _getFontSize(context, 20),
                    ),
                  ),
                  SizedBox(width: _getSpacing(context, 12)),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: _getSpacing(context, 4)),
                      child: Text(
                        label,
                        style: TextStyle(
                          color: isDisabled ? Colors.grey[600] : Colors.white,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                          fontSize: _getFontSize(context, 14),
                          letterSpacing: 0.5,
                        ),
                        softWrap: true,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEditTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(_getSpacing(context, 20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Estado del ticket
          Container(
            padding: EdgeInsets.all(_getSpacing(context, 20)),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.2),
                  Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(_getSpacing(context, 8)),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Theme.of(context).colorScheme.primary,
                            Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.tune_rounded,
                        color: Colors.white,
                        size: _getFontSize(context, 18),
                      ),
                    ),
                    SizedBox(width: _getSpacing(context, 12)),
                    Text(
                      context.l10n.ticketStatus,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: _getFontSize(context, 16),
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: _getSpacing(context, 16)),
                
                // Mensaje informativo cuando la rifa ya no admite ventas
                if (widget.raffle.isLocked) ...[
                  Container(
                    padding: EdgeInsets.all(_getSpacing(context, 12)),
                    margin: EdgeInsets.only(bottom: _getSpacing(context, 16)),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.orange.withValues(alpha: 0.5),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Colors.orange,
                          size: _getFontSize(context, 20),
                        ),
                        SizedBox(width: _getSpacing(context, 12)),
                        Expanded(
                          child: Text(
                            widget.raffle.hasWinner
                                ? context.l10n.ticketLockedWinner
                                : context.l10n.ticketLockedInactive,
                            style: TextStyle(
                              color: Colors.orange,
                              fontSize: _getFontSize(context, 13),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                
                _buildStatusButton('available', context.l10n.ticketAvailableButton, Icons.check_circle_rounded, const Color(0xFF38A169)),
                _buildStatusButton('reserved', context.l10n.ticketReservedButton, Icons.bookmark_added_rounded, const Color(0xFFFF8C00)),
                _buildStatusButton('sold', context.l10n.ticketSoldButton, Icons.monetization_on_rounded, const Color(0xFFE53E3E)),
              ],
            ),
          ),
          
          if (_status != 'available') ...[
            SizedBox(height: _getSpacing(context, 24)),
            Container(
              padding: EdgeInsets.all(_getSpacing(context, 20)),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                    Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.1),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(_getSpacing(context, 8)),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Theme.of(context).colorScheme.secondary,
                              Theme.of(context).colorScheme.secondary.withValues(alpha: 0.8),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.person_add_rounded,
                          color: Colors.white,
                          size: _getFontSize(context, 18),
                        ),
                      ),
                      SizedBox(width: _getSpacing(context, 12)),
                      Expanded(
                        child: Text(
                          context.l10n.ticketBuyerSetup,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: _getFontSize(context, 16),
                            color: Colors.white,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: _getSpacing(context, 20)),
                  
                  // Campo Nombre
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[800],
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    // Sugiere a los compradores que ya tiene la rifa; elegir
                    // uno llena también el contacto.
                    child: BuyerNameField(
                      fieldKey: ValueKey('name_${widget.ticket?.number}_${widget.ticket?.buyerName}'),
                      controller: _nameCtrl,
                      focusNode: _nameFocus,
                      knownBuyers: _knownBuyers,
                      onSelected: (buyer) => setState(() {
                        _contactCtrl.text = buyer.contact;
                        _errors.remove('contact');
                      }),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: _getFontSize(context, 14),
                      ),
                      decoration: InputDecoration(
                        labelText: context.l10n.buyerName,
                        labelStyle: TextStyle(
                          fontSize: _getFontSize(context, 12),
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        prefixIcon: Container(
                          margin: EdgeInsets.all(_getSpacing(context, 8)),
                          padding: EdgeInsets.all(_getSpacing(context, 6)),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.person_rounded,
                            size: _getFontSize(context, 18),
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        errorText: _errors['name'],
                        errorStyle: TextStyle(fontSize: _getFontSize(context, 11)),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: Theme.of(context).colorScheme.primary,
                            width: 2,
                          ),
                        ),
                        filled: true,
                        fillColor: Colors.grey[800],
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: _getSpacing(context, 20),
                          vertical: _getSpacing(context, 16),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: _getSpacing(context, 16)),
                  
                  // Campo Contacto
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[800],
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      key: ValueKey('contact_${widget.ticket?.number}_${widget.ticket?.buyerContact}'),
                      controller: _contactCtrl,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: _getFontSize(context, 14),
                      ),
                      decoration: InputDecoration(
                        labelText: context.l10n.buyerContact,
                        labelStyle: TextStyle(
                          fontSize: _getFontSize(context, 12),
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        prefixIcon: Container(
                          margin: EdgeInsets.all(_getSpacing(context, 8)),
                          padding: EdgeInsets.all(_getSpacing(context, 6)),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.phone_rounded,
                            size: _getFontSize(context, 18),
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        errorText: _errors['contact'],
                        errorStyle: TextStyle(fontSize: _getFontSize(context, 11)),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: Theme.of(context).colorScheme.primary,
                            width: 2,
                          ),
                        ),
                        filled: true,
                        fillColor: Colors.grey[800],
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: _getSpacing(context, 20),
                          vertical: _getSpacing(context, 16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          
          SizedBox(height: _getSpacing(context, 32)),
          
          // Botón Guardar
          Container(
            height: _getButtonHeight(context) + 4,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  _getStatusColor(_status),
                  _getStatusSecondaryColor(_status),
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: _getStatusColor(_status).withValues(alpha: 0.4),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                  spreadRadius: 2,
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _save,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: _getSpacing(context, 24)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: EdgeInsets.all(_getSpacing(context, 6)),
                        margin: EdgeInsets.only(right: _getSpacing(context, 12)),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          _status == 'available'
                              ? Icons.check_circle_rounded
                              : _status == 'sold'
                                  ? Icons.monetization_on_rounded
                                  : Icons.bookmark_added_rounded,
                          color: Colors.white,
                          size: _getFontSize(context, 20),
                        ),
                      ),
                      Text(
                        _getButtonText(),
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: _getFontSize(context, 16),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.ticket == null) return const SizedBox.shrink();

    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 480;

    return ScaleTransition(
      scale: _scaleAnimation,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(
          horizontal: _getSpacing(context, 16), 
          vertical: _getSpacing(context, 24)
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Container(
          height: MediaQuery.of(context).size.height * 0.85,
          constraints: BoxConstraints(
            maxWidth: isSmallScreen ? screenWidth * 0.95 : 500,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF1e1e1e),
                const Color(0xFF1e1e1e).withValues(alpha: 0.95),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 30,
                offset: const Offset(0, 15),
                spreadRadius: 5,
              ),
              BoxShadow(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                blurRadius: 20,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            children: [
              // Header con efecto glassmorphism
              Container(
                padding: EdgeInsets.all(_getSpacing(context, 20)),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
                      Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.1),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(28),
                    topRight: Radius.circular(28),
                  ),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(_getSpacing(context, 12)),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Theme.of(context).colorScheme.primary,
                                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.confirmation_number_rounded,
                              color: Colors.white,
                              size: _getFontSize(context, 22),
                            ),
                          ),
                          SizedBox(width: _getSpacing(context, 16)),
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.l10n.ticketTitle,
                                  style: TextStyle(
                                    fontSize: _getFontSize(context, 14),
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white.withValues(alpha: 0.7),
                                  ),
                                ),
                                Text(
                                  '#${widget.ticket!.number}',
                                  style: TextStyle(
                                    fontSize: _getFontSize(context, 24),
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    letterSpacing: 0.5,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        onPressed: widget.onClose,
                        tooltip: context.l10n.close,
                        icon: const Icon(Icons.close_rounded, color: Colors.white),
                        iconSize: _getFontSize(context, 20),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Tab Bar mejorado
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.grey[850]!,
                      Colors.grey[800]!,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  border: Border(
                    bottom: BorderSide(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicatorColor: Theme.of(context).colorScheme.primary,
                  indicatorWeight: 3,
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.grey[400],
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: _getFontSize(context, 14),
                  ),
                  unselectedLabelStyle: TextStyle(
                    fontWeight: FontWeight.normal,
                    fontSize: _getFontSize(context, 14),
                  ),
                  tabs: [
                    Tab(
                      icon: Container(
                        padding: EdgeInsets.all(_getSpacing(context, 6)),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.visibility_rounded,
                          size: _getFontSize(context, 18),
                        ),
                      ),
                      text: context.l10n.ticketPreview,
                    ),
                    Tab(
                      icon: Container(
                        padding: EdgeInsets.all(_getSpacing(context, 6)),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.tune_rounded,
                          size: _getFontSize(context, 18),
                        ),
                      ),
                      text: context.l10n.ticketStatus,
                    ),
                  ],
                ),
              ),
              
              // Tab Views
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(28),
                    bottomRight: Radius.circular(28),
                  ),
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      // Tab 1: Vista Previa
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFF1e1e1e),
                              Colors.grey[900]!.withValues(alpha: 0.8),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                        child: SingleChildScrollView(
                          padding: EdgeInsets.all(_getSpacing(context, 20)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (_buyerTickets.length > 1)
                                _buildBuyerTicketsCard(),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(1),
                                child: TicketExportWidget(
                                  // `_ticket`, no `widget.ticket`: tras
                                  // guardar, la previa debe mostrar el estado
                                  // nuevo.
                                  ticket: _ticket!,
                                  raffle: widget.raffle,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      // Tab 2: Estado del Ticket
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFF1e1e1e),
                              Colors.grey[900]!.withValues(alpha: 0.8),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                        child: _buildEditTab(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
