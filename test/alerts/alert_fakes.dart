import 'package:raffle/features/alerts/data/alert_local_datasource.dart';
import 'package:raffle/features/alerts/data/notification_scheduler.dart';
import 'package:raffle/features/alerts/domain/alert_data.dart';
import 'package:raffle/features/raffles/domain/entities/raffle.dart';
import 'package:raffle/features/raffles/domain/entities/ticket_counts.dart';

import '../helpers/l10n.dart';

/// Jueves 17 de diciembre de 2026, 10:00, hora del teléfono.
final DateTime fixedNow = DateTime(2026, 12, 17, 10);

Raffle buildAlertRaffle({
  int id = 1,
  String name = 'Rifa Moto',
  required DateTime date,
  String status = 'active',
  String gameType = 'app',
  String? winningNumber,
  DateTime? deletedAt,
}) {
  final created = DateTime(2026, 12, 1);
  return Raffle(
    id: id,
    name: name,
    lotteryNumber: '',
    priceMinor: 100000,
    totalTickets: 100,
    status: status,
    createdAt: created,
    updatedAt: created,
    date: date,
    gameType: gameType,
    digitCount: 2,
    winningNumber: winningNumber,
    deletedAt: deletedAt,
  );
}

RaffleAlertInfo raffleInfo(
  Raffle raffle, {
  int available = 37,
  int reserved = 5,
  int sold = 58,
  List<DateTime> reservedAt = const [],
}) {
  return RaffleAlertInfo(
    raffle: raffle,
    counts: TicketCounts(available: available, reserved: reserved, sold: sold),
    reservedAt: reservedAt,
  );
}

/// Datos fijos en memoria: con el reloj falso de `testWidgets` la base real
/// nunca respondería.
class FakeAlertSource implements AlertSource {
  FakeAlertSource([this.data = const AlertData()]);

  AlertData data;

  @override
  Future<AlertData> load() async => data;
}

/// Plugin de notificaciones falso que recuerda lo que se le pidió.
class FakeNotificationGateway implements NotificationGateway {
  FakeNotificationGateway({this.granted = true, this.launch});

  bool granted;
  String? launch;
  final Map<int, ScheduledNotification> pending = {};
  final List<String> calls = [];
  int permissionRequests = 0;
  Set<int> failingIds = {};
  void Function(String? payload)? onTap;

  @override
  Future<void> initialize({
    required void Function(String? payload) onTap,
  }) async {
    calls.add('initialize');
    this.onTap = onTap;
  }

  @override
  Future<String?> launchPayload() async => launch;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return granted;
  }

  @override
  Future<void> openSystemSettings() async => calls.add('settings');

  @override
  Future<void> cancelPending() async {
    calls.add('cancel');
    pending.clear();
  }

  /// Idioma con el que se crearon los canales por última vez.
  String? channelsLocale;

  @override
  Future<void> createChannels(AppLocalizations l10n) async =>
      channelsLocale = l10n.localeName;

  @override
  Future<void> schedule(
    ScheduledNotification notification,
    AppLocalizations l10n,
  ) async {
    if (failingIds.contains(notification.id)) {
      throw StateError('rechazada');
    }
    calls.add('schedule:${notification.id}');
    pending[notification.id] = notification;
  }
}
