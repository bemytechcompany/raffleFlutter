import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:raffle/features/tutorials/data/youtube_playlist_feed.dart';

/// Misma estructura que el feed real de
/// https://www.youtube.com/feeds/videos.xml?playlist_id=PLFg3tuDH97Sc
const feed = '''<?xml version="1.0" encoding="UTF-8"?>
<feed xmlns:yt="http://www.youtube.com/xml/schemas/2015" xmlns:media="http://search.yahoo.com/mrss/" xmlns="http://www.w3.org/2005/Atom">
 <id>yt:playlist:PLFg3tuDH97Sc</id>
 <yt:playlistId>PLFg3tuDH97Sc</yt:playlistId>
 <title>Tutoriales Raffle - Rifas y Sorteos</title>
 <entry>
  <id>yt:video:video00001</id>
  <yt:videoId>video00001</yt:videoId>
  <title>Cómo exportar la lista de compradores en PDF o Excel</title>
  <published>2026-12-17T18:00:00+00:00</published>
  <media:group>
   <media:title>Cómo exportar la lista de compradores en PDF o Excel</media:title>
   <media:thumbnail url="https://i3.ytimg.com/vi/video00001/hqdefault.jpg" width="480" height="360"/>
  </media:group>
 </entry>
 <entry>
  <yt:videoId>video00002</yt:videoId>
  <title>Rifas &amp; sorteos: qué es Raffle</title>
  <published>2026-12-20T18:00:00+00:00</published>
 </entry>
 <entry>
  <title>Entrada rota sin id</title>
  <published>2026-12-21T18:00:00+00:00</published>
 </entry>
</feed>''';

void main() {
  group('parsePlaylistFeed', () {
    test('lee id, título, fecha y miniatura en el orden de la lista', () {
      final videos = parsePlaylistFeed(feed);

      expect(videos.map((v) => v.id), ['video00001', 'video00002']);
      expect(videos.first.title,
          'Cómo exportar la lista de compradores en PDF o Excel');
      expect(videos.first.published, DateTime.utc(2026, 12, 17, 18));
      expect(videos.first.thumbnailUrl,
          'https://i3.ytimg.com/vi/video00001/hqdefault.jpg');
    });

    test('decodifica entidades y tolera la falta de miniatura', () {
      final second = parsePlaylistFeed(feed)[1];

      expect(second.title, 'Rifas & sorteos: qué es Raffle');
      expect(second.thumbnailUrl, isNull);
    });

    test('no confunde el título de la lista con el de un video', () {
      expect(
        parsePlaylistFeed(feed).map((v) => v.title),
        isNot(contains('Tutoriales Raffle - Rifas y Sorteos')),
      );
    });

    test('un feed ilegible se reporta como no disponible', () {
      expect(() => parsePlaylistFeed('<feed><entry>'),
          throwsA(isA<TutorialsUnavailable>()));
    });
  });

  group('YoutubePlaylistFeed.fetch', () {
    test('pide el feed de la lista y devuelve sus videos', () async {
      late Uri requested;
      final client = MockClient((request) async {
        requested = request.url;
        return http.Response.bytes(
          utf8.encode(feed),
          200,
          headers: {'content-type': 'text/xml; charset=UTF-8'},
        );
      });

      final videos = await YoutubePlaylistFeed(client: client).fetch();

      expect(requested.host, 'www.youtube.com');
      expect(requested.path, '/feeds/videos.xml');
      expect(requested.queryParameters['playlist_id'], tutorialsPlaylistId);
      expect(videos, hasLength(2));
    });

    test('una respuesta distinta de 200 se reporta como no disponible',
        () async {
      final client = MockClient((_) async => http.Response('', 404));

      expect(YoutubePlaylistFeed(client: client).fetch(),
          throwsA(isA<TutorialsUnavailable>()));
    });
  });

  test('el enlace del video abre en YouTube', () {
    final video = parsePlaylistFeed(feed).first;
    expect(video.watchUrl.toString(),
        'https://www.youtube.com/watch?v=video00001');
  });

  test('la fecha va con el mes en letras', () {
    expect(formatTutorialDate(DateTime.utc(2026, 12, 17, 18)),
        '17 de diciembre de 2026');
  });
}
