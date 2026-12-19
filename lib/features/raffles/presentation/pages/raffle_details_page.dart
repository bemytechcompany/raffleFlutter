import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:raffle/features/raffles/domain/entities/ticket.dart';
import 'package:raffle/features/raffles/domain/entities/raffle.dart';
import 'package:raffle/features/raffles/presentation/bloc/details/raffle_details_bloc.dart';
import 'package:raffle/features/raffles/presentation/bloc/details/raffle_details_event.dart';
import 'package:raffle/features/raffles/presentation/bloc/details/raffle_details_state.dart';
import 'package:raffle/features/raffles/presentation/bloc/raffle_bloc.dart';
import 'package:raffle/features/raffles/presentation/bloc/raffle_event.dart';
import 'package:raffle/features/raffles/presentation/bloc/trash/trash_bloc.dart';
import 'package:raffle/features/raffles/presentation/widgets/status_modal.dart';
import 'package:raffle/features/raffles/presentation/widgets/ticket_info_modal.dart';
import 'package:raffle/features/raffles/presentation/widgets/ticket_grid.dart';
import 'package:raffle/features/raffles/presentation/widgets/financial_summary.dart';
import 'package:raffle/features/raffles/presentation/pages/raffle_edit_page.dart';
import 'package:raffle/features/raffles/presentation/pages/raffle_share_page.dart';
import 'package:raffle/features/raffles/presentation/widgets/buyers_summary.dart';
import 'package:raffle/features/raffles/presentation/pages/buyers_list_page.dart';
import 'package:raffle/features/raffles/presentation/selection/number_list_parser.dart';
import 'package:raffle/features/raffles/presentation/selection/ticket_selection.dart';
import 'package:raffle/features/raffles/presentation/widgets/bulk_assign_dialog.dart';
import 'package:raffle/features/raffles/presentation/widgets/buyer_ticket_dialog.dart';
import 'package:raffle/features/raffles/presentation/widgets/selection_bar.dart';
import 'package:raffle/core/theme/app_colors.dart';
import 'dart:io';

class RaffleDetailsPage extends StatefulWidget {
  final int raffleId;

  const RaffleDetailsPage({super.key, required this.raffleId});

  @override
  State<RaffleDetailsPage> createState() => _RaffleDetailsPageState();
}

class _RaffleDetailsPageState extends State<RaffleDetailsPage> {
  bool showStatusModal = false;
  bool showDeleteConfirm = false;
  Raffle? raffle;
  int currentPage = 0;
  late ScrollController _scrollController;
  late ValueNotifier<double> _scrollOffset;

