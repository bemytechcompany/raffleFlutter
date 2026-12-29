import 'dart:async';
import 'dart:ui';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:raffle/core/l10n/l10n.dart';
import 'package:raffle/features/tutorials/data/youtube_playlist_feed.dart';

import '../data/alert_local_datasource.dart';
import '../data/alert_settings_store.dart';
import '../data/notification_scheduler.dart';
import '../domain/alert_data.dart';
import '../domain/alert_rules.dart';
import '../domain/alert_settings.dart';
import '../domain/app_alert.dart';

class AlertsState extends Equatable {
  const AlertsState({
    this.active = const [],
    this.settings = AlertSettings.defaults,
    this.loaded = false,
  });

  /// Avisos que ya tocan, en orden de urgencia: los de la campana.
  final List<AppAlert> active;
  final AlertSettings settings;

  /// `false` hasta la primera lectura, para no mostrar «sin avisos» mientras
  /// carga.
  final bool loaded;

  int get count => active.length;

  /// Rifas vencidas sin ganador, para el banner del listado.
  int get overdueCount =>
      active.where((alert) => alert.type == AlertType.drawOverdue).length;

  /// Los avisos de una rifa, para las etiquetas de su tarjeta.
  List<AppAlert> alertsForRaffle(int raffleId) => active
      .where((alert) =>
          alert.raffleId == raffleId &&
          alert.target.kind == AlertTargetKind.raffle)
      .toList();

  AlertsState copyWith({
    List<AppAlert>? active,
    AlertSettings? settings,
    bool? loaded,
  }) {
    return AlertsState(
      active: active ?? this.active,
      settings: settings ?? this.settings,
      loaded: loaded ?? this.loaded,
    );
  }

  @override
  List<Object?> get props => [active, settings, loaded];
}

/// Avisos de la app y notificaciones del teléfono, desde una sola lista.
///
/// [refresh] recalcula los avisos de la campana; [sync] además reprograma el
/// teléfono. La app llama a `refresh` cada vez que cambian los listados y a
/// `sync` al arrancar, al pasar a segundo plano, al volver y al cambiar los
/// ajustes: como los datos solo cambian con la app abierta, sincronizar al
/// pausar deja programado el estado final.
class AlertsCubit extends Cubit<AlertsState> {
  AlertsCubit({
    required AlertSource source,
    required AlertSettingsStore store,
    NotificationScheduler? scheduler,
    Future<List<TutorialVideo>> Function()? loadTutorials,
    DateTime Function()? clock,
    this.trashRetention = const Duration(days: 30),
  })  : _source = source,
        _store = store,
        _scheduler = scheduler,
        _loadTutorials = loadTutorials,
        _clock = clock ?? DateTime.now,
        super(const AlertsState());

  final AlertSource _source;
  final AlertSettingsStore _store;
  final NotificationScheduler? _scheduler;
  final Future<List<TutorialVideo>> Function()? _loadTutorials;
  final DateTime Function() _clock;
  final Duration trashRetention;

  /// Idioma de los avisos. Lo fija la pantalla principal; el español es solo
  /// hasta que lo haga.
  AppLocalizations _l10n = lookupAppLocalizations(const Locale('es'));

  List<AppAlert> _upcoming = const [];
  TutorialInfo? _latestTutorial;
  bool _tutorialsRequested = false;

  Future<void>? _refreshing;
  bool _refreshAgain = false;

  /// Avisos futuros calculados en la última lectura.
  List<AppAlert> get upcoming => _upcoming;

  /// Notificaciones tocadas con la app abierta o en segundo plano.
  Stream<AlertTarget> get notificationTaps =>
      _scheduler?.taps ?? const Stream<AlertTarget>.empty();

  /// Cambia el idioma de los avisos.
  ///
  /// Las notificaciones ya programadas llevan el texto escrito, así que se
  /// vuelven a programar: si no, seguirían saliendo en el idioma anterior.
  Future<void> setLocalizations(AppLocalizations l10n) async {
    if (l10n.localeName == _l10n.localeName) return;
    _l10n = l10n;
    if (state.loaded || _refreshing != null) await sync();
  }

  /// Arranque: lee, programa y busca tutoriales nuevos en segundo plano.
  Future<void> start() async {
    _checkTutorials();
    await sync();
  }

  /// Recalcula los avisos de la app.
  ///
  /// Si llega otra petición mientras se calcula, se repite al terminar en vez
  /// de lanzar lecturas en paralelo: varios listados pueden cambiar a la vez.
  Future<void> refresh() {
    final running = _refreshing;
    if (running != null) {
      _refreshAgain = true;
      return running;
    }
    return _refreshing = _refreshLoop();
  }

  Future<void> _refreshLoop() async {
    try {
      do {
        _refreshAgain = false;
        await _refreshOnce();
      } while (_refreshAgain && !isClosed);
    } finally {
      // En el mismo paso que la última comprobación: una petición que llegue
      // justo después arranca una lectura nueva en vez de perderse.
      _refreshing = null;
    }
  }

