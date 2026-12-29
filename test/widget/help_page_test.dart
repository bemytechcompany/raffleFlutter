import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:raffle/features/help/presentation/help_page.dart';
import 'package:raffle/features/raffles/presentation/pages/about_page.dart';
import 'package:raffle/features/tutorials/data/youtube_playlist_feed.dart';
import 'package:raffle/features/tutorials/presentation/tutorials_section.dart';

import '../helpers/l10n.dart';

final video = TutorialVideo(
  id: 'video00001',
  title: 'Cómo crear una rifa',
  published: DateTime.utc(2026, 12, 17, 18),
);

const whatsAppUrl = 'https://wa.me/573114302256'
    '?text=Hola%20BEMYTECH%2C%20necesito%20ayuda%20con%20Raffle';
const castevoUrl = 'https://castevo.com/?utm_source=raffle_app'
    '&utm_medium=ayuda&utm_campaign=castevo';

/// Monta Ayuda en una pantalla alta para que todas las secciones estén a la
/// vista sin desplazarse.
Future<List<String>> pumpHelp(
  WidgetTester tester, {
  bool opens = true,
  ValueChanged<List<TutorialVideo>>? onTutorialsShown,
}) async {
  tester.view.physicalSize = const Size(800, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final opened = <String>[];
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: HelpPage(
        loadTutorials: () async => [video],
        onTutorialsShown: onTutorialsShown,
        openUrl: (url) async {
          opened.add(url.toString());
          return opens;
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
  return opened;
}

double top(WidgetTester tester, String text) =>
    tester.getTopLeft(find.text(text)).dy;

void main() {
  testWidgets('las secciones van de lo más usado a lo menos', (tester) async {
    await pumpHelp(tester);

    expect(find.text('Ayuda'), findsOneWidget);
    final order = [
      top(tester, 'Tutoriales en video'),
      top(tester, '¿Necesitas ayuda?'),
      top(tester, 'Otros productos de BEMYTECH'),
      top(tester, 'Visitar castevo.com'),
      top(tester, 'Acerca de Raffle'),
    ];
    expect(order, [...order]..sort());
  });

  testWidgets('WhatsApp abre el chat de soporte de BEMYTECH', (tester) async {
    final semantics = tester.ensureSemantics();
    final opened = await pumpHelp(tester);

    expect(
      find.bySemanticsLabel('Escribir a soporte por WhatsApp'),
      findsOneWidget,
    );
    await tester.tap(find.text('Escríbenos por WhatsApp'));
    await tester.pump();

    expect(opened, [whatsAppUrl]);
    semantics.dispose();
  });

  testWidgets('si no se pudo abrir WhatsApp lo dice', (tester) async {
    await pumpHelp(tester, opens: false);

    await tester.tap(find.text('Escríbenos por WhatsApp'));
    await tester.pump();

    expect(find.text('No se pudo abrir WhatsApp'), findsOneWidget);
  });

  testWidgets('la tarjeta de Castevo lleva a castevo.com desde Ayuda',
      (tester) async {
    final semantics = tester.ensureSemantics();
    final opened = await pumpHelp(tester);

    // El nombre solo está en el logo: TalkBack lo tiene que leer.
    expect(find.bySemanticsLabel('Castevo'), findsOneWidget);
    expect(
      find.text('Todo tu negocio, en un solo lugar: ventas, inventario y '
          'clientes.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Visitar castevo.com'));
    await tester.pump();

    expect(opened, [castevoUrl]);
    semantics.dispose();
  });

  testWidgets('«Acerca de Raffle» abre la pantalla de siempre, sin tutoriales',
      (tester) async {
    await pumpHelp(tester);

    await tester.tap(find.text('Acerca de Raffle'));
    await tester.pumpAndSettle();

    final about = find.byType(AboutPage);
    expect(about, findsOneWidget);
    expect(find.text('Política de privacidad'), findsOneWidget);
    expect(
      find.descendant(of: about, matching: find.byType(TutorialsSection)),
      findsNothing,
    );
  });

  testWidgets('al mostrar los tutoriales avisa para apagar el aviso de video',
      (tester) async {
    final shown = <List<TutorialVideo>>[];
    await pumpHelp(tester, onTutorialsShown: shown.add);

    expect(find.text('Cómo crear una rifa'), findsOneWidget);
    expect(shown, [
      [video],
    ]);
  });
}
