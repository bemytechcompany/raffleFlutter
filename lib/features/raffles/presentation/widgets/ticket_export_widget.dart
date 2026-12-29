import 'dart:ui' as ui;
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:raffle/core/money/money.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/foundation.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:intl/intl.dart';
import 'package:gal/gal.dart';
import 'package:raffle/core/l10n/l10n.dart';

import '../../../../core/share/share_origin.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/ticket.dart';
import '../../domain/entities/raffle.dart';
import '../share/buyer_tickets_message.dart';

class TicketExportWidget extends StatefulWidget {
  /// Los números del boleto. Con uno solo se dibuja el boleto de siempre.
  final List<Ticket> tickets;
  final Raffle raffle;

  TicketExportWidget({
    super.key,
    required Ticket ticket,
    required this.raffle,
  }) : tickets = [ticket];

  /// Un solo boleto con todos los números de un comprador.
  ///
  /// Quien compra cinco números recibía cinco imágenes; así recibe una, con
  /// el estado de cada número y cuánto lleva pagado y cuánto debe.
  const TicketExportWidget.forBuyer({
    super.key,
    required this.tickets,
    required this.raffle,
  });

  @override
  State<TicketExportWidget> createState() => _TicketExportWidgetState();
}

class _TicketExportWidgetState extends State<TicketExportWidget> {
  final GlobalKey repaintKey = GlobalKey();
  bool isProcessing = false;

  Future<void> _exportTicket({required bool share}) async {
    if (isProcessing) return; // Prevenir múltiples ejecuciones
    // Antes del primer await: en iPad la hoja de compartir lo necesita.
    final shareOrigin = shareOriginOf(context);
    final l10n = context.l10n;
    setState(() => isProcessing = true);

    try {
      // Esperar a que se pinte el frame para capturar el ticket tal como se ve.
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;

      final renderObject = repaintKey.currentContext?.findRenderObject();
      if (renderObject is! RenderRepaintBoundary) {
        _showMessage((l10n) => l10n.ticketCaptureError);
        return;
      }
      final image = await renderObject.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (byteData == null) {
        _showMessage((l10n) => l10n.ticketImageError);
        return;
      }
      final pngBytes = byteData.buffer.asUint8List();

      if (share) {
        final tempDir = await getTemporaryDirectory();
        final file = File('${tempDir.path}/ticket.png');
        await file.writeAsBytes(pngBytes, flush: true);

        try {
          if (kDebugMode) {
            print('📱 TicketExport - Iniciando compartir en ${Platform.isIOS ? 'iOS' : 'Android'}');
          }
          
          // Timeout de seguridad para iOS
          if (Platform.isIOS) {
            await Future.any([
              SharePlus.instance.share(ShareParams(
                  files: [XFile(file.path)],
                  text: l10n.ticketThanks,
                  sharePositionOrigin: shareOrigin)),
              Future.delayed(const Duration(seconds: 10)), // Timeout de 10 segundos
            ]);
          } else {
            await SharePlus.instance.share(ShareParams(
                  files: [XFile(file.path)],
                  text: l10n.ticketThanks,
                  sharePositionOrigin: shareOrigin));
          }
          
          if (kDebugMode) {
            print('📱 TicketExport - Compartir completado');
          }
        } catch (e) {
          if (kDebugMode) {
            print('📱 TicketExport - Error al compartir: $e');
          }
        }
      } else {
        var hasAccess = await Gal.hasAccess(toAlbum: true);
        if (!hasAccess) {
          hasAccess = await Gal.requestAccess(toAlbum: true);
        }

        if (hasAccess) {
          final stamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
          await Gal.putImageBytes(
            pngBytes,
            album: 'RaffleTickets',
            name: _isMultiple
                ? '${l10n.ticketFileName}_${widget.tickets.length}_'
                    '${l10n.ticketFileNumbers}_$stamp'
                : '${l10n.ticketFileName}_${widget.tickets.first.number}_$stamp',
          );
          _showMessage((l10n) => l10n.imageSavedToGallery);
        } else {
          _showMessage((l10n) => l10n.galleryPermissionDenied);
        }
      }
    } catch (e) {
      _showMessage((l10n) => l10n.errorExporting('$e'));
    } finally {
      // Resetear el estado siempre, sin importar la plataforma ni la rama
      if (mounted) {
        setState(() => isProcessing = false);
      }
    }
  }