  Future<void> _refreshOnce() async {
    try {
      final settings = await _store.load();
      final lastSeen = await _store.lastSeenTutorialId();
      final data = (await _source.load()).copyWith(
        latestTutorial: _latestTutorial,
        lastSeenTutorialId: lastSeen,
      );
      final now = _clock();
      final alerts = buildAlerts(
        now: now,
        data: data,
        settings: settings,
        l10n: _l10n,
        trashRetention: trashRetention,
      );
      _upcoming = alerts.upcomingAfter(now);
      if (isClosed) return;
      emit(AlertsState(
        active: alerts.activeAt(now),
        settings: settings,
        loaded: true,
      ));
    } catch (_) {
      // Si la lectura falla, la app sigue funcionando sin avisos: no es motivo
      // para romper la pantalla principal.
      if (!isClosed && !state.loaded) emit(state.copyWith(loaded: true));
    }
  }

  /// Recalcula y reprograma las notificaciones del teléfono.
  Future<void> sync() async {
    await refresh();
    final scheduler = _scheduler;
    if (scheduler == null) return;
    try {
      // Con el interruptor general apagado se programa una lista vacía, que
      // cancela lo pendiente.
      await scheduler.syncAll(
        state.settings.phoneEnabled ? _upcoming : const [],
        now: _clock(),
        l10n: _l10n,
      );
    } catch (_) {
      // Sin plugin (o si el sistema lo rechaza) la campana sigue sirviendo.
    }
  }

  Future<void> updateSettings(AlertSettings settings) async {
    await _store.save(settings);
    // Se publica ya para que el interruptor responda sin esperar a la base.
    if (!isClosed) emit(state.copyWith(settings: settings));
    await sync();
  }

  /// Enciende o apaga las notificaciones del teléfono.
  ///
  /// Al encenderlas pide el permiso del sistema; si se niega, se quedan
  /// apagadas para que el interruptor no prometa algo que no va a pasar.
  /// Devuelve si quedaron como se pidió.
  Future<bool> setPhoneEnabled(bool enabled) async {
    if (enabled && !await _requestPermission()) return false;
    await updateSettings(state.settings.copyWith(phoneEnabled: enabled));
    return true;
  }

  /// Si toca mostrar la explicación antes del permiso: hay algo que programar
  /// y nunca se preguntó.
  Future<bool> shouldAskPermission() async {
    if (_scheduler == null || isClosed) return false;
    if (!state.settings.phoneEnabled || _upcoming.isEmpty) return false;
    final hasPhoneAlert = _upcoming.any((alert) => alert.type.phone);
    return hasPhoneAlert && !await _store.wasPermissionAsked();
  }

  /// Respuesta a «¿Te avisamos el día del sorteo?».
  ///
  /// «Ahora no» apaga las notificaciones del teléfono en vez de dejarlas
  /// encendidas sin permiso: así Ajustes refleja lo que de verdad pasa, y ahí
  /// se pueden volver a encender.
  Future<void> answerPermissionPrompt({required bool accepted}) async {
    if (!accepted) {
      await _store.markPermissionAsked();
      await updateSettings(state.settings.copyWith(phoneEnabled: false));
      return;
    }
    final granted = await _requestPermission();
    await updateSettings(state.settings.copyWith(phoneEnabled: granted));
  }

  Future<bool> _requestPermission() async {
    await _store.markPermissionAsked();
    final scheduler = _scheduler;
    if (scheduler == null) return true;
    try {
      return await scheduler.requestPermission();
    } catch (_) {
      return false;
    }
  }

  Future<void> openSystemSettings() async {
    try {
      await _scheduler?.openSystemSettings();
    } catch (_) {
      // Si el sistema no tiene esa pantalla, no hay nada más que hacer.
    }
  }

  /// La sección de tutoriales ya se mostró: el aviso de video nuevo se va.
  Future<void> markTutorialsSeen(List<TutorialVideo> videos) async {
    final latest = latestTutorial(videos);
    if (latest == null) return;
    _latestTutorial = latest;
    await _store.setLastSeenTutorialId(latest.id);
    await refresh();
  }

  /// A dónde ir si la app se abrió tocando una notificación.
  Future<AlertTarget?> takeLaunchTarget() async {
    try {
      return await _scheduler?.launchTarget();
    } catch (_) {
      return null;
    }
  }

  /// Consulta la lista de YouTube una vez por sesión, sin bloquear nada.
  /// Sin internet simplemente no hay aviso de tutorial.
  void _checkTutorials() {
    final load = _loadTutorials;
    if (load == null || _tutorialsRequested) return;
    _tutorialsRequested = true;
    unawaited(() async {
      try {
        _latestTutorial = latestTutorial(await load());
        if (_latestTutorial != null && !isClosed) await refresh();
      } catch (_) {
        // Sin conexión: se intenta de nuevo en el próximo arranque.
      }
    }());
  }

  /// El video publicado más recientemente. El orden de la lista lo decide
  /// quien la edita en YouTube, así que no se toma el primero sin más.
  static TutorialInfo? latestTutorial(List<TutorialVideo> videos) {
    if (videos.isEmpty) return null;
    final latest = videos.reduce(
      (a, b) => b.published.isAfter(a.published) ? b : a,
    );
    return TutorialInfo(id: latest.id, title: latest.title);
  }
}
