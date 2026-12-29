import 'package:raffle/features/raffles/domain/entities/raffle.dart';
import 'package:raffle/features/raffles/domain/entities/ticket_counts.dart';
import 'package:raffle/core/l10n/l10n.dart';

import 'alert_data.dart';
import 'alert_settings.dart';
import 'app_alert.dart';

/// Cuántos días antes del sorteo se avisa de las reservas sin pagar.
const int unpaidLeadDays = 2;

/// Desde cuándo una reserva sin pagar se considera vieja.
const Duration agedReservationAge = Duration(days: 3);

/// Cuánto antes de borrarse se avisa de una rifa en la papelera.
const Duration trashWarningLead = Duration(days: 3);

/// Calcula todos los avisos a partir de los datos y los ajustes.
///
/// Función pura: el reloj entra como [now] para poder probarla con fechas
/// fijas, y el idioma como [l10n]. Devuelve primero los activos (`fireAt <= now`, ordenados por
/// urgencia) y después los futuros (ordenados por fecha), que son los que se
/// programan en el teléfono. Los tipos apagados en Ajustes no salen en
/// ninguna de las dos listas.
List<AppAlert> buildAlerts({
  required DateTime now,
  required AlertData data,
  required AlertSettings settings,
  required AppLocalizations l10n,
  Duration trashRetention = const Duration(days: 30),
}) {
  final rules = _Rules(now, settings, l10n);
  final alerts = <AppAlert>[
    for (final info in data.raffles) ...rules.forRaffle(info),
    for (final giveaway in data.giveaways) ...rules.forGiveaway(giveaway),
    for (final trashed in data.trash)
      ...rules.forTrash(trashed, trashRetention),
    ...rules.forTutorial(data.latestTutorial, data.lastSeenTutorialId),
  ].where((alert) => settings.isEnabled(alert.type));

  final active = alerts.where((a) => a.isActiveAt(now)).toList()
    ..sort(_byUrgency);
  final upcoming = alerts.where((a) => !a.isActiveAt(now)).toList()
    ..sort(_bySchedule);
  return [...active, ...upcoming];
}

extension AlertListX on Iterable<AppAlert> {
  /// Los que ya tocan: los de la campana.
  List<AppAlert> activeAt(DateTime now) =>
      where((alert) => alert.isActiveAt(now)).toList();

  /// Los que faltan: los que se programan en el teléfono.
  List<AppAlert> upcomingAfter(DateTime now) =>
      where((alert) => !alert.isActiveAt(now)).toList();
}

int _byUrgency(AppAlert a, AppAlert b) {
  final byPriority = a.priority.index.compareTo(b.priority.index);
  if (byPriority != 0) return byPriority;
  final byDate = a.fireAt.compareTo(b.fireAt);
  return byDate != 0 ? byDate : a.id.compareTo(b.id);
}

int _bySchedule(AppAlert a, AppAlert b) {
  final byDate = a.fireAt.compareTo(b.fireAt);
  return byDate != 0 ? byDate : a.id.compareTo(b.id);
}

/// Las reglas de cada tipo de aviso.
///
/// Cada regla emite, por separado, la versión de la app (si el aviso aplica
/// hoy, con `fireAt` en el pasado) y la del teléfono (si su hora todavía no
/// llegó). Así la campana muestra «Sorteo mañana» desde primera hora aunque
/// la notificación salga a la hora elegida.
class _Rules {
  _Rules(this.now, this.settings, this.l10n) : today = _day(now);

  final DateTime now;
  final DateTime today;
  final AlertSettings settings;
  final AppLocalizations l10n;

  DateTime _reminder(DateTime day) => DateTime(
        day.year,
        day.month,
        day.day,
        settings.reminderHour,
        settings.reminderMinute,
      );

  // ------------------------------------------------------------------
  // Rifas
  // ------------------------------------------------------------------

