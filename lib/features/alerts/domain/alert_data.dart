import 'package:raffle/features/raffles/domain/entities/raffle.dart';
import 'package:raffle/features/raffles/domain/entities/ticket_counts.dart';

/// Una rifa con lo que las reglas necesitan para decidir sus avisos.
class RaffleAlertInfo {
  const RaffleAlertInfo({
    required this.raffle,
    required this.counts,
    this.reservedAt = const [],
  });

  final Raffle raffle;
  final TicketCounts counts;

  /// Cuándo se reservó cada boleto que sigue reservado. Solo los que tienen
  /// fecha: las reservas anteriores a la columna `reserved_at` no la tienen y
  /// cuentan como sin pagar pero de antigüedad desconocida.
  final List<DateTime> reservedAt;
}

/// Rifa en la papelera, con lo justo para avisar antes de que se borre.
class TrashedRaffleInfo {
  const TrashedRaffleInfo({
    required this.id,
    required this.name,
    required this.deletedAt,
  });

  final int id;
  final String name;
  final DateTime deletedAt;
}

/// Sorteo entre participantes.
class GiveawayAlertInfo {
  const GiveawayAlertInfo({
    required this.id,
    required this.name,
    required this.drawDate,
    required this.status,
    required this.participants,
  });

  final int id;
  final String name;
  final DateTime drawDate;

  /// `'pending'`, `'completed'` o `'cancelled'`.
  final String status;
  final int participants;
}

/// El tutorial más reciente de la lista de YouTube.
class TutorialInfo {
  const TutorialInfo({required this.id, required this.title});

  final String id;
  final String title;
}

/// Todo lo que entra al motor de reglas, ya leído.
///
/// Las reglas son una función pura sobre esto: nada de base de datos ni de
/// reloj del sistema, para poder probarlas con fechas fijas.
class AlertData {
  const AlertData({
    this.raffles = const [],
    this.trash = const [],
    this.giveaways = const [],
    this.latestTutorial,
    this.lastSeenTutorialId,
  });

  /// Rifas fuera de la papelera.
  final List<RaffleAlertInfo> raffles;
  final List<TrashedRaffleInfo> trash;
  final List<GiveawayAlertInfo> giveaways;
  final TutorialInfo? latestTutorial;
  final String? lastSeenTutorialId;

  AlertData copyWith({
    TutorialInfo? latestTutorial,
    String? lastSeenTutorialId,
  }) {
    return AlertData(
      raffles: raffles,
      trash: trash,
      giveaways: giveaways,
      latestTutorial: latestTutorial ?? this.latestTutorial,
      lastSeenTutorialId: lastSeenTutorialId ?? this.lastSeenTutorialId,
    );
  }
}
