import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:raffle/features/raffles/presentation/widgets/poster_templates.dart';

import '../helpers/l10n.dart';

void main() {
  setUpAll(() {
    // Sin red en los tests: solo interesa que el nombre de la familia exista,
    // que es lo que hace lanzar a `getFont` de forma síncrona.
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('las fuentes de las plantillas cargan desde los assets sin red',
      (tester) async {
    final families = <String>{
      for (final template in PosterTemplates.all) ...[
        if (template.titleFont != null) template.titleFont!,
        if (template.bodyFont != null) template.bodyFont!,
      ],
    };

    // Con allowRuntimeFetching en false, si la variante no está empaquetada
    // la carga falla y pendingFonts relanza el error.
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SingleChildScrollView(
          child: Column(
            children: [
              for (final family in families)
                for (final weight in [FontWeight.normal, FontWeight.bold])
                  Text(
                    family,
                    style: GoogleFonts.getFont(
                      family,
                      textStyle: TextStyle(fontWeight: weight),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );

    await tester.runAsync(() => GoogleFonts.pendingFonts());
    expect(tester.takeException(), isNull);
  });

  test('todas las fuentes de las plantillas existen en google_fonts', () {
    for (final template in PosterTemplates.all) {
      for (final family in [template.titleFont, template.bodyFont]) {
        if (family == null) continue;
        expect(
          () => GoogleFonts.getFont(family),
          returnsNormally,
          reason: '${template.name}: $family',
        );
      }
    }
  });

  test('el catálogo trae Personalizado más al menos diez diseños', () {
    expect(PosterTemplates.all.first, PosterTemplates.custom);
    expect(PosterTemplates.all.length, greaterThanOrEqualTo(11));
  });

  test('los ids de plantilla son únicos', () {
    final ids = PosterTemplates.all.map((t) => t.id).toSet();
    expect(ids.length, PosterTemplates.all.length);
  });

  test('Personalizado conserva la paleta original del póster', () {
    final custom = PosterTemplates.custom;
    expect(custom.background, Colors.deepPurple);
    expect(custom.textColor, Colors.white);
    expect(custom.availableColor, Colors.green);
    expect(custom.reservedColor, Colors.orange);
    expect(custom.soldColor, Colors.red);
    expect(custom.pattern, PosterPattern.none);
    expect(custom.ornament, PosterOrnament.none);
  });

  test('los adornos de esquina usan un motivo dibujable', () {
    for (final template in PosterTemplates.all) {
      expect(template.cornerMotif, isNot(PosterPattern.none));
      expect(template.cornerMotif, isNot(PosterPattern.waves));
      expect(template.cornerMotif, isNot(PosterPattern.stripes));
    }
  });

  testWidgets('los pintores dibujan cada patrón sin lanzar excepciones',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Column(
          children: [
            for (final pattern in PosterPattern.values)
              SizedBox(
                width: 120,
                height: 40,
                child: CustomPaint(
                  painter: PosterPatternPainter(
                    pattern: pattern,
                    colors: const [Colors.pink, Colors.amber],
                  ),
                  foregroundPainter: PosterOrnamentPainter(
                    ornament: PosterOrnament.corners,
                    motif: pattern,
                    color: Colors.pink,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