  Iterable<AppAlert> forRaffle(RaffleAlertInfo info) sync* {
    final raffle = info.raffle;
    final id = raffle.id;
    // Una rifa cerrada, con ganador o en la papelera no tiene nada pendiente.
    if (id == null || !_isOpen(raffle)) return;

    final name = raffle.name;
    final counts = info.counts;
    final drawDay = _day(raffle.date);
    final daysToDraw = _daysBetween(today, drawDay);

    AppAlert alert({
      required int slot,
      required AlertType type,
      required String title,
      required String body,
      required DateTime fireAt,
      int? count,
    }) {
      return AppAlert(
        id: alertId(id, slot),
        type: type,
        target: AlertTarget.raffle(id),
        title: title,
        body: body,
        fireAt: fireAt,
        raffleId: id,
        count: count,
      );
    }

    // 1. Sorteo mañana.
    final tomorrowBody = l10n.alertDrawTomorrowBody(
      name,
      _stockSentence(l10n, counts),
    );
    if (daysToDraw == 1) {
      yield alert(
        slot: AlertSlot.drawTomorrow,
        type: AlertType.drawTomorrow,
        title: l10n.alertDrawTomorrowTitle(name),
        body: tomorrowBody,
        fireAt: today,
      );
    }
    final tomorrowAt = _reminder(_addDays(drawDay, -1));
    if (tomorrowAt.isAfter(now)) {
      yield alert(
        slot: AlertSlot.drawTomorrow,
        type: AlertType.drawTomorrow,
        title: l10n.alertDrawTomorrowTitle(name),
        body: tomorrowBody,
        fireAt: tomorrowAt,
      );
    }

    // 2. Sorteo hoy. En las de lotería el ganador lo decide la lotería, así
    // que el aviso pide registrarlo; en las de la app, sortearlo.
    final todayBody = raffle.gameType == 'lottery'
        ? l10n.alertDrawTodayLotteryBody(name)
        : l10n.alertDrawTodayAppBody(name);
    if (daysToDraw == 0) {
      yield alert(
        slot: AlertSlot.drawToday,
        type: AlertType.drawToday,
        title: l10n.alertDrawTodayTitle(name),
        body: todayBody,
        fireAt: today,
      );
    }
    final todayAt = _reminder(drawDay);
    if (todayAt.isAfter(now)) {
      yield alert(
        slot: AlertSlot.drawToday,
        type: AlertType.drawToday,
        title: l10n.alertDrawTodayTitle(name),
        body: todayBody,
        fireAt: todayAt,
      );
    }

    // 3. Vencida sin ganador: en la app mientras siga así; en el teléfono,
    // al día siguiente y a los tres días, nunca más de dos veces.
    final overdueBody = l10n.alertOverdueBody(name, _formatDay(drawDay));
    if (daysToDraw < 0) {
      yield alert(
        slot: AlertSlot.overdueFirst,
        type: AlertType.drawOverdue,
        title: l10n.alertOverdueTitle(name),
        body: overdueBody,
        fireAt: _addDays(drawDay, 1),
      );
    }
    for (final (slot, days) in const [
      (AlertSlot.overdueFirst, 1),
      (AlertSlot.overdueSecond, 3),
    ]) {
      final at = _reminder(_addDays(drawDay, days));
      if (at.isAfter(now)) {
        yield alert(
          slot: slot,
          type: AlertType.drawOverdue,
          title: l10n.alertOverdueTitle(name),
          body: overdueBody,
          fireAt: at,
        );
      }
    }

    // 4. Reservas sin pagar.
    yield* _unpaid(info, daysToDraw, drawDay, alert);

    // 7. Agotada: solo en la app, porque pasa mientras se está usando.
    if (counts.total > 0 && counts.available == 0) {
      final soldOutBody = raffle.gameType == 'lottery'
          ? l10n.alertSoldOutLotteryBody(name)
          : l10n.alertSoldOutAppBody(name);
      yield alert(
        slot: AlertSlot.soldOut,
        type: AlertType.soldOut,
        title: l10n.alertSoldOutTitle(name),
        body: counts.reserved == 0
            ? soldOutBody
            : l10n.alertSoldOutUnpaidBody(name, counts.reserved),
        // Inicio del día y no `now`: con la misma fecha en cada lectura el
        // estado no cambia y la campana no se redibuja sin motivo.
        fireAt: today,
      );
    }
  }

