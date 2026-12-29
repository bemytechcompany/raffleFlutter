import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:raffle/l10n/generated/app_localizations.dart';

export 'package:raffle/l10n/generated/app_localizations.dart';

/// `context.l10n.cancel` en vez de `AppLocalizations.of(context).cancel`.
extension AppLocalizationsContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Fechas en el idioma de la app.
///
/// En inglés el mes va en letras: «03/04/2026» es 4 de marzo en Estados
/// Unidos y 3 de abril en el resto del mundo, y aquí es la fecha del sorteo.
extension AppLocalizationsDates on AppLocalizations {
  bool get _isSpanish => localeName.startsWith('es');

  /// `17/12/2026` · `Dec 17, 2026`.
  String formatDate(DateTime date) => _isSpanish
      ? DateFormat('dd/MM/yyyy', localeName).format(date)
      : DateFormat.yMMMd(localeName).format(date);

  /// `17/12/2026 15:30` · `Dec 17, 2026 3:30 PM`.
  String formatDateTime(DateTime date) => _isSpanish
      ? DateFormat('dd/MM/yyyy HH:mm', localeName).format(date)
      : DateFormat.yMMMd(localeName).add_jm().format(date);

  /// `17 de diciembre de 2026` · `December 17, 2026`.
  ///
  /// El mes en letras para que TalkBack lo lea como fecha y no como
  /// «diecisiete barra doce».
  String formatLongDate(DateTime date) =>
      DateFormat.yMMMMd(localeName).format(date);

  /// `17 de diciembre` · `December 17`.
  String formatDayMonth(DateTime date) =>
      DateFormat.MMMMd(localeName).format(date);
}
