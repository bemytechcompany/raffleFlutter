import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Idioma elegido en Ajustes.
enum AppLanguage {
  /// Sigue el idioma del teléfono.
  system(null),
  spanish(Locale('es')),
  english(Locale('en'));

  const AppLanguage(this.locale);

  /// `null` deja que Flutter elija según los idiomas del teléfono.
  final Locale? locale;

  static AppLanguage fromCode(String? code) => values.firstWhere(
        (language) => language.locale?.languageCode == code,
        orElse: () => system,
      );
}

/// Guarda el idioma en `shared_preferences`, igual que los ajustes de avisos:
/// es una preferencia del teléfono y «Borrar todo» no debe cambiarla.
class LanguageStore {
  LanguageStore({Future<SharedPreferences> Function()? preferences})
      : _preferences = preferences ?? SharedPreferences.getInstance;

  final Future<SharedPreferences> Function() _preferences;

  static const String languageKey = 'app.language';

  Future<AppLanguage> load() async =>
      AppLanguage.fromCode((await _preferences()).getString(languageKey));

  Future<void> save(AppLanguage language) async {
    final prefs = await _preferences();
    final code = language.locale?.languageCode;
    if (code == null) {
      await prefs.remove(languageKey);
    } else {
      await prefs.setString(languageKey, code);
    }
  }
}

/// Idioma de la app. `MaterialApp` lo escucha y se redibuja al cambiarlo.
class LocaleCubit extends Cubit<AppLanguage> {
  LocaleCubit(this._store, {AppLanguage initial = AppLanguage.system})
      : super(initial);

  final LanguageStore _store;

  Future<void> select(AppLanguage language) async {
    // Primero la pantalla: el cambio se ve al instante aunque guardar tarde.
    emit(language);
    await _store.save(language);
  }
}
