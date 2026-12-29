// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get cancel => 'Cancelar';

  @override
  String get close => 'Cerrar';

  @override
  String get save => 'Guardar';

  @override
  String get saveChanges => 'Guardar Cambios';

  @override
  String get delete => 'Eliminar';

  @override
  String get edit => 'Editar';

  @override
  String get add => 'Agregar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get accept => 'Aceptar';

  @override
  String get back => 'Volver';

  @override
  String get view => 'Ver';

  @override
  String get share => 'Compartir';

  @override
  String get download => 'Descargar';

  @override
  String get retry => 'Reintentar';

  @override
  String get undo => 'Deshacer';

  @override
  String get total => 'Total';

  @override
  String get name => 'Nombre';

  @override
  String get contact => 'Contacto';

  @override
  String get number => 'Número';

  @override
  String get numbers => 'Números';

  @override
  String get status => 'Estado';

  @override
  String get description => 'Descripción';

  @override
  String get prize => 'Premio';

  @override
  String get fieldRequired => 'Campo obligatorio';

  @override
  String get selectDate => 'Seleccionar fecha';

  @override
  String get firstPage => 'Primera página';

  @override
  String get previousPage => 'Página anterior';

  @override
  String get nextPage => 'Página siguiente';

  @override
  String get lastPage => 'Última página';

  @override
  String pageOf(int page, int total) {
    return 'Página $page de $total';
  }

  @override
  String couldNotOpen(String target) {
    return 'No se pudo abrir $target';
  }

  @override
  String errorWithDetail(String detail) {
    return 'Error: $detail';
  }

  @override
  String errorExporting(String detail) {
    return 'Error al exportar: $detail';
  }

  @override
  String errorSharing(String detail) {
    return 'Error al compartir: $detail';
  }

  @override
  String get errorSomethingWrong => 'Algo salió mal';

  @override
  String get errorRaffleNotFound => 'La rifa ya no existe.';

  @override
  String get errorRaffleNotLoaded =>
      'No hay ninguna rifa cargada en esta pantalla.';

  @override
  String get errorNoParticipantsToDraw =>
      'No hay participantes disponibles para sortear.';

  @override
  String get galleryPermissionDenied => 'Permiso de galería denegado';

  @override
  String get imageSavedToGallery => 'Imagen guardada en la galería';

  @override
  String get drawDate => 'Fecha del sorteo';

  @override
  String drawDateIs(String date) {
    return 'Fecha del sorteo: $date';
  }

  @override
  String dateIs(String date) {
    return 'Fecha: $date';
  }

  @override
  String prizeIs(String prize) {
    return 'Premio: $prize';
  }

  @override
  String priceIs(String price) {
    return 'Precio: $price';
  }

  @override
  String lotteryIs(String lottery) {
    return 'Lotería: $lottery';
  }

  @override
  String get rangeTo => 'a';

  @override
  String get rangeThrough => 'al';

  @override
  String get statusAvailable => 'Disponible';

  @override
  String get statusReserved => 'Reservado';

  @override
  String get statusSold => 'Vendido';

  @override
  String get statusAvailablePlural => 'Disponibles';

  @override
  String get statusReservedPlural => 'Reservados';

  @override
  String get statusSoldPlural => 'Vendidos';

  @override
  String numberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count números',
      one: '1 número',
    );
    return '$_temp0';
  }

  @override
  String unpaidReservationCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reservas sin pagar',
      one: '1 reserva sin pagar',
    );
    return '$_temp0';
  }

  @override
  String get navRaffles => 'Rifas';

  @override
  String get navGiveaways => 'Sorteos';

  @override
  String get navTrash => 'Papelera';

  @override
  String get settings => 'Ajustes';

  @override
  String get help => 'Ayuda';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageSystem => 'Automático';

  @override
  String get settingsLanguageSystemHint => 'Usa el idioma del teléfono';

  @override
  String settingsLanguageSystemNow(String language) {
    return 'Automático ($language)';
  }

  @override
  String get settingsNotifications => 'Notificaciones';

  @override
  String get settingsPhoneNotifications => 'Notificaciones del teléfono';

  @override
  String get settingsPhoneNotificationsHint =>
      'Recordatorios aunque la app esté cerrada.';

  @override
  String get settingsReminderTime => 'Hora del recordatorio';

  @override
  String get settingsWhichAlerts => 'Qué avisos recibir';

  @override
  String get settingsWhichAlertsHint =>
      'También deciden lo que se ve en la campana de avisos.';

  @override
  String get settingsNotificationsBlocked =>
      'Para recibir avisos, permite las notificaciones de Raffle en los ajustes del teléfono.';

  @override
  String get settingsOpenSystem => 'Abrir ajustes';

  @override
  String get updateRequiredTitle => 'Actualización necesaria';

  @override
  String get updateRequiredBody =>
      'Hay una versión nueva de la app. Actualiza para continuar y tener los últimos cambios.';

  @override
  String get updateAction => 'Actualizar';

  @override
  String get alertChannelDraws => 'Sorteos';

  @override
  String get alertChannelDrawsHint =>
      'Recordatorios del día del sorteo y rifas que siguen sin ganador.';

  @override
  String get alertChannelPayments => 'Cobros';

  @override
  String get alertChannelPaymentsHint =>
      'Números reservados que siguen sin pagar.';

  @override
  String get alertChannelTrash => 'Papelera';

  @override
  String get alertChannelTrashHint =>
      'Rifas que están por borrarse de la papelera.';

  @override
  String get alertTypeDrawTomorrow => 'Sorteo mañana';

  @override
  String get alertTypeDrawTomorrowHint =>
      'El día anterior, con los números libres y las reservas sin pagar.';

  @override
  String get alertTypeDrawToday => 'Día del sorteo';

  @override
  String get alertTypeDrawTodayHint =>
      'Para sortear o registrar el número ganador ese mismo día.';

  @override
  String get alertTypeDrawOverdue => 'Rifa vencida sin ganador';

  @override
  String get alertTypeDrawOverdueHint =>
      'Si pasó la fecha y la rifa sigue sin número ganador.';

  @override
  String get alertTypeUnpaid => 'Reservas sin pagar';

  @override
  String get alertTypeUnpaidHint =>
      'Dos días antes del sorteo y cuando una reserva pasa de 3 días.';

  @override
  String get alertTypeGiveawayToday => 'Sorteos entre participantes';

  @override
  String get alertTypeGiveawayTodayHint =>
      'El día del sorteo y mientras siga pendiente.';

  @override
  String get alertTypeTrashExpiring => 'Papelera por vencer';

  @override
  String get alertTypeTrashExpiringHint =>
      'Tres días antes de que una rifa se borre para siempre.';

  @override
  String get alertTypeSoldOut => 'Rifa agotada';

  @override
  String get alertTypeSoldOutHint =>
      'Cuando ya no quedan números libres. Solo en la app.';

  @override
  String get alertTypeNewTutorial => 'Nuevos tutoriales';

  @override
  String get alertTypeNewTutorialHint =>
      'Cuando hay un video nuevo en «Ayuda». Solo en la app.';

  @override
  String alertDrawTomorrowTitle(String name) {
    return 'Sorteo mañana: $name';
  }

  @override
  String alertDrawTomorrowBody(String name, String stock) {
    return 'Mañana se juega «$name». $stock';
  }

  @override
  String alertDrawTodayTitle(String name) {
    return 'Sorteo hoy: $name';
  }

  @override
  String alertDrawTodayLotteryBody(String name) {
    return 'Hoy se juega «$name». Cuando salga el resultado, registra el número que salió.';
  }

  @override
  String alertDrawTodayAppBody(String name) {
    return 'Hoy es el sorteo de «$name». Ya puedes sortear el ganador.';
  }

  @override
  String alertOverdueTitle(String name) {
    return 'Rifa sin número ganador: $name';
  }

  @override
  String alertOverdueBody(String name, String date) {
    return 'La rifa «$name» se jugó el $date y aún no tiene número ganador.';
  }

  @override
  String alertSoldOutTitle(String name) {
    return 'Rifa agotada: $name';
  }

  @override
  String alertSoldOutLotteryBody(String name) {
    return '¡Vendiste todos los números de «$name»! Registra el número ganador cuando salga el resultado.';
  }

  @override
  String alertSoldOutAppBody(String name) {
    return '¡Vendiste todos los números de «$name»! Ya puedes sortear el ganador.';
  }

  @override
  String alertSoldOutUnpaidBody(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reservas',
      one: '1 reserva',
    );
    return 'Ya no quedan números libres en «$name». Falta cobrar $_temp0.';
  }

  @override
  String alertUnpaidTitle(String name) {
    return 'Reservas sin pagar: $name';
  }

  @override
  String alertUnpaidBeforeDrawBody(int count, String name, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count números reservados',
      one: '1 número reservado',
    );
    return '$_temp0 sin pagar en «$name». El sorteo es en $days días.';
  }

  @override
  String alertUnpaidAgedBody(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reservas de «$name» llevan',
      one: '1 reserva de «$name» lleva',
    );
    return '$_temp0 más de 3 días sin pagar.';
  }

  @override
  String alertUnpaidIn(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reservas sin pagar',
      one: '1 reserva sin pagar',
    );
    return '$_temp0 en «$name».';
  }

  @override
  String alertDrawIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'El sorteo es en $days días.',
      one: 'El sorteo es mañana.',
      zero: 'El sorteo es hoy.',
    );
    return '$_temp0';
  }

  @override
  String alertAllAged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Todas llevan más de 3 días.',
      one: 'Lleva más de 3 días.',
    );
    return '$_temp0';
  }

  @override
  String alertSomeAged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de ellas llevan más de 3 días.',
      one: '1 de ellas lleva más de 3 días.',
    );
    return '$_temp0';
  }

  @override
  String alertFreeNumbers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count números libres',
      one: 'Queda 1 número libre',
      zero: 'Ya no quedan números libres',
    );
    return '$_temp0';
  }

  @override
  String alertStockFree(String free) {
    return '$free.';
  }

  @override
  String alertStockFreeAndUnpaid(String free, String unpaid) {
    return '$free y $unpaid.';
  }

  @override
  String alertStockNoneButUnpaid(String free, String unpaid) {
    return '$free, pero hay $unpaid.';
  }

  @override
  String alertGiveawayParticipants(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participantes',
      one: '1 participante',
      zero: 'todavía no tiene participantes',
    );
    return '$_temp0';
  }

  @override
  String alertGiveawayTodayTitle(String name) {
    return 'Sorteo hoy: $name';
  }

  @override
  String alertGiveawayTodayBody(String name, String participants) {
    return 'Hoy es el sorteo «$name»: $participants.';
  }

  @override
  String alertGiveawayPendingTitle(String name) {
    return 'Sorteo pendiente: $name';
  }

  @override
  String alertGiveawayPendingBody(
      String name, String date, String participants) {
    return 'El sorteo «$name» era el $date y sigue pendiente: $participants.';
  }

  @override
  String alertTrashTitle(String name) {
    return 'Papelera: $name';
  }

  @override
  String alertTrashBody(int days, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'La rifa «$name» se borrará de la papelera en $days días.',
      one: 'La rifa «$name» se borrará de la papelera mañana.',
      zero: 'La rifa «$name» se borrará de la papelera hoy.',
    );
    return '$_temp0 Restáurala si todavía la necesitas.';
  }

  @override
  String get alertNewTutorialTitle => 'Nuevo tutorial';

  @override
  String alertNewTutorialBody(String title) {
    return 'Hay un video nuevo en «Ayuda»: «$title».';
  }

  @override
  String get alerts => 'Avisos';

  @override
  String get alertsLoading => 'Cargando avisos';

  @override
  String alertsPendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avisos pendientes',
      one: '1 aviso pendiente',
      zero: 'Sin avisos pendientes',
    );
    return '$_temp0';
  }

  @override
  String get alertsView => 'Ver avisos';

  @override
  String get alertsEmptyTitle => 'No tienes avisos pendientes.';

  @override
  String get alertsEmptyBody =>
      'Aquí verás los sorteos de hoy y de mañana, las rifas sin número ganador y las reservas sin pagar.';

  @override
  String get alertsMarkFinished => 'Marcar como finalizada';

  @override
  String get alertsMarkedFinished => 'La rifa quedó marcada como finalizada.';

  @override
  String get alertsOpenRaffle => 'Abrir rifa';

  @override
  String get alertsOpenGiveaway => 'Abrir sorteo';

  @override
  String get alertsGoToTrash => 'Ir a la papelera';

  @override
  String get alertsViewTutorials => 'Ver tutoriales';

  @override
  String alertsOverdueBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rifas esperan su número ganador',
      one: '1 rifa espera su número ganador',
    );
    return '$_temp0';
  }

  @override
  String get alertChipDrawToday => 'Sorteo hoy';

  @override
  String get alertChipDrawTomorrow => 'Sorteo mañana';

  @override
  String get alertChipOverdue => 'Vencida sin ganador';

  @override
  String get alertRationaleTitle => '¿Te avisamos el día del sorteo?';

  @override
  String get alertRationaleBody =>
      'Te recordamos el día anterior y el día del sorteo, las reservas sin pagar y las rifas que se queden sin número ganador. Puedes cambiarlo cuando quieras en Ajustes.';

  @override
  String get alertRationaleLater => 'Ahora no';

  @override
  String get alertRationaleEnable => 'Activar';

  @override
  String get giveawayNotFound => 'Ese sorteo ya no existe.';

  @override
  String get giveawayNew => 'Nuevo sorteo';

  @override
  String get giveawayCreateTitle => '🎁 Crear Sorteo';

  @override
  String get giveawayCreate => 'Crear Sorteo';

  @override
  String get giveawayNewHeading => 'Nuevo Sorteo';

  @override
  String get giveawayName => 'Nombre del Sorteo';

  @override
  String get giveawayDate => 'Fecha del sorteo';

  @override
  String get giveawayEdit => 'Editar Sorteo';

  @override
  String get giveawayNameRequired => 'El nombre es obligatorio';

  @override
  String get giveawayDelete => 'Eliminar Sorteo';

  @override
  String giveawayDeleteConfirm(String name) {
    return '¿Seguro que quieres eliminar \"$name\"? Se borrarán también sus participantes y no se puede deshacer.';
  }

  @override
  String get giveawayEmpty => 'No hay sorteos todavía.';

  @override
  String get giveawayOptions => 'Opciones del sorteo';

  @override
  String get giveawayChangeStatus => 'Cambiar estado del sorteo';

  @override
  String get giveawayStatusPending => 'Pendiente';

  @override
  String get giveawayStatusCompleted => 'Completado';

  @override
  String get giveawayStatusCancelled => 'Cancelado';

  @override
  String get giveawayReset => 'Reiniciar';

  @override
  String get giveawayResetTitle => 'Reiniciar Sorteo';

  @override
  String get giveawayResetConfirm =>
      'Se borrarán los ganadores, los premios y la preselección. Los participantes se conservan.';

  @override
  String get giveawayDrawWinner => 'Sortear Ganador';

  @override
  String get giveawayWinnerSelected => '🏆 ¡Ganador seleccionado exitosamente!';

  @override
  String get giveawayPreselect => 'Preseleccionar';

  @override
  String get giveawayPreselectTitle => 'Preseleccionar Participantes';

  @override
  String get giveawayPreselectCount => 'Número a preseleccionar';

  @override
  String giveawayPreselected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '🎯 Se preseleccionaron $count participantes',
      one: '🎯 Se preseleccionó 1 participante',
    );
    return '$_temp0';
  }

  @override
  String get giveawayAwardGold => '🏆 Ganador de Oro';

  @override
  String get giveawayAwardSilver => '🥈 Ganador de Plata';

  @override
  String get giveawayAwardBronze => '🥉 Ganador de Bronce';

  @override
  String get giveawayAwardSpecial => '🎖️ Reconocimiento Especial';

  @override
  String get giveawayAwardWinner => '🎉 ¡Ganador!';

  @override
  String get giveawayStatParticipants => 'Participantes';

  @override
  String get giveawayStatPreselected => 'Preseleccionados';

  @override
  String get giveawayStatWinners => 'Ganadores';

  @override
  String get participantNew => 'Nuevo Participante';

  @override
  String get participantAddTitle => '👤 Agregar Participante';

  @override
  String get participantFieldsRequired =>
      '⚠️ Por favor completa todos los campos';

  @override
  String get participantAdded => '✅ Participante agregado exitosamente';

  @override
  String get participantEmpty => 'No hay participantes aún.';

  @override
  String get helpOtherProducts => 'Otros productos de BEMYTECH';

  @override
  String get helpAboutRaffle => 'Acerca de Raffle';

  @override
  String get helpAboutRaffleHint => 'Privacidad, términos y raffle.bemytech.io';

  @override
  String get helpSupportSemantics => 'Escribir a soporte por WhatsApp';

  @override
  String get helpSupportTitle => '¿Necesitas ayuda?';

  @override
  String get helpSupportHint => 'Escríbenos por WhatsApp';

  @override
  String get helpSupportGreeting => 'Hola BEMYTECH, necesito ayuda con Raffle';

  @override
  String get promoSemantics =>
      'Publicidad de BEMYTECH. Castevo: gestiona todo tu negocio con castevo.com';

  @override
  String get promoLearnMore => 'Conocer';

  @override
  String get promoClose => 'Cerrar publicidad';

  @override
  String get promoTitle => 'Gestiona todo tu negocio';

  @override
  String get promoSubtitle => 'con castevo.com';

  @override
  String get promoBy => 'Un producto de BEMYTECH';

  @override
  String get promoCardBody =>
      'Todo tu negocio, en un solo lugar: ventas, inventario y clientes.';

  @override
  String get promoVisit => 'Visitar castevo.com';

  @override
  String get tutorials => 'Tutoriales';

  @override
  String get tutorialsTitle => 'Tutoriales en video';

  @override
  String get tutorialsHint =>
      'Videos cortos para sacarle el máximo provecho a la app.';

  @override
  String get tutorialsLoading => 'Cargando tutoriales';

  @override
  String get tutorialsLoadError =>
      'No se pudieron cargar los tutoriales. Revisa tu conexión a internet.';

  @override
  String get tutorialsEmpty => 'Pronto publicaremos tutoriales aquí.';

  @override
  String tutorialsViewAll(int count) {
    return 'Ver los $count tutoriales';
  }

  @override
  String get tutorialsViewOnYoutube => 'Ver todos en YouTube';

  @override
  String tutorialSemantics(String title, String date) {
    return 'Video: $title. Publicado el $date';
  }

  @override
  String get about => 'Acerca de';

  @override
  String get aboutTagline => 'Rifas y Sorteos';

  @override
  String get aboutDevelopedBy => 'Desarrollada por BeMyTech';

  @override
  String get aboutPrivacy => 'Política de privacidad';

  @override
  String get aboutTerms => 'Términos y condiciones';

  @override
  String get aboutLocalData =>
      'Los datos de tus rifas y sorteos se guardan solo en este dispositivo.';

  @override
  String get raffleSearchHint => 'Buscar por nombre o número de lotería...';

  @override
  String get raffleFilterAll => 'Todas';

  @override
  String get raffleStatusActive => 'Activa';

  @override
  String get raffleStatusInactive => 'Inactiva';

  @override
  String get raffleStatusExpired => 'Expirada';

  @override
  String rafflePageOf(int page, int pages, int total) {
    return 'Página $page de $pages ($total rifas)';
  }

  @override
  String raffleRange(int start, int end) {
    return 'Rifas $start-$end';
  }

  @override
  String get raffleNoMatches =>
      'No se encontraron rifas con los criterios de búsqueda.';

  @override
  String get raffleEmpty => 'No hay rifas creadas.';

  @override
  String get raffleDrawnInApp => 'Sorteo en la app';

  @override
  String rafflePercentSold(String percent) {
    return '$percent% vendido';
  }

  @override
  String get raffleOptions => 'Opciones de la rifa';

  @override
  String get raffleActivate => 'Activar';

  @override
  String get rafflePause => 'Pausar';

  @override
  String get raffleExpire => 'Expirar';

  @override
  String get raffleCreateTooltip => 'Crear rifa';

  @override
  String get historyEmpty => 'Todavía no hay historial.';

  @override
  String get raffleSelectDateError => 'Por favor selecciona una fecha';

  @override
  String raffleCreateError(String detail) {
    return 'No se pudo crear la rifa: $detail';
  }

  @override
  String get raffleCreateTitle => 'Crear Nueva Rifa';

  @override
  String get raffleAddImage => 'Toca para agregar una imagen';

  @override
  String get raffleBasicInfo => 'Información básica';

  @override
  String get raffleName => 'Nombre de la Rifa';

  @override
  String get raffleNameRequired => 'Por favor ingresa un nombre';

  @override
  String get raffleTicketPrice => 'Precio por Boleto';

  @override
  String get rafflePriceRequired => 'Por favor ingresa un precio';

  @override
  String get raffleNumberInvalid => 'Por favor ingresa un número válido';

  @override
  String get rafflePricePositive => 'El precio debe ser mayor que 0';

  @override
  String get rafflePriceInvalid => 'Por favor ingresa un precio válido';

  @override
  String get raffleDrawSettings => 'Configuración del sorteo';

  @override
  String get raffleDrawType => 'Tipo de Sorteo';

  @override
  String raffleTypeIs(String type) {
    return 'Tipo de Rifa: $type';
  }

  @override
  String get raffleTypeApp => 'Sorteo en la App';

  @override
  String get raffleTypeLottery => 'Lotería Nacional';

  @override
  String get raffleDigitCount => 'Número de Dígitos';

  @override
  String raffleDigitOption(int digits, String range) {
    return '$digits dígitos ($range)';
  }

  @override
  String get raffleLotteryName => 'Nombre de la lotería';

  @override
  String get raffleLotteryNameRequired =>
      'Por favor ingresa el nombre de la lotería';

  @override
  String get raffleTotalTickets => 'Total de Boletos';

  @override
  String get raffleTotalTicketsRequired =>
      'Por favor ingresa el total de boletos';

  @override
  String get raffleMinTickets => 'Debe haber al menos 1 boleto';

  @override
  String raffleMaxTickets(int max) {
    return 'Máximo $max boletos';
  }

  @override
  String get raffleSelectDrawDate => 'Seleccionar Fecha del Sorteo';

  @override
  String get raffleCreating => 'Creando…';

  @override
  String get raffleCreate => 'Crear Rifa';

  @override
  String get raffleEditTitle => '✏️ Editar Rifa';

  @override
  String raffleSoldCheckError(String detail) {
    return 'No se pudo revisar los números vendidos: $detail';
  }

  @override
  String get prizeOptional => 'Premio (opcional)';

  @override
  String get prizeHint => 'Ej.: Moto Yamaha FZ 2025';

  @override
  String get prizeHelper => 'Sale en el boleto y en los mensajes.';

  @override
  String get priceChangeTitle => 'Cambiar el precio';

  @override
  String priceChangeCommitted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count números vendidos o apartados',
      one: '1 número vendido o apartado',
    );
    return '$_temp0';
  }

  @override
  String priceChangeQuestionMixed(String what) {
    return 'Ya hay $what a precios anteriores. ¿A qué precio quedan?';
  }

  @override
  String priceChangeQuestion(String what, String price) {
    return 'Ya hay $what a $price. ¿A qué precio quedan?';
  }

  @override
  String get priceChangeKeepMixed => 'Mantener sus precios';

  @override
  String priceChangeKeep(String price) {
    return 'Mantener $price';
  }

  @override
  String priceChangeKeepHint(String price) {
    return 'Recomendado. Solo las ventas nuevas usan $price.';
  }

  @override
  String priceChangeApply(int count, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pasar todos a $price',
      one: 'Pasarlo a $price',
    );
    return '$_temp0';
  }

  @override
  String get priceChangeApplyHint =>
      'Si el precio anterior fue un error. También cambia lo ya cobrado y apartado.';

  @override
  String raffleWinnerIs(String number) {
    return 'Ganador: $number';
  }

  @override
  String get raffleShareTooltip => 'Compartir rifa';

  @override
  String get raffleEditTooltip => 'Editar rifa';

  @override
  String get raffleChangeStatusTooltip => 'Cambiar estado de la rifa';

  @override
  String get raffleDelete => 'Eliminar Rifa';

  @override
  String get raffleDeleteConfirm =>
      '¿Seguro que quieres eliminar esta rifa? Se moverá a la papelera y podrás restaurarla desde allí.';

  @override
  String get statusChangeTitle => 'Cambiar Estado';

  @override
  String get statusChangeHint => 'Selecciona un nuevo estado para esta rifa';

  @override
  String get statusActiveHint =>
      'La rifa está activa y se pueden vender tickets';

  @override
  String get statusInactiveHint =>
      'Pausada temporalmente, no se venderán tickets';

  @override
  String get statusExpiredHint =>
      'La rifa ha finalizado y ya no está disponible';

  @override
  String get summaryTitle => 'Resumen Financiero';

  @override
  String summaryTickets(int count) {
    return '$count Tickets';
  }

  @override
  String get summaryGoal => 'Meta De Ventas: ';

  @override
  String get summaryCollected => 'Cobrado';

  @override
  String get summaryPending => 'Pendiente';

  @override
  String summaryTotalSales(String amount) {
    return 'Total ventas: $amount';
  }

  @override
  String summarySemantics(
      String goal,
      String collected,
      String collectedPercent,
      String reserved,
      String reservedPercent,
      String pending,
      String pendingPercent,
      String totalSales,
      int tickets) {
    return 'Resumen financiero. Meta de ventas: $goal. Cobrado: $collected, $collectedPercent. Reservado: $reserved, $reservedPercent. Pendiente: $pending, $pendingPercent. Total ventas: $totalSales. $tickets tickets.';
  }

  @override
  String get buyers => 'Compradores';

  @override
  String get buyersViewList => 'Ver lista';

  @override
  String get buyersSold => 'Vendidas';

  @override
  String get buyersReserved => 'Reservadas';

  @override
  String buyersSemantics(int total, int sold, int reserved) {
    return 'Compradores. Total: $total. Vendidas: $sold. Reservadas: $reserved. Ver lista';
  }

  @override
  String get gridNoTicketsToDraw => 'No hay boletos para sortear';

  @override
  String get gridConfirmWinner => 'Confirmar Número Ganador';

  @override
  String get gridConfirmWinnerIntro =>
      '¿Deseas establecer este número como el ganador?';

  @override
  String gridWinningNumberIs(String number) {
    return 'Número ganador: $number';
  }

  @override
  String get gridWinningNumber => 'Número Ganador';

  @override
  String get gridWinningNumberIntro => 'El número ganador es:';

  @override
  String get gridResetDraw => 'Reiniciar Sorteo';

  @override
  String gridTicketRange(String start, String end) {
    return 'Boletos $start-$end';
  }

  @override
  String get gridSelectSeveral => 'Seleccionar varios';

  @override
  String get gridAddByNumber => 'Agregar por número';

  @override
  String get gridSearchNumber => 'Buscar número';

  @override
  String get gridWinner => 'Ganador';

  @override
  String get gridViewWinner => 'Ver Número Ganador';

  @override
  String get gridDrawWinner => 'Seleccionar Número Ganador';

  @override
  String get gridRegisterWinner => 'Registrar Número Ganador';

  @override
  String get gridLotteryWinner => 'Número ganador de la lotería';

  @override
  String get gridContinue => 'Continuar';

  @override
  String gridExample(String example) {
    return 'Por ejemplo, $example';
  }

  @override
  String gridDigitsError(int digits) {
    return 'Escribe un número de $digits cifras';
  }

  @override
  String gridNotInRaffle(String number) {
    return 'El número $number no está en esta rifa';
  }

  @override
  String get gridConfirmLotteryIntro =>
      '¿Este es el número que salió en la lotería?';

  @override
  String gridSelectedSemantics(String label) {
    return '$label, seleccionado';
  }

  @override
  String get gridSoldSemantics => 'vendido';

  @override
  String gridSoldToSemantics(String buyer) {
    return 'vendido a $buyer';
  }

  @override
  String get gridReservedSemantics => 'reservado';

  @override
  String gridReservedForSemantics(String buyer) {
    return 'reservado para $buyer';
  }

  @override
  String get gridAvailableSemantics => 'disponible';

  @override
  String gridNumberSemantics(String number, String status) {
    return 'Número $number, $status';
  }

  @override
  String gridNumberWinnerSemantics(String number, String status) {
    return 'Número $number, ganador, $status';
  }

  @override
  String get gridOpen => 'Abrir';

  @override
  String gridNotANumber(String text) {
    return '«$text» no es un número';
  }

  @override
  String gridNotNumbers(String texts) {
    return 'No son números: $texts';
  }

  @override
  String gridQuoted(String text) {
    return '«$text»';
  }

  @override
  String get gridAddHint => 'Por ejemplo: 5, 12, 40-45';

  @override
  String get gridAddHelper =>
      'Sepáralos con comas. Un rango va con guion: 40-45';

  @override
  String gridAddTooMany(int max) {
    return 'Puedes agregar hasta $max números a la vez. Escríbelos en varias partes.';
  }

  @override
  String get gridHolderSold => 'Número vendido';

  @override
  String gridHolderSoldTo(String buyer) {
    return 'Vendido a $buyer';
  }

  @override
  String get gridHolderReserved => 'Número reservado';

  @override
  String gridHolderReservedFor(String buyer) {
    return 'Reservado para $buyer';
  }

  @override
  String get gridHolderNone => 'Este número no se vendió';

  @override
  String selectionTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seleccionados',
      one: '1 seleccionado',
      zero: 'Selecciona números',
    );
    return '$_temp0';
  }

  @override
  String get selectionExit => 'Salir de la selección';

  @override
  String get selectionHint => 'Toca los números para seleccionarlos';

  @override
  String selectionTotalMixed(String numbers, String total) {
    return '$numbers = $total';
  }

  @override
  String selectionTotal(String numbers, String price, String total) {
    return '$numbers × $price = $total';
  }

  @override
  String selectionSemantics(String title, String numbers, String total) {
    return '$title: $numbers. Total $total';
  }

  @override
  String get selectionAssign => 'Asignar a comprador';

  @override
  String get selectionSendTicket => 'Enviar boleto';

  @override
  String get selectionMarkPaid => 'Marcar pagados';

  @override
  String get selectionRelease => 'Liberar';

  @override
  String numbersAndMore(String numbers, int count) {
    return '$numbers y $count más';
  }

  @override
  String numberNotInRaffle(String number) {
    return 'El $number no está en esta rifa';
  }

  @override
  String numbersNotInRaffle(String numbers) {
    return 'No están en esta rifa: $numbers';
  }

  @override
  String numbersAdded(int count, String numbers) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count números agregados',
      one: '1 número agregado',
    );
    return '$_temp0: $numbers';
  }

  @override
  String conflictLine(int count, String numbers, String buyer) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$numbers son de $buyer',
      one: '$numbers es de $buyer',
    );
    return '$_temp0';
  }

  @override
  String get conflictSomeoneElse => 'otra persona';

  @override
  String conflictMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'y $count números de otras personas',
      one: 'y 1 número de otras personas',
    );
    return '$_temp0';
  }

  @override
  String get assignConflictTitle => 'Estos números ya tienen comprador';

  @override
  String assignConflictBody(String conflicts, String name) {
    return '$conflicts\n\n¿Reemplazarlos por $name?';
  }

  @override
  String get assignReplace => 'Reemplazar';

  @override
  String assignSoldTo(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count números vendidos a $name',
      one: '1 número vendido a $name',
    );
    return '$_temp0';
  }

  @override
  String assignReservedFor(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count números reservados para $name',
      one: '1 número reservado para $name',
    );
    return '$_temp0';
  }

  @override
  String releaseTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Liberar $count números',
      one: 'Liberar 1 número',
    );
    return '$_temp0';
  }

  @override
  String releaseBody(String numbers, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Se borrarán el nombre y el contacto de esos números y quedarán disponibles.',
      one:
          'Se borrarán el nombre y el contacto de ese número y quedará disponible.',
    );
    return '$numbers\n\n$_temp0 Podrás deshacerlo justo después.';
  }

  @override
  String releaseDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count números liberados',
      one: '1 número liberado',
    );
    return '$_temp0';
  }

  @override
  String markPaidDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count números marcados como pagados',
      one: '1 número marcado como pagado',
    );
    return '$_temp0';
  }

  @override
  String get undoDone => 'Cambio deshecho';

  @override
  String get buyerName => 'Nombre del comprador';

  @override
  String get buyerNameRequired => 'El nombre del comprador es obligatorio';

  @override
  String get buyerContact => 'Información de contacto';

  @override
  String get buyerContactRequired =>
      'La información de contacto es obligatoria';

  @override
  String assignSummary(int count, String numbers) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count números',
      one: '1 número',
    );
    return '$_temp0: $numbers';
  }

  @override
  String get ticketTitle => 'Ticket';

  @override
  String get ticketPreview => 'Vista Previa';

  @override
  String get ticketStatus => 'Estado del Ticket';

  @override
  String ticketBuyerHas(String buyer, int count, String numbers) {
    return '$buyer tiene $count números: $numbers';
  }

  @override
  String get ticketThisBuyer => 'Este comprador';

  @override
  String ticketSendAll(int count) {
    return 'Enviar boleto con los $count';
  }

  @override
  String get ticketSelectAll => 'Seleccionarlos';

  @override
  String ticketSoldMessage(String number, String buyer) {
    return 'Número $number vendido a $buyer. Ya puedes compartirlo.';
  }

  @override
  String ticketReservedMessage(String number, String buyer) {
    return 'Número $number reservado para $buyer. Ya puedes compartirlo.';
  }

  @override
  String ticketReleasedMessage(String number) {
    return 'Número $number liberado.';
  }

  @override
  String get ticketConfirmSale => 'Confirmar Venta';

  @override
  String get ticketConfirmReservation => 'Confirmar Reserva';

  @override
  String get ticketRelease => 'Liberar Ticket';

  @override
  String get ticketLockedWinner =>
      'Esta rifa ya tiene número ganador. Solo se pueden liberar tickets, no vender ni reservar.';

  @override
  String get ticketLockedInactive =>
      'Esta rifa no está activa. Solo se pueden liberar tickets, no vender ni reservar.';

  @override
  String get ticketAvailableButton => 'DISPONIBLE';

  @override
  String get ticketReservedButton => 'RESERVADO';

  @override
  String get ticketSoldButton => 'VENDIDO';

  @override
  String get ticketBuyerSetup => 'Configurar Comprador';

  @override
  String ticketOf(String buyer) {
    return 'Boleto de $buyer';
  }

  @override
  String get ticketGeneric => 'Boleto';

  @override
  String get ticketCaptureError =>
      'No se pudo capturar el ticket. Inténtalo de nuevo.';

  @override
  String get ticketImageError => 'No se pudo generar la imagen del ticket.';

  @override
  String ticketShareTextError(String detail) {
    return 'No se pudo compartir el texto: $detail';
  }

  @override
  String get ticketThanks => '¡Gracias por participar!';

  @override
  String get ticketThanksUpper => '¡GRACIAS POR PARTICIPAR!';

  @override
  String get ticketHeader => 'TICKET DE RIFA';

  @override
  String get ticketBuyerInfo => 'INFORMACIÓN DEL COMPRADOR';

  @override
  String ticketNameIs(String name) {
    return 'Nombre: $name';
  }

  @override
  String ticketContactIs(String contact) {
    return 'Contacto: $contact';
  }

  @override
  String ticketQr(int number, String status, String name, String contact) {
    return 'Ticket #$number\nEstado: $status\nNombre: $name\nContacto: $contact';
  }

  @override
  String get ticketSendAsText => 'Enviar como texto';

  @override
  String get ticketPaid => 'Pagado';

  @override
  String get ticketReservedUnpaid => 'Reservado, pendiente de pago';

  @override
  String ticketPaidCount(int count) {
    return 'Pagado ($count)';
  }

  @override
  String ticketPendingCount(int count) {
    return 'Pendiente ($count)';
  }

  @override
  String ticketPricePerNumber(String price) {
    return 'Precio por número: $price';
  }

  @override
  String get ticketPaidSemantics => 'pagado';

  @override
  String get ticketReservedSemantics => 'reservado';

  @override
  String get ticketFileName => 'boleta';

  @override
  String get ticketFileNumbers => 'numeros';

  @override
  String messageRaffle(String name) {
    return 'Rifa: $name';
  }

  @override
  String messageTicketFor(String name) {
    return 'Boleto de la rifa: $name';
  }

  @override
  String messagePlaysWith(String lottery) {
    return 'Juega con: $lottery';
  }

  @override
  String messagePricePerNumber(String price) {
    return 'Valor por número: $price';
  }

  @override
  String get messageNoneAvailable => 'Ya no quedan números disponibles.';

  @override
  String messageAllAvailable(String first, String last) {
    return 'Todos los números están disponibles: del $first al $last.';
  }

  @override
  String messageAvailableCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count números disponibles:',
      one: 'Queda 1 número disponible:',
    );
    return '$_temp0';
  }

  @override
  String messageBuyer(String buyer) {
    return 'Comprador: $buyer';
  }

  @override
  String messageNumbers(int count, String numbers) {
    return 'Números ($count): $numbers';
  }

  @override
  String messagePaidNumbers(int count, String numbers) {
    return 'Pagados ($count): $numbers';
  }

  @override
  String messageReservedNumbers(int count, String numbers) {
    return 'Reservados, pendientes de pago ($count): $numbers';
  }

  @override
  String get messageAllReserved => 'Todos reservados, pendientes de pago.';

  @override
  String get messageAllPaid => 'Todos pagados.';

  @override
  String messageTotal(String amount) {
    return 'Total: $amount';
  }

  @override
  String messagePaid(String amount) {
    return 'Pagado: $amount';
  }

  @override
  String messagePending(String amount) {
    return 'Pendiente: $amount';
  }

  @override
  String get buyersListTitle => 'Lista de Compradores';

  @override
  String get availableNumbers => 'Números disponibles';

  @override
  String buyersLoadAvailableError(String detail) {
    return 'No se pudieron cargar los disponibles: $detail';
  }

  @override
  String get buyersLoadingAvailable => 'Cargando números disponibles';

  @override
  String get buyersSearchNumber => 'Buscar por número';

  @override
  String get buyersSearchName => 'Buscar por nombre';

  @override
  String get buyersSearchContact => 'Buscar por contacto';

  @override
  String get buyersSearchAny => 'Buscar por número, nombre o contacto';

  @override
  String get buyersNoBuyer => 'Sin comprador';

  @override
  String get buyersNoResults => 'Sin resultados para la búsqueda';

  @override
  String get buyersNoAvailable => 'No hay números disponibles';

  @override
  String get buyersNoneWithFilter => 'No hay compradores con este filtro';

  @override
  String get buyersFilterAny => 'Todo';

  @override
  String get buyersFilterAll => 'Todos';

  @override
  String get exportList => 'Exportar lista';

  @override
  String exportAs(String format) {
    return 'Exportar $format';
  }

  @override
  String get exportNothing => 'No hay números para exportar con este filtro';

  @override
  String exportFormatError(String format, String detail) {
    return 'Error al exportar $format: $detail';
  }

  @override
  String get exportFileAvailable => 'disponibles';

  @override
  String get exportFileBuyers => 'compradores';

  @override
  String exportAvailableCount(int count) {
    return 'Disponibles: $count';
  }

  @override
  String exportTicketCount(int count) {
    return 'Total boletas: $count';
  }

  @override
  String exportTotalAvailable(int count) {
    return 'Total disponibles: $count';
  }

  @override
  String get exportSummary => 'Resumen:';

  @override
  String exportSoldCount(int count) {
    return 'Vendidas: $count';
  }

  @override
  String exportReservedCount(int count) {
    return 'Reservadas: $count';
  }

  @override
  String exportTotalValue(String amount) {
    return 'Valor total: $amount';
  }

  @override
  String trashCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rifas en la papelera',
      one: '1 rifa en la papelera',
    );
    return '$_temp0';
  }

  @override
  String get trashEmptyAction => 'Vaciar';

  @override
  String get trashEmptyTitle => 'Vaciar papelera';

  @override
  String trashEmptyConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rifas',
      one: '1 rifa',
    );
    return 'Se eliminarán definitivamente $_temp0 y todos sus boletos. Esta acción no se puede deshacer.';
  }

  @override
  String trashSoldOf(int sold, int total) {
    return '$sold vendidos · $total boletos';
  }

  @override
  String trashDeletedOn(String date) {
    return 'Eliminada el $date';
  }

  @override
  String get trashRestore => 'Restaurar';

  @override
  String get trashDeleteForever => 'Eliminar definitivamente';

  @override
  String trashDeleteConfirm(String name, int count) {
    return '\"$name\" y sus $count boletos se borrarán para siempre. Esta acción no se puede deshacer.';
  }

  @override
  String get trashEmpty => 'La papelera está vacía';

  @override
  String get trashEmptyHint =>
      'Las rifas que elimines aparecerán aquí\ny podrás restaurarlas.';

  @override
  String get posterTitle => 'Compartir Rifa';

  @override
  String get posterDefaultMessage => '¡Participa en nuestra rifa!';

  @override
  String get posterDefaultFont => 'Según plantilla';

  @override
  String posterPickImageError(String detail) {
    return 'Error al seleccionar imagen: $detail';
  }

  @override
  String get posterCaptureError =>
      'No se pudo capturar la vista previa. Inténtalo de nuevo.';

  @override
  String posterAvailableSubject(String name) {
    return 'Números disponibles - $name';
  }

  @override
  String get posterFilePrefix => 'rifa';

  @override
  String posterResponsibleIs(String name) {
    return 'Responsable: $name';
  }

  @override
  String get posterTemplate => 'Plantilla';

  @override
  String get posterDetails => 'Datos del póster';

  @override
  String get posterResponsible => 'Responsable';

  @override
  String get posterResponsibleHint => 'Nombre de quien organiza';

  @override
  String get posterPrizeHint => 'Ej.: una moto o \$1.000.000';

  @override
  String get posterContactHint => 'WhatsApp o teléfono';

  @override
  String get posterPhrase => 'Frase';

  @override
  String get posterPhraseHint =>
      'Ej.: Juega el viernes con la Lotería de Risaralda';

  @override
  String get posterBackground => 'Fondo';

  @override
  String get posterImage => 'Imagen';

  @override
  String get posterSolidColor => 'Color sólido';

  @override
  String get posterBackgroundColor => 'Color de fondo';

  @override
  String get posterImageHint => 'Reemplaza el color y el patrón';

  @override
  String get posterChooseImage => 'Elegir imagen de fondo';

  @override
  String get posterFont => 'Fuente del texto';

  @override
  String get posterTicketColors => 'Colores de los tickets';

  @override
  String get posterTicketColorsHint => 'Fondo y texto según el estado';

  @override
  String get posterRestore => 'Restablecer';

  @override
  String get posterText => 'Texto';

  @override
  String posterBackgroundOf(String status) {
    return 'Fondo de $status';
  }

  @override
  String posterTextOf(String status) {
    return 'Texto de $status';
  }

  @override
  String get posterUseGlobalText => 'Usar el color de texto global';

  @override
  String get posterVisibleElements => 'Elementos visibles';

  @override
  String get posterShowDate => 'Mostrar fecha y lotería';

  @override
  String get posterShowPrice => 'Mostrar precio';

  @override
  String get posterShowProgress => 'Mostrar barra de progreso';

  @override
  String get posterShowPercent => 'Mostrar detalles de porcentaje';

  @override
  String get posterBoldText => 'Texto en negrita';

  @override
  String get posterShowLogo => 'Mostrar logo';

  @override
  String get posterRoundLogo => 'Logo redondeado';

  @override
  String get posterLogoSize => 'Tamaño del logo';

  @override
  String get posterTitleSize => 'Tamaño del título';

  @override
  String get posterTicketOpacity => 'Opacidad de los tickets';

  @override
  String get posterPreview => 'Vista previa del póster de la rifa';

  @override
  String get posterShareText => 'Compartir disponibles como texto';

  @override
  String get posterCustomize => 'Personalización';

  @override
  String get posterTextColor => 'Color de texto';

  @override
  String get posterShareMessage => 'Mensaje al compartir';

  @override
  String get posterTemplateCustom => 'Personalizado';

  @override
  String get posterTemplateHearts => 'Corazones';

  @override
  String get posterTemplateElegant => 'Elegante';

  @override
  String get posterTemplateParty => 'Fiesta';

  @override
  String get posterTemplateChristmas => 'Navidad';

  @override
  String get posterTemplateMinimal => 'Minimal';

  @override
  String get posterTemplateOcean => 'Océano';

  @override
  String get posterTemplateSoccer => 'Fútbol';

  @override
  String get posterTemplateBirthday => 'Cumpleaños';

  @override
  String get posterTemplateStars => 'Estrellas';

  @override
  String get posterTemplateHalloween => 'Halloween';

  @override
  String get posterTemplateSpring => 'Primavera';
}
