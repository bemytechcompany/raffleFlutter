import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:raffle/core/share/share_origin.dart';
import 'package:raffle/core/theme/app_colors.dart';
import 'package:raffle/features/raffles/domain/entities/raffle.dart';
import 'package:raffle/features/raffles/domain/entities/ticket.dart';
import 'package:raffle/features/raffles/presentation/export/ticket_export.dart';
import 'package:share_plus/share_plus.dart';
import 'package:raffle/core/l10n/l10n.dart';

class BuyersListPage extends StatefulWidget {
  final Raffle raffle;

  /// Boletos con comprador: los vendidos y los reservados.
  final List<Ticket> tickets;

  /// Trae todos los boletos de la rifa, de los que se muestran los disponibles.
  ///
  /// Se pide solo al elegir el filtro «Disponibles»: en una lotería de cuatro
  /// cifras son diez mil boletos y casi nunca hacen falta.
  final Future<List<Ticket>> Function() loadAllTickets;

  const BuyersListPage({
    super.key,
    required this.raffle,
    required this.tickets,
    required this.loadAllTickets,
  });

  @override
  State<BuyersListPage> createState() => _BuyersListPageState();
}

enum _ExportFormat { pdf, excel, csv }

class _BuyersListPageState extends State<BuyersListPage> {
  String _searchQuery = '';
  String _statusFilter = 'all'; // 'all' | 'sold' | 'reserved' | 'available'
  String _searchFilter = 'all'; // 'all', 'number', 'name', 'contact'
  List<Ticket> _filteredTickets = [];
  List<Ticket> _paginatedTickets = [];
  List<Ticket>? _availableTickets;
  bool _loadingAvailable = false;
  int _currentPage = 1;
  final int _itemsPerPage = 100;

  bool get _showingAvailable => _statusFilter == 'available';

