import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colores, logos y letra de Castevo, el otro producto de BEMYTECH.
///
/// Los contrastes están medidos contra WCAG (4,5:1 para texto normal), porque
/// la app la usan también personas con baja visión.
abstract final class CastevoBrand {
  /// Morado de Castevo. El blanco encima da 6:1.
  static const Color purple = Color(0xFF7E31EB);

  /// Texto del botón blanco «Conocer»: 8,5:1 sobre blanco.
  static const Color purpleDark = Color(0xFF601CC4);

  /// Lila de «con castevo.com».
  ///
  /// El del diseño (#E2D3FC) se quedaba en 4,2:1 sobre el morado, por debajo
  /// de 4,5:1; este es el mismo tono un poco más claro y da 4,7:1.
  static const Color lilac = Color(0xFFEBE0FD);

  /// «Un producto de BEMYTECH». El 75 % de blanco del diseño daba 4:1; al
  /// 90 % sube a 5,1:1 y se sigue leyendo como texto secundario.
  static const Color byline = Color(0xE6FFFFFF);

  /// Texto y borde lila sobre las tarjetas oscuras de la app: 7,9:1.
  static const Color lilacOnDark = Color(0xFFC4A3F7);

  /// Logo oficial de Castevo en blanco sobre fondo transparente (cubos con
  /// «Castevo» debajo), para el banner. Sale del logo que entregó Castevo; si
  /// llega una exportación en mayor resolución, basta con reemplazar el
  /// archivo.
  static const String logoVertical = 'assets/images/castevo_logo_vertical.png';

  /// El mismo logo en horizontal (cubos y «Castevo» al lado), para la tarjeta
  /// de la pantalla Ayuda.
  static const String logoHorizontal =
      'assets/images/castevo_logo_horizontal.png';

  /// Poppins, la letra de Castevo.
  ///
  /// Va empaquetada en google_fonts/ solo en Regular y Bold, para que no
  /// dependa de internet: por eso solo se piden los pesos 400 y 700. Otro
  /// peso haría que google_fonts lo intentara bajar de la red.
  static TextStyle font(TextStyle style) =>
      GoogleFonts.poppins(textStyle: style);
}
