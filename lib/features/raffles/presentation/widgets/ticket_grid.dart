import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:raffle/features/raffles/domain/entities/ticket.dart';
import 'package:raffle/features/raffles/domain/entities/raffle.dart';
import 'package:raffle/features/raffles/presentation/bloc/details/raffle_details_bloc.dart';
import 'package:raffle/features/raffles/presentation/bloc/details/raffle_details_event.dart';
import 'package:raffle/features/raffles/presentation/bloc/details/raffle_details_state.dart';
import 'dart:math' as math;
import 'package:raffle/core/pagination/paged.dart';
import 'package:raffle/core/theme/app_colors.dart';
import 'package:raffle/features/raffles/presentation/selection/number_list_parser.dart';
import 'package:raffle/features/raffles/presentation/selection/ticket_selection.dart';
import 'package:raffle/core/l10n/l10n.dart';

class TicketGrid extends StatefulWidget {
  /// Página de boletos que se está mostrando. La trae el bloc con
  /// `LIMIT/OFFSET`: el grid nunca tiene los diez mil boletos en memoria.
  final Paged<Ticket> page;

  final Function(Ticket) onTap;
  final Raffle raffle;
  final bool showRandomButton;
  final Function(int)? onPageChanged;

  /// Modo selección de varios números. Sin él la cuadrícula funciona como
  /// siempre: tocar un número abre su ficha.
  final TicketSelection? selection;

  const TicketGrid({
    super.key,
    required this.page,
    required this.onTap,
    required this.raffle,
    this.showRandomButton = false,
    this.onPageChanged,
    this.selection,
  });

  @override
  State<TicketGrid> createState() => _TicketGridState();
}

class _TicketGridState extends State<TicketGrid> {
  int get itemsPerPage => widget.page.pageSize;
  int get totalPages => widget.page.totalPages;
  int get _page => widget.page.page;
  List<Ticket> get currentPageTickets => widget.page.items;

  /// La paginación la lleva el bloc: aquí solo se avisa de la página pedida.
  void _onPageChanged(int page) {
    if (totalPages == 0) return;
    widget.onPageChanged?.call(page.clamp(0, totalPages - 1));
  }

  String _formatNumber(int number) => _formatNumberFor(widget.raffle, number);

  /// El formato depende de `gameType` y `digitCount`, así que se toma de la
  /// rifa que se está pintando y no de la que llegó por parámetro: durante un
  /// sorteo el widget conserva una copia vieja mientras el bloc ya tiene la
  /// nueva, y comparar contra la vieja dejaba al ganador sin resaltar.
  String _formatNumberFor(Raffle raffle, int number) =>
      raffle.formatTicketNumber(number);

  Color _getTicketColor(String status) {
    switch (status) {
      case 'sold':
        return AppColors.statusSold.withValues(alpha: 0.3);
      case 'reserved':
        return AppColors.statusReserved.withValues(alpha: 0.3);
      case 'available':
        return AppColors.statusAvailable.withValues(alpha: 0.3);
      default:
        return AppColors.textSecondary.withValues(alpha: 0.3);
    }
  }

  Color _getTicketBorderColor(String status) {
    switch (status) {
      case 'sold':
        return AppColors.statusSold;
      case 'reserved':
        return AppColors.statusReserved;
      case 'available':
        return AppColors.statusAvailable;
      default:
        return AppColors.textSecondary;
    }
  }

  Color _getTicketTextColor(String status) {
    switch (status) {
      case 'sold':
        return Colors.white; 
      case 'reserved':
        return Colors.white; 
      case 'available':
        return Colors.white; 
      default:
        return Colors.black;
    }
  }