  static bool _hasBuyer(Ticket ticket) =>
      (ticket.buyerName ?? '').trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _filterTickets();
  }

  List<Ticket> get _sourceTickets => _showingAvailable
      ? (_availableTickets ?? const [])
      : widget.tickets.where(_hasBuyer).toList();

  void _filterTickets() {
    final query = _searchQuery.trim().toLowerCase();

    _filteredTickets = _sourceTickets.where((ticket) {
      final matchesStatus = _showingAvailable ||
          _statusFilter == 'all' ||
          ticket.status == _statusFilter;
      if (!matchesStatus) return false;
      if (query.isEmpty) return true;

      final number = widget.raffle.formatTicketNumber(ticket.number);
      final name = (ticket.buyerName ?? '').toLowerCase();
      final contact = (ticket.buyerContact ?? '').toLowerCase();
      switch (_searchFilter) {
        case 'number':
          return number.contains(query);
        case 'name':
          return name.contains(query);
        case 'contact':
          return contact.contains(query);
        default:
          return number.contains(query) ||
              name.contains(query) ||
              contact.contains(query);
      }
    }).toList();

    // Reset to first page when filtering changes
    _currentPage = 1;
    _updatePaginatedTickets();
  }

  Future<void> _onStatusChanged(String status) async {
    setState(() {
      _statusFilter = status;
      _filterTickets();
    });
    if (status != 'available' || _availableTickets != null || _loadingAvailable) {
      return;
    }

    setState(() => _loadingAvailable = true);
    try {
      final all = await widget.loadAllTickets();
      if (!mounted) return;
      setState(() {
        _availableTickets = all.where((t) => t.status == 'available').toList()
          ..sort((a, b) => a.number.compareTo(b.number));
        _loadingAvailable = false;
        _filterTickets();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingAvailable = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.buyersLoadAvailableError('$e'))),
      );
    }
  }

  void _updatePaginatedTickets() {
    final startIndex = (_currentPage - 1) * _itemsPerPage;
    final endIndex = startIndex + _itemsPerPage;

    _paginatedTickets = _filteredTickets.sublist(
      startIndex.clamp(0, _filteredTickets.length),
      endIndex > _filteredTickets.length ? _filteredTickets.length : endIndex,
    );
  }

  int get _totalPages => (_filteredTickets.length / _itemsPerPage).ceil();

  void _goToPage(int page) {
    setState(() {
      _currentPage = page;
      _updatePaginatedTickets();
    });
  }

  Widget _buildPagination() {
    final itemLabel = _showingAvailable ? context.l10n.numbers : context.l10n.buyers;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final isSmallScreen = constraints.maxWidth < 400;

              return Column(
                children: [
                  // Indicador de página actual
                  Text(
                    context.l10n.pageOf(_currentPage, _totalPages),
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
                              _currentPage > 1 ? () => _goToPage(1) : null,
                          icon: const Icon(Icons.first_page),
                          tooltip: context.l10n.firstPage,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 40,
                            minHeight: 40,
                          ),
                        ),
                      IconButton(
                        onPressed: _currentPage > 1
                            ? () => _goToPage(_currentPage - 1)
                            : null,
                        icon: const Icon(Icons.chevron_left),
                        tooltip: context.l10n.previousPage,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 40,
                          minHeight: 40,
                        ),
                      ),
                      // Selector de página
                      Container(
                        constraints: BoxConstraints(
                          maxWidth: isSmallScreen ? 200 : 300,
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            value: _currentPage - 1,
                            isDense: true,
                            isExpanded: true,
                            items: List.generate(_totalPages, (index) {
                              final start = index * _itemsPerPage + 1;
                              final end = (index + 1) * _itemsPerPage >
                                      _filteredTickets.length
                                  ? _filteredTickets.length
                                  : (index + 1) * _itemsPerPage;
                              return DropdownMenuItem(
                                value: index,
                                child: Text(
                                  '$itemLabel $start-$end',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              );
                            }),
                            onChanged: (value) {
                              if (value != null) {
                                _goToPage(value + 1);
                              }
                            },
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _currentPage < _totalPages
                            ? () => _goToPage(_currentPage + 1)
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
                          onPressed: _currentPage < _totalPages
                              ? () => _goToPage(_totalPages)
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

  String _getSearchHint() {
    switch (_searchFilter) {
      case 'number':
        return context.l10n.buyersSearchNumber;
      case 'name':
        return context.l10n.buyersSearchName;
      case 'contact':
        return context.l10n.buyersSearchContact;
      default:
        return context.l10n.buyersSearchAny;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'sold':
        return AppColors.statusSold;
      case 'reserved':
        return AppColors.statusReserved;
      default:
        return AppColors.statusAvailable;
    }
  }

  Future<String> _getExportPath(
      AppLocalizations l10n, String extension, DateTime now) async {
    final prefix = _showingAvailable ? l10n.exportFileAvailable : l10n.exportFileBuyers;
    final timestamp = DateFormat('dd-MM-yyyy_HH-mm').format(now);
    final fileName = '${prefix}_${widget.raffle.name}_$timestamp.$extension'
        .replaceAll(RegExp(r'[<>:"/\\|?*]'), '_');

    if (Platform.isIOS) {
      final directory = await getApplicationDocumentsDirectory();
      return '${directory.path}/$fileName';
    } else {
      final directory = await getTemporaryDirectory();
      return '${directory.path}/$fileName';
    }
  }

  /// Exporta exactamente lo que se ve: el filtro de estado y la búsqueda.
  Future<void> _export(_ExportFormat format) async {
    final l10n = context.l10n;
    final label = format == _ExportFormat.pdf
        ? 'PDF'
        : format == _ExportFormat.excel
            ? 'Excel'
            : 'CSV';
    final messenger = ScaffoldMessenger.of(context);
    // Antes del primer await: en iPad la hoja de compartir lo necesita.
    final shareOrigin = shareOriginOf(context);

    if (_loadingAvailable) return;
    if (_filteredTickets.isEmpty) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.exportNothing)),
      );
      return;
    }

    try {
      final now = DateTime.now();
      final onlyAvailable = _showingAvailable;
      final table = TicketExportTable.fromTickets(
        l10n,
        widget.raffle,
        _filteredTickets,
        onlyAvailable: onlyAvailable,
      );

      final Uint8List bytes;
      final String extension;
      final String mimeType;
      if (format == _ExportFormat.pdf) {
        bytes = await buildTicketsPdf(
          l10n: l10n,
          raffle: widget.raffle,
          tickets: _filteredTickets,
          onlyAvailable: onlyAvailable,
          now: now,
        );
        extension = 'pdf';
        mimeType = 'application/pdf';
      } else if (format == _ExportFormat.excel) {
        bytes = buildTicketsExcel(
          table,
          sheetName:
              onlyAvailable ? l10n.statusAvailablePlural : l10n.buyers,
        );
        extension = 'xlsx';
        mimeType =
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
      } else {
        bytes = encodeCsvFile(table.toCsv());
        extension = 'csv';
        mimeType = 'text/csv';
      }

      final file = File(await _getExportPath(l10n, extension, now));
      await file.writeAsBytes(bytes);
      final title = onlyAvailable ? l10n.availableNumbers : l10n.buyersListTitle;
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: mimeType)],
          subject: '$title - ${widget.raffle.name}',
          sharePositionOrigin: shareOrigin,
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.exportFormatError(label, '$e'))),
      );
    }
  }

  Widget _buildTicketTile(Ticket ticket) {
    final hasBuyer = _hasBuyer(ticket);
    final contact = ticket.buyerContact ?? '';
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: hasBuyer ? AppColors.primary : AppColors.statusAvailable,
        foregroundColor: AppColors.textBlack,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              widget.raffle.formatTicketNumber(ticket.number),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                // Negro: en blanco sobre el verde o el gris no se leía.
                color: AppColors.textBlack,
              ),
            ),
          ),
        ),
      ),
      title: Text(
        hasBuyer ? ticket.buyerName! : context.l10n.buyersNoBuyer,
        style: TextStyle(
          color: hasBuyer ? AppColors.text : AppColors.textSecondary,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: hasBuyer && contact.isNotEmpty
          ? Text(contact, style: const TextStyle(color: AppColors.textSecondary))
          : null,
      trailing: Chip(
        label: Text(
          ticketStatusLabel(context.l10n, ticket.status),
          style: const TextStyle(
            // Negro: el blanco sobre estos colores quedaba por debajo de 3:1.
            color: AppColors.textBlack,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: _statusColor(ticket.status),
      ),
    );
  }

  Widget _buildList() {
    if (_loadingAvailable) {
      return Center(
        child: CircularProgressIndicator(
          semanticsLabel: context.l10n.buyersLoadingAvailable,
        ),
      );
    }
    if (_filteredTickets.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _searchQuery.trim().isNotEmpty
                ? context.l10n.buyersNoResults
                : _showingAvailable
                    ? context.l10n.buyersNoAvailable
                    : context.l10n.buyersNoneWithFilter,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }
    return ListView.builder(
      itemCount: _paginatedTickets.length,
      itemBuilder: (context, index) => _buildTicketTile(_paginatedTickets[index]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundCard,
        foregroundColor: AppColors.text,
        title: Text(context.l10n.buyersListTitle),
        actions: [
          PopupMenuButton<_ExportFormat>(
            // Sin tooltip, TalkBack lo anunciaba como «Mostrar menú».
            tooltip: context.l10n.exportList,
            icon: const Icon(Icons.file_download),
            onSelected: _export,
            itemBuilder: (context) => [
              PopupMenuItem(
                value: _ExportFormat.pdf,
                child: Text(context.l10n.exportAs('PDF')),
              ),
              PopupMenuItem(
                value: _ExportFormat.excel,
                child: Text(context.l10n.exportAs('Excel')),
              ),
              PopupMenuItem(
                value: _ExportFormat.csv,
                child: Text(context.l10n.exportAs('CSV')),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        style: const TextStyle(color: AppColors.text),
                        decoration: InputDecoration(
                          hintText: _getSearchHint(),
                          hintStyle: const TextStyle(color: AppColors.textHint),
                          prefixIcon: const Icon(Icons.search, color: AppColors.text),
                          border: const OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.border),
                          ),
                          enabledBorder: const OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.border),
                          ),
                          focusedBorder: const OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.primary),
                          ),
                          filled: true,
                          fillColor: AppColors.backgroundInput,
                        ),
                        onChanged: (value) {
                          setState(() {
                            _searchQuery = value;
                            _filterTickets();
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 1,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.primary),
                          ),
                          filled: true,
                          fillColor: AppColors.backgroundInput,
                          contentPadding:
                              EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _searchFilter,
                            isExpanded: true,
                            style: const TextStyle(color: AppColors.text),
                            dropdownColor: AppColors.backgroundModal,
                            onChanged: (String? newValue) {
                              setState(() {
                                _searchFilter = newValue!;
                                _filterTickets();
                              });
                            },
                            items: [
                              DropdownMenuItem(
                                value: 'all',
                                child: Text(context.l10n.buyersFilterAny, style: TextStyle(color: AppColors.text)),
                              ),
                              DropdownMenuItem(
                                value: 'number',
                                child: Text(context.l10n.number, style: TextStyle(color: AppColors.text)),
                              ),
                              DropdownMenuItem(
                                value: 'name',
                                child: Text(context.l10n.name, style: TextStyle(color: AppColors.text)),
                              ),
                              DropdownMenuItem(
                                value: 'contact',
                                child: Text(context.l10n.contact, style: TextStyle(color: AppColors.text)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Con cuatro opciones y letra grande no siempre cabe a lo
                // ancho: se desplaza en vez de desbordarse.
                LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minWidth: constraints.maxWidth),
                      child: Center(
                        child: SegmentedButton<String>(
                          showSelectedIcon: false,
                          style: SegmentedButton.styleFrom(
                            backgroundColor: AppColors.backgroundCard,
                            foregroundColor: AppColors.text,
                            selectedBackgroundColor: AppColors.primary,
                            // Negro: el blanco sobre este verde quedaba en 1,4:1.
                            selectedForegroundColor: AppColors.buttonGreenForeground,
                            side: const BorderSide(color: AppColors.border),
                          ),
                          segments: [
                            ButtonSegment(
                              value: 'all',
                              label: Text(context.l10n.buyersFilterAll),
                            ),
                            ButtonSegment(
                              value: 'sold',
                              label: Text(context.l10n.statusSoldPlural),
                            ),
                            ButtonSegment(
                              value: 'reserved',
                              label: Text(context.l10n.statusReservedPlural),
                            ),
                            ButtonSegment(
                              value: 'available',
                              label: Text(context.l10n.statusAvailablePlural),
                            ),
                          ],
                          selected: {_statusFilter},
                          onSelectionChanged: (Set<String> newSelection) {
                            _onStatusChanged(newSelection.first);
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Controles de paginación
          if (!_loadingAvailable && _filteredTickets.isNotEmpty && _totalPages > 1)
            _buildPagination(),
          Expanded(child: _buildList()),
        ],
      ),
    );
  }
}
