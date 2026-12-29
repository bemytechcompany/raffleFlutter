import 'package:flutter/material.dart';
import 'package:raffle/core/l10n/l10n.dart';

import '../../core/theme/app_colors.dart';
import 'castevo_brand.dart';
import 'promo_links.dart';

/// Tarjeta de Castevo en la pantalla Ayuda, sección «Otros productos de
/// BEMYTECH».
///
/// Aquí no se cierra ni estorba: está en una pantalla a la que se entra a
/// propósito, al final de la ayuda.
class CastevoProductCard extends StatelessWidget {
  const CastevoProductCard({super.key, this.openUrl});

  /// Por defecto abre castevo.com en el navegador del sistema.
  final UrlOpener? openUrl;

  /// Alto del logo horizontal; el ancho sale de su proporción (484 × 147).
  static const double _logoHeight = 28;
  static const double _logoWidth = _logoHeight * 484 / 147;

  Future<void> _open(BuildContext context) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.maybeOf(context);
    var opened = false;
    try {
      opened = await (openUrl ?? openInBrowser)(PromoLinks.castevoFromHelp);
    } catch (_) {
      opened = false;
    }
    if (!opened) {
      messenger?.showSnackBar(
        SnackBar(content: Text(l10n.couldNotOpen('castevo.com'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: CastevoBrand.purple,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  // Es el único sitio de la tarjeta donde aparece el nombre:
                  // TalkBack lo tiene que leer.
                  child: Image.asset(
                    CastevoBrand.logoHorizontal,
                    width: _logoWidth,
                    height: _logoHeight,
                    fit: BoxFit.contain,
                    semanticLabel: 'Castevo',
                    errorBuilder: (_, __, ___) => Text(
                      'Castevo',
                      style: CastevoBrand.font(
                        const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              context.l10n.promoCardBody,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => _open(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: CastevoBrand.lilacOnDark,
                side: const BorderSide(
                  color: CastevoBrand.lilacOnDark,
                  width: 1.5,
                ),
                shape: const StadiumBorder(),
                minimumSize: const Size.fromHeight(48),
                textStyle: CastevoBrand.font(
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
              child: Text(context.l10n.promoVisit),
            ),
          ],
        ),
      ),
    );
  }
}
