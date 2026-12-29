import 'package:flutter/material.dart';
import 'package:raffle/core/l10n/l10n.dart';

import '../../../core/theme/app_colors.dart';
import '../../promo/castevo_product_card.dart';
import '../../promo/promo_links.dart';
import '../../raffles/presentation/pages/about_page.dart';
import '../../tutorials/data/youtube_playlist_feed.dart';
import '../../tutorials/presentation/tutorials_section.dart';

/// Pantalla «Ayuda», el ícono «?» de la barra principal.
///
/// Reúne en un solo ícono lo que antes era «Acerca de» y lo nuevo, para no
/// sumar un cuarto botón a la barra: en un teléfono pequeño aprieta el título
/// y deja los botones muy juntos, difíciles de tocar y lentos de recorrer con
/// TalkBack. Va de lo más usado a lo menos: tutoriales, soporte, otros
/// productos y, al final, lo legal.
class HelpPage extends StatelessWidget {
  const HelpPage({
    super.key,
    this.onTutorialsShown,
    this.loadTutorials,
    this.openUrl,
  });

  /// Avisa de que se vieron los tutoriales, para apagar el aviso de video
  /// nuevo de la campana.
  final ValueChanged<List<TutorialVideo>>? onTutorialsShown;

  /// Por defecto lee la lista de YouTube. Se cambia en las pruebas.
  final Future<List<TutorialVideo>> Function()? loadTutorials;

  /// Por defecto abre los enlaces fuera de la app. Se cambia en las pruebas.
  final UrlOpener? openUrl;

  Future<void> _openSupport(BuildContext context) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await (openUrl ??
          openInBrowser)(PromoLinks.supportWhatsApp(l10n.helpSupportGreeting));
    } catch (_) {
      opened = false;
    }
    if (!opened) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.couldNotOpen('WhatsApp'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.help)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
        children: [
          // Solo los 3 primeros: con la lista completa, el soporte y lo demás
          // quedaban varias pantallas más abajo.
          TutorialsSection(
            onVideosShown: onTutorialsShown,
            loadVideos: loadTutorials,
            openUrl: openUrl,
            maxVisible: 3,
          ),
          const SizedBox(height: 24),
          _SupportTile(onTap: () => _openSupport(context)),
          const SizedBox(height: 32),
          _SectionHeader(context.l10n.helpOtherProducts),
          const SizedBox(height: 12),
          CastevoProductCard(openUrl: openUrl),
          const SizedBox(height: 32),
          Card(
            margin: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.info_outline, color: AppColors.primary),
              title: Text(
                context.l10n.helpAboutRaffle,
                style: TextStyle(color: AppColors.text),
              ),
              subtitle: Text(context.l10n.helpAboutRaffleHint),
              trailing: const Icon(Icons.chevron_right),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const AboutPage()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// «¿Necesitas ayuda? Escríbenos por WhatsApp», con el soporte de BEMYTECH.
class _SupportTile extends StatelessWidget {
  const _SupportTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Un solo botón para TalkBack que dice a dónde lleva, en vez de leer la
    // pregunta y el subtítulo por separado.
    return Semantics(
      button: true,
      label: context.l10n.helpSupportSemantics,
      excludeSemantics: true,
      onTap: onTap,
      child: Card(
        margin: EdgeInsets.zero,
        child: ListTile(
          onTap: onTap,
          leading: const Icon(Icons.chat_outlined, color: AppColors.primary),
          title: Text(
            context.l10n.helpSupportTitle,
            style: TextStyle(
              color: AppColors.text,
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: Text(context.l10n.helpSupportHint),
          trailing: const Icon(Icons.open_in_new, size: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.text,
        ),
      ),
    );
  }
}
