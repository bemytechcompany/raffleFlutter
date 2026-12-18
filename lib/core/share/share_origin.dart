import 'package:flutter/widgets.dart';

/// Rectángulo, en coordenadas de pantalla, desde el que sale la hoja de
/// compartir.
///
/// En iPad, share_plus exige `sharePositionOrigin`: sin él la hoja no se abre
/// o la app se cierra (la app también se instala en iPad). En iPhone y Android
/// se ignora. Se toma la caja del widget que comparte; si todavía no tiene
/// tamaño se devuelve `null` y share_plus usa su valor por defecto.
///
/// Llamarla antes del primer `await` del método que comparte, mientras el
/// `context` sigue montado.
Rect? shareOriginOf(BuildContext context) {
  final box = context.findRenderObject();
  if (box is! RenderBox || !box.hasSize) return null;
  return box.localToGlobal(Offset.zero) & box.size;
}
