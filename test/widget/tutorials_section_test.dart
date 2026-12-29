import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raffle/features/tutorials/data/youtube_playlist_feed.dart';
import 'package:raffle/features/tutorials/presentation/tutorials_section.dart';

import '../helpers/l10n.dart';

final video = TutorialVideo(
  id: 'video00001',
  title: 'Cómo exportar la lista de compradores',
  published: DateTime.utc(2026, 12, 17, 18),
);

Future<void> pumpSection(
  WidgetTester tester, {
  required Future<List<TutorialVideo>> Function() loadVideos,
  Future<bool> Function(Uri)? openUrl,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: TutorialsSection(
            loadVideos: loadVideos,
            openUrl: openUrl ?? (_) async => true,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('muestra los videos y los abre en YouTube', (tester) async {
    final opened = <Uri>[];
    await pumpSection(
      tester,
      loadVideos: () async => [video],
      openUrl: (url) async {
        opened.add(url);
        return true;
      },
    );

    expect(find.text('Tutoriales en video'), findsOneWidget);
    expect(find.text('Cómo exportar la lista de compradores'), findsOneWidget);
    expect(find.text('17 de diciembre de 2026'), findsOneWidget);

    await tester.tap(find.text('Cómo exportar la lista de compradores'));
    await tester.tap(find.text('Ver todos en YouTube'));
    await tester.pumpAndSettle();

    expect(opened, [video.watchUrl, tutorialsPlaylistUrl]);
  });

  testWidgets('TalkBack lee cada video como un botón con título y fecha',
      (tester) async {
    final handle = tester.ensureSemantics();
    await pumpSection(tester, loadVideos: () async => [video]);

    expect(
      find.bySemanticsLabel('Video: Cómo exportar la lista de compradores. '
          'Publicado el 17 de diciembre de 2026'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('sin conexión avisa y deja reintentar', (tester) async {
    var calls = 0;
    await pumpSection(
      tester,
      loadVideos: () async {
        calls++;
        if (calls == 1) throw const TutorialsUnavailable('sin conexión');
        return [video];
      },
    );

    expect(find.textContaining('No se pudieron cargar los tutoriales'),
        findsOneWidget);

    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(calls, 2);
    expect(find.text('Cómo exportar la lista de compradores'), findsOneWidget);
  });

  testWidgets('sin videos todavía lo dice', (tester) async {
    await pumpSection(tester, loadVideos: () async => const []);

    expect(find.text('Pronto publicaremos tutoriales aquí.'), findsOneWidget);
  });

  testWidgets('avisa si no se pudo abrir YouTube', (tester) async {
    await pumpSection(
      tester,
      loadVideos: () async => [video],
      openUrl: (_) async => false,
    );

    await tester.tap(find.text('Cómo exportar la lista de compradores'));
    await tester.pumpAndSettle();

    expect(find.text('No se pudo abrir YouTube'), findsOneWidget);
  });

  testWidgets('mientras carga lo anuncia', (tester) async {
    final pending = Completer<List<TutorialVideo>>();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: TutorialsSection(loadVideos: () => pending.future),
        ),
      ),
    );

    expect(find.bySemanticsLabel('Cargando tutoriales'), findsOneWidget);
    pending.complete(const []);
    await tester.pumpAndSettle();
  });

  testWidgets('con límite muestra los primeros y abre la lista completa aparte',
      (tester) async {
    final videos = [
      for (var i = 1; i <= 5; i++)
        TutorialVideo(
          id: 'video0000$i',
          title: 'Video $i',
          published: DateTime.utc(2026, 12, 18),
        ),
    ];
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: TutorialsSection(
              loadVideos: () async => videos,
              openUrl: (_) async => true,
              maxVisible: 3,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Video 3'), findsOneWidget);
    expect(find.text('Video 4'), findsNothing);
    expect(find.text('Ver todos en YouTube'), findsNothing);

    await tester.tap(find.text('Ver los 5 tutoriales'));
    await tester.pumpAndSettle();

    expect(find.text('Tutoriales'), findsOneWidget);
    expect(find.text('Tutoriales en video'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Ver todos en YouTube'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Video 5'), findsOneWidget);
  });
}
