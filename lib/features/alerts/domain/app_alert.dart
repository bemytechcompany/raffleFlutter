import 'package:equatable/equatable.dart';

/// Canal de Android por el que sale cada aviso.
///
/// Van separados para que se puedan silenciar por tipo desde los ajustes de
/// Android: alguien puede querer callar los cobros sin perder el recordatorio
/// del día del sorteo.
enum AlertChannel {
  draws(
    id: 'sorteos',
    label: 'Sorteos',
    description:
        'Recordatorios del día del sorteo y rifas que siguen sin ganador.',
  ),
  payments(
    id: 'cobros',
    label: 'Cobros',
    description: 'Números reservados que siguen sin pagar.',
  ),
  trash(
    id: 'papelera',
    label: 'Papelera',
    description: 'Rifas que están por borrarse de la papelera.',
  );

  const AlertChannel({
    required this.id,
    required this.label,
    required this.description,
  });

  /// Identificador del canal en Android. No se puede cambiar una vez
  /// publicado: Android conserva los canales viejos y sus ajustes.
  final String id;
  final String label;
  final String description;
}

/// Orden en el centro de avisos: lo urgente arriba.
enum AlertPriority { high, normal, low }

/// Cada tipo de aviso que la app sabe calcular.
///
/// La etiqueta y la descripción son las que se ven en Ajustes, donde cada tipo
/// se puede apagar por separado.
enum AlertType {
  drawTomorrow(
    key: 'draw_tomorrow',
    label: 'Sorteo mañana',
    description:
        'El día anterior, con los números libres y las reservas sin pagar.',
    channel: AlertChannel.draws,
    priority: AlertPriority.normal,
  ),
  drawToday(
    key: 'draw_today',
    label: 'Día del sorteo',
    description: 'Para sortear o registrar el número ganador ese mismo día.',
    channel: AlertChannel.draws,
    priority: AlertPriority.high,
  ),
  drawOverdue(
    key: 'draw_overdue',
    label: 'Rifa vencida sin ganador',
    description: 'Si pasó la fecha y la rifa sigue sin número ganador.',
    channel: AlertChannel.draws,
    priority: AlertPriority.high,
  ),
  unpaidReservations(
    key: 'unpaid_reservations',
    label: 'Reservas sin pagar',
    description:
        'Dos días antes del sorteo y cuando una reserva pasa de 3 días.',
    channel: AlertChannel.payments,
    priority: AlertPriority.normal,
  ),
  giveawayToday(
    key: 'giveaway_today',
    label: 'Sorteos entre participantes',
    description: 'El día del sorteo y mientras siga pendiente.',
    channel: AlertChannel.draws,
    priority: AlertPriority.normal,
  ),
  trashExpiring(
    key: 'trash_expiring',
    label: 'Papelera por vencer',
    description: 'Tres días antes de que una rifa se borre para siempre.',
    channel: AlertChannel.trash,
    priority: AlertPriority.normal,
  ),
  soldOut(
    key: 'sold_out',
    label: 'Rifa agotada',
    description: 'Cuando ya no quedan números libres. Solo en la app.',
    channel: AlertChannel.draws,
    priority: AlertPriority.low,
    phone: false,
  ),
  newTutorial(
    key: 'new_tutorial',
    label: 'Nuevos tutoriales',
    description: 'Cuando hay un video nuevo en «Ayuda». Solo en la app.',
    channel: AlertChannel.draws,
    priority: AlertPriority.low,
    phone: false,
  );

  const AlertType({
    required this.key,
    required this.label,
    required this.description,
    required this.channel,
    required this.priority,
    this.phone = true,
  });

  /// Clave con la que se guarda el ajuste. Estable aunque cambie el texto.
  final String key;
  final String label;
  final String description;
  final AlertChannel channel;
  final AlertPriority priority;

  /// `false` para los avisos que solo tienen sentido con la app abierta:
  /// nunca se programan como notificación del teléfono.
  final bool phone;
}

