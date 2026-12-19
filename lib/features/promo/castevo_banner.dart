import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'castevo_brand.dart';
import 'promo_links.dart';

/// Si el banner de Castevo se cerró en esta sesión de la app.
///
/// Solo en memoria, a propósito: al abrir la app de nuevo el banner vuelve.
/// A cambio se cierra de un toque, sin temporizadores, esperas ni
/// confirmaciones: lo molesto de la publicidad es no poder quitarla, no verla
/// una vez por sesión.
///
/// Es uno solo para toda la app: cerrarlo en Rifas lo quita también de
/// Sorteos.
abstract final class CastevoBannerSession {
  static final ValueNotifier<bool> dismissed = ValueNotifier<bool>(false);

  static void dismiss() => dismissed.value = true;

  /// Lo vuelve a mostrar, como un arranque nuevo de la app.
  @visibleForTesting
  static void reset() => dismissed.value = false;
}

/// Banner de Castevo, el otro producto de BEMYTECH, encima de las listas de
/// Rifas y Sorteos.
///
/// Va fijo, fuera de la lista: la lista se desplaza debajo de él. Lo ve todo
/// el mundo, tenga o no rifas, cada vez que abre la app; la X lo quita al
/// instante hasta el próximo arranque.
class CastevoBanner extends StatelessWidget {
  const CastevoBanner({
    super.key,
    required this.placement,
    this.openUrl,
    this.dismissed,
    this.margin = const EdgeInsets.fromLTRB(16, 0, 16, 12),
  });

  /// Pestaña donde se muestra; decide el `utm_content` del enlace.
  final CastevoPlacement placement;

  /// Por defecto abre castevo.com en el navegador del sistema.
  final UrlOpener? openUrl;

  /// Por defecto, el de la sesión ([CastevoBannerSession.dismissed]),
  /// compartido por las dos pestañas.
  final ValueNotifier<bool>? dismissed;

  final EdgeInsetsGeometry margin;

  /// Lo primero que lee TalkBack. Empieza por «Publicidad» para que quien no
  /// ve la pantalla sepa que esto no es una de sus rifas.
  static const String semanticsLabel = 'Publicidad de BEMYTECH. Castevo: '
      'gestiona todo tu negocio con castevo.com';

  Future<void> _open(BuildContext context) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    var opened = false;
    try {
      opened = await (openUrl ?? openInBrowser)(placement.bannerUrl);
    } catch (_) {
      opened = false;
    }
    if (!opened) {
      messenger?.showSnackBar(
        const SnackBar(content: Text('No se pudo abrir castevo.com')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifier = dismissed ?? CastevoBannerSession.dismissed;
    return ValueListenableBuilder<bool>(
      valueListenable: notifier,
      builder: (context, isDismissed, _) {
        if (isDismissed) return const SizedBox.shrink();
        return Padding(
          padding: margin,
          child: _BannerCard(
            onOpen: () => _open(context),
            onClose: () => notifier.value = true,
          ),
        );
      },
    );
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({required this.onOpen, required this.onClose});

  final VoidCallback onOpen;
  final VoidCallback onClose;

  /// Alto del logo. Va con ancho y alto fijos para que el banner no salte
  /// cuando termina de cargar la imagen.
  static const double _logoHeight = 64;
  static const double _logoWidth = _logoHeight * 300 / 225;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: CastevoBrand.purple,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      // Contenedor con hijos explícitos y claves de orden: TalkBack lee
      // primero de qué se trata, luego «Conocer» y al final «Cerrar
      // publicidad». Sin las claves leería la X antes que «Conocer», porque
      // está más arriba en la pantalla.
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        child: Stack(
          children: [
            Padding(
              // A la derecha queda sitio para la X, que va en la esquina.
              padding: const EdgeInsets.fromLTRB(12, 8, 40, 0),
              child: Row(
                children: [
                  // El nombre ya está en la etiqueta del banner.
                  ExcludeSemantics(
                    child: Image.asset(
                      CastevoBrand.logoVertical,
                      width: _logoWidth,
                      height: _logoHeight,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const SizedBox(
                        width: _logoWidth,
                        height: _logoHeight,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          container: true,
                          sortKey: const OrdinalSortKey(0),
                          label: CastevoBanner.semanticsLabel,
                          child: const ExcludeSemantics(child: _Texts()),
                        ),
                        Semantics(
                          container: true,
                          sortKey: const OrdinalSortKey(1),
                          child: FilledButton(
                            onPressed: onOpen,
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: CastevoBrand.purpleDark,
                              shape: const StadiumBorder(),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20),
                              // Se ve de 32 dp para no agrandar el banner,
                              // pero responde al toque en 48: el resto es
                              // margen invisible alrededor.
                              minimumSize: const Size(64, 32),
                              tapTargetSize: MaterialTapTargetSize.padded,
                              visualDensity: VisualDensity.standard,
                              textStyle: CastevoBrand.font(
                                const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            child: const Text('Conocer'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: Semantics(
                container: true,
                sortKey: const OrdinalSortKey(2),
                child: IconButton(
                  tooltip: 'Cerrar publicidad',
                  onPressed: onClose,
                  icon: const Icon(Icons.close, color: Colors.white, size: 20),
                  // 48 × 48: cerrar tiene que ser tan fácil como abrir.
                  constraints:
                      const BoxConstraints.tightFor(width: 48, height: 48),
                  padding: EdgeInsets.zero,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Los tres renglones del mensaje. Sin alto fijo: con letra grande o en un
/// teléfono angosto se parten en más líneas y el banner crece, en vez de
/// cortarse o desbordarse.
class _Texts extends StatelessWidget {
  const _Texts();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Gestiona todo tu negocio',
          style: CastevoBrand.font(
            const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
        ),
        Text(
          'con castevo.com',
          style: CastevoBrand.font(
            const TextStyle(
              color: CastevoBrand.lilac,
              fontSize: 13,
              height: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 1),
        Text(
          'Un producto de BEMYTECH',
          style: CastevoBrand.font(
            const TextStyle(
              color: CastevoBrand.byline,
              fontSize: 11,
              height: 1.2,
            ),
          ),
        ),
      ],
    );
  }
}