  /// Sortea un boleto y pide confirmación antes de fijarlo como ganador.
  ///
  /// El sorteo lo hace la base entre todos los boletos disponibles de la rifa,
  /// no entre los de la página cargada.
  Future<void> _selectRandomTicket(BuildContext context, Raffle raffle) async {
    final l10n = context.l10n;
    // El bloc se resuelve **antes** de abrir el diálogo, y el resultado se
    // devuelve por `Navigator.pop`. `showDialog` monta en el Navigator raíz,
    // así que el context del diálogo no desciende del `BlocProvider` de esta
    // ruta: buscarlo desde dentro devolvía otro bloc, sin rifa cargada, que
    // descartaba el evento en silencio.
    final bloc = context.read<RaffleDetailsBloc>();
    final messenger = ScaffoldMessenger.of(context);

    final selectedTicket = await bloc.pickWinningTicket();
    if (!mounted) return;

    if (selectedTicket == null) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.gridNoTicketsToDraw)),
      );
      return;
    }

    if (!context.mounted) return;

    final winningNumber = _formatNumberFor(raffle, selectedTicket.number);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.gridConfirmWinner),
        content: _WinnerSummary(
          intro: l10n.gridConfirmWinnerIntro,
          number: winningNumber,
          ticket: selectedTicket,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.buttonGreenBackground,
              foregroundColor: AppColors.buttonGreenForeground,
              side: const BorderSide(color: AppColors.buttonGreenBorder),
            ),
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    bloc.add(SetWinningNumber(
      raffleId: raffle.id!,
      winningNumber: winningNumber,
    ));
    // TalkBack lee los SnackBar: así quien no ve la copa se entera igual.
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.gridWinningNumberIs(winningNumber))),
    );
  }

  Future<void> _showWinningNumberDialog(
      BuildContext context, Raffle raffle) async {
    final bloc = context.read<RaffleDetailsBloc>();

    // Quién tiene el número: es lo primero que se pregunta al saber el ganador.
    final number = int.tryParse(raffle.winningNumber!);
    final ticket =
        number == null ? null : await bloc.findTicketByNumber(number);
    if (!mounted || !context.mounted) return;

    final reset = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.gridWinningNumber),
        content: _WinnerSummary(
          intro: context.l10n.gridWinningNumberIntro,
          number: raffle.winningNumber!,
          ticket: ticket,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.l10n.close),
          ),
          // Sin condicionar al estado: sortear en la app deja la rifa en
          // `expired`, que es justo el caso en el que hace falta reiniciar.
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text(context.l10n.gridResetDraw),
          ),
        ],
      ),
    );

    if (reset != true) return;

    bloc.add(ResetDraw(raffle.id!));
  }

  Widget _buildPagination() {
    // Con una sola página no hay nada que paginar, y con cero un
    // `DropdownButton` cuyo `value` no está entre sus items dispara una
    // assertion de Flutter.
    if (totalPages <= 1) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final isSmallScreen = constraints.maxWidth < 400;
              final is4Digits = widget.raffle.digitCount >= 4;

              return Column(
                children: [
                  // Indicador de página actual
                  Text(
                    context.l10n.pageOf(_page + 1, totalPages),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Controles de navegación
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (!isSmallScreen)
                        IconButton(
                          onPressed:
                              _page > 0 ? () => _onPageChanged(0) : null,
                          icon: const Icon(Icons.first_page),
                          tooltip: context.l10n.firstPage,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 40,
                            minHeight: 40,
                          ),
                        ),
                      IconButton(
                        onPressed: _page > 0
                            ? () => _onPageChanged(_page - 1)
                            : null,
                        icon: const Icon(Icons.chevron_left),
                        tooltip: context.l10n.previousPage,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 40,
                          minHeight: 40,
                        ),
                      ),
                      // Selector de página con diseño adaptativo
                      Container(
                        constraints: BoxConstraints(
                          maxWidth:
                              is4Digits ? 150 : (isSmallScreen ? 200 : 300),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            value: _page,
                            isDense: true,
                            isExpanded: true,
                            items: List.generate(totalPages, (index) {
                              // Las de lotería arrancan en 00 (000, 0000) y
                              // las de la app en 1: la página 1 de una
                              // lotería es «000-099», no «001-100».
                              final first =
                                  widget.raffle.gameType == 'lottery' ? 0 : 1;
                              final start = first + index * itemsPerPage;
                              final end = first +
                                  math.min<int>((index + 1) * itemsPerPage,
                                      widget.page.total) -
                                  1;
                              return DropdownMenuItem(
                                alignment: Alignment.center,
                                value: index,
                                child: Text(
                                  context.l10n.gridTicketRange(
                                    _formatNumber(start), _formatNumber(end)),
                                  style: TextStyle(
                                    fontSize: is4Digits ? 12 : 14,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              );
                            }),
                            onChanged: (value) {
                              if (value != null) {
                                _onPageChanged(value);
                              }
                            },
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _page < totalPages - 1
                            ? () => _onPageChanged(_page + 1)
                            : null,
                        icon: const Icon(Icons.chevron_right),
                        tooltip: context.l10n.nextPage,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 40,
                          minHeight: 40,
                        ),
                      ),
                      if (!isSmallScreen)
                        IconButton(
                          onPressed: _page < totalPages - 1
                              ? () => _onPageChanged(totalPages - 1)
                              : null,
                          icon: const Icon(Icons.last_page),
                          tooltip: context.l10n.lastPage,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 40,
                            minHeight: 40,
                          ),
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  bool get _selecting => widget.selection?.active ?? false;

  /// Una rifa cerrada o con ganador no admite cambios en bloque: no se puede
  /// vender ni reservar, y liberar varios de una vez después del sorteo es
  /// justo el error que no queremos facilitar.
  bool _canSelect(Raffle raffle) =>
      widget.selection != null && !raffle.isLocked;

  @override
  Widget build(BuildContext context) {
    final selection = widget.selection;
    if (selection == null) return _buildContent(context);
    return ListenableBuilder(
      listenable: selection,
      builder: (context, _) => _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Column(
      children: [
        // Botón de acción (aleatorio o ver ganador). Se oculta mientras se
        // seleccionan números: un toque de más no debe sortear la rifa.
        if (!_selecting)
          Padding(
            padding: const EdgeInsets.only(bottom: 1),
            child: BlocBuilder<RaffleDetailsBloc, RaffleDetailsState>(
              builder: (context, state) {
                if (state is RaffleDetailsLoaded) {
                  final updatedRaffle = state.raffle;
                  return _buildActionButton(updatedRaffle);
                }
                return _buildActionButton(widget.raffle);
              },
            ),
          ),

        // Botones sobre la cuadrícula. «Seleccionar varios» es la entrada que
        // se descubre sin saber que existe mantener presionado, y la natural
        // con TalkBack.
        BlocBuilder<RaffleDetailsBloc, RaffleDetailsState>(
          builder: (context, state) {
            final currentRaffle =
                state is RaffleDetailsLoaded ? state.raffle : widget.raffle;
            return Align(
              alignment: Alignment.centerRight,
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 4,
                children: [
                  if (_canSelect(currentRaffle) && !_selecting)
                    TextButton.icon(
                      onPressed: () => widget.selection!.start(),
                      icon: const Icon(Icons.checklist),
                      label: Text(context.l10n.gridSelectSeveral),
                    ),
                  if (_selecting)
                    TextButton.icon(
                      onPressed: () => _addByNumber(context),
                      icon: const Icon(Icons.playlist_add),
                      label: Text(context.l10n.gridAddByNumber),
                    )
                  else
                    TextButton.icon(
                      onPressed: () => _searchNumber(context),
                      icon: const Icon(Icons.search),
                      label: Text(context.l10n.gridSearchNumber),
                    ),
                ],
              ),
            );
          },
        ),

        // Grid de tickets
        BlocBuilder<RaffleDetailsBloc, RaffleDetailsState>(
          builder: (context, state) {
            final currentRaffle =
                state is RaffleDetailsLoaded ? state.raffle : widget.raffle;

            // Ajustar el número de columnas según la cantidad de dígitos
            final crossAxisCount = currentRaffle.gameType == 'lottery'
                ? (currentRaffle.digitCount >= 4 ? 5 : 10)
                : 10;

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                childAspectRatio: currentRaffle.digitCount >= 4 ? 1.5 : 0.8,
                crossAxisSpacing: 4,
                mainAxisSpacing: 4,
              ),
              itemCount: currentPageTickets.length,
              itemBuilder: (context, index) {
                final ticket = currentPageTickets[index];
                return _buildTicketCell(currentRaffle, ticket);
              },
            );
          },
        ),

        const SizedBox(height: 8),

        // Paginación inferior
        _buildPagination(),

        // Leyenda
        BlocBuilder<RaffleDetailsBloc, RaffleDetailsState>(
          builder: (context, state) {
            final currentRaffle =
                state is RaffleDetailsLoaded ? state.raffle : widget.raffle;

            return Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildLegendItem(context.l10n.statusAvailable, AppColors.statusAvailable),
                  const SizedBox(width: 16),
                  _buildLegendItem(
                      context.l10n.statusReserved, AppColors.statusReserved, Icons.bookmark),
                  const SizedBox(width: 16),
                  _buildLegendItem(context.l10n.statusSold, AppColors.statusSold, Icons.check),
                  if (currentRaffle.hasWinner) ...[
                    const SizedBox(width: 16),
                    _buildLegendItem(
                        context.l10n.gridWinner, AppColors.awardGold, Icons.emoji_events),
                  ],
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildActionButton([Raffle? currentRaffle]) {
    final raffle = currentRaffle ?? widget.raffle;

    if (raffle.hasWinner) {
      return ElevatedButton.icon(
        onPressed: () => _showWinningNumberDialog(context, raffle),
        icon: const Icon(Icons.emoji_events),
        label: Text(context.l10n.gridViewWinner),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.buttonGreenBackground,
          foregroundColor: AppColors.buttonGreenForeground,
          side: const BorderSide(color: AppColors.buttonGreenBorder),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
      );
    }

    if (widget.showRandomButton && raffle.gameType == 'app') {
      return ElevatedButton.icon(
        onPressed: () => _selectRandomTicket(context, raffle),
        icon: const Icon(Icons.shuffle),
        label: Text(context.l10n.gridDrawWinner),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
      );
    }

    // En las rifas de lotería gana el número que sale en la lotería: no se
    // sortea, se anota el resultado.
    if (widget.showRandomButton && raffle.gameType == 'lottery') {
      return ElevatedButton.icon(
        onPressed: () => _registerLotteryWinner(context, raffle),
        icon: const Icon(Icons.emoji_events_outlined),
        label: Text(context.l10n.gridRegisterWinner),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  /// Anota el número que salió en la lotería como ganador de la rifa.
  ///
  /// Antes no había dónde hacerlo: el botón de ganador solo existía en las
  /// rifas que se juegan en la app y las de lotería se quedaban sin ganador.
  Future<void> _registerLotteryWinner(
      BuildContext context, Raffle raffle) async {
    final l10n = context.l10n;
    final bloc = context.read<RaffleDetailsBloc>();
    final messenger = ScaffoldMessenger.of(context);

    final input = await showDialog<String>(
      context: context,
      builder: (_) => _NumberInputDialog(
        title: l10n.gridLotteryWinner,
        actionLabel: l10n.gridContinue,
        hintText: l10n.gridExample('7'.padLeft(raffle.digitCount, '0')),
        maxLength: raffle.digitCount,
      ),
    );
    final text = input?.trim() ?? '';
    if (text.isEmpty) return;

    final number = int.tryParse(text);
    if (number == null || number < 0 || text.length > raffle.digitCount) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.gridDigitsError(raffle.digitCount)),
        ),
      );
      return;
    }

    final winningNumber = raffle.formatTicketNumber(number);
    final ticket = await bloc.findTicketByNumber(number);
    if (!mounted || !context.mounted) return;
    if (ticket == null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.gridNotInRaffle(winningNumber)),
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.gridConfirmWinner),
        content: _WinnerSummary(
          intro: l10n.gridConfirmLotteryIntro,
          number: winningNumber,
          ticket: ticket,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.buttonGreenBackground,
              foregroundColor: AppColors.buttonGreenForeground,
              side: const BorderSide(color: AppColors.buttonGreenBorder),
            ),
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    bloc.add(SetWinningNumber(
      raffleId: raffle.id!,
      winningNumber: winningNumber,
    ));
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.gridWinningNumberIs(winningNumber))),
    );
  }

  /// Una celda de la cuadrícula.
  ///
  /// TalkBack leía solo "05": el estado se distinguía únicamente por el color.
  /// Ahora la celda anuncia número, estado y comprador, y lleva además una
  /// marca para quien no distingue bien los colores.
  Widget _buildTicketCell(Raffle currentRaffle, Ticket ticket) {
    final number = _formatNumberFor(currentRaffle, ticket.number);
    final isWinner = currentRaffle.winningNumber == number;
    final is4Digits = currentRaffle.digitCount >= 4;
    final marker = _statusMarker(ticket.status, isWinner);
    final selecting = _selecting;
    final isSelected = selecting && widget.selection!.contains(ticket.number);

    // En modo selección tocar marca o desmarca; fuera de él abre la ficha.
    // Mantener presionado entra en el modo con ese número ya marcado. El modo
    // se mira al tocar y no al construir la celda, por si cambió entre medio.
    void onTap() =>
        _selecting ? widget.selection!.toggle(ticket) : widget.onTap(ticket);
    final VoidCallback? onLongPress = !_canSelect(currentRaffle)
        ? null
        : () => _selecting
            ? widget.selection!.toggle(ticket)
            : widget.selection!.start([ticket]);

    final label = _ticketSemanticsLabel(number, ticket, isWinner);

    return Semantics(
      button: true,
      // Solo en modo selección: fuera de él el número no es seleccionable y
      // TalkBack no debe decir «no seleccionado» en cada celda.
      selected: selecting ? isSelected : null,
      label: isSelected ? context.l10n.gridSelectedSemantics(label) : label,
      excludeSemantics: true,
      onTap: onTap,
      onLongPress: onLongPress,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Container(
          decoration: BoxDecoration(
            color: isWinner
                ? Colors.amber.shade200
                : _getTicketColor(ticket.status),
            borderRadius: BorderRadius.circular(8),
            // Seleccionado: borde blanco y grueso, además de la marca ✓ de la
            // esquina; el color solo no basta para quien no lo distingue.
            border: Border.all(
              color: isSelected
                  ? AppColors.text
                  : isWinner
                      ? Colors.amber.shade700
                      : _getTicketBorderColor(ticket.status),
              width: isSelected ? 3 : (isWinner ? 2 : 1),
            ),
            boxShadow: isWinner
                ? [
                    BoxShadow(
                      color: Colors.amber.shade200.withValues(alpha: 0.5),
                      blurRadius: 4,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: is4Digits ? 8 : 4,
                        ),
                        child: Text(
                          number,
                          style: TextStyle(
                            fontSize:
                                _getTicketFontSize(currentRaffle.digitCount),
                            fontWeight:
                                isWinner || ticket.status != 'available'
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                            color: isWinner
                                ? Colors.black87 // Contraste con el dorado del ganador
                                : _getTicketTextColor(ticket.status),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (marker != null)
                Positioned(
                  top: 2,
                  right: 2,
                  child: Icon(
                    marker,
                    size: 11,
                    color: isWinner
                        ? Colors.black87
                        : _getTicketBorderColor(ticket.status),
                  ),
                ),
              // En modo selección cada celda lleva un círculo: vacío si no está
              // elegida y con ✓ si lo está, como en la galería del teléfono.
              if (selecting)
                Positioned(
                  top: 1,
                  left: 1,
                  child: Icon(
                    isSelected
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    size: 12,
                    color: AppColors.text,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Lo que lee TalkBack en cada número.
  String _ticketSemanticsLabel(String number, Ticket ticket, bool isWinner) {
    final buyer = (ticket.buyerName ?? '').trim();
    final status = switch (ticket.status) {
      'sold' => buyer.isEmpty
          ? context.l10n.gridSoldSemantics
          : context.l10n.gridSoldToSemantics(buyer),
      'reserved' => buyer.isEmpty
          ? context.l10n.gridReservedSemantics
          : context.l10n.gridReservedForSemantics(buyer),
      'available' => context.l10n.gridAvailableSemantics,
      _ => ticket.status,
    };
    return isWinner
        ? context.l10n.gridNumberWinnerSemantics(number, status)
        : context.l10n.gridNumberSemantics(number, status);
  }

  /// Marca de estado que acompaña al color: ✓ vendido, marcador reservado,
  /// copa ganador. Los disponibles van sin marca.
  IconData? _statusMarker(String status, bool isWinner) {
    if (isWinner) return Icons.emoji_events;
    switch (status) {
      case 'sold':
        return Icons.check;
      case 'reserved':
        return Icons.bookmark;
      default:
        return null;
    }
  }

  /// Abre un número escribiéndolo: con TalkBack, llegar al 0745 deslizando
  /// celda por celda no es práctico.
  Future<void> _searchNumber(BuildContext context) async {
    final l10n = context.l10n;
    final bloc = context.read<RaffleDetailsBloc>();
    final messenger = ScaffoldMessenger.of(context);
    final state = bloc.state;
    final raffle = state is RaffleDetailsLoaded ? state.raffle : widget.raffle;

    final input = await showDialog<String>(
      context: context,
      builder: (_) => _NumberInputDialog(
        title: l10n.gridSearchNumber,
        actionLabel: l10n.gridOpen,
        hintText: l10n.gridExample('07'),
      ),
    );
    final text = input?.trim() ?? '';
    if (text.isEmpty) return;

    final number = int.tryParse(text);
    if (number == null) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.gridNotANumber(text))),
      );
      return;
    }

    final ticket = await bloc.findTicketByNumber(number);
    if (!mounted) return;
    if (ticket == null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            l10n.gridNotInRaffle(raffle.formatTicketNumber(number)),
          ),
        ),
      );
      return;
    }
    widget.onTap(ticket);
  }

  /// «Agregar por número» en modo selección: escribir `5, 12, 40-45` y que
  /// queden seleccionados, estén en la página que estén.
  ///
  /// En una lotería de cuatro cifras son cien páginas; buscar el 0745
  /// recorriendo la cuadrícula no es práctico, y con TalkBack menos.
  Future<void> _addByNumber(BuildContext context) async {
    final l10n = context.l10n;
    final selection = widget.selection;
    if (selection == null) return;
    final bloc = context.read<RaffleDetailsBloc>();
    final messenger = ScaffoldMessenger.of(context);
    final state = bloc.state;
    final raffle = state is RaffleDetailsLoaded ? state.raffle : widget.raffle;

    final input = await showDialog<String>(
      context: context,
      builder: (_) => _NumberInputDialog(
        title: l10n.gridAddByNumber,
        actionLabel: l10n.add,
        labelText: l10n.numbers,
        hintText: l10n.gridAddHint,
        helperText: l10n.gridAddHelper,
        // Teclado de texto: el numérico de muchos teléfonos no trae coma ni
        // guion, y sin ellos no se puede escribir una lista.
        keyboardType: TextInputType.text,
      ),
    );
    final text = input?.trim() ?? '';
    if (text.isEmpty) return;

    final range = ticketNumberRange(raffle);
    final parsed = parseNumberList(text, min: range.min, max: range.max);
    final format = raffle.formatTicketNumber;

    if (parsed.tooMany) {
      messenger.showSnackBar(SnackBar(
        content: Text(
          l10n.gridAddTooMany(maxNumbersPerEntry),
        ),
      ));
      return;
    }

    final found = await bloc.findTicketsByNumbers(parsed.numbers);
    if (!mounted) return;

    // El rango de la rifa ya filtró casi todo; lo que aun así no está en la
    // base también se avisa, en vez de desaparecer en silencio.
    final foundNumbers = found.map((t) => t.number).toSet();
    final missing = [
      ...parsed.outOfRange,
      for (final n in parsed.numbers)
        if (!foundNumbers.contains(n)) NumberRange(n, n),
    ]..sort((a, b) => a.start.compareTo(b.start));

    if (found.isNotEmpty) selection.addAll(found);

    final invalid = parsed.invalid;
    final lines = [
      if (found.isNotEmpty)
        describeAddedNumbers(l10n, found.map((t) => t.number).toList(), format),
      if (missing.isNotEmpty) describeOutOfRange(l10n, missing, format),
      if (invalid.length == 1)
        l10n.gridNotANumber(invalid.first)
      else if (invalid.length > 1)
        l10n.gridNotNumbers(
            invalid.map(l10n.gridQuoted).join(', ')),
    ];
    if (lines.isEmpty) return;
    // TalkBack lee el aviso: quien no ve la barra sabe qué entró y qué no.
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(lines.join('\n'))));
  }

  Widget _buildLegendItem(String text, Color color, [IconData? marker]) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: marker == null
              ? null
              : Icon(marker, size: 12, color: Colors.black87),
        ),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  double _getTicketFontSize(int digitCount) {
    switch (digitCount) {
      case 4:
        return 20;
      case 3:
        return 16;
      default:
        return 14;
    }
  }
}

