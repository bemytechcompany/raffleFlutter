import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:raffle/features/giveaways/data/datasources/giveaway_local_datasource.dart';
import 'package:raffle/features/giveaways/domain/entities/giveaway.dart';
import 'package:raffle/features/giveaways/domain/use_cases/participant_usecases.dart';
import 'package:raffle/features/giveaways/presentation/bloc/participant_bloc.dart';
import 'package:raffle/features/giveaways/presentation/pages/giveaway_details_page.dart';
import 'package:raffle/features/help/presentation/help_page.dart';
import 'package:raffle/features/raffles/presentation/bloc/details/raffle_details_bloc.dart';
import 'package:raffle/features/raffles/presentation/bloc/raffle_bloc.dart';
import 'package:raffle/features/raffles/presentation/bloc/raffle_event.dart';
import 'package:raffle/features/raffles/presentation/bloc/trash/trash_bloc.dart';
import 'package:raffle/features/raffles/presentation/pages/raffle_details_page.dart';
import 'package:raffle/features/raffles/presentation/pages/settings_page.dart';
import 'package:raffle/features/tutorials/data/youtube_playlist_feed.dart';
import 'package:raffle/core/l10n/l10n.dart';

import '../domain/app_alert.dart';
import 'alerts_cubit.dart';
import 'pages/alerts_page.dart';

/// Navigator raíz de la app.
///
/// Global porque una notificación se puede tocar con cualquier pantalla
/// abierta, o con la app cerrada, y su destino se abre desde fuera del árbol
/// de widgets.
final GlobalKey<NavigatorState> appNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'app');

/// Lleva a donde apunta cada aviso.
///
/// Usa el contexto del Navigator raíz, que está por debajo de los blocs
/// globales: desde ahí se alcanzan `RaffleBloc`, `TrashBloc` y los casos de
/// uso aunque la llamada venga de una notificación.
class AlertNavigator {
  AlertNavigator({
    GlobalKey<NavigatorState>? navigatorKey,
    Future<Giveaway?> Function(int id)? loadGiveaway,
    Future<List<TutorialVideo>> Function()? loadTutorials,
  })  : navigatorKey = navigatorKey ?? appNavigatorKey,
        _loadGiveaway =
            loadGiveaway ?? GiveawayLocalDatasource.instance.getGiveawayById,
        _loadTutorials = loadTutorials;

  final GlobalKey<NavigatorState> navigatorKey;
  final Future<Giveaway?> Function(int id) _loadGiveaway;

  /// Por defecto la pantalla Ayuda lee la lista de YouTube. Las pruebas la
  /// cambian: con el reloj falso la red real nunca respondería.
  final Future<List<TutorialVideo>> Function()? _loadTutorials;

  /// La registra `MainLayout` para mostrar la pestaña de la papelera, que no
  /// es una ruta sino una pestaña suya.
  VoidCallback? onShowTrash;

  NavigatorState? get _navigator => navigatorKey.currentState;
  BuildContext? get _context => navigatorKey.currentContext;

  Future<void> openAlertsCenter() async {
    await _navigator?.push(MaterialPageRoute<void>(
      builder: (_) => AlertsPage(
        onOpen: openTarget,
        onMarkFinished: markRaffleFinished,
        onOpenSettings: openSettings,
      ),
    ));
  }

  Future<void> openSettings() async {
    await _navigator?.push(MaterialPageRoute<void>(
      builder: (_) => const SettingsPage(),
    ));
  }

  /// Pantalla Ayuda. Ver los tutoriales ahí apaga el aviso de video nuevo.
  Future<void> openHelp() async {
    final context = _context;
    final navigator = _navigator;
    if (context == null || navigator == null) return;
    final alerts = context.read<AlertsCubit>();
    await navigator.push(MaterialPageRoute<void>(
      builder: (_) => HelpPage(
        onTutorialsShown: alerts.markTutorialsSeen,
        loadTutorials: _loadTutorials,
      ),
    ));
  }

  Future<void> openTarget(AlertTarget target) async {
    switch (target.kind) {
      case AlertTargetKind.raffle:
        await _openRaffle(target.id!);
      case AlertTargetKind.giveaway:
        await _openGiveaway(target.id!);
      case AlertTargetKind.trash:
        _showTrash();
      case AlertTargetKind.help:
        await openHelp();
    }
  }

  /// La rifa vencida se da por terminada sin registrar ganador. Es el mismo
  /// cambio que «Expirar» en el menú de la tarjeta, y se deshace igual.
  void markRaffleFinished(int raffleId) {
    _context?.read<RaffleBloc>().add(
          UpdateRaffleStatusEvent(raffleId: raffleId, newStatus: 'expired'),
        );
  }

  /// Igual que al tocar la tarjeta en el listado: el detalle necesita su
  /// propio `RaffleDetailsBloc`, creado por la ruta.
  Future<void> _openRaffle(int raffleId) async {
    final context = _context;
    final navigator = _navigator;
    if (context == null || navigator == null) return;
    final bloc = context.read<RaffleBloc>();

    await navigator.push(MaterialPageRoute<void>(
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: bloc),
          BlocProvider(create: (_) => RaffleDetailsBloc(bloc.repository)),
        ],
        child: RaffleDetailsPage(raffleId: raffleId),
      ),
    ));
    // Al volver, el listado refleja lo que se vendió o sorteó en el detalle.
    bloc.add(const LoadRaffles());
  }

  Future<void> _openGiveaway(int giveawayId) async {
    final context = _context;
    final navigator = _navigator;
    if (context == null || navigator == null) return;
    final useCases = context.read<ParticipantUseCases>();
    final messenger = ScaffoldMessenger.maybeOf(context);
    final l10n = context.l10n;

    // Se lee de la base y no del listado: con la app recién abierta desde la
    // notificación, el listado puede no haber cargado todavía.
    final giveaway = await _loadGiveaway(giveawayId);
    if (giveaway == null) {
      messenger?.showSnackBar(
        SnackBar(content: Text(l10n.giveawayNotFound)),
      );
      return;
    }

    await navigator.push(MaterialPageRoute<void>(
      builder: (_) => BlocProvider(
        create: (_) => ParticipantBloc(useCases),
        child: GiveawayDetailsPage(giveaway: giveaway),
      ),
    ));
  }

  void _showTrash() {
    _navigator?.popUntil((route) => route.isFirst);
    _context?.read<TrashBloc>().add(const LoadTrash());
    onShowTrash?.call();
  }
}
