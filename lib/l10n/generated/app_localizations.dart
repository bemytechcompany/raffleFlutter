import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('es'),
    Locale('en')
  ];

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get close;

  /// No description provided for @save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @saveChanges.
  ///
  /// In es, this message translates to:
  /// **'Guardar Cambios'**
  String get saveChanges;

  /// No description provided for @delete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get edit;

  /// No description provided for @add.
  ///
  /// In es, this message translates to:
  /// **'Agregar'**
  String get add;

  /// No description provided for @confirm.
  ///
  /// In es, this message translates to:
  /// **'Confirmar'**
  String get confirm;

  /// No description provided for @accept.
  ///
  /// In es, this message translates to:
  /// **'Aceptar'**
  String get accept;

  /// No description provided for @back.
  ///
  /// In es, this message translates to:
  /// **'Volver'**
  String get back;

  /// No description provided for @view.
  ///
  /// In es, this message translates to:
  /// **'Ver'**
  String get view;

  /// No description provided for @share.
  ///
  /// In es, this message translates to:
  /// **'Compartir'**
  String get share;

  /// No description provided for @download.
  ///
  /// In es, this message translates to:
  /// **'Descargar'**
  String get download;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @undo.
  ///
  /// In es, this message translates to:
  /// **'Deshacer'**
  String get undo;

  /// No description provided for @total.
  ///
  /// In es, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @name.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get name;

  /// No description provided for @contact.
  ///
  /// In es, this message translates to:
  /// **'Contacto'**
  String get contact;

  /// No description provided for @number.
  ///
  /// In es, this message translates to:
  /// **'Número'**
  String get number;

  /// No description provided for @numbers.
  ///
  /// In es, this message translates to:
  /// **'Números'**
  String get numbers;

  /// No description provided for @status.
  ///
  /// In es, this message translates to:
  /// **'Estado'**
  String get status;

  /// No description provided for @description.
  ///
  /// In es, this message translates to:
  /// **'Descripción'**
  String get description;

  /// No description provided for @prize.
  ///
  /// In es, this message translates to:
  /// **'Premio'**
  String get prize;

  /// No description provided for @fieldRequired.
  ///
  /// In es, this message translates to:
  /// **'Campo obligatorio'**
  String get fieldRequired;

  /// No description provided for @selectDate.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar fecha'**
  String get selectDate;

  /// No description provided for @firstPage.
  ///
  /// In es, this message translates to:
  /// **'Primera página'**
  String get firstPage;

  /// No description provided for @previousPage.
  ///
  /// In es, this message translates to:
  /// **'Página anterior'**
  String get previousPage;

  /// No description provided for @nextPage.
  ///
  /// In es, this message translates to:
  /// **'Página siguiente'**
  String get nextPage;

  /// No description provided for @lastPage.
  ///
  /// In es, this message translates to:
  /// **'Última página'**
  String get lastPage;

  /// No description provided for @pageOf.
  ///
  /// In es, this message translates to:
  /// **'Página {page} de {total}'**
  String pageOf(int page, int total);

  /// No description provided for @couldNotOpen.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir {target}'**
  String couldNotOpen(String target);

  /// No description provided for @errorWithDetail.
  ///
  /// In es, this message translates to:
  /// **'Error: {detail}'**
  String errorWithDetail(String detail);

  /// No description provided for @errorExporting.
  ///
  /// In es, this message translates to:
  /// **'Error al exportar: {detail}'**
  String errorExporting(String detail);

  /// No description provided for @errorSharing.
  ///
  /// In es, this message translates to:
  /// **'Error al compartir: {detail}'**
  String errorSharing(String detail);

  /// No description provided for @errorSomethingWrong.
  ///
  /// In es, this message translates to:
  /// **'Algo salió mal'**
  String get errorSomethingWrong;

  /// No description provided for @errorRaffleNotFound.
  ///
  /// In es, this message translates to:
  /// **'La rifa ya no existe.'**
  String get errorRaffleNotFound;

  /// No description provided for @errorRaffleNotLoaded.
  ///
  /// In es, this message translates to:
  /// **'No hay ninguna rifa cargada en esta pantalla.'**
  String get errorRaffleNotLoaded;

  /// No description provided for @errorNoParticipantsToDraw.
  ///
  /// In es, this message translates to:
  /// **'No hay participantes disponibles para sortear.'**
  String get errorNoParticipantsToDraw;

  /// No description provided for @galleryPermissionDenied.
  ///
  /// In es, this message translates to:
  /// **'Permiso de galería denegado'**
  String get galleryPermissionDenied;

  /// No description provided for @imageSavedToGallery.
  ///
  /// In es, this message translates to:
  /// **'Imagen guardada en la galería'**
  String get imageSavedToGallery;

  /// No description provided for @drawDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha del sorteo'**
  String get drawDate;

  /// No description provided for @drawDateIs.
  ///
  /// In es, this message translates to:
  /// **'Fecha del sorteo: {date}'**
  String drawDateIs(String date);

  /// No description provided for @dateIs.
  ///
  /// In es, this message translates to:
  /// **'Fecha: {date}'**
  String dateIs(String date);

  /// No description provided for @prizeIs.
  ///
  /// In es, this message translates to:
  /// **'Premio: {prize}'**
  String prizeIs(String prize);

  /// No description provided for @priceIs.
  ///
  /// In es, this message translates to:
  /// **'Precio: {price}'**
  String priceIs(String price);

  /// No description provided for @lotteryIs.
  ///
  /// In es, this message translates to:
  /// **'Lotería: {lottery}'**
  String lotteryIs(String lottery);

  /// No description provided for @rangeTo.
  ///
  /// In es, this message translates to:
  /// **'a'**
  String get rangeTo;

  /// No description provided for @rangeThrough.
  ///
  /// In es, this message translates to:
  /// **'al'**
  String get rangeThrough;

  /// No description provided for @statusAvailable.
  ///
  /// In es, this message translates to:
  /// **'Disponible'**
  String get statusAvailable;

  /// No description provided for @statusReserved.
  ///
  /// In es, this message translates to:
  /// **'Reservado'**
  String get statusReserved;

  /// No description provided for @statusSold.
  ///
  /// In es, this message translates to:
  /// **'Vendido'**
  String get statusSold;

  /// No description provided for @statusAvailablePlural.
  ///
  /// In es, this message translates to:
  /// **'Disponibles'**
  String get statusAvailablePlural;

  /// No description provided for @statusReservedPlural.
  ///
  /// In es, this message translates to:
  /// **'Reservados'**
  String get statusReservedPlural;

  /// No description provided for @statusSoldPlural.
  ///
  /// In es, this message translates to:
  /// **'Vendidos'**
  String get statusSoldPlural;

  /// No description provided for @numberCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 número} other{{count} números}}'**
  String numberCount(int count);

  /// No description provided for @unpaidReservationCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 reserva sin pagar} other{{count} reservas sin pagar}}'**
  String unpaidReservationCount(int count);

  /// No description provided for @navRaffles.
  ///
  /// In es, this message translates to:
  /// **'Rifas'**
  String get navRaffles;

  /// No description provided for @navGiveaways.
  ///
  /// In es, this message translates to:
  /// **'Sorteos'**
  String get navGiveaways;

  /// No description provided for @navTrash.
  ///
  /// In es, this message translates to:
  /// **'Papelera'**
  String get navTrash;

  /// No description provided for @settings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get settings;

  /// No description provided for @help.
  ///
  /// In es, this message translates to:
  /// **'Ayuda'**
  String get help;

  /// No description provided for @settingsLanguage.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In es, this message translates to:
  /// **'Automático'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsLanguageSystemHint.
  ///
  /// In es, this message translates to:
  /// **'Usa el idioma del teléfono'**
  String get settingsLanguageSystemHint;

  /// No description provided for @settingsLanguageSystemNow.
  ///
  /// In es, this message translates to:
  /// **'Automático ({language})'**
  String settingsLanguageSystemNow(String language);

  /// No description provided for @settingsNotifications.
  ///
  /// In es, this message translates to:
  /// **'Notificaciones'**
  String get settingsNotifications;

  /// No description provided for @settingsPhoneNotifications.
  ///
  /// In es, this message translates to:
  /// **'Notificaciones del teléfono'**
  String get settingsPhoneNotifications;

  /// No description provided for @settingsPhoneNotificationsHint.
  ///
  /// In es, this message translates to:
  /// **'Recordatorios aunque la app esté cerrada.'**
  String get settingsPhoneNotificationsHint;

  /// No description provided for @settingsReminderTime.
  ///
  /// In es, this message translates to:
  /// **'Hora del recordatorio'**
  String get settingsReminderTime;

  /// No description provided for @settingsWhichAlerts.
  ///
  /// In es, this message translates to:
  /// **'Qué avisos recibir'**
  String get settingsWhichAlerts;

  /// No description provided for @settingsWhichAlertsHint.
  ///
  /// In es, this message translates to:
  /// **'También deciden lo que se ve en la campana de avisos.'**
  String get settingsWhichAlertsHint;

  /// No description provided for @settingsNotificationsBlocked.
  ///
  /// In es, this message translates to:
  /// **'Para recibir avisos, permite las notificaciones de Raffle en los ajustes del teléfono.'**
  String get settingsNotificationsBlocked;

  /// No description provided for @settingsOpenSystem.
  ///
  /// In es, this message translates to:
  /// **'Abrir ajustes'**
  String get settingsOpenSystem;

  /// No description provided for @updateRequiredTitle.
  ///
  /// In es, this message translates to:
  /// **'Actualización necesaria'**
  String get updateRequiredTitle;

  /// No description provided for @updateRequiredBody.
  ///
  /// In es, this message translates to:
  /// **'Hay una versión nueva de la app. Actualiza para continuar y tener los últimos cambios.'**
  String get updateRequiredBody;

  /// No description provided for @updateAction.
  ///
  /// In es, this message translates to:
  /// **'Actualizar'**
  String get updateAction;

  /// No description provided for @alertChannelDraws.
  ///
  /// In es, this message translates to:
  /// **'Sorteos'**
  String get alertChannelDraws;

  /// No description provided for @alertChannelDrawsHint.
  ///
  /// In es, this message translates to:
  /// **'Recordatorios del día del sorteo y rifas que siguen sin ganador.'**
  String get alertChannelDrawsHint;

  /// No description provided for @alertChannelPayments.
  ///
  /// In es, this message translates to:
  /// **'Cobros'**
  String get alertChannelPayments;

  /// No description provided for @alertChannelPaymentsHint.
  ///
  /// In es, this message translates to:
  /// **'Números reservados que siguen sin pagar.'**
  String get alertChannelPaymentsHint;

  /// No description provided for @alertChannelTrash.
  ///
  /// In es, this message translates to:
  /// **'Papelera'**
  String get alertChannelTrash;

  /// No description provided for @alertChannelTrashHint.
  ///
  /// In es, this message translates to:
  /// **'Rifas que están por borrarse de la papelera.'**
  String get alertChannelTrashHint;

  /// No description provided for @alertTypeDrawTomorrow.
  ///
  /// In es, this message translates to:
  /// **'Sorteo mañana'**
  String get alertTypeDrawTomorrow;

  /// No description provided for @alertTypeDrawTomorrowHint.
  ///
  /// In es, this message translates to:
  /// **'El día anterior, con los números libres y las reservas sin pagar.'**
  String get alertTypeDrawTomorrowHint;

  /// No description provided for @alertTypeDrawToday.
  ///
  /// In es, this message translates to:
  /// **'Día del sorteo'**
  String get alertTypeDrawToday;

  /// No description provided for @alertTypeDrawTodayHint.
  ///
  /// In es, this message translates to:
  /// **'Para sortear o registrar el número ganador ese mismo día.'**
  String get alertTypeDrawTodayHint;

  /// No description provided for @alertTypeDrawOverdue.
  ///
  /// In es, this message translates to:
  /// **'Rifa vencida sin ganador'**
  String get alertTypeDrawOverdue;

  /// No description provided for @alertTypeDrawOverdueHint.
  ///
  /// In es, this message translates to:
  /// **'Si pasó la fecha y la rifa sigue sin número ganador.'**
  String get alertTypeDrawOverdueHint;

  /// No description provided for @alertTypeUnpaid.
  ///
  /// In es, this message translates to:
  /// **'Reservas sin pagar'**
  String get alertTypeUnpaid;

  /// No description provided for @alertTypeUnpaidHint.
  ///
  /// In es, this message translates to:
  /// **'Dos días antes del sorteo y cuando una reserva pasa de 3 días.'**
  String get alertTypeUnpaidHint;

  /// No description provided for @alertTypeGiveawayToday.
  ///
  /// In es, this message translates to:
  /// **'Sorteos entre participantes'**
  String get alertTypeGiveawayToday;

  /// No description provided for @alertTypeGiveawayTodayHint.
  ///
  /// In es, this message translates to:
  /// **'El día del sorteo y mientras siga pendiente.'**
  String get alertTypeGiveawayTodayHint;

  /// No description provided for @alertTypeTrashExpiring.
  ///
  /// In es, this message translates to:
  /// **'Papelera por vencer'**
  String get alertTypeTrashExpiring;

  /// No description provided for @alertTypeTrashExpiringHint.
  ///
  /// In es, this message translates to:
  /// **'Tres días antes de que una rifa se borre para siempre.'**
  String get alertTypeTrashExpiringHint;

  /// No description provided for @alertTypeSoldOut.
  ///
  /// In es, this message translates to:
  /// **'Rifa agotada'**
  String get alertTypeSoldOut;

  /// No description provided for @alertTypeSoldOutHint.
  ///
  /// In es, this message translates to:
  /// **'Cuando ya no quedan números libres. Solo en la app.'**
  String get alertTypeSoldOutHint;

  /// No description provided for @alertTypeNewTutorial.
  ///
  /// In es, this message translates to:
  /// **'Nuevos tutoriales'**
  String get alertTypeNewTutorial;

  /// No description provided for @alertTypeNewTutorialHint.
  ///
  /// In es, this message translates to:
  /// **'Cuando hay un video nuevo en «Ayuda». Solo en la app.'**
  String get alertTypeNewTutorialHint;

  /// No description provided for @alertDrawTomorrowTitle.
  ///
  /// In es, this message translates to:
  /// **'Sorteo mañana: {name}'**
  String alertDrawTomorrowTitle(String name);

  /// No description provided for @alertDrawTomorrowBody.
  ///
  /// In es, this message translates to:
  /// **'Mañana se juega «{name}». {stock}'**
  String alertDrawTomorrowBody(String name, String stock);

  /// No description provided for @alertDrawTodayTitle.
  ///
  /// In es, this message translates to:
  /// **'Sorteo hoy: {name}'**
  String alertDrawTodayTitle(String name);

  /// No description provided for @alertDrawTodayLotteryBody.
  ///
  /// In es, this message translates to:
  /// **'Hoy se juega «{name}». Cuando salga el resultado, registra el número que salió.'**
  String alertDrawTodayLotteryBody(String name);

  /// No description provided for @alertDrawTodayAppBody.
  ///
  /// In es, this message translates to:
  /// **'Hoy es el sorteo de «{name}». Ya puedes sortear el ganador.'**
  String alertDrawTodayAppBody(String name);

  /// No description provided for @alertOverdueTitle.
  ///
  /// In es, this message translates to:
  /// **'Rifa sin número ganador: {name}'**
  String alertOverdueTitle(String name);

  /// No description provided for @alertOverdueBody.
  ///
  /// In es, this message translates to:
  /// **'La rifa «{name}» se jugó el {date} y aún no tiene número ganador.'**
  String alertOverdueBody(String name, String date);

  /// No description provided for @alertSoldOutTitle.
  ///
  /// In es, this message translates to:
  /// **'Rifa agotada: {name}'**
  String alertSoldOutTitle(String name);

  /// No description provided for @alertSoldOutLotteryBody.
  ///
  /// In es, this message translates to:
  /// **'¡Vendiste todos los números de «{name}»! Registra el número ganador cuando salga el resultado.'**
  String alertSoldOutLotteryBody(String name);

  /// No description provided for @alertSoldOutAppBody.
  ///
  /// In es, this message translates to:
  /// **'¡Vendiste todos los números de «{name}»! Ya puedes sortear el ganador.'**
  String alertSoldOutAppBody(String name);

  /// No description provided for @alertSoldOutUnpaidBody.
  ///
  /// In es, this message translates to:
  /// **'Ya no quedan números libres en «{name}». Falta cobrar {count, plural, =1{1 reserva} other{{count} reservas}}.'**
  String alertSoldOutUnpaidBody(String name, int count);

  /// No description provided for @alertUnpaidTitle.
  ///
  /// In es, this message translates to:
  /// **'Reservas sin pagar: {name}'**
  String alertUnpaidTitle(String name);

  /// No description provided for @alertUnpaidBeforeDrawBody.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 número reservado} other{{count} números reservados}} sin pagar en «{name}». El sorteo es en {days} días.'**
  String alertUnpaidBeforeDrawBody(int count, String name, int days);

  /// No description provided for @alertUnpaidAgedBody.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 reserva de «{name}» lleva} other{{count} reservas de «{name}» llevan}} más de 3 días sin pagar.'**
  String alertUnpaidAgedBody(int count, String name);

  /// No description provided for @alertUnpaidIn.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 reserva sin pagar} other{{count} reservas sin pagar}} en «{name}».'**
  String alertUnpaidIn(int count, String name);

  /// No description provided for @alertDrawIn.
  ///
  /// In es, this message translates to:
  /// **'{days, plural, =0{El sorteo es hoy.} =1{El sorteo es mañana.} other{El sorteo es en {days} días.}}'**
  String alertDrawIn(int days);

  /// No description provided for @alertAllAged.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Lleva más de 3 días.} other{Todas llevan más de 3 días.}}'**
  String alertAllAged(int count);

  /// No description provided for @alertSomeAged.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 de ellas lleva más de 3 días.} other{{count} de ellas llevan más de 3 días.}}'**
  String alertSomeAged(int count);

  /// No description provided for @alertFreeNumbers.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Ya no quedan números libres} =1{Queda 1 número libre} other{Quedan {count} números libres}}'**
  String alertFreeNumbers(int count);

  /// No description provided for @alertStockFree.
  ///
  /// In es, this message translates to:
  /// **'{free}.'**
  String alertStockFree(String free);

  /// No description provided for @alertStockFreeAndUnpaid.
  ///
  /// In es, this message translates to:
  /// **'{free} y {unpaid}.'**
  String alertStockFreeAndUnpaid(String free, String unpaid);

  /// No description provided for @alertStockNoneButUnpaid.
  ///
  /// In es, this message translates to:
  /// **'{free}, pero hay {unpaid}.'**
  String alertStockNoneButUnpaid(String free, String unpaid);

  /// No description provided for @alertGiveawayParticipants.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{todavía no tiene participantes} =1{1 participante} other{{count} participantes}}'**
  String alertGiveawayParticipants(int count);

  /// No description provided for @alertGiveawayTodayTitle.
  ///
  /// In es, this message translates to:
  /// **'Sorteo hoy: {name}'**
  String alertGiveawayTodayTitle(String name);

  /// No description provided for @alertGiveawayTodayBody.
  ///
  /// In es, this message translates to:
  /// **'Hoy es el sorteo «{name}»: {participants}.'**
  String alertGiveawayTodayBody(String name, String participants);

  /// No description provided for @alertGiveawayPendingTitle.
  ///
  /// In es, this message translates to:
  /// **'Sorteo pendiente: {name}'**
  String alertGiveawayPendingTitle(String name);

  /// No description provided for @alertGiveawayPendingBody.
  ///
  /// In es, this message translates to:
  /// **'El sorteo «{name}» era el {date} y sigue pendiente: {participants}.'**
  String alertGiveawayPendingBody(
      String name, String date, String participants);

  /// No description provided for @alertTrashTitle.
  ///
  /// In es, this message translates to:
  /// **'Papelera: {name}'**
  String alertTrashTitle(String name);

  /// No description provided for @alertTrashBody.
  ///
  /// In es, this message translates to:
  /// **'{days, plural, =0{La rifa «{name}» se borrará de la papelera hoy.} =1{La rifa «{name}» se borrará de la papelera mañana.} other{La rifa «{name}» se borrará de la papelera en {days} días.}} Restáurala si todavía la necesitas.'**
  String alertTrashBody(int days, String name);

  /// No description provided for @alertNewTutorialTitle.
  ///
  /// In es, this message translates to:
  /// **'Nuevo tutorial'**
  String get alertNewTutorialTitle;

  /// No description provided for @alertNewTutorialBody.
  ///
  /// In es, this message translates to:
  /// **'Hay un video nuevo en «Ayuda»: «{title}».'**
  String alertNewTutorialBody(String title);

  /// No description provided for @alerts.
  ///
  /// In es, this message translates to:
  /// **'Avisos'**
  String get alerts;

  /// No description provided for @alertsLoading.
  ///
  /// In es, this message translates to:
  /// **'Cargando avisos'**
  String get alertsLoading;

  /// No description provided for @alertsPendingCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin avisos pendientes} =1{1 aviso pendiente} other{{count} avisos pendientes}}'**
  String alertsPendingCount(int count);

  /// No description provided for @alertsView.
  ///
  /// In es, this message translates to:
  /// **'Ver avisos'**
  String get alertsView;

  /// No description provided for @alertsEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'No tienes avisos pendientes.'**
  String get alertsEmptyTitle;

  /// No description provided for @alertsEmptyBody.
  ///
  /// In es, this message translates to:
  /// **'Aquí verás los sorteos de hoy y de mañana, las rifas sin número ganador y las reservas sin pagar.'**
  String get alertsEmptyBody;

  /// No description provided for @alertsMarkFinished.
  ///
  /// In es, this message translates to:
  /// **'Marcar como finalizada'**
  String get alertsMarkFinished;

  /// No description provided for @alertsMarkedFinished.
  ///
  /// In es, this message translates to:
  /// **'La rifa quedó marcada como finalizada.'**
  String get alertsMarkedFinished;

  /// No description provided for @alertsOpenRaffle.
  ///
  /// In es, this message translates to:
  /// **'Abrir rifa'**
  String get alertsOpenRaffle;

  /// No description provided for @alertsOpenGiveaway.
  ///
  /// In es, this message translates to:
  /// **'Abrir sorteo'**
  String get alertsOpenGiveaway;

  /// No description provided for @alertsGoToTrash.
  ///
  /// In es, this message translates to:
  /// **'Ir a la papelera'**
  String get alertsGoToTrash;

  /// No description provided for @alertsViewTutorials.
  ///
  /// In es, this message translates to:
  /// **'Ver tutoriales'**
  String get alertsViewTutorials;

  /// No description provided for @alertsOverdueBanner.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 rifa espera su número ganador} other{{count} rifas esperan su número ganador}}'**
  String alertsOverdueBanner(int count);

  /// No description provided for @alertChipDrawToday.
  ///
  /// In es, this message translates to:
  /// **'Sorteo hoy'**
  String get alertChipDrawToday;

  /// No description provided for @alertChipDrawTomorrow.
  ///
  /// In es, this message translates to:
  /// **'Sorteo mañana'**
  String get alertChipDrawTomorrow;

  /// No description provided for @alertChipOverdue.
  ///
  /// In es, this message translates to:
  /// **'Vencida sin ganador'**
  String get alertChipOverdue;

  /// No description provided for @alertRationaleTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Te avisamos el día del sorteo?'**
  String get alertRationaleTitle;

  /// No description provided for @alertRationaleBody.
  ///
  /// In es, this message translates to:
  /// **'Te recordamos el día anterior y el día del sorteo, las reservas sin pagar y las rifas que se queden sin número ganador. Puedes cambiarlo cuando quieras en Ajustes.'**
  String get alertRationaleBody;

  /// No description provided for @alertRationaleLater.
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get alertRationaleLater;

  /// No description provided for @alertRationaleEnable.
  ///
  /// In es, this message translates to:
  /// **'Activar'**
  String get alertRationaleEnable;

  /// No description provided for @giveawayNotFound.
  ///
  /// In es, this message translates to:
  /// **'Ese sorteo ya no existe.'**
  String get giveawayNotFound;

  /// No description provided for @giveawayNew.
  ///
  /// In es, this message translates to:
  /// **'Nuevo sorteo'**
  String get giveawayNew;

  /// No description provided for @giveawayCreateTitle.
  ///
  /// In es, this message translates to:
  /// **'🎁 Crear Sorteo'**
  String get giveawayCreateTitle;

  /// No description provided for @giveawayCreate.
  ///
  /// In es, this message translates to:
  /// **'Crear Sorteo'**
  String get giveawayCreate;

  /// No description provided for @giveawayNewHeading.
  ///
  /// In es, this message translates to:
  /// **'Nuevo Sorteo'**
  String get giveawayNewHeading;

  /// No description provided for @giveawayName.
  ///
  /// In es, this message translates to:
  /// **'Nombre del Sorteo'**
  String get giveawayName;

  /// No description provided for @giveawayDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha del sorteo'**
  String get giveawayDate;

  /// No description provided for @giveawayEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar Sorteo'**
  String get giveawayEdit;

  /// No description provided for @giveawayNameRequired.
  ///
  /// In es, this message translates to:
  /// **'El nombre es obligatorio'**
  String get giveawayNameRequired;

  /// No description provided for @giveawayDelete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar Sorteo'**
  String get giveawayDelete;

  /// No description provided for @giveawayDeleteConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Seguro que quieres eliminar \"{name}\"? Se borrarán también sus participantes y no se puede deshacer.'**
  String giveawayDeleteConfirm(String name);

  /// No description provided for @giveawayEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay sorteos todavía.'**
  String get giveawayEmpty;

  /// No description provided for @giveawayOptions.
  ///
  /// In es, this message translates to:
  /// **'Opciones del sorteo'**
  String get giveawayOptions;

  /// No description provided for @giveawayChangeStatus.
  ///
  /// In es, this message translates to:
  /// **'Cambiar estado del sorteo'**
  String get giveawayChangeStatus;

  /// No description provided for @giveawayStatusPending.
  ///
  /// In es, this message translates to:
  /// **'Pendiente'**
  String get giveawayStatusPending;

  /// No description provided for @giveawayStatusCompleted.
  ///
  /// In es, this message translates to:
  /// **'Completado'**
  String get giveawayStatusCompleted;

  /// No description provided for @giveawayStatusCancelled.
  ///
  /// In es, this message translates to:
  /// **'Cancelado'**
  String get giveawayStatusCancelled;

  /// No description provided for @giveawayReset.
  ///
  /// In es, this message translates to:
  /// **'Reiniciar'**
  String get giveawayReset;

  /// No description provided for @giveawayResetTitle.
  ///
  /// In es, this message translates to:
  /// **'Reiniciar Sorteo'**
  String get giveawayResetTitle;

  /// No description provided for @giveawayResetConfirm.
  ///
  /// In es, this message translates to:
  /// **'Se borrarán los ganadores, los premios y la preselección. Los participantes se conservan.'**
  String get giveawayResetConfirm;

  /// No description provided for @giveawayDrawWinner.
  ///
  /// In es, this message translates to:
  /// **'Sortear Ganador'**
  String get giveawayDrawWinner;

  /// No description provided for @giveawayWinnerSelected.
  ///
  /// In es, this message translates to:
  /// **'🏆 ¡Ganador seleccionado exitosamente!'**
  String get giveawayWinnerSelected;

  /// No description provided for @giveawayPreselect.
  ///
  /// In es, this message translates to:
  /// **'Preseleccionar'**
  String get giveawayPreselect;

  /// No description provided for @giveawayPreselectTitle.
  ///
  /// In es, this message translates to:
  /// **'Preseleccionar Participantes'**
  String get giveawayPreselectTitle;

  /// No description provided for @giveawayPreselectCount.
  ///
  /// In es, this message translates to:
  /// **'Número a preseleccionar'**
  String get giveawayPreselectCount;

  /// No description provided for @giveawayPreselected.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{🎯 Se preseleccionó 1 participante} other{🎯 Se preseleccionaron {count} participantes}}'**
  String giveawayPreselected(int count);

  /// No description provided for @giveawayAwardGold.
  ///
  /// In es, this message translates to:
  /// **'🏆 Ganador de Oro'**
  String get giveawayAwardGold;

  /// No description provided for @giveawayAwardSilver.
  ///
  /// In es, this message translates to:
  /// **'🥈 Ganador de Plata'**
  String get giveawayAwardSilver;

  /// No description provided for @giveawayAwardBronze.
  ///
  /// In es, this message translates to:
  /// **'🥉 Ganador de Bronce'**
  String get giveawayAwardBronze;

  /// No description provided for @giveawayAwardSpecial.
  ///
  /// In es, this message translates to:
  /// **'🎖️ Reconocimiento Especial'**
  String get giveawayAwardSpecial;

  /// No description provided for @giveawayAwardWinner.
  ///
  /// In es, this message translates to:
  /// **'🎉 ¡Ganador!'**
  String get giveawayAwardWinner;

  /// No description provided for @giveawayStatParticipants.
  ///
  /// In es, this message translates to:
  /// **'Participantes'**
  String get giveawayStatParticipants;

  /// No description provided for @giveawayStatPreselected.
  ///
  /// In es, this message translates to:
  /// **'Preseleccionados'**
  String get giveawayStatPreselected;

  /// No description provided for @giveawayStatWinners.
  ///
  /// In es, this message translates to:
  /// **'Ganadores'**
  String get giveawayStatWinners;

  /// No description provided for @participantNew.
  ///
  /// In es, this message translates to:
  /// **'Nuevo Participante'**
  String get participantNew;

  /// No description provided for @participantAddTitle.
  ///
  /// In es, this message translates to:
  /// **'👤 Agregar Participante'**
  String get participantAddTitle;

  /// No description provided for @participantFieldsRequired.
  ///
  /// In es, this message translates to:
  /// **'⚠️ Por favor completa todos los campos'**
  String get participantFieldsRequired;

  /// No description provided for @participantAdded.
  ///
  /// In es, this message translates to:
  /// **'✅ Participante agregado exitosamente'**
  String get participantAdded;

  /// No description provided for @participantEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay participantes aún.'**
  String get participantEmpty;

  /// No description provided for @helpOtherProducts.
  ///
  /// In es, this message translates to:
  /// **'Otros productos de BEMYTECH'**
  String get helpOtherProducts;

  /// No description provided for @helpAboutRaffle.
  ///
  /// In es, this message translates to:
  /// **'Acerca de Raffle'**
  String get helpAboutRaffle;

  /// No description provided for @helpAboutRaffleHint.
  ///
  /// In es, this message translates to:
  /// **'Privacidad, términos y raffle.bemytech.io'**
  String get helpAboutRaffleHint;

  /// No description provided for @helpSupportSemantics.
  ///
  /// In es, this message translates to:
  /// **'Escribir a soporte por WhatsApp'**
  String get helpSupportSemantics;

  /// No description provided for @helpSupportTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Necesitas ayuda?'**
  String get helpSupportTitle;

  /// No description provided for @helpSupportHint.
  ///
  /// In es, this message translates to:
  /// **'Escríbenos por WhatsApp'**
  String get helpSupportHint;

  /// No description provided for @helpSupportGreeting.
  ///
  /// In es, this message translates to:
  /// **'Hola BEMYTECH, necesito ayuda con Raffle'**
  String get helpSupportGreeting;

  /// No description provided for @promoSemantics.
  ///
  /// In es, this message translates to:
  /// **'Publicidad de BEMYTECH. Castevo: gestiona todo tu negocio con castevo.com'**
  String get promoSemantics;

  /// No description provided for @promoLearnMore.
  ///
  /// In es, this message translates to:
  /// **'Conocer'**
  String get promoLearnMore;

  /// No description provided for @promoClose.
  ///
  /// In es, this message translates to:
  /// **'Cerrar publicidad'**
  String get promoClose;

  /// No description provided for @promoTitle.
  ///
  /// In es, this message translates to:
  /// **'Gestiona todo tu negocio'**
  String get promoTitle;

  /// No description provided for @promoSubtitle.
  ///
  /// In es, this message translates to:
  /// **'con castevo.com'**
  String get promoSubtitle;

  /// No description provided for @promoBy.
  ///
  /// In es, this message translates to:
  /// **'Un producto de BEMYTECH'**
  String get promoBy;

  /// No description provided for @promoCardBody.
  ///
  /// In es, this message translates to:
  /// **'Todo tu negocio, en un solo lugar: ventas, inventario y clientes.'**
  String get promoCardBody;

  /// No description provided for @promoVisit.
  ///
  /// In es, this message translates to:
  /// **'Visitar castevo.com'**
  String get promoVisit;

  /// No description provided for @tutorials.
  ///
  /// In es, this message translates to:
  /// **'Tutoriales'**
  String get tutorials;

  /// No description provided for @tutorialsTitle.
  ///
  /// In es, this message translates to:
  /// **'Tutoriales en video'**
  String get tutorialsTitle;

  /// No description provided for @tutorialsHint.
  ///
  /// In es, this message translates to:
  /// **'Videos cortos para sacarle el máximo provecho a la app.'**
  String get tutorialsHint;

  /// No description provided for @tutorialsLoading.
  ///
  /// In es, this message translates to:
  /// **'Cargando tutoriales'**
  String get tutorialsLoading;

  /// No description provided for @tutorialsLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar los tutoriales. Revisa tu conexión a internet.'**
  String get tutorialsLoadError;

  /// No description provided for @tutorialsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Pronto publicaremos tutoriales aquí.'**
  String get tutorialsEmpty;

  /// No description provided for @tutorialsViewAll.
  ///
  /// In es, this message translates to:
  /// **'Ver los {count} tutoriales'**
  String tutorialsViewAll(int count);

  /// No description provided for @tutorialsViewOnYoutube.
  ///
  /// In es, this message translates to:
  /// **'Ver todos en YouTube'**
  String get tutorialsViewOnYoutube;

  /// No description provided for @tutorialSemantics.
  ///
  /// In es, this message translates to:
  /// **'Video: {title}. Publicado el {date}'**
  String tutorialSemantics(String title, String date);

  /// No description provided for @about.
  ///
  /// In es, this message translates to:
  /// **'Acerca de'**
  String get about;

  /// No description provided for @aboutTagline.
  ///
  /// In es, this message translates to:
  /// **'Rifas y Sorteos'**
  String get aboutTagline;

  /// No description provided for @aboutDevelopedBy.
  ///
  /// In es, this message translates to:
  /// **'Desarrollada por BeMyTech'**
  String get aboutDevelopedBy;

  /// No description provided for @aboutPrivacy.
  ///
  /// In es, this message translates to:
  /// **'Política de privacidad'**
  String get aboutPrivacy;

  /// No description provided for @aboutTerms.
  ///
  /// In es, this message translates to:
  /// **'Términos y condiciones'**
  String get aboutTerms;

  /// No description provided for @aboutLocalData.
  ///
  /// In es, this message translates to:
  /// **'Los datos de tus rifas y sorteos se guardan solo en este dispositivo.'**
  String get aboutLocalData;

  /// No description provided for @raffleSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar por nombre o número de lotería...'**
  String get raffleSearchHint;

  /// No description provided for @raffleFilterAll.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get raffleFilterAll;

  /// No description provided for @raffleStatusActive.
  ///
  /// In es, this message translates to:
  /// **'Activa'**
  String get raffleStatusActive;

  /// No description provided for @raffleStatusInactive.
  ///
  /// In es, this message translates to:
  /// **'Inactiva'**
  String get raffleStatusInactive;

  /// No description provided for @raffleStatusExpired.
  ///
  /// In es, this message translates to:
  /// **'Expirada'**
  String get raffleStatusExpired;

  /// No description provided for @rafflePageOf.
  ///
  /// In es, this message translates to:
  /// **'Página {page} de {pages} ({total} rifas)'**
  String rafflePageOf(int page, int pages, int total);

  /// No description provided for @raffleRange.
  ///
  /// In es, this message translates to:
  /// **'Rifas {start}-{end}'**
  String raffleRange(int start, int end);

  /// No description provided for @raffleNoMatches.
  ///
  /// In es, this message translates to:
  /// **'No se encontraron rifas con los criterios de búsqueda.'**
  String get raffleNoMatches;

  /// No description provided for @raffleEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay rifas creadas.'**
  String get raffleEmpty;

  /// No description provided for @raffleDrawnInApp.
  ///
  /// In es, this message translates to:
  /// **'Sorteo en la app'**
  String get raffleDrawnInApp;

  /// No description provided for @rafflePercentSold.
  ///
  /// In es, this message translates to:
  /// **'{percent}% vendido'**
  String rafflePercentSold(String percent);

  /// No description provided for @raffleOptions.
  ///
  /// In es, this message translates to:
  /// **'Opciones de la rifa'**
  String get raffleOptions;

  /// No description provided for @raffleActivate.
  ///
  /// In es, this message translates to:
  /// **'Activar'**
  String get raffleActivate;

  /// No description provided for @rafflePause.
  ///
  /// In es, this message translates to:
  /// **'Pausar'**
  String get rafflePause;

  /// No description provided for @raffleExpire.
  ///
  /// In es, this message translates to:
  /// **'Expirar'**
  String get raffleExpire;

  /// No description provided for @raffleCreateTooltip.
  ///
  /// In es, this message translates to:
  /// **'Crear rifa'**
  String get raffleCreateTooltip;

  /// No description provided for @historyEmpty.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay historial.'**
  String get historyEmpty;

  /// No description provided for @raffleSelectDateError.
  ///
  /// In es, this message translates to:
  /// **'Por favor selecciona una fecha'**
  String get raffleSelectDateError;

  /// No description provided for @raffleCreateError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo crear la rifa: {detail}'**
  String raffleCreateError(String detail);

  /// No description provided for @raffleCreateTitle.
  ///
  /// In es, this message translates to:
  /// **'Crear Nueva Rifa'**
  String get raffleCreateTitle;

  /// No description provided for @raffleAddImage.
  ///
  /// In es, this message translates to:
  /// **'Toca para agregar una imagen'**
  String get raffleAddImage;

  /// No description provided for @raffleBasicInfo.
  ///
  /// In es, this message translates to:
  /// **'Información básica'**
  String get raffleBasicInfo;

  /// No description provided for @raffleName.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la Rifa'**
  String get raffleName;

  /// No description provided for @raffleNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Por favor ingresa un nombre'**
  String get raffleNameRequired;

  /// No description provided for @raffleTicketPrice.
  ///
  /// In es, this message translates to:
  /// **'Precio por Boleto'**
  String get raffleTicketPrice;

  /// No description provided for @rafflePriceRequired.
  ///
  /// In es, this message translates to:
  /// **'Por favor ingresa un precio'**
  String get rafflePriceRequired;

  /// No description provided for @raffleNumberInvalid.
  ///
  /// In es, this message translates to:
  /// **'Por favor ingresa un número válido'**
  String get raffleNumberInvalid;

  /// No description provided for @rafflePricePositive.
  ///
  /// In es, this message translates to:
  /// **'El precio debe ser mayor que 0'**
  String get rafflePricePositive;

  /// No description provided for @rafflePriceInvalid.
  ///
  /// In es, this message translates to:
  /// **'Por favor ingresa un precio válido'**
  String get rafflePriceInvalid;

  /// No description provided for @raffleDrawSettings.
  ///
  /// In es, this message translates to:
  /// **'Configuración del sorteo'**
  String get raffleDrawSettings;

  /// No description provided for @raffleDrawType.
  ///
  /// In es, this message translates to:
  /// **'Tipo de Sorteo'**
  String get raffleDrawType;

  /// No description provided for @raffleTypeIs.
  ///
  /// In es, this message translates to:
  /// **'Tipo de Rifa: {type}'**
  String raffleTypeIs(String type);

  /// No description provided for @raffleTypeApp.
  ///
  /// In es, this message translates to:
  /// **'Sorteo en la App'**
  String get raffleTypeApp;

  /// No description provided for @raffleTypeLottery.
  ///
  /// In es, this message translates to:
  /// **'Lotería Nacional'**
  String get raffleTypeLottery;

  /// No description provided for @raffleDigitCount.
  ///
  /// In es, this message translates to:
  /// **'Número de Dígitos'**
  String get raffleDigitCount;

  /// No description provided for @raffleDigitOption.
  ///
  /// In es, this message translates to:
  /// **'{digits} dígitos ({range})'**
  String raffleDigitOption(int digits, String range);

  /// No description provided for @raffleLotteryName.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la lotería'**
  String get raffleLotteryName;

  /// No description provided for @raffleLotteryNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Por favor ingresa el nombre de la lotería'**
  String get raffleLotteryNameRequired;

  /// No description provided for @raffleTotalTickets.
  ///
  /// In es, this message translates to:
  /// **'Total de Boletos'**
  String get raffleTotalTickets;

  /// No description provided for @raffleTotalTicketsRequired.
  ///
  /// In es, this message translates to:
  /// **'Por favor ingresa el total de boletos'**
  String get raffleTotalTicketsRequired;

  /// No description provided for @raffleMinTickets.
  ///
  /// In es, this message translates to:
  /// **'Debe haber al menos 1 boleto'**
  String get raffleMinTickets;

  /// No description provided for @raffleMaxTickets.
  ///
  /// In es, this message translates to:
  /// **'Máximo {max} boletos'**
  String raffleMaxTickets(int max);

  /// No description provided for @raffleSelectDrawDate.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar Fecha del Sorteo'**
  String get raffleSelectDrawDate;

  /// No description provided for @raffleCreating.
  ///
  /// In es, this message translates to:
  /// **'Creando…'**
  String get raffleCreating;

  /// No description provided for @raffleCreate.
  ///
  /// In es, this message translates to:
  /// **'Crear Rifa'**
  String get raffleCreate;

  /// No description provided for @raffleEditTitle.
  ///
  /// In es, this message translates to:
  /// **'✏️ Editar Rifa'**
  String get raffleEditTitle;

  /// No description provided for @raffleSoldCheckError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo revisar los números vendidos: {detail}'**
  String raffleSoldCheckError(String detail);

  /// No description provided for @prizeOptional.
  ///
  /// In es, this message translates to:
  /// **'Premio (opcional)'**
  String get prizeOptional;

  /// No description provided for @prizeHint.
  ///
  /// In es, this message translates to:
  /// **'Ej.: Moto Yamaha FZ 2025'**
  String get prizeHint;

  /// No description provided for @prizeHelper.
  ///
  /// In es, this message translates to:
  /// **'Sale en el boleto y en los mensajes.'**
  String get prizeHelper;

  /// No description provided for @priceChangeTitle.
  ///
  /// In es, this message translates to:
  /// **'Cambiar el precio'**
  String get priceChangeTitle;

  /// No description provided for @priceChangeCommitted.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 número vendido o apartado} other{{count} números vendidos o apartados}}'**
  String priceChangeCommitted(int count);

  /// No description provided for @priceChangeQuestionMixed.
  ///
  /// In es, this message translates to:
  /// **'Ya hay {what} a precios anteriores. ¿A qué precio quedan?'**
  String priceChangeQuestionMixed(String what);

  /// No description provided for @priceChangeQuestion.
  ///
  /// In es, this message translates to:
  /// **'Ya hay {what} a {price}. ¿A qué precio quedan?'**
  String priceChangeQuestion(String what, String price);

  /// No description provided for @priceChangeKeepMixed.
  ///
  /// In es, this message translates to:
  /// **'Mantener sus precios'**
  String get priceChangeKeepMixed;

  /// No description provided for @priceChangeKeep.
  ///
  /// In es, this message translates to:
  /// **'Mantener {price}'**
  String priceChangeKeep(String price);

  /// No description provided for @priceChangeKeepHint.
  ///
  /// In es, this message translates to:
  /// **'Recomendado. Solo las ventas nuevas usan {price}.'**
  String priceChangeKeepHint(String price);

  /// No description provided for @priceChangeApply.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Pasarlo a {price}} other{Pasar todos a {price}}}'**
  String priceChangeApply(int count, String price);

  /// No description provided for @priceChangeApplyHint.
  ///
  /// In es, this message translates to:
  /// **'Si el precio anterior fue un error. También cambia lo ya cobrado y apartado.'**
  String get priceChangeApplyHint;

  /// No description provided for @raffleWinnerIs.
  ///
  /// In es, this message translates to:
  /// **'Ganador: {number}'**
  String raffleWinnerIs(String number);

  /// No description provided for @raffleShareTooltip.
  ///
  /// In es, this message translates to:
  /// **'Compartir rifa'**
  String get raffleShareTooltip;

  /// No description provided for @raffleEditTooltip.
  ///
  /// In es, this message translates to:
  /// **'Editar rifa'**
  String get raffleEditTooltip;

  /// No description provided for @raffleChangeStatusTooltip.
  ///
  /// In es, this message translates to:
  /// **'Cambiar estado de la rifa'**
  String get raffleChangeStatusTooltip;

  /// No description provided for @raffleDelete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar Rifa'**
  String get raffleDelete;

  /// No description provided for @raffleDeleteConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Seguro que quieres eliminar esta rifa? Se moverá a la papelera y podrás restaurarla desde allí.'**
  String get raffleDeleteConfirm;

  /// No description provided for @statusChangeTitle.
  ///
  /// In es, this message translates to:
  /// **'Cambiar Estado'**
  String get statusChangeTitle;

  /// No description provided for @statusChangeHint.
  ///
  /// In es, this message translates to:
  /// **'Selecciona un nuevo estado para esta rifa'**
  String get statusChangeHint;

  /// No description provided for @statusActiveHint.
  ///
  /// In es, this message translates to:
  /// **'La rifa está activa y se pueden vender tickets'**
  String get statusActiveHint;

  /// No description provided for @statusInactiveHint.
  ///
  /// In es, this message translates to:
  /// **'Pausada temporalmente, no se venderán tickets'**
  String get statusInactiveHint;

  /// No description provided for @statusExpiredHint.
  ///
  /// In es, this message translates to:
  /// **'La rifa ha finalizado y ya no está disponible'**
  String get statusExpiredHint;

  /// No description provided for @summaryTitle.
  ///
  /// In es, this message translates to:
  /// **'Resumen Financiero'**
  String get summaryTitle;

  /// No description provided for @summaryTickets.
  ///
  /// In es, this message translates to:
  /// **'{count} Tickets'**
  String summaryTickets(int count);

  /// No description provided for @summaryGoal.
  ///
  /// In es, this message translates to:
  /// **'Meta De Ventas: '**
  String get summaryGoal;

  /// No description provided for @summaryCollected.
  ///
  /// In es, this message translates to:
  /// **'Cobrado'**
  String get summaryCollected;

  /// No description provided for @summaryPending.
  ///
  /// In es, this message translates to:
  /// **'Pendiente'**
  String get summaryPending;

  /// No description provided for @summaryTotalSales.
  ///
  /// In es, this message translates to:
  /// **'Total ventas: {amount}'**
  String summaryTotalSales(String amount);

  /// No description provided for @summarySemantics.
  ///
  /// In es, this message translates to:
  /// **'Resumen financiero. Meta de ventas: {goal}. Cobrado: {collected}, {collectedPercent}. Reservado: {reserved}, {reservedPercent}. Pendiente: {pending}, {pendingPercent}. Total ventas: {totalSales}. {tickets} tickets.'**
  String summarySemantics(
      String goal,
      String collected,
      String collectedPercent,
      String reserved,
      String reservedPercent,
      String pending,
      String pendingPercent,
      String totalSales,
      int tickets);

  /// No description provided for @buyers.
  ///
  /// In es, this message translates to:
  /// **'Compradores'**
  String get buyers;

  /// No description provided for @buyersViewList.
  ///
  /// In es, this message translates to:
  /// **'Ver lista'**
  String get buyersViewList;

  /// No description provided for @buyersSold.
  ///
  /// In es, this message translates to:
  /// **'Vendidas'**
  String get buyersSold;

  /// No description provided for @buyersReserved.
  ///
  /// In es, this message translates to:
  /// **'Reservadas'**
  String get buyersReserved;

  /// No description provided for @buyersSemantics.
  ///
  /// In es, this message translates to:
  /// **'Compradores. Total: {total}. Vendidas: {sold}. Reservadas: {reserved}. Ver lista'**
  String buyersSemantics(int total, int sold, int reserved);

  /// No description provided for @gridNoTicketsToDraw.
  ///
  /// In es, this message translates to:
  /// **'No hay boletos para sortear'**
  String get gridNoTicketsToDraw;

  /// No description provided for @gridConfirmWinner.
  ///
  /// In es, this message translates to:
  /// **'Confirmar Número Ganador'**
  String get gridConfirmWinner;

  /// No description provided for @gridConfirmWinnerIntro.
  ///
  /// In es, this message translates to:
  /// **'¿Deseas establecer este número como el ganador?'**
  String get gridConfirmWinnerIntro;

  /// No description provided for @gridWinningNumberIs.
  ///
  /// In es, this message translates to:
  /// **'Número ganador: {number}'**
  String gridWinningNumberIs(String number);

  /// No description provided for @gridWinningNumber.
  ///
  /// In es, this message translates to:
  /// **'Número Ganador'**
  String get gridWinningNumber;

  /// No description provided for @gridWinningNumberIntro.
  ///
  /// In es, this message translates to:
  /// **'El número ganador es:'**
  String get gridWinningNumberIntro;

  /// No description provided for @gridResetDraw.
  ///
  /// In es, this message translates to:
  /// **'Reiniciar Sorteo'**
  String get gridResetDraw;

  /// No description provided for @gridTicketRange.
  ///
  /// In es, this message translates to:
  /// **'Boletos {start}-{end}'**
  String gridTicketRange(String start, String end);

  /// No description provided for @gridSelectSeveral.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar varios'**
  String get gridSelectSeveral;

  /// No description provided for @gridAddByNumber.
  ///
  /// In es, this message translates to:
  /// **'Agregar por número'**
  String get gridAddByNumber;

  /// No description provided for @gridSearchNumber.
  ///
  /// In es, this message translates to:
  /// **'Buscar número'**
  String get gridSearchNumber;

  /// No description provided for @gridWinner.
  ///
  /// In es, this message translates to:
  /// **'Ganador'**
  String get gridWinner;

  /// No description provided for @gridViewWinner.
  ///
  /// In es, this message translates to:
  /// **'Ver Número Ganador'**
  String get gridViewWinner;

  /// No description provided for @gridDrawWinner.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar Número Ganador'**
  String get gridDrawWinner;

  /// No description provided for @gridRegisterWinner.
  ///
  /// In es, this message translates to:
  /// **'Registrar Número Ganador'**
  String get gridRegisterWinner;

  /// No description provided for @gridLotteryWinner.
  ///
  /// In es, this message translates to:
  /// **'Número ganador de la lotería'**
  String get gridLotteryWinner;

  /// No description provided for @gridContinue.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get gridContinue;

  /// No description provided for @gridExample.
  ///
  /// In es, this message translates to:
  /// **'Por ejemplo, {example}'**
  String gridExample(String example);

  /// No description provided for @gridDigitsError.
  ///
  /// In es, this message translates to:
  /// **'Escribe un número de {digits} cifras'**
  String gridDigitsError(int digits);

  /// No description provided for @gridNotInRaffle.
  ///
  /// In es, this message translates to:
  /// **'El número {number} no está en esta rifa'**
  String gridNotInRaffle(String number);

  /// No description provided for @gridConfirmLotteryIntro.
  ///
  /// In es, this message translates to:
  /// **'¿Este es el número que salió en la lotería?'**
  String get gridConfirmLotteryIntro;

  /// No description provided for @gridSelectedSemantics.
  ///
  /// In es, this message translates to:
  /// **'{label}, seleccionado'**
  String gridSelectedSemantics(String label);

  /// No description provided for @gridSoldSemantics.
  ///
  /// In es, this message translates to:
  /// **'vendido'**
  String get gridSoldSemantics;

  /// No description provided for @gridSoldToSemantics.
  ///
  /// In es, this message translates to:
  /// **'vendido a {buyer}'**
  String gridSoldToSemantics(String buyer);

  /// No description provided for @gridReservedSemantics.
  ///
  /// In es, this message translates to:
  /// **'reservado'**
  String get gridReservedSemantics;

  /// No description provided for @gridReservedForSemantics.
  ///
  /// In es, this message translates to:
  /// **'reservado para {buyer}'**
  String gridReservedForSemantics(String buyer);

  /// No description provided for @gridAvailableSemantics.
  ///
  /// In es, this message translates to:
  /// **'disponible'**
  String get gridAvailableSemantics;

  /// No description provided for @gridNumberSemantics.
  ///
  /// In es, this message translates to:
  /// **'Número {number}, {status}'**
  String gridNumberSemantics(String number, String status);

  /// No description provided for @gridNumberWinnerSemantics.
  ///
  /// In es, this message translates to:
  /// **'Número {number}, ganador, {status}'**
  String gridNumberWinnerSemantics(String number, String status);

  /// No description provided for @gridOpen.
  ///
  /// In es, this message translates to:
  /// **'Abrir'**
  String get gridOpen;

  /// No description provided for @gridNotANumber.
  ///
  /// In es, this message translates to:
  /// **'«{text}» no es un número'**
  String gridNotANumber(String text);

  /// No description provided for @gridNotNumbers.
  ///
  /// In es, this message translates to:
  /// **'No son números: {texts}'**
  String gridNotNumbers(String texts);

  /// No description provided for @gridQuoted.
  ///
  /// In es, this message translates to:
  /// **'«{text}»'**
  String gridQuoted(String text);

  /// No description provided for @gridAddHint.
  ///
  /// In es, this message translates to:
  /// **'Por ejemplo: 5, 12, 40-45'**
  String get gridAddHint;

  /// No description provided for @gridAddHelper.
  ///
  /// In es, this message translates to:
  /// **'Sepáralos con comas. Un rango va con guion: 40-45'**
  String get gridAddHelper;

  /// No description provided for @gridAddTooMany.
  ///
  /// In es, this message translates to:
  /// **'Puedes agregar hasta {max} números a la vez. Escríbelos en varias partes.'**
  String gridAddTooMany(int max);

  /// No description provided for @gridHolderSold.
  ///
  /// In es, this message translates to:
  /// **'Número vendido'**
  String get gridHolderSold;

  /// No description provided for @gridHolderSoldTo.
  ///
  /// In es, this message translates to:
  /// **'Vendido a {buyer}'**
  String gridHolderSoldTo(String buyer);

  /// No description provided for @gridHolderReserved.
  ///
  /// In es, this message translates to:
  /// **'Número reservado'**
  String get gridHolderReserved;

  /// No description provided for @gridHolderReservedFor.
  ///
  /// In es, this message translates to:
  /// **'Reservado para {buyer}'**
  String gridHolderReservedFor(String buyer);

  /// No description provided for @gridHolderNone.
  ///
  /// In es, this message translates to:
  /// **'Este número no se vendió'**
  String get gridHolderNone;

  /// No description provided for @selectionTitle.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Selecciona números} =1{1 seleccionado} other{{count} seleccionados}}'**
  String selectionTitle(int count);

  /// No description provided for @selectionExit.
  ///
  /// In es, this message translates to:
  /// **'Salir de la selección'**
  String get selectionExit;

  /// No description provided for @selectionHint.
  ///
  /// In es, this message translates to:
  /// **'Toca los números para seleccionarlos'**
  String get selectionHint;

  /// No description provided for @selectionTotalMixed.
  ///
  /// In es, this message translates to:
  /// **'{numbers} = {total}'**
  String selectionTotalMixed(String numbers, String total);

  /// No description provided for @selectionTotal.
  ///
  /// In es, this message translates to:
  /// **'{numbers} × {price} = {total}'**
  String selectionTotal(String numbers, String price, String total);

  /// No description provided for @selectionSemantics.
  ///
  /// In es, this message translates to:
  /// **'{title}: {numbers}. Total {total}'**
  String selectionSemantics(String title, String numbers, String total);

  /// No description provided for @selectionAssign.
  ///
  /// In es, this message translates to:
  /// **'Asignar a comprador'**
  String get selectionAssign;

  /// No description provided for @selectionSendTicket.
  ///
  /// In es, this message translates to:
  /// **'Enviar boleto'**
  String get selectionSendTicket;

  /// No description provided for @selectionMarkPaid.
  ///
  /// In es, this message translates to:
  /// **'Marcar pagados'**
  String get selectionMarkPaid;

  /// No description provided for @selectionRelease.
  ///
  /// In es, this message translates to:
  /// **'Liberar'**
  String get selectionRelease;

  /// No description provided for @numbersAndMore.
  ///
  /// In es, this message translates to:
  /// **'{numbers} y {count} más'**
  String numbersAndMore(String numbers, int count);

  /// No description provided for @numberNotInRaffle.
  ///
  /// In es, this message translates to:
  /// **'El {number} no está en esta rifa'**
  String numberNotInRaffle(String number);

  /// No description provided for @numbersNotInRaffle.
  ///
  /// In es, this message translates to:
  /// **'No están en esta rifa: {numbers}'**
  String numbersNotInRaffle(String numbers);

  /// No description provided for @numbersAdded.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 número agregado} other{{count} números agregados}}: {numbers}'**
  String numbersAdded(int count, String numbers);

  /// No description provided for @conflictLine.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{{numbers} es de {buyer}} other{{numbers} son de {buyer}}}'**
  String conflictLine(int count, String numbers, String buyer);

  /// No description provided for @conflictSomeoneElse.
  ///
  /// In es, this message translates to:
  /// **'otra persona'**
  String get conflictSomeoneElse;

  /// No description provided for @conflictMore.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{y 1 número de otras personas} other{y {count} números de otras personas}}'**
  String conflictMore(int count);

  /// No description provided for @assignConflictTitle.
  ///
  /// In es, this message translates to:
  /// **'Estos números ya tienen comprador'**
  String get assignConflictTitle;

  /// No description provided for @assignConflictBody.
  ///
  /// In es, this message translates to:
  /// **'{conflicts}\n\n¿Reemplazarlos por {name}?'**
  String assignConflictBody(String conflicts, String name);

  /// No description provided for @assignReplace.
  ///
  /// In es, this message translates to:
  /// **'Reemplazar'**
  String get assignReplace;

  /// No description provided for @assignSoldTo.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 número vendido a {name}} other{{count} números vendidos a {name}}}'**
  String assignSoldTo(int count, String name);

  /// No description provided for @assignReservedFor.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 número reservado para {name}} other{{count} números reservados para {name}}}'**
  String assignReservedFor(int count, String name);

  /// No description provided for @releaseTitle.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Liberar 1 número} other{Liberar {count} números}}'**
  String releaseTitle(int count);

  /// No description provided for @releaseBody.
  ///
  /// In es, this message translates to:
  /// **'{numbers}\n\n{count, plural, =1{Se borrarán el nombre y el contacto de ese número y quedará disponible.} other{Se borrarán el nombre y el contacto de esos números y quedarán disponibles.}} Podrás deshacerlo justo después.'**
  String releaseBody(String numbers, int count);

  /// No description provided for @releaseDone.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 número liberado} other{{count} números liberados}}'**
  String releaseDone(int count);

  /// No description provided for @markPaidDone.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 número marcado como pagado} other{{count} números marcados como pagados}}'**
  String markPaidDone(int count);

  /// No description provided for @undoDone.
  ///
  /// In es, this message translates to:
  /// **'Cambio deshecho'**
  String get undoDone;

  /// No description provided for @buyerName.
  ///
  /// In es, this message translates to:
  /// **'Nombre del comprador'**
  String get buyerName;

  /// No description provided for @buyerNameRequired.
  ///
  /// In es, this message translates to:
  /// **'El nombre del comprador es obligatorio'**
  String get buyerNameRequired;

  /// No description provided for @buyerContact.
  ///
  /// In es, this message translates to:
  /// **'Información de contacto'**
  String get buyerContact;

  /// No description provided for @buyerContactRequired.
  ///
  /// In es, this message translates to:
  /// **'La información de contacto es obligatoria'**
  String get buyerContactRequired;

  /// No description provided for @assignSummary.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 número} other{{count} números}}: {numbers}'**
  String assignSummary(int count, String numbers);

  /// No description provided for @ticketTitle.
  ///
  /// In es, this message translates to:
  /// **'Ticket'**
  String get ticketTitle;

  /// No description provided for @ticketPreview.
  ///
  /// In es, this message translates to:
  /// **'Vista Previa'**
  String get ticketPreview;

  /// No description provided for @ticketStatus.
  ///
  /// In es, this message translates to:
  /// **'Estado del Ticket'**
  String get ticketStatus;

  /// No description provided for @ticketBuyerHas.
  ///
  /// In es, this message translates to:
  /// **'{buyer} tiene {count} números: {numbers}'**
  String ticketBuyerHas(String buyer, int count, String numbers);

  /// No description provided for @ticketThisBuyer.
  ///
  /// In es, this message translates to:
  /// **'Este comprador'**
  String get ticketThisBuyer;

  /// No description provided for @ticketSendAll.
  ///
  /// In es, this message translates to:
  /// **'Enviar boleto con los {count}'**
  String ticketSendAll(int count);

  /// No description provided for @ticketSelectAll.
  ///
  /// In es, this message translates to:
  /// **'Seleccionarlos'**
  String get ticketSelectAll;

  /// No description provided for @ticketSoldMessage.
  ///
  /// In es, this message translates to:
  /// **'Número {number} vendido a {buyer}. Ya puedes compartirlo.'**
  String ticketSoldMessage(String number, String buyer);

  /// No description provided for @ticketReservedMessage.
  ///
  /// In es, this message translates to:
  /// **'Número {number} reservado para {buyer}. Ya puedes compartirlo.'**
  String ticketReservedMessage(String number, String buyer);

  /// No description provided for @ticketReleasedMessage.
  ///
  /// In es, this message translates to:
  /// **'Número {number} liberado.'**
  String ticketReleasedMessage(String number);

  /// No description provided for @ticketConfirmSale.
  ///
  /// In es, this message translates to:
  /// **'Confirmar Venta'**
  String get ticketConfirmSale;

  /// No description provided for @ticketConfirmReservation.
  ///
  /// In es, this message translates to:
  /// **'Confirmar Reserva'**
  String get ticketConfirmReservation;

  /// No description provided for @ticketRelease.
  ///
  /// In es, this message translates to:
  /// **'Liberar Ticket'**
  String get ticketRelease;

  /// No description provided for @ticketLockedWinner.
  ///
  /// In es, this message translates to:
  /// **'Esta rifa ya tiene número ganador. Solo se pueden liberar tickets, no vender ni reservar.'**
  String get ticketLockedWinner;

  /// No description provided for @ticketLockedInactive.
  ///
  /// In es, this message translates to:
  /// **'Esta rifa no está activa. Solo se pueden liberar tickets, no vender ni reservar.'**
  String get ticketLockedInactive;

  /// No description provided for @ticketAvailableButton.
  ///
  /// In es, this message translates to:
  /// **'DISPONIBLE'**
  String get ticketAvailableButton;

  /// No description provided for @ticketReservedButton.
  ///
  /// In es, this message translates to:
  /// **'RESERVADO'**
  String get ticketReservedButton;

  /// No description provided for @ticketSoldButton.
  ///
  /// In es, this message translates to:
  /// **'VENDIDO'**
  String get ticketSoldButton;

  /// No description provided for @ticketBuyerSetup.
  ///
  /// In es, this message translates to:
  /// **'Configurar Comprador'**
  String get ticketBuyerSetup;

  /// No description provided for @ticketOf.
  ///
  /// In es, this message translates to:
  /// **'Boleto de {buyer}'**
  String ticketOf(String buyer);

  /// No description provided for @ticketGeneric.
  ///
  /// In es, this message translates to:
  /// **'Boleto'**
  String get ticketGeneric;

  /// No description provided for @ticketCaptureError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo capturar el ticket. Inténtalo de nuevo.'**
  String get ticketCaptureError;

  /// No description provided for @ticketImageError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo generar la imagen del ticket.'**
  String get ticketImageError;

  /// No description provided for @ticketShareTextError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo compartir el texto: {detail}'**
  String ticketShareTextError(String detail);

  /// No description provided for @ticketThanks.
  ///
  /// In es, this message translates to:
  /// **'¡Gracias por participar!'**
  String get ticketThanks;

  /// No description provided for @ticketThanksUpper.
  ///
  /// In es, this message translates to:
  /// **'¡GRACIAS POR PARTICIPAR!'**
  String get ticketThanksUpper;

  /// No description provided for @ticketHeader.
  ///
  /// In es, this message translates to:
  /// **'TICKET DE RIFA'**
  String get ticketHeader;

  /// No description provided for @ticketBuyerInfo.
  ///
  /// In es, this message translates to:
  /// **'INFORMACIÓN DEL COMPRADOR'**
  String get ticketBuyerInfo;

  /// No description provided for @ticketNameIs.
  ///
  /// In es, this message translates to:
  /// **'Nombre: {name}'**
  String ticketNameIs(String name);

  /// No description provided for @ticketContactIs.
  ///
  /// In es, this message translates to:
  /// **'Contacto: {contact}'**
  String ticketContactIs(String contact);

  /// No description provided for @ticketQr.
  ///
  /// In es, this message translates to:
  /// **'Ticket #{number}\nEstado: {status}\nNombre: {name}\nContacto: {contact}'**
  String ticketQr(int number, String status, String name, String contact);

  /// No description provided for @ticketSendAsText.
  ///
  /// In es, this message translates to:
  /// **'Enviar como texto'**
  String get ticketSendAsText;

  /// No description provided for @ticketPaid.
  ///
  /// In es, this message translates to:
  /// **'Pagado'**
  String get ticketPaid;

  /// No description provided for @ticketReservedUnpaid.
  ///
  /// In es, this message translates to:
  /// **'Reservado, pendiente de pago'**
  String get ticketReservedUnpaid;

  /// No description provided for @ticketPaidCount.
  ///
  /// In es, this message translates to:
  /// **'Pagado ({count})'**
  String ticketPaidCount(int count);

  /// No description provided for @ticketPendingCount.
  ///
  /// In es, this message translates to:
  /// **'Pendiente ({count})'**
  String ticketPendingCount(int count);

  /// No description provided for @ticketPricePerNumber.
  ///
  /// In es, this message translates to:
  /// **'Precio por número: {price}'**
  String ticketPricePerNumber(String price);

  /// No description provided for @ticketPaidSemantics.
  ///
  /// In es, this message translates to:
  /// **'pagado'**
  String get ticketPaidSemantics;

  /// No description provided for @ticketReservedSemantics.
  ///
  /// In es, this message translates to:
  /// **'reservado'**
  String get ticketReservedSemantics;

  /// No description provided for @ticketFileName.
  ///
  /// In es, this message translates to:
  /// **'boleta'**
  String get ticketFileName;

  /// No description provided for @ticketFileNumbers.
  ///
  /// In es, this message translates to:
  /// **'numeros'**
  String get ticketFileNumbers;

  /// No description provided for @messageRaffle.
  ///
  /// In es, this message translates to:
  /// **'Rifa: {name}'**
  String messageRaffle(String name);

  /// No description provided for @messageTicketFor.
  ///
  /// In es, this message translates to:
  /// **'Boleto de la rifa: {name}'**
  String messageTicketFor(String name);

  /// No description provided for @messagePlaysWith.
  ///
  /// In es, this message translates to:
  /// **'Juega con: {lottery}'**
  String messagePlaysWith(String lottery);

  /// No description provided for @messagePricePerNumber.
  ///
  /// In es, this message translates to:
  /// **'Valor por número: {price}'**
  String messagePricePerNumber(String price);

  /// No description provided for @messageNoneAvailable.
  ///
  /// In es, this message translates to:
  /// **'Ya no quedan números disponibles.'**
  String get messageNoneAvailable;

  /// No description provided for @messageAllAvailable.
  ///
  /// In es, this message translates to:
  /// **'Todos los números están disponibles: del {first} al {last}.'**
  String messageAllAvailable(String first, String last);

  /// No description provided for @messageAvailableCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Queda 1 número disponible:} other{Quedan {count} números disponibles:}}'**
  String messageAvailableCount(int count);

  /// No description provided for @messageBuyer.
  ///
  /// In es, this message translates to:
  /// **'Comprador: {buyer}'**
  String messageBuyer(String buyer);

  /// No description provided for @messageNumbers.
  ///
  /// In es, this message translates to:
  /// **'Números ({count}): {numbers}'**
  String messageNumbers(int count, String numbers);

  /// No description provided for @messagePaidNumbers.
  ///
  /// In es, this message translates to:
  /// **'Pagados ({count}): {numbers}'**
  String messagePaidNumbers(int count, String numbers);

  /// No description provided for @messageReservedNumbers.
  ///
  /// In es, this message translates to:
  /// **'Reservados, pendientes de pago ({count}): {numbers}'**
  String messageReservedNumbers(int count, String numbers);

  /// No description provided for @messageAllReserved.
  ///
  /// In es, this message translates to:
  /// **'Todos reservados, pendientes de pago.'**
  String get messageAllReserved;

  /// No description provided for @messageAllPaid.
  ///
  /// In es, this message translates to:
  /// **'Todos pagados.'**
  String get messageAllPaid;

  /// No description provided for @messageTotal.
  ///
  /// In es, this message translates to:
  /// **'Total: {amount}'**
  String messageTotal(String amount);

  /// No description provided for @messagePaid.
  ///
  /// In es, this message translates to:
  /// **'Pagado: {amount}'**
  String messagePaid(String amount);

  /// No description provided for @messagePending.
  ///
  /// In es, this message translates to:
  /// **'Pendiente: {amount}'**
  String messagePending(String amount);

  /// No description provided for @buyersListTitle.
  ///
  /// In es, this message translates to:
  /// **'Lista de Compradores'**
  String get buyersListTitle;

  /// No description provided for @availableNumbers.
  ///
  /// In es, this message translates to:
  /// **'Números disponibles'**
  String get availableNumbers;

  /// No description provided for @buyersLoadAvailableError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar los disponibles: {detail}'**
  String buyersLoadAvailableError(String detail);

  /// No description provided for @buyersLoadingAvailable.
  ///
  /// In es, this message translates to:
  /// **'Cargando números disponibles'**
  String get buyersLoadingAvailable;

  /// No description provided for @buyersSearchNumber.
  ///
  /// In es, this message translates to:
  /// **'Buscar por número'**
  String get buyersSearchNumber;

  /// No description provided for @buyersSearchName.
  ///
  /// In es, this message translates to:
  /// **'Buscar por nombre'**
  String get buyersSearchName;

  /// No description provided for @buyersSearchContact.
  ///
  /// In es, this message translates to:
  /// **'Buscar por contacto'**
  String get buyersSearchContact;

  /// No description provided for @buyersSearchAny.
  ///
  /// In es, this message translates to:
  /// **'Buscar por número, nombre o contacto'**
  String get buyersSearchAny;

  /// No description provided for @buyersNoBuyer.
  ///
  /// In es, this message translates to:
  /// **'Sin comprador'**
  String get buyersNoBuyer;

  /// No description provided for @buyersNoResults.
  ///
  /// In es, this message translates to:
  /// **'Sin resultados para la búsqueda'**
  String get buyersNoResults;

  /// No description provided for @buyersNoAvailable.
  ///
  /// In es, this message translates to:
  /// **'No hay números disponibles'**
  String get buyersNoAvailable;

  /// No description provided for @buyersNoneWithFilter.
  ///
  /// In es, this message translates to:
  /// **'No hay compradores con este filtro'**
  String get buyersNoneWithFilter;

  /// No description provided for @buyersFilterAny.
  ///
  /// In es, this message translates to:
  /// **'Todo'**
  String get buyersFilterAny;

  /// No description provided for @buyersFilterAll.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get buyersFilterAll;

  /// No description provided for @exportList.
  ///
  /// In es, this message translates to:
  /// **'Exportar lista'**
  String get exportList;

  /// No description provided for @exportAs.
  ///
  /// In es, this message translates to:
  /// **'Exportar {format}'**
  String exportAs(String format);

  /// No description provided for @exportNothing.
  ///
  /// In es, this message translates to:
  /// **'No hay números para exportar con este filtro'**
  String get exportNothing;

  /// No description provided for @exportFormatError.
  ///
  /// In es, this message translates to:
  /// **'Error al exportar {format}: {detail}'**
  String exportFormatError(String format, String detail);

  /// No description provided for @exportFileAvailable.
  ///
  /// In es, this message translates to:
  /// **'disponibles'**
  String get exportFileAvailable;

  /// No description provided for @exportFileBuyers.
  ///
  /// In es, this message translates to:
  /// **'compradores'**
  String get exportFileBuyers;

  /// No description provided for @exportAvailableCount.
  ///
  /// In es, this message translates to:
  /// **'Disponibles: {count}'**
  String exportAvailableCount(int count);

  /// No description provided for @exportTicketCount.
  ///
  /// In es, this message translates to:
  /// **'Total boletas: {count}'**
  String exportTicketCount(int count);

  /// No description provided for @exportTotalAvailable.
  ///
  /// In es, this message translates to:
  /// **'Total disponibles: {count}'**
  String exportTotalAvailable(int count);

  /// No description provided for @exportSummary.
  ///
  /// In es, this message translates to:
  /// **'Resumen:'**
  String get exportSummary;

  /// No description provided for @exportSoldCount.
  ///
  /// In es, this message translates to:
  /// **'Vendidas: {count}'**
  String exportSoldCount(int count);

  /// No description provided for @exportReservedCount.
  ///
  /// In es, this message translates to:
  /// **'Reservadas: {count}'**
  String exportReservedCount(int count);

  /// No description provided for @exportTotalValue.
  ///
  /// In es, this message translates to:
  /// **'Valor total: {amount}'**
  String exportTotalValue(String amount);

  /// No description provided for @trashCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 rifa en la papelera} other{{count} rifas en la papelera}}'**
  String trashCount(int count);

  /// No description provided for @trashEmptyAction.
  ///
  /// In es, this message translates to:
  /// **'Vaciar'**
  String get trashEmptyAction;

  /// No description provided for @trashEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Vaciar papelera'**
  String get trashEmptyTitle;

  /// No description provided for @trashEmptyConfirm.
  ///
  /// In es, this message translates to:
  /// **'Se eliminarán definitivamente {count, plural, =1{1 rifa} other{{count} rifas}} y todos sus boletos. Esta acción no se puede deshacer.'**
  String trashEmptyConfirm(int count);

  /// No description provided for @trashSoldOf.
  ///
  /// In es, this message translates to:
  /// **'{sold} vendidos · {total} boletos'**
  String trashSoldOf(int sold, int total);

  /// No description provided for @trashDeletedOn.
  ///
  /// In es, this message translates to:
  /// **'Eliminada el {date}'**
  String trashDeletedOn(String date);

  /// No description provided for @trashRestore.
  ///
  /// In es, this message translates to:
  /// **'Restaurar'**
  String get trashRestore;

  /// No description provided for @trashDeleteForever.
  ///
  /// In es, this message translates to:
  /// **'Eliminar definitivamente'**
  String get trashDeleteForever;

  /// No description provided for @trashDeleteConfirm.
  ///
  /// In es, this message translates to:
  /// **'\"{name}\" y sus {count} boletos se borrarán para siempre. Esta acción no se puede deshacer.'**
  String trashDeleteConfirm(String name, int count);

  /// No description provided for @trashEmpty.
  ///
  /// In es, this message translates to:
  /// **'La papelera está vacía'**
  String get trashEmpty;

  /// No description provided for @trashEmptyHint.
  ///
  /// In es, this message translates to:
  /// **'Las rifas que elimines aparecerán aquí\ny podrás restaurarlas.'**
  String get trashEmptyHint;

  /// No description provided for @posterTitle.
  ///
  /// In es, this message translates to:
  /// **'Compartir Rifa'**
  String get posterTitle;

  /// No description provided for @posterDefaultMessage.
  ///
  /// In es, this message translates to:
  /// **'¡Participa en nuestra rifa!'**
  String get posterDefaultMessage;

  /// No description provided for @posterDefaultFont.
  ///
  /// In es, this message translates to:
  /// **'Según plantilla'**
  String get posterDefaultFont;

  /// No description provided for @posterPickImageError.
  ///
  /// In es, this message translates to:
  /// **'Error al seleccionar imagen: {detail}'**
  String posterPickImageError(String detail);

  /// No description provided for @posterCaptureError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo capturar la vista previa. Inténtalo de nuevo.'**
  String get posterCaptureError;

  /// No description provided for @posterAvailableSubject.
  ///
  /// In es, this message translates to:
  /// **'Números disponibles - {name}'**
  String posterAvailableSubject(String name);

  /// No description provided for @posterFilePrefix.
  ///
  /// In es, this message translates to:
  /// **'rifa'**
  String get posterFilePrefix;

  /// No description provided for @posterResponsibleIs.
  ///
  /// In es, this message translates to:
  /// **'Responsable: {name}'**
  String posterResponsibleIs(String name);

  /// No description provided for @posterTemplate.
  ///
  /// In es, this message translates to:
  /// **'Plantilla'**
  String get posterTemplate;

  /// No description provided for @posterDetails.
  ///
  /// In es, this message translates to:
  /// **'Datos del póster'**
  String get posterDetails;

  /// No description provided for @posterResponsible.
  ///
  /// In es, this message translates to:
  /// **'Responsable'**
  String get posterResponsible;

  /// No description provided for @posterResponsibleHint.
  ///
  /// In es, this message translates to:
  /// **'Nombre de quien organiza'**
  String get posterResponsibleHint;

  /// No description provided for @posterPrizeHint.
  ///
  /// In es, this message translates to:
  /// **'Ej.: una moto o \$1.000.000'**
  String get posterPrizeHint;

  /// No description provided for @posterContactHint.
  ///
  /// In es, this message translates to:
  /// **'WhatsApp o teléfono'**
  String get posterContactHint;

  /// No description provided for @posterPhrase.
  ///
  /// In es, this message translates to:
  /// **'Frase'**
  String get posterPhrase;

  /// No description provided for @posterPhraseHint.
  ///
  /// In es, this message translates to:
  /// **'Ej.: Juega el viernes con la Lotería de Risaralda'**
  String get posterPhraseHint;

  /// No description provided for @posterBackground.
  ///
  /// In es, this message translates to:
  /// **'Fondo'**
  String get posterBackground;

  /// No description provided for @posterImage.
  ///
  /// In es, this message translates to:
  /// **'Imagen'**
  String get posterImage;

  /// No description provided for @posterSolidColor.
  ///
  /// In es, this message translates to:
  /// **'Color sólido'**
  String get posterSolidColor;

  /// No description provided for @posterBackgroundColor.
  ///
  /// In es, this message translates to:
  /// **'Color de fondo'**
  String get posterBackgroundColor;

  /// No description provided for @posterImageHint.
  ///
  /// In es, this message translates to:
  /// **'Reemplaza el color y el patrón'**
  String get posterImageHint;

  /// No description provided for @posterChooseImage.
  ///
  /// In es, this message translates to:
  /// **'Elegir imagen de fondo'**
  String get posterChooseImage;

  /// No description provided for @posterFont.
  ///
  /// In es, this message translates to:
  /// **'Fuente del texto'**
  String get posterFont;

  /// No description provided for @posterTicketColors.
  ///
  /// In es, this message translates to:
  /// **'Colores de los tickets'**
  String get posterTicketColors;

  /// No description provided for @posterTicketColorsHint.
  ///
  /// In es, this message translates to:
  /// **'Fondo y texto según el estado'**
  String get posterTicketColorsHint;

  /// No description provided for @posterRestore.
  ///
  /// In es, this message translates to:
  /// **'Restablecer'**
  String get posterRestore;

  /// No description provided for @posterText.
  ///
  /// In es, this message translates to:
  /// **'Texto'**
  String get posterText;

  /// No description provided for @posterBackgroundOf.
  ///
  /// In es, this message translates to:
  /// **'Fondo de {status}'**
  String posterBackgroundOf(String status);

  /// No description provided for @posterTextOf.
  ///
  /// In es, this message translates to:
  /// **'Texto de {status}'**
  String posterTextOf(String status);

  /// No description provided for @posterUseGlobalText.
  ///
  /// In es, this message translates to:
  /// **'Usar el color de texto global'**
  String get posterUseGlobalText;

  /// No description provided for @posterVisibleElements.
  ///
  /// In es, this message translates to:
  /// **'Elementos visibles'**
  String get posterVisibleElements;

  /// No description provided for @posterShowDate.
  ///
  /// In es, this message translates to:
  /// **'Mostrar fecha y lotería'**
  String get posterShowDate;

  /// No description provided for @posterShowPrice.
  ///
  /// In es, this message translates to:
  /// **'Mostrar precio'**
  String get posterShowPrice;

  /// No description provided for @posterShowProgress.
  ///
  /// In es, this message translates to:
  /// **'Mostrar barra de progreso'**
  String get posterShowProgress;

  /// No description provided for @posterShowPercent.
  ///
  /// In es, this message translates to:
  /// **'Mostrar detalles de porcentaje'**
  String get posterShowPercent;

  /// No description provided for @posterBoldText.
  ///
  /// In es, this message translates to:
  /// **'Texto en negrita'**
  String get posterBoldText;

  /// No description provided for @posterShowLogo.
  ///
  /// In es, this message translates to:
  /// **'Mostrar logo'**
  String get posterShowLogo;

  /// No description provided for @posterRoundLogo.
  ///
  /// In es, this message translates to:
  /// **'Logo redondeado'**
  String get posterRoundLogo;

  /// No description provided for @posterLogoSize.
  ///
  /// In es, this message translates to:
  /// **'Tamaño del logo'**
  String get posterLogoSize;

  /// No description provided for @posterTitleSize.
  ///
  /// In es, this message translates to:
  /// **'Tamaño del título'**
  String get posterTitleSize;

  /// No description provided for @posterTicketOpacity.
  ///
  /// In es, this message translates to:
  /// **'Opacidad de los tickets'**
  String get posterTicketOpacity;

  /// No description provided for @posterPreview.
  ///
  /// In es, this message translates to:
  /// **'Vista previa del póster de la rifa'**
  String get posterPreview;

  /// No description provided for @posterShareText.
  ///
  /// In es, this message translates to:
  /// **'Compartir disponibles como texto'**
  String get posterShareText;

  /// No description provided for @posterCustomize.
  ///
  /// In es, this message translates to:
  /// **'Personalización'**
  String get posterCustomize;

  /// No description provided for @posterTextColor.
  ///
  /// In es, this message translates to:
  /// **'Color de texto'**
  String get posterTextColor;

  /// No description provided for @posterShareMessage.
  ///
  /// In es, this message translates to:
  /// **'Mensaje al compartir'**
  String get posterShareMessage;

  /// No description provided for @posterTemplateCustom.
  ///
  /// In es, this message translates to:
  /// **'Personalizado'**
  String get posterTemplateCustom;

  /// No description provided for @posterTemplateHearts.
  ///
  /// In es, this message translates to:
  /// **'Corazones'**
  String get posterTemplateHearts;

  /// No description provided for @posterTemplateElegant.
  ///
  /// In es, this message translates to:
  /// **'Elegante'**
  String get posterTemplateElegant;

  /// No description provided for @posterTemplateParty.
  ///
  /// In es, this message translates to:
  /// **'Fiesta'**
  String get posterTemplateParty;

  /// No description provided for @posterTemplateChristmas.
  ///
  /// In es, this message translates to:
  /// **'Navidad'**
  String get posterTemplateChristmas;

  /// No description provided for @posterTemplateMinimal.
  ///
  /// In es, this message translates to:
  /// **'Minimal'**
  String get posterTemplateMinimal;

  /// No description provided for @posterTemplateOcean.
  ///
  /// In es, this message translates to:
  /// **'Océano'**
  String get posterTemplateOcean;

  /// No description provided for @posterTemplateSoccer.
  ///
  /// In es, this message translates to:
  /// **'Fútbol'**
  String get posterTemplateSoccer;

  /// No description provided for @posterTemplateBirthday.
  ///
  /// In es, this message translates to:
  /// **'Cumpleaños'**
  String get posterTemplateBirthday;

  /// No description provided for @posterTemplateStars.
  ///
  /// In es, this message translates to:
  /// **'Estrellas'**
  String get posterTemplateStars;

  /// No description provided for @posterTemplateHalloween.
  ///
  /// In es, this message translates to:
  /// **'Halloween'**
  String get posterTemplateHalloween;

  /// No description provided for @posterTemplateSpring.
  ///
  /// In es, this message translates to:
  /// **'Primavera'**
  String get posterTemplateSpring;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
