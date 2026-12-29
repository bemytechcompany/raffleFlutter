import 'package:url_launcher/url_launcher.dart';

/// Abre un enlace y dice si lo logró.
///
/// Se recibe por parámetro para que las pruebas pongan uno falso: con el
/// reloj falso de `testWidgets` el navegador real nunca respondería.
typedef UrlOpener = Future<bool> Function(Uri url);

/// Abre el enlace fuera de la app, en el navegador o la app del sistema.
///
/// `externalApplication` y no una webview embebida: así el usuario ve la
/// barra de direcciones y puede comprobar que el dominio es el nuestro.
Future<bool> openInBrowser(Uri url) =>
    launchUrl(url, mode: LaunchMode.externalApplication);

/// Pestaña donde se muestra el banner de Castevo.
///
/// Cada una manda su propio `utm_content` para saber, en las estadísticas de
/// castevo.com, desde cuál llegó el clic.
enum CastevoPlacement {
  raffles('rifas'),
  giveaways('sorteos');

  const CastevoPlacement(this.utmContent);

  final String utmContent;

  /// Enlace de «Conocer». Los UTM miden los clics sin meter un SDK de
  /// analítica en la app ni cambiar la ficha de privacidad de las tiendas.
  Uri get bannerUrl => Uri.parse(
        'https://castevo.com/?utm_source=raffle_app&utm_medium=banner'
        '&utm_campaign=castevo&utm_content=$utmContent',
      );
}

/// Enlaces fijos de la pantalla Ayuda.
abstract final class PromoLinks {
  /// Botón «Visitar castevo.com» de la tarjeta de otros productos.
  static final Uri castevoFromHelp = Uri.parse(
    'https://castevo.com/?utm_source=raffle_app&utm_medium=ayuda'
    '&utm_campaign=castevo',
  );

  /// Número de soporte de BEMYTECH: el mismo del botón «Hablemos de tu
  /// proyecto» de bemytech.io.
  static const String supportWhatsAppNumber = '573114302256';

  /// Chat de WhatsApp con soporte, con el saludo ya escrito para que la
  /// persona solo tenga que enviarlo.
  static Uri supportWhatsApp(String greeting) => Uri.parse(
        'https://wa.me/$supportWhatsAppNumber'
        '?text=${Uri.encodeComponent(greeting)}',
      );
}
