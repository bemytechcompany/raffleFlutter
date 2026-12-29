import 'l10n.dart';

/// Errores propios que un bloc puede emitir.
///
/// Los blocs no conocen el idioma de la pantalla, así que emiten uno de estos
/// códigos como mensaje y la pantalla lo traduce con [describeError].
abstract final class AppError {
  static const String raffleNotFound = 'raffle-not-found';
  static const String raffleNotLoaded = 'raffle-not-loaded';
  static const String noParticipantsToDraw = 'no-participants-to-draw';
}

/// Texto de un error para mostrar. Lo que no es un código de [AppError] (el
/// detalle de una excepción) se devuelve tal cual.
String describeError(AppLocalizations l10n, String message) =>
    switch (message) {
      AppError.raffleNotFound => l10n.errorRaffleNotFound,
      AppError.raffleNotLoaded => l10n.errorRaffleNotLoaded,
      AppError.noParticipantsToDraw => l10n.errorNoParticipantsToDraw,
      _ => message,
    };
