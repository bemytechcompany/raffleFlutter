import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:raffle/core/l10n/l10n.dart';

import '../../../core/theme/app_colors.dart';
import '../data/youtube_playlist_feed.dart';

/// Videos de la lista de tutoriales de YouTube, para la pantalla «Ayuda».
///
/// Se piden al abrir la pantalla. Sin conexión muestra un aviso con
/// «Reintentar»; el resto de la app no depende de esto y sigue funcionando
/// sin internet.
class TutorialsSection extends StatefulWidget {
  const TutorialsSection({
    super.key,
    this.loadVideos,
    this.openUrl,
    this.onVideosShown,
    this.maxVisible,
    this.showHeader = true,
  });

  /// Cuántos videos mostrar antes del botón «Ver los N tutoriales». La lista
  /// crece con cada video nuevo y, completa, enterraba el soporte y el resto
  /// de la pantalla de Ayuda. `null` muestra todos.
  final int? maxVisible;

  /// En la pantalla que ya se titula «Tutoriales» el encabezado sobra.
  final bool showHeader;

  /// Por defecto lee el feed de YouTube. Se puede cambiar en las pruebas.
  final Future<List<TutorialVideo>> Function()? loadVideos;

  /// Por defecto abre el enlace fuera de la app, en YouTube.
  final Future<bool> Function(Uri url)? openUrl;

  /// Se llama cuando la lista llega con videos: así el aviso de «Nuevo
  /// tutorial» se apaga al verlos de verdad y no solo al abrir la pantalla.
  final ValueChanged<List<TutorialVideo>>? onVideosShown;

  @override
  State<TutorialsSection> createState() => _TutorialsSectionState();
}

class _TutorialsSectionState extends State<TutorialsSection> {
  late Future<List<TutorialVideo>> _videos;

  @override
  void initState() {
    super.initState();
    _videos = _load();
  }

  Future<List<TutorialVideo>> _load() async {
    final videos = await (widget.loadVideos ?? YoutubePlaylistFeed().fetch)();
    if (videos.isNotEmpty) widget.onVideosShown?.call(videos);
    return videos;
  }

  // Con llaves: una flecha devolvería el Future y setState lo rechaza.
  void _retry() {
    setState(() {
      _videos = _load();
    });
  }

  /// Fuera de la app: en la de YouTube el video se ve mejor y es más
  /// accesible con TalkBack que un reproductor embebido.
  Future<void> _open(Uri url) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await (widget.openUrl ??
          (u) => launchUrl(u, mode: LaunchMode.externalApplication))(url);
    } catch (_) {
      opened = false;
    }
    if (!opened) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.couldNotOpen('YouTube'))),
      );
    }
  }

  /// La lista completa en su propia pantalla, con los videos ya cargados para
  /// no volver a pedirlos a YouTube.
  void _openAll(List<TutorialVideo> videos) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(context.l10n.tutorials)),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TutorialsSection(
                showHeader: false,
                loadVideos: () async => videos,
                openUrl: widget.openUrl,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showHeader) ...[
          Semantics(
            header: true,
            child: Text(
              context.l10n.tutorialsTitle,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            context.l10n.tutorialsHint,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 12),
        ],
        FutureBuilder<List<TutorialVideo>>(
          future: _videos,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: CircularProgressIndicator(
                    semanticsLabel: context.l10n.tutorialsLoading,
                  ),
                ),
              );
            }
            if (snapshot.hasError) {
              return _Notice(
                message: context.l10n.tutorialsLoadError,
                actionLabel: context.l10n.retry,
                onAction: _retry,
              );
            }

            final videos = snapshot.data ?? const <TutorialVideo>[];
            if (videos.isEmpty) {
              return _Notice(
                message: context.l10n.tutorialsEmpty,
              );
            }
            final limit = widget.maxVisible;
            final shown = limit != null && videos.length > limit
                ? videos.take(limit).toList()
                : videos;
            final hasMore = shown.length < videos.length;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final video in shown) ...[
                  _VideoTile(video: video, onTap: () => _open(video.watchUrl)),
                  const SizedBox(height: 12),
                ],
                Align(
                  alignment: Alignment.centerLeft,
                  child: hasMore
                      ? TextButton.icon(
                          onPressed: () => _openAll(videos),
                          icon: const Icon(Icons.video_library_outlined),
                          label: Text(context.l10n.tutorialsViewAll(videos.length)),
                        )
                      : TextButton.icon(
                          onPressed: () => _open(tutorialsPlaylistUrl),
                          icon: const Icon(Icons.playlist_play),
                          label: Text(context.l10n.tutorialsViewOnYoutube),
                        ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _VideoTile extends StatelessWidget {
  final TutorialVideo video;
  final VoidCallback onTap;

  const _VideoTile({required this.video, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final date = context.l10n.formatLongDate(video.published.toLocal());

    // Un solo botón para TalkBack, con el título y la fecha completos.
    return Semantics(
      button: true,
      label: context.l10n.tutorialSemantics(video.title, date),
      excludeSemantics: true,
      onTap: onTap,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: InkWell(
          onTap: onTap,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 112,
                height: 84,
                child: _Thumbnail(url: video.thumbnailUrl),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        video.title,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.text,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        date,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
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

class _Thumbnail extends StatelessWidget {
  final String? url;

  const _Thumbnail({required this.url});

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(color: AppColors.backgroundModal);
    return Stack(
      fit: StackFit.expand,
      children: [
        if (url == null)
          placeholder
        else
          Image.network(
            url!,
            fit: BoxFit.cover,
            // Sin miniatura se ve el fondo y el botón de reproducir: la
            // tarjeta sigue sirviendo igual.
            errorBuilder: (_, __, ___) => placeholder,
          ),
        const Center(
          child: Icon(Icons.play_circle_fill, color: Colors.white, size: 32),
        ),
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _Notice({required this.message, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message,
                style: const TextStyle(color: AppColors.textSecondary)),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.refresh),
                label: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