  /// Recibe una función y no el texto porque casi siempre se llama después de
  /// un `await`: el idioma se lee aquí, ya comprobado que sigue montado.
  void _showMessage(String Function(AppLocalizations l10n) message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message(context.l10n))),
    );
  }

  bool get _isMultiple => widget.tickets.length > 1;

  /// El boleto como texto: más liviano que la imagen y TalkBack lo lee.
  Future<void> _shareAsText() async {
    final shareOrigin = shareOriginOf(context);
    try {
      await SharePlus.instance.share(ShareParams(
        text: buildBuyerTicketsMessage(
            context.l10n, widget.raffle, widget.tickets),
        sharePositionOrigin: shareOrigin,
      ));
    } catch (e) {
      _showMessage((l10n) => l10n.ticketShareTextError('$e'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final ticket = widget.tickets.first;
    final raffle = widget.raffle;

    return Column(
      children: [
        RepaintBoundary(
          key: repaintKey,
          child: _isMultiple
              ? _buildBuyerCard()
              : Container(
            padding: const EdgeInsets.all(24),
            margin: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF111111),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Text(
                    context.l10n.ticketHeader,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Divider(color: Colors.white24, height: 16),
                _prizeBanner(raffle),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Columna izquierda
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ticket.buyerName ?? '—',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            raffle.gameType == 'lottery'
                                ? context.l10n.lotteryIs(raffle.lotteryNumber)
                                : raffle.name,
                            style: const TextStyle(color: Colors.white54),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            // Con los ceros de la lotería: «#07», como sale
                            // en el sorteo.
                            '#${raffle.formatTicketNumber(ticket.number)} ',
                            style: const TextStyle(
                              color: Colors.tealAccent,
                              fontSize: 42,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 6, horizontal: 12),
                            decoration: BoxDecoration(
                              color: _statusColor(ticket.status),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _translateStatus(ticket.status),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            context.l10n.drawDateIs(context.l10n.formatDate(raffle.date)),
                            style: const TextStyle(color: Colors.white54),
                          ),
                          Text(
                            // El de su venta, no el actual de la rifa.
                            context.l10n.priceIs(Money.format(raffle.priceOf(ticket))),
                            style: const TextStyle(color: Colors.white54),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 24),
                    // Columna derecha
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.ticketBuyerInfo,
                            style: TextStyle(
                              color: Colors.white70,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(context.l10n.ticketNameIs(ticket.buyerName ?? '—'),
                              style: const TextStyle(color: Colors.white)),
                          Text(context.l10n.ticketContactIs(ticket.buyerContact ?? '—'),
                              style: const TextStyle(color: Colors.white)),
                          const SizedBox(height: 16),
                          Center(
                            child: QrImageView(
                              data:
                                  context.l10n.ticketQr(
                                ticket.number,
                                _translateStatus(ticket.status),
                                ticket.buyerName ?? '—',
                                ticket.buyerContact ?? '—',
                              ),
                              version: QrVersions.auto,
                              size: 100,
                              backgroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    context.l10n.ticketThanksUpper,
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (!isProcessing)
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _exportTicket(share: true),
                  icon: const Icon(Icons.share),
                  label: const Text('WhatsApp'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonGreenBackground,
                    foregroundColor: AppColors.buttonGreenForeground,
                    side: const BorderSide(color: AppColors.buttonGreenBorder),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _exportTicket(share: false),
                  icon: const Icon(Icons.download),
                  label: Text(context.l10n.download),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonGreenBackground,
                    foregroundColor: AppColors.buttonGreenForeground,
                    side: const BorderSide(color: AppColors.buttonGreenBorder),
                  ),
                ),
              ),
            ],
          )
        else
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 5),
            child: Center(child: CircularProgressIndicator()),
          ),
        if (_isMultiple && !isProcessing) ...[
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _shareAsText,
              icon: const Icon(Icons.notes),
              label: Text(context.l10n.ticketSendAsText),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.text,
                side: const BorderSide(color: AppColors.textSecondary),
              ),
            ),
          ),
        ],
      ],
    );
  }

  /// El boleto con todos los números de un comprador.
  ///
  /// Sin QR: el de un número promete poco y en Play ya hubo un rechazo por
  /// anunciar «verificación rápida con QR»; con varios números, además, el
  /// código crecería hasta no leerse en una captura de chat.
  Widget _buildBuyerCard() {
    final raffle = widget.raffle;
    final tickets = [...widget.tickets]
      ..sort((a, b) => a.number.compareTo(b.number));
    final totals = BuyerTicketTotals.of(raffle, tickets);
    // Con muchos números se agrupan en tramos y la letra baja, para que la
    // imagen siga cabiendo en una pantalla de chat.
    final pills = buildNumberPills(
      tickets,
      raffle.formatTicketNumber,
      compress: tickets.length > 24,
    );
    final pillFont = pills.length <= 12
        ? 20.0
        : pills.length <= 30
            ? 16.0
            : 13.0;
    String firstNonEmpty(String? Function(Ticket) field) => tickets
        .map((t) => (field(t) ?? '').trim())
        .firstWhere((v) => v.isNotEmpty, orElse: () => '');
    final buyer = firstNonEmpty((t) => t.buyerName);
    final contact = firstNonEmpty((t) => t.buyerContact);

    return Container(
      padding: const EdgeInsets.all(24),
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Text(
              context.l10n.ticketHeader,
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Divider(color: Colors.white24, height: 16),
          _prizeBanner(raffle),
          Text(
            buyer.isEmpty ? '—' : buyer,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (contact.isNotEmpty)
            Text(contact, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 2),
          Text(
            raffle.gameType == 'lottery'
                ? context.l10n.lotteryIs(raffle.lotteryNumber)
                : raffle.name,
            style: const TextStyle(color: Colors.white54),
          ),
          const SizedBox(height: 12),
          Text(
            context.l10n.numberCount(totals.count),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [for (final pill in pills) _numberPill(pill, pillFont)],
          ),
          const SizedBox(height: 10),
          // Leyenda: el estado va con una marca además del color.
          Wrap(
            spacing: 16,
            children: [
              _LegendEntry(
                icon: Icons.check_circle,
                color: AppColors.statusSold,
                label: context.l10n.ticketPaid,
              ),
              _LegendEntry(
                icon: Icons.bookmark,
                color: AppColors.statusReserved,
                label: context.l10n.ticketReservedUnpaid,
              ),
            ],
          ),
          const Divider(color: Colors.white24, height: 24),
          _totalRow(context.l10n.total, Money.format(totals.totalMinor), bold: true),
          _totalRow(
            context.l10n.ticketPaidCount(totals.paidCount),
            Money.format(totals.paidMinor),
          ),
          if (totals.reservedCount > 0)
            _totalRow(
              context.l10n.ticketPendingCount(totals.reservedCount),
              Money.format(totals.pendingMinor),
            ),
          const SizedBox(height: 8),
          // Con números a precios distintos no hay un precio por número que
          // dar: los totales ya suman cada uno al suyo.
          if (totals.unitPriceMinor != null)
            Text(
              context.l10n.ticketPricePerNumber(
                  Money.format(totals.unitPriceMinor!)),
              style: const TextStyle(color: Colors.white54),
            ),
          Text(
            context.l10n.drawDateIs(context.l10n.formatDate(raffle.date)),
            style: const TextStyle(color: Colors.white54),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              context.l10n.ticketThanksUpper,
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Lo que se rifa, destacado bajo el título: es lo primero que quiere ver
  /// quien recibe el boleto. Sin premio no ocupa lugar.
  Widget _prizeBanner(Raffle raffle) {
    if (!raffle.hasPrize) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.awardGold.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.awardGold.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          const Icon(Icons.card_giftcard, color: AppColors.awardGold, size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: context.l10n.prizeIs(''),
                    style: TextStyle(color: Colors.white70),
                  ),
                  TextSpan(
                    text: raffle.prize!.trim(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Pagado: verde lleno con texto negro y ✓. Reservado: borde ámbar, texto
  /// blanco y marcador. Así se distinguen también sin ver los colores.
  Widget _numberPill(NumberPill pill, double fontSize) {
    final foreground = pill.paid ? Colors.black : Colors.white;
    return Semantics(
      label: '${pill.label.replaceAll('–', ' ${context.l10n.rangeTo} ')}, '
          '${pill.paid ? context.l10n.ticketPaidSemantics : context.l10n.ticketReservedSemantics}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: pill.paid ? AppColors.statusSold : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: pill.paid ? AppColors.statusSold : AppColors.statusReserved,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              pill.paid ? Icons.check_circle : Icons.bookmark,
              size: fontSize * 0.8,
              color: pill.paid ? Colors.black : AppColors.statusReserved,
            ),
            const SizedBox(width: 4),
            Text(
              pill.label,
              style: TextStyle(
                color: foreground,
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _totalRow(String label, String value, {bool bold = false}) {
    final style = TextStyle(
      color: Colors.white,
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
    );
    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        Text(value, style: style),
      ],
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'sold':
        return Colors.red;
      case 'reserved':
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  String _translateStatus(String status) {
    switch (status.toLowerCase()) {
      case 'available':
        return context.l10n.statusAvailable;
      case 'reserved':
        return context.l10n.statusReserved;
      case 'sold':
      default:
        return context.l10n.statusSold;
    }
  }
}

/// Una entrada de la leyenda del boleto con varios números.
class _LegendEntry extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;

  const _LegendEntry({
    required this.icon,
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }
}