  Iterable<AppAlert> _unpaid(
    RaffleAlertInfo info,
    int daysToDraw,
    DateTime drawDay,
    AppAlert Function({
      required int slot,
      required AlertType type,
      required String title,
      required String body,
      required DateTime fireAt,
      int? count,
    }) alert,
  ) sync* {
    final reserved = info.counts.reserved;
    if (reserved == 0) return;
    final name = info.raffle.name;
    final title = l10n.alertUnpaidTitle(name);

    // Teléfono: dos días antes del sorteo. El día anterior ya lo cubre
    // «Sorteo mañana», que también cuenta las reservas.
    final beforeAt = _reminder(_addDays(drawDay, -unpaidLeadDays));
    if (beforeAt.isAfter(now)) {
      yield alert(
        slot: AlertSlot.unpaidBeforeDraw,
        type: AlertType.unpaidReservations,
        title: title,
        body: l10n.alertUnpaidBeforeDrawBody(reserved, name, unpaidLeadDays),
        fireAt: beforeAt,
        count: reserved,
      );
    }

    // Las reservas sin fecha (anteriores a `reserved_at`) cuentan como sin
    // pagar, pero no como viejas: no se sabe cuánto llevan.
    final aged = info.reservedAt
        .where((at) => !at.add(agedReservationAge).isAfter(now))
        .toList()
      ..sort();
    final nearDraw = daysToDraw >= 0 && daysToDraw <= unpaidLeadDays;

    // App: cerca del sorteo o en cuanto alguna reserva pasa de tres días.
    if (nearDraw || aged.isNotEmpty) {
      yield alert(
        slot: AlertSlot.unpaidBeforeDraw,
        type: AlertType.unpaidReservations,
        title: title,
        body: _unpaidBody(
          name: name,
          reserved: reserved,
          aged: aged.length,
          daysToDraw: nearDraw ? daysToDraw : null,
        ),
        fireAt: nearDraw
            ? _addDays(drawDay, -unpaidLeadDays)
            : aged.first.add(agedReservationAge),
        count: reserved,
      );
    }

    // Teléfono: cuando la próxima reserva cumpla tres días, a la hora del
    // recordatorio. Solo si cae antes de los avisos del sorteo, que ya hablan
    // de las reservas: así no llegan dos notificaciones el mismo día.
    final turning = info.reservedAt
        .map((at) => at.add(agedReservationAge))
        .where((at) => at.isAfter(now))
        .toList()
      ..sort();
    if (turning.isEmpty) return;
    final turnsAt = turning.first;
    var fireAt = _reminder(_day(turnsAt));
    if (fireAt.isBefore(turnsAt)) {
      fireAt = _reminder(_addDays(_day(turnsAt), 1));
    }
    if (_daysBetween(_day(fireAt), drawDay) <= unpaidLeadDays) return;

    final agedThen = info.reservedAt
        .where((at) => !at.add(agedReservationAge).isAfter(fireAt))
        .length;
    yield alert(
      slot: AlertSlot.unpaidAged,
      type: AlertType.unpaidReservations,
      title: title,
      body: l10n.alertUnpaidAgedBody(agedThen, name),
      fireAt: fireAt,
      count: agedThen,
    );
  }

  String _unpaidBody({
    required String name,
    required int reserved,
    required int aged,
    required int? daysToDraw,
  }) {
    final parts = <String>[
      l10n.alertUnpaidIn(reserved, name),
      if (daysToDraw != null)
        l10n.alertDrawIn(daysToDraw),
      if (aged > 0)
        if (aged == reserved)
          l10n.alertAllAged(reserved)
        else
          l10n.alertSomeAged(aged),
    ];
    return parts.join(' ');
  }

  // ------------------------------------------------------------------
  // Sorteos entre participantes
  // ------------------------------------------------------------------