/// Posición de cada aviso dentro del bloque de diez ids de su rifa o sorteo.
///
/// Con ids estables, volver a programar reemplaza la notificación en vez de
/// duplicarla. El vencido y las reservas ocupan dos posiciones porque pueden
/// tener dos recordatorios por rifa.
abstract final class AlertSlot {
  static const int drawTomorrow = 0;
  static const int drawToday = 1;
  static const int overdueFirst = 2;
  static const int overdueSecond = 3;
  static const int unpaidBeforeDraw = 4;
  static const int unpaidAged = 5;
  static const int giveawayToday = 6;
  static const int trashExpiring = 7;
  static const int soldOut = 8;
  static const int newTutorial = 9;
}

/// Id estable del aviso: `id de la rifa o sorteo * 10 + posición`.
///
/// Rifas y sorteos no chocan aunque compartan id porque los sorteos solo usan
/// su propia posición ([AlertSlot.giveawayToday]).
int alertId(int targetId, int slot) => targetId * 10 + slot;

/// `help` abre la pantalla Ayuda. Antes se llamaba `about`; cambiar el texto
/// del payload no rompe nada porque solo lo usa el aviso de tutorial nuevo,
/// que nunca se programa en el teléfono.
enum AlertTargetKind { raffle, giveaway, trash, help }

/// Dónde lleva un aviso al tocarlo.
///
/// Se convierte a texto ([toPayload]) porque es lo único que guarda la
/// notificación del teléfono y lo que vuelve al tocarla, incluso con la app
/// cerrada.
class AlertTarget extends Equatable {
  const AlertTarget._(this.kind, [this.id]);

  const AlertTarget.raffle(int id) : this._(AlertTargetKind.raffle, id);
  const AlertTarget.giveaway(int id) : this._(AlertTargetKind.giveaway, id);
  const AlertTarget.trash() : this._(AlertTargetKind.trash);
  const AlertTarget.help() : this._(AlertTargetKind.help);

  final AlertTargetKind kind;
  final int? id;

  /// `raffle:12`, `giveaway:3`, `trash` o `help`.
  String toPayload() => id == null ? kind.name : '${kind.name}:$id';

  /// Lee un payload; devuelve `null` si no es de esta versión de la app.
  static AlertTarget? fromPayload(String? payload) {
    if (payload == null || payload.isEmpty) return null;
    final parts = payload.split(':');
    final kind =
        AlertTargetKind.values.where((k) => k.name == parts.first).firstOrNull;
    if (kind == null) return null;

    switch (kind) {
      case AlertTargetKind.raffle:
      case AlertTargetKind.giveaway:
        final id = parts.length == 2 ? int.tryParse(parts[1]) : null;
        return id == null ? null : AlertTarget._(kind, id);
      case AlertTargetKind.trash:
      case AlertTargetKind.help:
        return parts.length == 1 ? AlertTarget._(kind) : null;
    }
  }

  @override
  List<Object?> get props => [kind, id];
}

/// Un aviso calculado por las reglas.
///
/// Si [fireAt] ya pasó, el aviso está activo y se ve en la campana; si es
/// futuro, se programa como notificación del teléfono. La lista sale de una
/// sola función ([buildAlerts]) para que la campana, el banner y el teléfono
/// nunca se contradigan.
class AppAlert extends Equatable {
  const AppAlert({
    required this.id,
    required this.type,
    required this.target,
    required this.title,
    required this.body,
    required this.fireAt,
    this.raffleId,
    this.count,
  });

  final int id;
  final AlertType type;
  final AlertTarget target;
  final String title;
  final String body;
  final DateTime fireAt;

  /// Rifa de la que habla, también cuando el destino es la papelera.
  final int? raffleId;

  /// Cifra principal del aviso (por ejemplo, reservas sin pagar), para las
  /// etiquetas de las tarjetas.
  final int? count;

  AlertChannel get channel => type.channel;
  AlertPriority get priority => type.priority;

  bool isActiveAt(DateTime now) => !fireAt.isAfter(now);

  @override
  List<Object?> get props =>
      [id, type, target, title, body, fireAt, raffleId, count];
}
