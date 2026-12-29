import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:raffle/core/l10n/l10n.dart';
import 'package:raffle/core/l10n/locale_cubit.dart';
import 'package:raffle/features/raffles/data/datasources/raffle_local_datasource.dart';
import 'package:raffle/features/raffles/data/repositories/raffle_repository_impl.dart';
import 'package:raffle/features/raffles/domain/repositories/raffle_repository.dart';
import 'package:raffle/features/raffles/presentation/bloc/raffle_bloc.dart';
import 'package:raffle/features/raffles/presentation/bloc/trash/trash_bloc.dart';
import 'package:raffle/features/giveaways/presentation/bloc/giveaway_bloc.dart';
import 'package:raffle/features/giveaways/data/repositories/giveaway_repository_impl.dart';
import 'package:raffle/features/giveaways/data/repositories/participant_repository_impl.dart';
import 'package:raffle/features/giveaways/data/datasources/giveaway_local_datasource.dart';
import 'package:raffle/features/giveaways/data/datasources/participant_local_datasource.dart';
import 'package:raffle/features/alerts/data/alert_local_datasource.dart';
import 'package:raffle/features/alerts/data/alert_settings_store.dart';
import 'package:raffle/features/alerts/data/flutter_local_notifications_gateway.dart';
import 'package:raffle/features/alerts/data/notification_scheduler.dart';
import 'package:raffle/features/alerts/presentation/alert_navigator.dart';
import 'package:raffle/features/alerts/presentation/alerts_cubit.dart';
import 'package:raffle/features/tutorials/data/youtube_playlist_feed.dart';

import 'features/giveaways/domain/use_cases/giveaway_use_cases.dart';
import 'features/giveaways/domain/use_cases/participant_usecases.dart';
import 'layout/main_layout.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Antes del primer frame: si se leyera después, quien eligió un idioma
  // distinto al del teléfono vería un parpadeo en el otro al abrir la app.
  final languageStore = LanguageStore();
  var language = AppLanguage.system;
  try {
    language = await languageStore.load();
  } catch (_) {
    // Sin preferencias legibles se sigue el idioma del teléfono.
  }

  // Las fuentes del póster van empaquetadas en google_fonts/ bajo licencia
  // OFL, que exige incluir el texto de la licencia en la app.
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString('google_fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(['google_fonts'], license);
  });

  final RaffleRepository raffleRepository = RaffleRepositoryImpl(
    raffleLocalDatasource: RaffleLocalDatasource.instance,
  );

  final giveawayRepository =
      GiveawayRepositoryImpl(GiveawayLocalDatasource.instance);
  final participantRepository =
      ParticipantRepositoryImpl(ParticipantLocalDatasource.instance);

  final giveawayUseCases = GiveawayUseCases(giveawayRepository);
  final participantUseCases = ParticipantUseCases(participantRepository);

  runApp(
    // `RaffleDetailsBloc` y `ParticipantBloc` no viven aquí a propósito: los
    // crea la ruta de detalle, uno por rifa o sorteo abierto. Cuando estaban
    // aquí, un diálogo montado en el Navigator raíz resolvía este bloc vacío
    // en vez del de la pantalla y el evento se perdía sin dar error.
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ParticipantUseCases>.value(
          value: participantUseCases,
        ),
        RepositoryProvider<AlertNavigator>(create: (_) => AlertNavigator()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => LocaleCubit(languageStore, initial: language),
          ),
          BlocProvider(create: (_) => RaffleBloc(raffleRepository)),
          BlocProvider(create: (_) => TrashBloc(raffleRepository)),
          BlocProvider(create: (_) => GiveawayBloc(giveawayUseCases)),
          // Global y no por pantalla: la campana, el banner, las etiquetas y
          // Ajustes leen la misma lista de avisos.
          BlocProvider(
            create: (_) => AlertsCubit(
              source: AlertLocalDatasource(),
              store: AlertSettingsStore(),
              scheduler:
                  NotificationScheduler(FlutterLocalNotificationsGateway()),
              loadTutorials: YoutubePlaylistFeed().fetch,
              trashRetention: trashRetention,
            ),
          ),
        ],
        child: const MyApp(),
      ),
    ),
  );
}

// Crear un widget global para manejar el teclado
class GlobalKeyboardDismissWrapper extends StatelessWidget {
  final Widget child;

  const GlobalKeyboardDismissWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        // Cerrar teclado en iOS y Android
        FocusScope.of(context).unfocus();
        // Forzar cierre específico para iOS
        SystemChannels.textInput.invokeMethod('TextInput.hide');
      },
      child: child,
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Raffle App',
      debugShowCheckedModeBanner: false,
      // Para abrir el destino de una notificación desde fuera del árbol.
      navigatorKey: appNavigatorKey,
      theme: AppTheme.darkTheme,
      // `null` sigue el idioma del teléfono. Si no es ninguno de los que
      // tenemos, Flutter usa el primero de la lista (ver l10n.yaml).
      locale: context.watch<LocaleCubit>().state.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      // Agregar el wrapper global aquí
      builder: (context, child) {
        // Para lo que da formato sin tener un `context`, como `Money`.
        Intl.defaultLocale = context.l10n.localeName;
        return GlobalKeyboardDismissWrapper(child: child ?? Container());
      },
      home: const MainLayout(),
    );
  }
}
