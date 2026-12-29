import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:raffle/core/l10n/l10n.dart';
import 'package:raffle/features/alerts/domain/app_alert.dart';
import 'package:raffle/features/alerts/presentation/alert_navigator.dart';
import 'package:raffle/features/alerts/presentation/alerts_cubit.dart';
import 'package:raffle/features/alerts/presentation/widgets/alert_indicators.dart';
import 'package:raffle/features/alerts/presentation/widgets/notification_rationale_dialog.dart';
import 'package:raffle/features/giveaways/presentation/bloc/giveaway_bloc.dart';
import 'package:raffle/features/giveaways/presentation/pages/giveaway_list_page.dart';
import 'package:raffle/features/raffles/presentation/bloc/raffle_bloc.dart';
import 'package:raffle/features/raffles/presentation/bloc/raffle_state.dart';
import 'package:raffle/features/raffles/presentation/bloc/trash/trash_bloc.dart';
import '../core/updates/update_prompt.dart';
import '../features/raffles/presentation/pages/raffle_list_page.dart';
import '../features/raffles/presentation/pages/trash_page.dart';

/// Una entrada del menú inferior: título, icono y pantalla, juntos.
///
/// Antes eran tres listas paralelas y se habían desincronizado: había cinco
/// pantallas registradas y solo tres botones, así que `HistoryPage` y
/// `SettingsPage` no se podían abrir. `SettingsPage` ya se abre desde el
/// engranaje de la barra; `HistoryPage` sigue pendiente de enlazar.
class _Destination {
  final String Function(AppLocalizations l10n) title;
  final IconData icon;
  final Widget page;

  const _Destination({
    required this.title,
    required this.icon,
    required this.page,
  });
}

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> with WidgetsBindingObserver {
  /// Posición de la papelera en el menú inferior.
  static const int _trashTab = 2;

  static final List<_Destination> _destinations = [
    _Destination(
      title: (l10n) => l10n.navRaffles,
      icon: Icons.confirmation_number,
      page: const RaffleListPage(),
    ),
    _Destination(
      title: (l10n) => l10n.navGiveaways,
      icon: Icons.card_giftcard,
      page: const GiveawaysListPage(),
    ),
    _Destination(
      title: (l10n) => l10n.navTrash,
      icon: Icons.delete,
      page: const TrashPage(),
    ),
  ];

  int _currentIndex = 0;

  late final AlertNavigator _navigator;
  late final AlertsCubit _alerts;
  StreamSubscription<AlertTarget>? _notificationTaps;
  bool _askingPermission = false;

  @override
  void initState() {
    super.initState();
    _navigator = context.read<AlertNavigator>();
    _alerts = context.read<AlertsCubit>();
    _navigator.onShowTrash = () {
      if (mounted) setState(() => _currentIndex = _trashTab);
    };
    WidgetsBinding.instance.addObserver(this);

    // Mantenimiento de arranque: vacía lo que lleve más de un mes en la
    // papelera para que no crezca sin límite.
    Future.microtask(() {
      if (!mounted) return;
      context.read<TrashBloc>().add(PurgeExpiredTrash());
    });

    // El aviso de actualización espera al primer frame: el diálogo necesita un
    // `Navigator` ya montado, y la consulta a Play no debe competir con el
    // arranque de la primera pantalla.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      maybePromptForUpdate(context);
      _startAlerts();
    });
  }

  /// También se llama al cambiar de idioma: los avisos y las notificaciones
  /// ya programadas pasan al nuevo.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _alerts.setLocalizations(context.l10n);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _notificationTaps?.cancel();
    _navigator.onShowTrash = null;
    super.dispose();
  }

  /// Avisos al arrancar: programa el teléfono y, si la app se abrió tocando
  /// una notificación, va directo a su rifa o sorteo.
  Future<void> _startAlerts() async {
    _notificationTaps = _alerts.notificationTaps.listen(_navigator.openTarget);
    await _alerts.start();
    final launchTarget = await _alerts.takeLaunchTarget();
    if (!mounted) return;
    if (launchTarget != null) {
      await _navigator.openTarget(launchTarget);
    } else {
      await _maybeAskPermission();
    }
  }

  /// Los datos solo cambian con la app abierta: al pasar a segundo plano se
  /// programa el estado final, y al volver se recalcula por si cambió el día.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _alerts.sync().then((_) => _maybeAskPermission());
      case AppLifecycleState.paused:
        _alerts.sync();
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        break;
    }
  }

  /// Cambió un listado (rifas, papelera o sorteos): la campana, el banner y
  /// las etiquetas se ponen al día.
  Future<void> _onDataChanged() async {
    await _alerts.refresh();
    await _maybeAskPermission();
  }

  /// La primera vez que hay algo que programar, explica para qué sirve el
  /// permiso antes de que lo pida el sistema. Solo una vez.
  Future<void> _maybeAskPermission() async {
    if (_askingPermission || !mounted) return;
    if (!await _alerts.shouldAskPermission()) return;
    _askingPermission = true;
    try {
      // Espera a que esta pantalla esté al frente: abierto sobre «Crear rifa»,
      // el `pop` con el que esa pantalla se cierra cerraría el diálogo.
      for (var i = 0; i < 20 && mounted && !_isOnTop; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
      if (!mounted || !_isOnTop) return;
      final accepted = await showNotificationRationale(context);
      await _alerts.answerPermissionPrompt(accepted: accepted);
    } finally {
      _askingPermission = false;
    }
  }

  bool get _isOnTop => ModalRoute.of(context)?.isCurrent ?? false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final destination = _destinations[_currentIndex];

    return MultiBlocListener(
      listeners: [
        BlocListener<RaffleBloc, RaffleState>(
          listenWhen: (_, current) => current is RaffleLoaded,
          listener: (_, __) => _onDataChanged(),
        ),
        BlocListener<TrashBloc, TrashState>(
          listenWhen: (_, current) => current is TrashLoaded,
          listener: (_, __) => _onDataChanged(),
        ),
        BlocListener<GiveawayBloc, GiveawayState>(
          listenWhen: (_, current) => current is GiveawayLoaded,
          listener: (_, __) => _onDataChanged(),
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: Text(destination.title(l10n)),
          actions: [
            BlocBuilder<AlertsCubit, AlertsState>(
              buildWhen: (previous, current) =>
                  previous.count != current.count,
              builder: (context, state) => AlertBellButton(
                count: state.count,
                onPressed: _navigator.openAlertsCenter,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.settings_outlined),
              tooltip: l10n.settings,
              onPressed: _navigator.openSettings,
            ),
            // En la barra principal y no dentro de ajustes: la política de
            // privacidad tiene que ser alcanzable desde cualquier pestaña para
            // pasar la revisión de las tiendas (Ayuda › Acerca de Raffle).
            // Ayuda reemplaza al antiguo «Acerca de» en vez de sumar un cuarto
            // ícono que apretaría la barra en teléfonos pequeños.
            IconButton(
              icon: const Icon(Icons.help_outline),
              tooltip: l10n.help,
              onPressed: _navigator.openHelp,
            ),
          ],
        ),
        body: IndexedStack(
          index: _currentIndex,
          children: [for (final d in _destinations) d.page],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          type: BottomNavigationBarType.fixed,
          items: [
            for (final d in _destinations)
              BottomNavigationBarItem(icon: Icon(d.icon), label: d.title(l10n)),
          ],
        ),
      ),
    );
  }
}