/// Pide un número: para buscarlo, para anotar el ganador de la lotería o,
/// en modo selección, una lista de números y rangos.
class _NumberInputDialog extends StatefulWidget {
  final String title;
  final String actionLabel;
  final String? hintText;
  final int? maxLength;
  final String? labelText;
  final String? helperText;
  final TextInputType keyboardType;

  const _NumberInputDialog({
    required this.title,
    required this.actionLabel,
    this.hintText,
    this.maxLength,
    this.labelText,
    this.helperText,
    this.keyboardType = TextInputType.number,
  });

  @override
  State<_NumberInputDialog> createState() => _NumberInputDialogState();
}

class _NumberInputDialogState extends State<_NumberInputDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => Navigator.pop(context, _controller.text);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      scrollable: true,
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: widget.keyboardType,
        textInputAction: TextInputAction.done,
        maxLength: widget.maxLength,
        decoration: InputDecoration(
          labelText: widget.labelText ?? context.l10n.number,
          hintText: widget.hintText,
          helperText: widget.helperText,
          helperMaxLines: 2,
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.cancel),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: Text(widget.actionLabel),
        ),
      ],
    );
  }
}

/// El número ganador y a nombre de quién está.
class _WinnerSummary extends StatelessWidget {
  final String intro;
  final String number;
  final Ticket? ticket;

  const _WinnerSummary({
    required this.intro,
    required this.number,
    this.ticket,
  });

  @override
  Widget build(BuildContext context) {
    final buyer = (ticket?.buyerName ?? '').trim();
    final contact = (ticket?.buyerContact ?? '').trim();
    final String holder;
    switch (ticket?.status) {
      case 'sold':
        holder = buyer.isEmpty
            ? context.l10n.gridHolderSold
            : context.l10n.gridHolderSoldTo(buyer);
        break;
      case 'reserved':
        holder = buyer.isEmpty
            ? context.l10n.gridHolderReserved
            : context.l10n.gridHolderReservedFor(buyer);
        break;
      default:
        holder = context.l10n.gridHolderNone;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(intro, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        Text(
          number,
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          holder,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        if (contact.isNotEmpty && ticket?.status != 'available')
          Text(
            contact,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
      ],
    );
  }
}