  Iterable<AppAlert> forGiveaway(GiveawayAlertInfo giveaway) sync* {
    if (giveaway.status != 'pending') return;

    final id = alertId(giveaway.id, AlertSlot.giveawayToday);
    final target = AlertTarget.giveaway(giveaway.id);
    final name = giveaway.name;
    final drawDay = _day(giveaway.drawDate);
    final days = _daysBetween(today, drawDay);
    final participants =
        l10n.alertGiveawayParticipants(giveaway.participants);
    final todayBody = l10n.alertGiveawayTodayBody(name, participants);

    if (days == 0) {
      yield AppAlert(
        id: id,
        type: AlertType.giveawayToday,
        target: target,
        title: l10n.alertGiveawayTodayTitle(name),
        body: todayBody,
        fireAt: drawDay,
        count: giveaway.participants,
      );
    } else if (days < 0) {
      // Pasó la fecha y nadie lo marcó como hecho o cancelado.
      yield AppAlert(
        id: id,
        type: AlertType.giveawayToday,
        target: target,
        title: l10n.alertGiveawayPendingTitle(name),
        body: l10n.alertGiveawayPendingBody(
          name,
          _formatDay(drawDay),
          participants,
        ),
        fireAt: drawDay,
        count: giveaway.participants,
      );
    }

    final at = _reminder(drawDay);
    if (at.isAfter(now)) {
      yield AppAlert(
        id: id,
        type: AlertType.giveawayToday,
        target: target,
        title: l10n.alertGiveawayTodayTitle(name),
        body: todayBody,
        fireAt: at,
        count: giveaway.participants,
      );
    }
  }

  // ------------------------------------------------------------------
  // Papelera
  // ------------------------------------------------------------------

  Iterable<AppAlert> forTrash(
    TrashedRaffleInfo trashed,
    Duration retention,
  ) sync* {
    final purgeAt = trashed.deletedAt.add(retention);
    final warnAt = purgeAt.subtract(trashWarningLead);
    final purgeDay = _day(purgeAt);

    AppAlert alert(DateTime fireAt, int daysLeft) {
      return AppAlert(
        id: alertId(trashed.id, AlertSlot.trashExpiring),
        type: AlertType.trashExpiring,
        target: const AlertTarget.trash(),
        title: l10n.alertTrashTitle(trashed.name),
        body: l10n.alertTrashBody(daysLeft < 0 ? 0 : daysLeft, trashed.name),
        fireAt: fireAt,
        raffleId: trashed.id,
        count: daysLeft,
      );
    }

    if (!now.isBefore(warnAt)) {
      yield alert(warnAt, _daysBetween(today, purgeDay));
    }

    final at = _reminder(_day(warnAt));
    if (at.isAfter(now) && at.isBefore(purgeAt)) {
      yield alert(at, _daysBetween(_day(at), purgeDay));
    }
  }

  // ------------------------------------------------------------------
  // Tutoriales
  // ------------------------------------------------------------------

  Iterable<AppAlert> forTutorial(TutorialInfo? latest, String? seenId) sync* {
    if (latest == null || latest.id == seenId) return;
    yield AppAlert(
      id: alertId(0, AlertSlot.newTutorial),
      type: AlertType.newTutorial,
      target: const AlertTarget.help(),
      title: l10n.alertNewTutorialTitle,
      body: l10n.alertNewTutorialBody(latest.title),
      fireAt: today,
    );
  }

  String _formatDay(DateTime day) => day.year == today.year
      ? l10n.formatDayMonth(day)
      : l10n.formatLongDate(day);
}

/// La rifa todavía espera algo: ni cerrada, ni con ganador, ni en la papelera.
bool _isOpen(Raffle raffle) =>
    !raffle.isInTrash && !raffle.hasWinner && raffle.status != 'expired';

/// «Quedan 37 números libres y 5 reservas sin pagar.»
String _stockSentence(AppLocalizations l10n, TicketCounts counts) {
  final free = l10n.alertFreeNumbers(counts.available);
  if (counts.reserved == 0) return l10n.alertStockFree(free);
  final unpaid = l10n.unpaidReservationCount(counts.reserved);
  return counts.available == 0
      ? l10n.alertStockNoneButUnpaid(free, unpaid)
      : l10n.alertStockFreeAndUnpaid(free, unpaid);
}

/// El día del calendario, sin hora, en la zona del teléfono.
DateTime _day(DateTime value) {
  final local = value.toLocal();
  return DateTime(local.year, local.month, local.day);
}

DateTime _addDays(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day + days);

/// Días de calendario entre dos fechas. En UTC para que un cambio de horario
/// de verano no convierta un día en 23 horas y lo cuente como cero.
int _daysBetween(DateTime from, DateTime to) =>
    DateTime.utc(to.year, to.month, to.day)
        .difference(DateTime.utc(from.year, from.month, from.day))
        .inDays;