  /// Modo selección de varios números. Es estado de la pantalla: no se
  /// guarda y se pierde al salir.
  final TicketSelection _selection = TicketSelection();

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollOffset = ValueNotifier<double>(0.0);
    _scrollController.addListener(_onScroll);
    context.read<RaffleDetailsBloc>().add(LoadRaffleDetails(widget.raffleId));
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _scrollOffset.dispose();
    _selection.dispose();
    super.dispose();
  }

  void _onScroll() {
    _scrollOffset.value = _scrollController.offset;
  }

  void _handleStatusChange(String newStatus) {
    context.read<RaffleDetailsBloc>().add(
          ChangeRaffleStatus(
            raffleId: widget.raffleId,
            newStatus: newStatus,
          ),
        );
    setState(() => showStatusModal = false);
  }

  void _handleTicketUpdate(Ticket ticket) {
    context.read<RaffleDetailsBloc>().add(EditTicket(ticket));
  }

  /// Envía la rifa a la papelera y vuelve a la lista.
  ///
  /// Se avisa a los dos blocs antes de salir: el listado tiene que dejar de
  /// mostrarla y la papelera tiene que recogerla.
  void _handleDeleteRaffle() {
    context.read<RaffleBloc>().add(MoveRaffleToTrash(widget.raffleId));
    context.read<TrashBloc>().add(const LoadTrash());
    Navigator.of(context).pop();
  }

  void _openTicketInfoModal(Ticket ticket) {
    if (raffle == null) return;
    // El bloc se resuelve aquí: el diálogo se monta en el Navigator raíz y
    // desde su propio context no lo encontraría.
    final bloc = context.read<RaffleDetailsBloc>();

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => TicketInfoModal(
        ticket: ticket,
        raffle: raffle!,
        onClose: () => Navigator.of(context).pop(),
        onEdit: (updatedTicket) {
          _handleTicketUpdate(updatedTicket);
        },
        loadBuyerTickets: (t) => bloc.findTicketsOfBuyer(
          buyerName: t.buyerName,
          buyerContact: t.buyerContact,
        ),
        loadKnownBuyers: bloc.loadKnownBuyers,
        onSelectTickets: _selectTickets,
      ),
    );
  }

  // --------------------------------------------------------------------
  // Modo selección
  // --------------------------------------------------------------------

  /// «Seleccionarlos» en la ficha de un número: cierra la ficha y entra en
  /// modo selección con todos los números de ese comprador.
  void _selectTickets(List<Ticket> tickets) {
    Navigator.of(context).pop();
    if (raffle?.isLocked ?? true) return;
    _selection.start(tickets);
  }

  static String _plural(int n, String one, String many) => n == 1 ? one : many;

  List<int> _idsOf(List<Ticket> tickets) =>
      [for (final t in tickets) if (t.id != null) t.id!];

  /// «Asignar a comprador»: pide estado, nombre y contacto, avisa si algún
  /// número ya es de otra persona y guarda todo junto.
  Future<void> _assignSelected() async {
    final current = raffle;
    if (current == null || _selection.isEmpty) return;
    final bloc = context.read<RaffleDetailsBloc>();
    final messenger = ScaffoldMessenger.of(context);
    final numbers = _selection.numbers;

    final knownBuyers = await bloc.loadKnownBuyers();
    if (!mounted) return;
    final result = await showDialog<BulkAssignResult>(
      context: context,
      builder: (_) => BulkAssignDialog(
        raffle: current,
        numbers: numbers,
        knownBuyers: knownBuyers,
      ),
    );
    if (result == null || !mounted) return;

    // Lo que hay en la base ahora y no la copia de cuando se marcó: con eso
    // se avisa de conflictos y «Deshacer» deja cada fila como estaba.
    final previous = await bloc.findTicketsByNumbers(numbers);
    if (!mounted || previous.isEmpty) return;

    final conflicts = ticketsOwnedByOthers(
      previous,
      name: result.name,
      contact: result.contact,
    );
    if (conflicts.isNotEmpty) {
      final replace = await _confirm(
        title: 'Estos números ya tienen comprador',
        message: '${describeConflicts(conflicts, current.formatTicketNumber)}'
            '\n\n¿Reemplazarlos por ${result.name}?',
        confirmLabel: 'Reemplazar',
      );
      if (replace != true || !mounted) return;
    }

    bloc.add(EditTickets(
      ticketIds: _idsOf(previous),
      status: result.status,
      buyerName: result.name,
      buyerContact: result.contact,
    ));
    _selection.exit();

    final n = previous.length;
    final verb = result.status == 'sold'
        ? _plural(n, 'vendido a', 'vendidos a')
        : _plural(n, 'reservado para', 'reservados para');
    _showUndo(
      messenger,
      '$n ${_plural(n, 'número', 'números')} $verb ${result.name}',
      previous,
      sendTicketTo: (name: result.name, contact: result.contact),
    );
  }

  /// «Liberar» siempre pregunta: borra el nombre y el contacto.
  Future<void> _releaseSelected() async {
    final current = raffle;
    if (current == null || _selection.isEmpty) return;
    final bloc = context.read<RaffleDetailsBloc>();
    final messenger = ScaffoldMessenger.of(context);
    final numbers = _selection.numbers;
    final n = numbers.length;

    final ok = await _confirm(
      title: 'Liberar $n ${_plural(n, 'número', 'números')}',
      message: '${shortNumberList(numbers, current.formatTicketNumber)}\n\n'
          'Se borrarán el nombre y el contacto de '
          '${_plural(n, 'ese número', 'esos números')} y '
          '${_plural(n, 'quedará disponible', 'quedarán disponibles')}. '
          'Podrás deshacerlo justo después.',
      confirmLabel: 'Liberar',
      destructive: true,
    );
    if (ok != true || !mounted) return;

    final previous = await bloc.findTicketsByNumbers(numbers);
    if (!mounted || previous.isEmpty) return;

    bloc.add(EditTickets(ticketIds: _idsOf(previous), status: 'available'));
    _selection.exit();
    _showUndo(
      messenger,
      '${previous.length} ${_plural(previous.length, 'número liberado', 'números liberados')}',
      previous,
    );
  }

  /// «Marcar pagados»: los reservados pasan a vendidos y cada uno conserva
  /// el nombre y el contacto que ya tenía.
  Future<void> _markSelectedPaid() async {
    if (_selection.isEmpty) return;
    final bloc = context.read<RaffleDetailsBloc>();
    final messenger = ScaffoldMessenger.of(context);

    final previous = await bloc.findTicketsByNumbers(_selection.numbers);
    if (!mounted) return;
    final reserved = previous.where((t) => t.status == 'reserved').toList();
    if (reserved.isEmpty) return;

    bloc.add(EditTickets(ticketIds: _idsOf(reserved), status: 'sold'));
    _selection.exit();

    final n = reserved.length;
    final buyer = reserved.first;
    _showUndo(
      messenger,
      '$n ${_plural(n, 'número marcado como pagado', 'números marcados como pagados')}',
      reserved,
      sendTicketTo: (
        name: buyer.buyerName ?? '',
        contact: buyer.buyerContact ?? '',
      ),
    );
  }

  /// «Enviar boleto» con lo seleccionado: un solo boleto con esos números.
  Future<void> _sendSelectedTicket() async {
    final current = raffle;
    if (current == null || _selection.isEmpty) return;
    final tickets = await context
        .read<RaffleDetailsBloc>()
        .findTicketsByNumbers(_selection.numbers);
    if (!mounted || tickets.isEmpty) return;
    await showBuyerTicketDialog(context, raffle: current, tickets: tickets);
  }

  /// El boleto con todos los números de esa persona, también los que ya
  /// tenía antes de esta venta.
  Future<void> _sendTicketOf(String name, String contact) async {
    final current = raffle;
    if (current == null) return;
    final tickets = await context
        .read<RaffleDetailsBloc>()
        .findTicketsOfBuyer(buyerName: name, buyerContact: contact);
    if (!mounted || tickets.isEmpty) return;
    await showBuyerTicketDialog(context, raffle: current, tickets: tickets);
  }

  /// Aviso de lo que se hizo, con «Deshacer» y, si hay comprador, «Enviar
  /// boleto» en el mismo aviso.
  void _showUndo(
    ScaffoldMessengerState messenger,
    String message,
    List<Ticket> previous, {
    ({String name, String contact})? sendTicketTo,
  }) {
    final bloc = context.read<RaffleDetailsBloc>();
    // Con TalkBack el aviso no se cierra solo: ocho segundos no alcanzan
    // para llegar hasta «Deshacer» deslizando.
    final persist = MediaQuery.accessibleNavigationOf(context);

    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      duration: const Duration(seconds: 8),
      persist: persist,
      showCloseIcon: persist,
      content: Row(
        children: [
          Expanded(child: Text(message)),
          if (sendTicketTo != null)
            TextButton(
              onPressed: () {
                messenger.hideCurrentSnackBar();
                _sendTicketOf(sendTicketTo.name, sendTicketTo.contact);
              },
              style: TextButton.styleFrom(foregroundColor: AppColors.primary),
              child: const Text('Enviar boleto'),
            ),
        ],
      ),
      action: SnackBarAction(
        label: 'Deshacer',
        textColor: AppColors.primary,
        onPressed: () {
          bloc.add(RestoreTickets(previous));
          messenger.showSnackBar(
            const SnackBar(content: Text('Cambio deshecho')),
          );
        },
      ),
    ));
  }

  Future<bool?> _confirm({
    required String title,
    required String message,
    required String confirmLabel,
    bool destructive = false,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(child: Text(message)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            // Rojo oscuro con blanco (5,6:1) para lo que borra datos; verde
            // con negro para lo demás, como el resto de la app.
            style: destructive
                ? ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade700,
                    foregroundColor: AppColors.text,
                  )
                : ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonGreenBackground,
                    foregroundColor: AppColors.buttonGreenForeground,
                    side: const BorderSide(color: AppColors.buttonGreenBorder),
                  ),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
  }

  /// La barra de arriba en modo selección: cuántos hay y una X para salir.
  Widget _buildSelectionAppBar() {
    return Material(
      color: AppColors.backgroundCard,
      elevation: 4,
      child: SafeArea(
        bottom: false,
        child: Container(
          height: kToolbarHeight,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.close),
                tooltip: 'Salir de la selección',
                color: AppColors.text,
                onPressed: _selection.exit,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    selectionTitle(_selection.count),
                    style: const TextStyle(
                      color: AppColors.text,
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Compartir necesita la lista completa de boletos, así que se pide a la
  /// base en el momento en vez de mantenerla cargada en la pantalla.
  Future<void> _openShareModal() async {
    final current = raffle;
    if (current == null) return;

    final navigator = Navigator.of(context);
    final tickets = await context.read<RaffleDetailsBloc>().loadAllTickets();
    if (!mounted) return;

    navigator.push(
      MaterialPageRoute(
        builder: (_) => RaffleSharePage(
          raffle: current,
          tickets: tickets,
          currentPage: currentPage,
        ),
      ),
    );
  }

  /// La lista de compradores abre con los boletos que tienen comprador; los
  /// disponibles se piden solo si se elige ese filtro.
  Future<void> _openBuyersList(Raffle current) async {
    final navigator = Navigator.of(context);
    final bloc = context.read<RaffleDetailsBloc>();
    final tickets = await bloc.loadTicketsWithBuyers();
    if (!mounted) return;

    navigator.push(
      MaterialPageRoute(
        builder: (_) => BuyersListPage(
          raffle: current,
          tickets: tickets,
          loadAllTickets: bloc.loadAllTickets,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Atrás sale primero del modo selección, como en la galería del teléfono,
    // en vez de cerrar la rifa con lo seleccionado.
    return ListenableBuilder(
      listenable: _selection,
      builder: (context, page) => PopScope(
        canPop: !_selection.active,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _selection.exit();
        },
        child: page!,
      ),
      child: Scaffold(
      extendBodyBehindAppBar: true,
      body: BlocBuilder<RaffleDetailsBloc, RaffleDetailsState>(
        builder: (context, state) {
          if (state is RaffleDetailsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is RaffleDetailsLoaded) {
            raffle = state.raffle;
            // Solo la página visible del grid; los totales vienen de los
            // contadores que calculó SQLite.
            final ticketPage = state.tickets;

            return Stack(
              children: [
                SingleChildScrollView(
                  controller: _scrollController,
                  physics: const BouncingScrollPhysics(), // Más fluido en iOS
                  child: Column(
                    children: [
                      Container(
                        height: 280,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          image: raffle!.imagePath != null
                              ? DecorationImage(
                                  image: FileImage(File(raffle!.imagePath!)),
                                  fit: BoxFit.cover,
                                  alignment: Alignment.center,
                                )
                              : null,
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                AppColors.blackWithOpacity(0.4),
                                AppColors.blackWithOpacity(0.1),
                              ],
                            ),
                          ),
                          child: Align(
                            alignment: Alignment.bottomLeft,
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    raffle!.name,
                                    style: TextStyle(
                                      color: AppColors.text,
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      shadows: [
                                        Shadow(
                                          offset: const Offset(0, 2),
                                          blurRadius: 4,
                                          color: AppColors.blackWithOpacity(0.38),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (raffle!.hasPrize) ...[
                                    const SizedBox(height: 6),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.card_giftcard,
                                          color: AppColors.text,
                                          size: 18,
                                          shadows: [
                                            Shadow(
                                              offset: const Offset(0, 1),
                                              blurRadius: 3,
                                              color: AppColors.blackWithOpacity(0.5),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(width: 6),
                                        Flexible(
                                          child: Text(
                                            'Premio: ${raffle!.prize!.trim()}',
                                            style: TextStyle(
                                              color: AppColors.text,
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              shadows: [
                                                Shadow(
                                                  offset: const Offset(0, 1),
                                                  blurRadius: 3,
                                                  color: AppColors.blackWithOpacity(0.5),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                  // Mostrar número ganador si existe
                                  if (raffle!.hasWinner) ...[
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: AppColors.awardGold.withValues(alpha: 0.9),
                                        borderRadius: BorderRadius.circular(12),
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppColors.awardGold.withValues(alpha: 0.3),
                                            blurRadius: 8,
                                            spreadRadius: 1,
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.emoji_events,
                                            color: Colors.black87,
                                            size: 18,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            'Ganador: ${raffle!.winningNumber}',
                                            style: const TextStyle(
                                              color: Colors.black87,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            FinancialSummary(
                              raffle: raffle!,
                              counts: state.counts,
                            ),
                            BuyersSummary(
                              buyers: state.buyers,
                              onTap: () => _openBuyersList(raffle!),
                            ),
                            TicketGrid(
                              page: ticketPage,
                              raffle: raffle!,
                              onTap: _openTicketInfoModal,
                              showRandomButton: raffle!.status == 'active',
                              selection: _selection,
                              onPageChanged: (page) {
                                currentPage = page;
                                context
                                    .read<RaffleDetailsBloc>()
                                    .add(LoadTicketPage(page));
                              },
                            ),
                            // Con la barra de selección o el botón rojo de
                            // «Eliminar Rifa» abajo hace falta más aire para
                            // que no tapen la última fila ni la paginación.
                            ListenableBuilder(
                              listenable: _selection,
                              builder: (context, _) => SizedBox(
                                height: _selection.active
                                    ? 220
                                    : (raffle!.status == 'expired' ? 130 : 60),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // AppBar animado que se superpone
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  // En modo selección la barra de arriba pasa a ser «3
                  // seleccionados» con una X para salir.
                  child: ListenableBuilder(
                    listenable: _selection,
                    builder: (context, normalBar) => _selection.active
                        ? _buildSelectionAppBar()
                        : normalBar!,
                    child: ValueListenableBuilder<double>(
                    valueListenable: _scrollOffset,
                    builder: (context, offset, child) {
                      final double opacity = (offset / 150).clamp(0.0, 1.0);
                      final double elevation = opacity * 4;

                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 100),
                        curve: Curves.easeOut,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: opacity),
                          boxShadow: elevation > 0
                              ? [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.2),
                                    blurRadius: elevation,
                                    offset: Offset(0, elevation / 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: SafeArea(
                          child: Container(
                            height: kToolbarHeight,
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.arrow_back),
                                  tooltip: 'Volver',
                                  color: AppColors.text,
                                  onPressed: () => Navigator.of(context).pop(),
                                ),
                                Expanded(
                                  child: AnimatedOpacity(
                                    duration: const Duration(milliseconds: 200),
                                    opacity: opacity > 0.5 ? 1.0 : 0.0,
                                    child: Text(
                                      raffle?.name ?? '',
                                      style: const TextStyle(
                                        color: AppColors.text,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      textAlign: TextAlign.center,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (raffle?.status != 'expired') ...[
                                      IconButton(
                                        icon: const Icon(Icons.share),
                                        tooltip: 'Compartir rifa',
                                        color: AppColors.text,
                                        onPressed: _openShareModal,
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.edit),
                                        tooltip: 'Editar rifa',
                                        color: AppColors.text,
                                        onPressed: () async {
                                          // Los blocs se resuelven antes de
                                          // navegar: al volver del await el
                                          // context puede estar desmontado.
                                          final raffleBloc =
                                              context.read<RaffleBloc>();
                                          final detailsBloc =
                                              context.read<RaffleDetailsBloc>();

                                          await Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  BlocProvider.value(
                                                value: raffleBloc,
                                                child: RaffleEditPage(
                                                    raffle: raffle!),
                                              ),
                                            ),
                                          );

                                          detailsBloc.add(
                                            LoadRaffleDetails(widget.raffleId),
                                          );
                                        },
                                      ),
                                    ],
                                    IconButton(
                                      icon: const Icon(Icons.sync_alt),
                                      tooltip: 'Cambiar estado de la rifa',
                                      color: AppColors.text,
                                      onPressed: () => setState(
                                          () => showStatusModal = true),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  ),
                ),
                if (raffle!.status == 'expired')
                  Positioned(
                    bottom: 24,
                    left: 16,
                    right: 16,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () => setState(() => showDeleteConfirm = true),
                      icon: const Icon(Icons.delete, color: AppColors.text),
                      label: const Text(
                        'Eliminar Rifa',
                        style: TextStyle(color: AppColors.text),
                      ),
                    ),
                  ),
                // Una sola barra fija abajo con lo seleccionado y sus acciones.
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: ListenableBuilder(
                    listenable: _selection,
                    builder: (context, _) => _selection.active
                        ? SelectionBar(
                            raffle: raffle!,
                            tickets: _selection.tickets,
                            onAssign: _assignSelected,
                            onRelease: _releaseSelected,
                            onMarkPaid: _markSelectedPaid,
                            onSendTicket: _sendSelectedTicket,
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
                if (showStatusModal)
                  StatusModal(
                    currentStatus: raffle!.status,
                    onSelect: _handleStatusChange,
                    onClose: () => setState(() => showStatusModal = false),
                  ),
                if (showDeleteConfirm)
                  AlertDialog(
                    backgroundColor: AppColors.backgroundModal,
                    title: const Text(
                      'Eliminar Rifa',
                      style: TextStyle(color: AppColors.text),
                    ),
                    // A diferencia de los sorteos, esto no borra nada de
                    // verdad: manda la rifa a la papelera y se puede restaurar.
                    content: const Text(
                      '¿Seguro que quieres eliminar esta rifa? '
                      'Se moverá a la papelera y podrás restaurarla desde allí.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () =>
                            setState(() => showDeleteConfirm = false),
                        child: const Text(
                          'Cancelar',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: _handleDeleteRaffle,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.error,
                        ),
                        child: const Text(
                          'Eliminar',
                          style: TextStyle(color: AppColors.text),
                        ),
                      ),
                    ],
                  ),
              ],
            );
          }

          if (state is RaffleDetailsError) {
            return Center(
              child: Text(
                'Error: ${state.message}',
                style: const TextStyle(color: AppColors.error),
              ),
            );
          }

          return const Center(
            child: Text(
              'Algo salió mal',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          );
        },
      ),
      ),
    );
  }
}
