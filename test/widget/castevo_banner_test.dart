import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:raffle/features/promo/castevo_banner.dart';
import 'package:raffle/features/promo/promo_links.dart';

import '../helpers/l10n.dart';

const rafflesUrl = 'https://castevo.com/?utm_source=raffle_app'
    '&utm_medium=banner&utm_campaign=castevo&utm_content=rifas';
const giveawaysUrl = 'https://castevo.com/?utm_source=raffle_app'
    '&utm_medium=banner&utm_campaign=castevo&utm_content=sorteos';

Future<void> pumpBanner(
  WidgetTester tester, {
  CastevoPlacement placement = CastevoPlacement.raffles,
  UrlOpener? openUrl,
  double textScale = 1,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: child!,
      ),
      home: Scaffold(
        body: Column(
          children: [
            CastevoBanner(
              placement: placement,
              openUrl: openUrl ?? (_) async => true,
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  // Cada prueba empieza como una app recién abierta.
  setUp(CastevoBannerSession.reset);
  tearDown(CastevoBannerSession.reset);

  testWidgets('muestra el mensaje completo, «Conocer» y la X', (tester) async {
    await pumpBanner(tester);

    expect(find.text('Gestiona todo tu negocio'), findsOneWidget);
    expect(find.text('con castevo.com'), findsOneWidget);
    expect(find.text('Un producto de BEMYTECH'), findsOneWidget);
    expect(find.text('Conocer'), findsOneWidget);
    expect(find.byTooltip('Cerrar publicidad'), findsOneWidget);
  });

  testWidgets('TalkBack lee la publicidad, luego «Conocer» y al final la X',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpBanner(tester);

    expect(find.bySemanticsLabel(l10nEs.promoSemantics), findsOneWidget);
    // Los renglones no se leen otra vez por separado.
    expect(find.bySemanticsLabel('Gestiona todo tu negocio'), findsNothing);

    final order = tester.semantics
        .simulatedAccessibilityTraversal()
        .map((node) => node.label.isNotEmpty ? node.label : node.tooltip)
        .where((text) => text.isNotEmpty)
        .toList();
    expect(
      order,
      containsAllInOrder([
        l10nEs.promoSemantics,
        'Conocer',
        'Cerrar publicidad',
      ]),
    );

    // Botones de al menos 48 dp y todos con nombre.
    expect(
      tester.getSize(find.byTooltip('Cerrar publicidad')),
      const Size(48, 48),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  testWidgets('«Conocer» abre castevo.com con el utm de cada pestaña',
      (tester) async {
    final opened = <String>[];
    Future<bool> open(Uri url) async {
      opened.add(url.toString());
      return true;
    }

    await pumpBanner(tester, openUrl: open);
    await tester.tap(find.text('Conocer'));
    await tester.pump();

    await pumpBanner(
      tester,
      placement: CastevoPlacement.giveaways,
      openUrl: open,
    );
    await tester.tap(find.text('Conocer'));
    await tester.pump();

    expect(opened, [rafflesUrl, giveawaysUrl]);
  });

  testWidgets('si no se pudo abrir el navegador lo dice', (tester) async {
    await pumpBanner(tester, openUrl: (_) async => false);

    await tester.tap(find.text('Conocer'));
    await tester.pump();

    expect(find.text('No se pudo abrir castevo.com'), findsOneWidget);
  });

  testWidgets(
      'la X lo quita al instante, no guarda nada y en una sesión nueva vuelve',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await pumpBanner(tester);

    await tester.tap(find.byTooltip('Cerrar publicidad'));
    // Un solo cuadro: sin animaciones, temporizadores ni confirmación.
    await tester.pump();

    expect(find.text('Gestiona todo tu negocio'), findsNothing);
    expect(find.byTooltip('Cerrar publicidad'), findsNothing);
    expect(CastevoBannerSession.dismissed.value, isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), isEmpty);

    // Abrir la app otra vez es empezar con la sesión limpia.
    CastevoBannerSession.reset();
    await tester.pump();
    expect(find.text('Gestiona todo tu negocio'), findsOneWidget);
  });

  testWidgets('no se desborda en 320 dp ni con la letra al doble',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    for (final scale in [1.0, 2.0]) {
      await pumpBanner(tester, textScale: scale);

      expect(tester.takeException(), isNull, reason: 'escala $scale');
      expect(find.text('Conocer'), findsOneWidget);
      expect(find.byTooltip('Cerrar publicidad'), findsOneWidget);
      expect(
        tester.getSize(find.byType(CastevoBanner)).width,
        lessThanOrEqualTo(320),
      );
    }
  });
}
