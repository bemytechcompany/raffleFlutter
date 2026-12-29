import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, String> messages(String language) {
  final json = jsonDecode(File('lib/l10n/app_$language.arb').readAsStringSync())
      as Map<String, dynamic>;
  return {
    for (final MapEntry(:key, :value) in json.entries)
      if (!key.startsWith('@')) key: value as String,
  };
}

void main() {
  // `flutter gen-l10n` solo avisa de lo que falta: la app compilaría igual y
  // en inglés aparecerían textos en español.
  test('los dos idiomas tienen los mismos textos y ninguno vacío', () {
    final es = messages('es');
    final en = messages('en');

    expect(en.keys.toSet().difference(es.keys.toSet()), isEmpty);
    expect(es.keys.toSet().difference(en.keys.toSet()), isEmpty);
    expect(
        [...es.values, ...en.values].where((v) => v.trim().isEmpty), isEmpty);
  });

  test('en inglés no quedó nada en español', () {
    final spanish = RegExp(r'[áéíóúñ¿¡«»]', caseSensitive: false);
    expect(messages('en').entries.where((e) => spanish.hasMatch(e.value)),
        isEmpty);
  });
}
