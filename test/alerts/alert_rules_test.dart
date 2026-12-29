import 'package:flutter_test/flutter_test.dart';

import 'package:raffle/features/alerts/domain/alert_data.dart';
import 'package:raffle/features/alerts/domain/alert_rules.dart';
import 'package:raffle/features/alerts/domain/alert_settings.dart';
import 'package:raffle/features/alerts/domain/app_alert.dart';

import '../helpers/l10n.dart';
import 'alert_fakes.dart';

List<AppAlert> build(
  AlertData data, {
  AlertSettings settings = AlertSettings.defaults,
}) {
  return buildAlerts(
      now: fixedNow, data: data, settings: settings, l10n: l10nEs);
}

List<AppAlert> activeOf(List<AppAlert> alerts, [AlertType? type]) => alerts
    .activeAt(fixedNow)
    .where((a) => type == null || a.type == type)
    .toList();

List<AppAlert> upcomingOf(List<AppAlert> alerts, [AlertType? type]) => alerts
    .upcomingAfter(fixedNow)
    .where((a) => type == null || a.type == type)
    .toList();

AlertData rafflesData(List<RaffleAlertInfo> raffles) =>
    AlertData(raffles: raffles);

void main() {
  group('sorteo mañana', () {
    test('el día anterior sale en la app con libres y reservas sin pagar', () {
      final alerts = build(rafflesData([
        raffleInfo(buildAlertRaffle(date: DateTime(2026, 12, 18))),
      ]));

      final tomorrow = activeOf(alerts, AlertType.drawTomorrow).single;
      expect(tomorrow.title, 'Sorteo mañana: Rifa Moto');
      expect(
        tomorrow.body,
        'Mañana se juega «Rifa Moto». Quedan 37 números libres y 5 reservas '
        'sin pagar.',
      );
      expect(tomorrow.target, const AlertTarget.raffle(1));
      expect(tomorrow.id, alertId(1, AlertSlot.drawTomorrow));
      // Las 9:00 de hoy ya pasaron: no hay nada que programar para «mañana».
      expect(upcomingOf(alerts, AlertType.drawTomorrow), isEmpty);
      // El del día del sorteo sí, a la hora del recordatorio.
      expect(
        upcomingOf(alerts, AlertType.drawToday).single.fireAt,
        DateTime(2026, 12, 18, 9),
      );
    });

    test('se programa el día anterior a la hora elegida', () {
      final data = rafflesData([
        raffleInfo(buildAlertRaffle(date: DateTime(2026, 12, 25))),
      ]);

      expect(
        upcomingOf(build(data), AlertType.drawTomorrow).single.fireAt,
        DateTime(2026, 12, 24, 9),
      );

      const evening = AlertSettings(reminderHour: 18, reminderMinute: 30);
      expect(
        upcomingOf(build(data, settings: evening), AlertType.drawTomorrow)
            .single
            .fireAt,
        DateTime(2026, 12, 24, 18, 30),
      );
    });

    test('concuerda en singular', () {
      final alerts = build(rafflesData([
        raffleInfo(
          buildAlertRaffle(date: DateTime(2026, 12, 18)),
          available: 1,
          reserved: 0,
        ),
      ]));

      expect(
        activeOf(alerts, AlertType.drawTomorrow).single.body,
        'Mañana se juega «Rifa Moto». Queda 1 número libre.',
      );
    });
  });

  group('sorteo hoy', () {
    test('lotería: pide registrar el número que salió', () {
      final alerts = build(rafflesData([
        raffleInfo(buildAlertRaffle(
          date: DateTime(2026, 12, 17),
          gameType: 'lottery',
        )),
      ]));

      final today = activeOf(alerts, AlertType.drawToday).single;
      expect(today.title, 'Sorteo hoy: Rifa Moto');
      expect(today.body, contains('registra el número que salió'));
    });

    test('en la app: ya se puede sortear', () {
      final alerts = build(rafflesData([
        raffleInfo(buildAlertRaffle(date: DateTime(2026, 12, 17))),
      ]));

      expect(
        activeOf(alerts, AlertType.drawToday).single.body,
        contains('Ya puedes sortear el ganador'),
      );
    });

    test('si la hora del recordatorio no llegó, también se programa', () {
      final alerts = build(
        rafflesData([
          raffleInfo(buildAlertRaffle(date: DateTime(2026, 12, 17))),
        ]),
        settings: const AlertSettings(reminderHour: 18),
      );

      expect(activeOf(alerts, AlertType.drawToday), hasLength(1));
      expect(
        upcomingOf(alerts, AlertType.drawToday).single.fireAt,
        DateTime(2026, 12, 17, 18),
      );
    });
  });

  group('vencida sin ganador', () {
    test('sale en la app mientras siga así y en el teléfono a los 3 días', () {
      final alerts = build(rafflesData([
        raffleInfo(buildAlertRaffle(
          name: 'Rifa TV',
          date: DateTime(2026, 12, 15),
        )),
      ]));

      final overdue = activeOf(alerts, AlertType.drawOverdue).single;
      expect(
        overdue.body,
        'La rifa «Rifa TV» se jugó el 15 de diciembre y aún no tiene número '
        'ganador.',
      );
      // El del día siguiente (16, 9:00) ya pasó; queda el de los tres días.
      final phone = upcomingOf(alerts, AlertType.drawOverdue).single;
      expect(phone.fireAt, DateTime(2026, 12, 18, 9));
      expect(phone.id, alertId(1, AlertSlot.overdueSecond));
    });

    test('se programan como máximo dos recordatorios', () {
      final alerts = build(rafflesData([
        raffleInfo(buildAlertRaffle(date: DateTime(2026, 12, 20))),
      ]));

      final phone = upcomingOf(alerts, AlertType.drawOverdue);
      expect(phone.map((a) => a.fireAt), [
        DateTime(2026, 12, 21, 9),
        DateTime(2026, 12, 23, 9),
      ]);
      expect(phone.map((a) => a.id).toSet(), hasLength(2));
      expect(activeOf(alerts, AlertType.drawOverdue), isEmpty);
    });

    test('de otro año incluye el año', () {
      final alerts = build(rafflesData([
        raffleInfo(buildAlertRaffle(date: DateTime(2025, 12, 31))),
      ]));

      expect(
        activeOf(alerts, AlertType.drawOverdue).single.body,
        contains('se jugó el 31 de diciembre de 2025'),
      );
    });

    test('nada para rifas expiradas, con ganador o en la papelera', () {
      final past = DateTime(2026, 12, 15);
      final alerts = build(rafflesData([
        raffleInfo(buildAlertRaffle(id: 1, date: past, status: 'expired')),
        raffleInfo(buildAlertRaffle(id: 2, date: past, winningNumber: '07')),
        raffleInfo(buildAlertRaffle(
          id: 3,
          date: past,
          deletedAt: DateTime(2026, 12, 16),
        )),
      ]));

      expect(alerts, isEmpty);
    });

    test('una pausada sin ganador sí cuenta como vencida', () {
      final alerts = build(rafflesData([
        raffleInfo(buildAlertRaffle(
          date: DateTime(2026, 12, 15),
          status: 'inactive',
        )),
      ]));

      expect(activeOf(alerts, AlertType.drawOverdue), hasLength(1));
    });
  });

  group('reservas sin pagar', () {
    test('dos días antes del sorteo se programa con el conteo', () {
      final alerts = build(rafflesData([
        raffleInfo(buildAlertRaffle(date: DateTime(2026, 12, 21))),
      ]));

      final unpaid = upcomingOf(alerts, AlertType.unpaidReservations).single;
      expect(unpaid.fireAt, DateTime(2026, 12, 19, 9));
      expect(unpaid.id, alertId(1, AlertSlot.unpaidBeforeDraw));
      expect(unpaid.channel, AlertChannel.payments);
      expect(
        unpaid.body,
        '5 números reservados sin pagar en «Rifa Moto». El sorteo es en 2 '
        'días.',
      );
    });

    test('cerca del sorteo sale en la app con la cifra para la etiqueta', () {
      final alerts = build(rafflesData([
        raffleInfo(buildAlertRaffle(date: DateTime(2026, 12, 19))),
      ]));

      final unpaid = activeOf(alerts, AlertType.unpaidReservations).single;
      expect(unpaid.count, 5);
      expect(
        unpaid.body,
        '5 reservas sin pagar en «Rifa Moto». El sorteo es en 2 días.',
      );
    });

    test('sin reservas no hay aviso', () {
      final alerts = build(rafflesData([
        raffleInfo(
          buildAlertRaffle(date: DateTime(2026, 12, 19)),
          reserved: 0,
        ),
      ]));

      expect(
        alerts.where((a) => a.type == AlertType.unpaidReservations),
        isEmpty,
      );
    });

    test('las que pasan de 3 días avisan aunque falte para el sorteo', () {
      final alerts = build(rafflesData([
        raffleInfo(
          buildAlertRaffle(date: DateTime(2026, 12, 30)),
          reserved: 2,
          reservedAt: [
            DateTime(2026, 12, 10), // una semana: vieja
            DateTime(2026, 12, 16, 12), // ayer: todavía no
          ],
        ),
      ]));

      expect(
        activeOf(alerts, AlertType.unpaidReservations).single.body,
        '2 reservas sin pagar en «Rifa Moto». 1 de ellas lleva más de 3 '
        'días.',
      );

      // La de ayer cumple tres días el 19 a las 12:00, después de las 9:00:
      // el recordatorio sale al día siguiente.
      final aged = upcomingOf(alerts, AlertType.unpaidReservations)
          .where((a) => a.id == alertId(1, AlertSlot.unpaidAged))
          .single;
      expect(aged.fireAt, DateTime(2026, 12, 20, 9));
      expect(
        aged.body,
        '2 reservas de «Rifa Moto» llevan más de 3 días sin pagar.',
      );
    });

    test('las reservas sin fecha cuentan como sin pagar pero no como viejas',
        () {
      final alerts = build(rafflesData([
        raffleInfo(
          buildAlertRaffle(date: DateTime(2026, 12, 30)),
          reserved: 3,
          // Reservas de antes de la migración: sin `reserved_at`.
          reservedAt: const [],
        ),
      ]));

      expect(activeOf(alerts, AlertType.unpaidReservations), isEmpty);
      expect(
        upcomingOf(alerts, AlertType.unpaidReservations).single.count,
        3,
      );
    });
  });

  group('sorteos entre participantes', () {
    GiveawayAlertInfo giveaway({
      required DateTime date,
      String status = 'pending',
      int participants = 24,
    }) {
      return GiveawayAlertInfo(
        id: 7,
        name: 'Navidad',
        drawDate: date,
        status: status,
        participants: participants,
      );
    }

    test('el día del sorteo sale con los participantes', () {
      final alerts = build(AlertData(giveaways: [
        giveaway(date: DateTime(2026, 12, 17)),
      ]));

      final today = activeOf(alerts, AlertType.giveawayToday).single;
      expect(today.body, 'Hoy es el sorteo «Navidad»: 24 participantes.');
      expect(today.target, const AlertTarget.giveaway(7));
      expect(today.id, alertId(7, AlertSlot.giveawayToday));
    });

    test('vencido y pendiente sigue en la app', () {
      final alerts = build(AlertData(giveaways: [
        giveaway(date: DateTime(2026, 12, 15)),
      ]));

      final overdue = activeOf(alerts, AlertType.giveawayToday).single;
      expect(overdue.title, 'Sorteo pendiente: Navidad');
      expect(
          overdue.body, contains('era el 15 de diciembre y sigue pendiente'));
    });

    test('completado o cancelado no avisa', () {
      final alerts = build(AlertData(giveaways: [
        giveaway(date: DateTime(2026, 12, 17), status: 'completed'),
        giveaway(date: DateTime(2026, 12, 17), status: 'cancelled'),
      ]));

      expect(alerts, isEmpty);
    });

    test('uno futuro se programa a la hora del recordatorio', () {
      final alerts = build(AlertData(giveaways: [
        giveaway(date: DateTime(2026, 12, 24)),
      ]));

      expect(
        upcomingOf(alerts, AlertType.giveawayToday).single.fireAt,
        DateTime(2026, 12, 24, 9),
      );
    });
  });

  group('papelera por vencer', () {
    test('se programa 3 días antes de borrarse', () {
      final alerts = build(AlertData(trash: [
        TrashedRaffleInfo(
          id: 4,
          name: 'Rifa vieja',
          deletedAt: DateTime(2026, 12, 10, 10),
        ),
      ]));

      final phone = upcomingOf(alerts, AlertType.trashExpiring).single;
      // 30 días: se borra el 9 de enero; el aviso, el 6 a las 9:00.
      expect(phone.fireAt, DateTime(2027, 1, 6, 9));
      expect(
        phone.body,
        'La rifa «Rifa vieja» se borrará de la papelera en 3 días. '
        'Restáurala si todavía la necesitas.',
      );
      expect(phone.target, const AlertTarget.trash());
      expect(phone.raffleId, 4);
    });

    test('dentro de los últimos 3 días sale en la app con lo que falta', () {
      final alerts = build(AlertData(trash: [
        TrashedRaffleInfo(
          id: 4,
          name: 'Rifa vieja',
          deletedAt: DateTime(2026, 11, 19, 10),
        ),
      ]));

      expect(
        activeOf(alerts, AlertType.trashExpiring).single.body,
        contains('se borrará de la papelera en 2 días'),
      );
      expect(upcomingOf(alerts, AlertType.trashExpiring), isEmpty);
    });
  });

  group('rifa agotada', () {
    test('solo en la app, nunca en el teléfono', () {
      final alerts = build(rafflesData([
        raffleInfo(
          buildAlertRaffle(date: DateTime(2026, 12, 30)),
          available: 0,
          reserved: 0,
          sold: 100,
        ),
      ]));

      final soldOut = activeOf(alerts, AlertType.soldOut).single;
      expect(
        soldOut.body,
        '¡Vendiste todos los números de «Rifa Moto»! Ya puedes sortear el '
        'ganador.',
      );
      expect(AlertType.soldOut.phone, isFalse);
    });

    test('con ganador no avisa', () {
      final alerts = build(rafflesData([
        raffleInfo(
          buildAlertRaffle(date: DateTime(2026, 12, 30), winningNumber: '5'),
          available: 0,
        ),
      ]));

      expect(alerts, isEmpty);
    });
  });

  group('tutorial nuevo', () {
    test('avisa si el último video no se ha visto', () {
      final alerts = build(const AlertData(
        latestTutorial: TutorialInfo(id: 'abc', title: 'Cómo vender'),
      ));

      final tutorial = activeOf(alerts, AlertType.newTutorial).single;
      expect(tutorial.target, const AlertTarget.help());
      expect(tutorial.body, contains('«Cómo vender»'));
      expect(tutorial.body, contains('«Ayuda»'));
    });

    test('no avisa si ya se vio', () {
      final alerts = build(const AlertData(
        latestTutorial: TutorialInfo(id: 'abc', title: 'Cómo vender'),
        lastSeenTutorialId: 'abc',
      ));

      expect(alerts, isEmpty);
    });
  });

  group('ajustes', () {
    test('un tipo apagado no sale ni en la app ni en el teléfono', () {
      final data = rafflesData([
        raffleInfo(buildAlertRaffle(date: DateTime(2026, 12, 15))),
        raffleInfo(buildAlertRaffle(id: 2, date: DateTime(2026, 12, 20))),
      ]);
      final settings = AlertSettings.defaults
          .withType(AlertType.drawOverdue, enabled: false);

      final alerts = build(data, settings: settings);
      expect(alerts.where((a) => a.type == AlertType.drawOverdue), isEmpty);
      expect(upcomingOf(alerts, AlertType.drawToday), isNotEmpty);
    });

    test('todo apagado no deja ningún aviso', () {
      final settings = AlertSettings(disabledTypes: AlertType.values.toSet());
      final alerts = build(
        rafflesData([
          raffleInfo(buildAlertRaffle(date: DateTime(2026, 12, 18))),
        ]),
        settings: settings,
      );

      expect(alerts, isEmpty);
    });
  });

  group('ids y destinos', () {
    test('los ids de una rifa no se repiten entre sus avisos programados', () {
      final alerts = build(rafflesData([
        raffleInfo(
          buildAlertRaffle(date: DateTime(2026, 12, 28)),
          reservedAt: [DateTime(2026, 12, 16)],
        ),
      ]));

      final ids = upcomingOf(alerts).map((a) => a.id).toList();
      expect(ids.toSet(), hasLength(ids.length));
    });

    test('una rifa y un sorteo con el mismo id no chocan', () {
      final alerts = build(AlertData(
        raffles: [raffleInfo(buildAlertRaffle(date: DateTime(2026, 12, 24)))],
        giveaways: [
          GiveawayAlertInfo(
            id: 1,
            name: 'Navidad',
            drawDate: DateTime(2026, 12, 24),
            status: 'pending',
            participants: 3,
          ),
        ],
      ));

      final ids = upcomingOf(alerts).map((a) => a.id).toList();
      expect(ids.toSet(), hasLength(ids.length));
    });

    test('el payload ida y vuelta', () {
      for (final target in const [
        AlertTarget.raffle(12),
        AlertTarget.giveaway(3),
        AlertTarget.trash(),
        AlertTarget.help(),
      ]) {
        expect(AlertTarget.fromPayload(target.toPayload()), target);
      }
      expect(const AlertTarget.raffle(12).toPayload(), 'raffle:12');
      for (final bad in [null, '', 'raffle', 'raffle:x', 'otro:1', 'trash:1']) {
        expect(AlertTarget.fromPayload(bad), isNull, reason: '$bad');
      }
    });

    test('los activos van primero y los urgentes arriba', () {
      final alerts = build(AlertData(
        raffles: [
          raffleInfo(
            buildAlertRaffle(id: 1, date: DateTime(2026, 12, 30)),
            available: 0,
            reserved: 0,
          ),
          raffleInfo(buildAlertRaffle(id: 2, date: DateTime(2026, 12, 15))),
        ],
      ));

      final active = alerts.activeAt(fixedNow);
      expect(active.first.type, AlertType.drawOverdue);
      expect(active.last.type, AlertType.soldOut);
      // Todos los activos antes que el primer programado.
      final firstUpcoming = alerts.indexWhere((a) => !a.isActiveAt(fixedNow));
      expect(firstUpcoming, active.length);
    });
  });
}
