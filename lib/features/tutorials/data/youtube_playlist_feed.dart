import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

/// Lista de YouTube «Tutoriales Raffle - Rifas y Sorteos» del canal BEMYTECH.
///
/// Los videos que se agregan a esa lista aparecen solos en la app, sin
/// publicar una versión nueva.
const String tutorialsPlaylistId = 'PLFg3tuDH97Sc';

final Uri tutorialsPlaylistUrl =
    Uri.parse('https://www.youtube.com/playlist?list=$tutorialsPlaylistId');

class TutorialVideo {
  final String id;
  final String title;
  final DateTime published;
  final String? thumbnailUrl;

  const TutorialVideo({
    required this.id,
    required this.title,
    required this.published,
    this.thumbnailUrl,
  });

  /// `watch` sirve igual para videos normales y para Shorts.
  Uri get watchUrl => Uri.parse('https://www.youtube.com/watch?v=$id');
}

/// No se pudo leer la lista: sin conexión, respuesta inesperada o feed roto.
class TutorialsUnavailable implements Exception {
  final String message;

  const TutorialsUnavailable(this.message);

  @override
  String toString() => 'TutorialsUnavailable: $message';
}

/// Lee el feed público de la lista de tutoriales.
///
/// No necesita clave de API, pero YouTube solo devuelve los 15 videos más
/// recientes de la lista. Con más tutoriales habrá que pasar a la API de datos
/// de YouTube con una clave restringida a la app.
class YoutubePlaylistFeed {
  YoutubePlaylistFeed({
    http.Client? client,
    this.playlistId = tutorialsPlaylistId,
  }) : _client = client;

  final http.Client? _client;
  final String playlistId;

  Uri get feedUrl => Uri.https(
        'www.youtube.com',
        '/feeds/videos.xml',
        {'playlist_id': playlistId},
      );

  Future<List<TutorialVideo>> fetch() async {
    final client = _client ?? http.Client();
    try {
      final response =
          await client.get(feedUrl).timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        throw TutorialsUnavailable('YouTube respondió ${response.statusCode}');
      }
      return parsePlaylistFeed(utf8.decode(response.bodyBytes));
    } finally {
      // Solo se cierra el cliente propio; uno inyectado es de quien lo pasó.
      if (_client == null) client.close();
    }
  }
}

/// Los videos del feed, en el orden de la lista en YouTube.
///
/// Las entradas incompletas se descartan en vez de romper toda la sección.
List<TutorialVideo> parsePlaylistFeed(String body) {
  final XmlDocument document;
  try {
    document = XmlDocument.parse(body);
  } on XmlException catch (e) {
    throw TutorialsUnavailable('Feed ilegible: ${e.message}');
  }

  final videos = <TutorialVideo>[];
  // `namespace: '*'` busca por nombre local: encuentra `yt:videoId` y
  // `media:thumbnail` sin depender de los prefijos que use el feed.
  for (final entry in document.findAllElements('entry', namespace: '*')) {
    final id = entry.getElement('videoId', namespace: '*')?.innerText.trim();
    final title = entry.getElement('title', namespace: '*')?.innerText.trim();
    final published = DateTime.tryParse(
      entry.getElement('published', namespace: '*')?.innerText.trim() ?? '',
    );
    if (id == null || id.isEmpty || title == null || title.isEmpty) continue;
    if (published == null) continue;

    final thumbnail = entry
        .findAllElements('thumbnail', namespace: '*')
        .firstOrNull
        ?.getAttribute('url');
    videos.add(TutorialVideo(
      id: id,
      title: title,
      published: published,
      thumbnailUrl: thumbnail,
    ));
  }
  return videos;
}

const _months = [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];

/// "17 de diciembre de 2026", en la hora del teléfono.
///
/// El mes va en letras para que TalkBack lo lea como fecha y no como
/// "diecisiete barra doce".
String formatTutorialDate(DateTime date) {
  final local = date.toLocal();
  return '${local.day} de ${_months[local.month - 1]} de ${local.year}';
}
