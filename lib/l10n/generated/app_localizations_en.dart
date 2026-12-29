// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get save => 'Save';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get add => 'Add';

  @override
  String get confirm => 'Confirm';

  @override
  String get accept => 'OK';

  @override
  String get back => 'Back';

  @override
  String get view => 'View';

  @override
  String get share => 'Share';

  @override
  String get download => 'Download';

  @override
  String get retry => 'Try again';

  @override
  String get undo => 'Undo';

  @override
  String get total => 'Total';

  @override
  String get name => 'Name';

  @override
  String get contact => 'Contact';

  @override
  String get number => 'Number';

  @override
  String get numbers => 'Numbers';

  @override
  String get status => 'Status';

  @override
  String get description => 'Description';

  @override
  String get prize => 'Prize';

  @override
  String get fieldRequired => 'Required field';

  @override
  String get selectDate => 'Select date';

  @override
  String get firstPage => 'First page';

  @override
  String get previousPage => 'Previous page';

  @override
  String get nextPage => 'Next page';

  @override
  String get lastPage => 'Last page';

  @override
  String pageOf(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String couldNotOpen(String target) {
    return 'Couldn\'t open $target';
  }

  @override
  String errorWithDetail(String detail) {
    return 'Error: $detail';
  }

  @override
  String errorExporting(String detail) {
    return 'Export failed: $detail';
  }

  @override
  String errorSharing(String detail) {
    return 'Sharing failed: $detail';
  }

  @override
  String get errorSomethingWrong => 'Something went wrong';

  @override
  String get errorRaffleNotFound => 'This raffle no longer exists.';

  @override
  String get errorRaffleNotLoaded => 'No raffle is loaded on this screen.';

  @override
  String get errorNoParticipantsToDraw =>
      'There are no participants available for the draw.';

  @override
  String get galleryPermissionDenied => 'Gallery permission denied';

  @override
  String get imageSavedToGallery => 'Image saved to the gallery';

  @override
  String get drawDate => 'Draw date';

  @override
  String drawDateIs(String date) {
    return 'Draw date: $date';
  }

  @override
  String dateIs(String date) {
    return 'Date: $date';
  }

  @override
  String prizeIs(String prize) {
    return 'Prize: $prize';
  }

  @override
  String priceIs(String price) {
    return 'Price: $price';
  }

  @override
  String lotteryIs(String lottery) {
    return 'Lottery: $lottery';
  }

  @override
  String get rangeTo => 'to';

  @override
  String get rangeThrough => 'to';

  @override
  String get statusAvailable => 'Available';

  @override
  String get statusReserved => 'Reserved';

  @override
  String get statusSold => 'Sold';

  @override
  String get statusAvailablePlural => 'Available';

  @override
  String get statusReservedPlural => 'Reserved';

  @override
  String get statusSoldPlural => 'Sold';

  @override
  String numberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count numbers',
      one: '1 number',
    );
    return '$_temp0';
  }

  @override
  String unpaidReservationCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unpaid reservations',
      one: '1 unpaid reservation',
    );
    return '$_temp0';
  }

  @override
  String get navRaffles => 'Raffles';

  @override
  String get navGiveaways => 'Giveaways';

  @override
  String get navTrash => 'Trash';

  @override
  String get settings => 'Settings';

  @override
  String get help => 'Help';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'Automatic';

  @override
  String get settingsLanguageSystemHint => 'Uses your phone\'s language';

  @override
  String settingsLanguageSystemNow(String language) {
    return 'Automatic ($language)';
  }

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsPhoneNotifications => 'Phone notifications';

  @override
  String get settingsPhoneNotificationsHint =>
      'Reminders even when the app is closed.';

  @override
  String get settingsReminderTime => 'Reminder time';

  @override
  String get settingsWhichAlerts => 'Which alerts to get';

  @override
  String get settingsWhichAlertsHint =>
      'They also decide what shows up under the alerts bell.';

  @override
  String get settingsNotificationsBlocked =>
      'To get alerts, allow notifications for Raffle in your phone settings.';

  @override
  String get settingsOpenSystem => 'Open settings';

  @override
  String get updateRequiredTitle => 'Update required';

  @override
  String get updateRequiredBody =>
      'A new version of the app is available. Update to continue and get the latest changes.';

  @override
  String get updateAction => 'Update';

  @override
  String get alertChannelDraws => 'Draws';

  @override
  String get alertChannelDrawsHint =>
      'Draw day reminders and raffles that still have no winner.';

  @override
  String get alertChannelPayments => 'Payments';

  @override
  String get alertChannelPaymentsHint =>
      'Reserved numbers that are still unpaid.';

  @override
  String get alertChannelTrash => 'Trash';

  @override
  String get alertChannelTrashHint =>
      'Raffles about to be deleted from the trash.';

  @override
  String get alertTypeDrawTomorrow => 'Draw tomorrow';

  @override
  String get alertTypeDrawTomorrowHint =>
      'The day before, with the numbers left and the unpaid reservations.';

  @override
  String get alertTypeDrawToday => 'Draw day';

  @override
  String get alertTypeDrawTodayHint =>
      'To draw or enter the winning number that same day.';

  @override
  String get alertTypeDrawOverdue => 'Overdue raffle with no winner';

  @override
  String get alertTypeDrawOverdueHint =>
      'When the date has passed and the raffle still has no winning number.';

  @override
  String get alertTypeUnpaid => 'Unpaid reservations';

  @override
  String get alertTypeUnpaidHint =>
      'Two days before the draw and when a reservation is over 3 days old.';

  @override
  String get alertTypeGiveawayToday => 'Giveaways among participants';

  @override
  String get alertTypeGiveawayTodayHint =>
      'On the day of the giveaway and while it is still pending.';

  @override
  String get alertTypeTrashExpiring => 'Trash about to expire';

  @override
  String get alertTypeTrashExpiringHint =>
      'Three days before a raffle is deleted forever.';

  @override
  String get alertTypeSoldOut => 'Raffle sold out';

  @override
  String get alertTypeSoldOutHint =>
      'When there are no numbers left. In the app only.';

  @override
  String get alertTypeNewTutorial => 'New tutorials';

  @override
  String get alertTypeNewTutorialHint =>
      'When there is a new video in “Help”. In the app only.';

  @override
  String alertDrawTomorrowTitle(String name) {
    return 'Draw tomorrow: $name';
  }

  @override
  String alertDrawTomorrowBody(String name, String stock) {
    return 'The draw for “$name” is tomorrow. $stock';
  }

  @override
  String alertDrawTodayTitle(String name) {
    return 'Draw today: $name';
  }

  @override
  String alertDrawTodayLotteryBody(String name) {
    return 'The draw for “$name” is today. When the result is out, enter the winning number.';
  }

  @override
  String alertDrawTodayAppBody(String name) {
    return 'The draw for “$name” is today. You can draw the winner now.';
  }

  @override
  String alertOverdueTitle(String name) {
    return 'No winning number yet: $name';
  }

  @override
  String alertOverdueBody(String name, String date) {
    return 'The draw for “$name” was on $date and it still has no winning number.';
  }

  @override
  String alertSoldOutTitle(String name) {
    return 'Raffle sold out: $name';
  }

  @override
  String alertSoldOutLotteryBody(String name) {
    return 'You sold every number in “$name”! Enter the winning number when the result is out.';
  }

  @override
  String alertSoldOutAppBody(String name) {
    return 'You sold every number in “$name”! You can draw the winner now.';
  }

  @override
  String alertSoldOutUnpaidBody(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reservations',
      one: '1 reservation',
    );
    return 'There are no numbers left in “$name”. You still have to collect $_temp0.';
  }

  @override
  String alertUnpaidTitle(String name) {
    return 'Unpaid reservations: $name';
  }

  @override
  String alertUnpaidBeforeDrawBody(int count, String name, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reserved numbers',
      one: '1 reserved number',
    );
    return '$_temp0 still unpaid in “$name”. The draw is in $days days.';
  }

  @override
  String alertUnpaidAgedBody(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reservations in “$name” have',
      one: '1 reservation in “$name” has',
    );
    return '$_temp0 been unpaid for over 3 days.';
  }

  @override
  String alertUnpaidIn(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unpaid reservations',
      one: '1 unpaid reservation',
    );
    return '$_temp0 in “$name”.';
  }

  @override
  String alertDrawIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'The draw is in $days days.',
      one: 'The draw is tomorrow.',
      zero: 'The draw is today.',
    );
    return '$_temp0';
  }

  @override
  String alertAllAged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'All of them are over 3 days old.',
      one: 'It is over 3 days old.',
    );
    return '$_temp0';
  }

  @override
  String alertSomeAged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count of them are over 3 days old.',
      one: '1 of them is over 3 days old.',
    );
    return '$_temp0';
  }

  @override
  String alertFreeNumbers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'There are $count numbers left',
      one: 'There is 1 number left',
      zero: 'There are no numbers left',
    );
    return '$_temp0';
  }

  @override
  String alertStockFree(String free) {
    return '$free.';
  }

  @override
  String alertStockFreeAndUnpaid(String free, String unpaid) {
    return '$free and $unpaid.';
  }

  @override
  String alertStockNoneButUnpaid(String free, String unpaid) {
    return '$free, but you have $unpaid.';
  }

  @override
  String alertGiveawayParticipants(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants',
      one: '1 participant',
      zero: 'no participants yet',
    );
    return '$_temp0';
  }

  @override
  String alertGiveawayTodayTitle(String name) {
    return 'Giveaway today: $name';
  }

  @override
  String alertGiveawayTodayBody(String name, String participants) {
    return 'The giveaway “$name” is today: $participants.';
  }

  @override
  String alertGiveawayPendingTitle(String name) {
    return 'Pending giveaway: $name';
  }

  @override
  String alertGiveawayPendingBody(
      String name, String date, String participants) {
    return 'The giveaway “$name” was on $date and is still pending: $participants.';
  }

  @override
  String alertTrashTitle(String name) {
    return 'Trash: $name';
  }

  @override
  String alertTrashBody(int days, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'The raffle “$name” will be deleted from the trash in $days days.',
      one: 'The raffle “$name” will be deleted from the trash tomorrow.',
      zero: 'The raffle “$name” will be deleted from the trash today.',
    );
    return '$_temp0 Restore it if you still need it.';
  }

  @override
  String get alertNewTutorialTitle => 'New tutorial';

  @override
  String alertNewTutorialBody(String title) {
    return 'There is a new video in “Help”: “$title”.';
  }

  @override
  String get alerts => 'Alerts';

  @override
  String get alertsLoading => 'Loading alerts';

  @override
  String alertsPendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pending alerts',
      one: '1 pending alert',
      zero: 'No pending alerts',
    );
    return '$_temp0';
  }

  @override
  String get alertsView => 'View alerts';

  @override
  String get alertsEmptyTitle => 'You have no pending alerts.';

  @override
  String get alertsEmptyBody =>
      'Here you will see today\'s and tomorrow\'s draws, raffles with no winning number and unpaid reservations.';

  @override
  String get alertsMarkFinished => 'Mark as finished';

  @override
  String get alertsMarkedFinished => 'The raffle was marked as finished.';

  @override
  String get alertsOpenRaffle => 'Open raffle';

  @override
  String get alertsOpenGiveaway => 'Open giveaway';

  @override
  String get alertsGoToTrash => 'Go to trash';

  @override
  String get alertsViewTutorials => 'View tutorials';

  @override
  String alertsOverdueBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count raffles are waiting for their winning number',
      one: '1 raffle is waiting for its winning number',
    );
    return '$_temp0';
  }

  @override
  String get alertChipDrawToday => 'Draw today';

  @override
  String get alertChipDrawTomorrow => 'Draw tomorrow';

  @override
  String get alertChipOverdue => 'Overdue, no winner';

  @override
  String get alertRationaleTitle => 'Want a reminder on draw day?';

  @override
  String get alertRationaleBody =>
      'We\'ll remind you the day before and on draw day, and about unpaid reservations and raffles left without a winning number. You can change this anytime in Settings.';

  @override
  String get alertRationaleLater => 'Not now';

  @override
  String get alertRationaleEnable => 'Turn on';

  @override
  String get giveawayNotFound => 'That giveaway no longer exists.';

  @override
  String get giveawayNew => 'New giveaway';

  @override
  String get giveawayCreateTitle => '🎁 Create giveaway';

  @override
  String get giveawayCreate => 'Create giveaway';

  @override
  String get giveawayNewHeading => 'New giveaway';

  @override
  String get giveawayName => 'Giveaway name';

  @override
  String get giveawayDate => 'Giveaway date';

  @override
  String get giveawayEdit => 'Edit giveaway';

  @override
  String get giveawayNameRequired => 'The name is required';

  @override
  String get giveawayDelete => 'Delete giveaway';

  @override
  String giveawayDeleteConfirm(String name) {
    return 'Are you sure you want to delete \"$name\"? Its participants will be deleted too, and this can\'t be undone.';
  }

  @override
  String get giveawayEmpty => 'No giveaways yet.';

  @override
  String get giveawayOptions => 'Giveaway options';

  @override
  String get giveawayChangeStatus => 'Change giveaway status';

  @override
  String get giveawayStatusPending => 'Pending';

  @override
  String get giveawayStatusCompleted => 'Completed';

  @override
  String get giveawayStatusCancelled => 'Cancelled';

  @override
  String get giveawayReset => 'Reset';

  @override
  String get giveawayResetTitle => 'Reset giveaway';

  @override
  String get giveawayResetConfirm =>
      'The winners, awards and shortlist will be cleared. The participants are kept.';

  @override
  String get giveawayDrawWinner => 'Draw winner';

  @override
  String get giveawayWinnerSelected => '🏆 Winner selected!';

  @override
  String get giveawayPreselect => 'Shortlist';

  @override
  String get giveawayPreselectTitle => 'Shortlist participants';

  @override
  String get giveawayPreselectCount => 'How many to shortlist';

  @override
  String giveawayPreselected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '🎯 $count participants shortlisted',
      one: '🎯 1 participant shortlisted',
    );
    return '$_temp0';
  }

  @override
  String get giveawayAwardGold => '🏆 Gold winner';

  @override
  String get giveawayAwardSilver => '🥈 Silver winner';

  @override
  String get giveawayAwardBronze => '🥉 Bronze winner';

  @override
  String get giveawayAwardSpecial => '🎖️ Special mention';

  @override
  String get giveawayAwardWinner => '🎉 Winner!';

  @override
  String get giveawayStatParticipants => 'Participants';

  @override
  String get giveawayStatPreselected => 'Shortlisted';

  @override
  String get giveawayStatWinners => 'Winners';

  @override
  String get participantNew => 'New participant';

  @override
  String get participantAddTitle => '👤 Add participant';

  @override
  String get participantFieldsRequired => '⚠️ Please fill in all the fields';

  @override
  String get participantAdded => '✅ Participant added';

  @override
  String get participantEmpty => 'No participants yet.';

  @override
  String get helpOtherProducts => 'Other BEMYTECH products';

  @override
  String get helpAboutRaffle => 'About Raffle';

  @override
  String get helpAboutRaffleHint => 'Privacy, terms and raffle.bemytech.io';

  @override
  String get helpSupportSemantics => 'Message support on WhatsApp';

  @override
  String get helpSupportTitle => 'Need help?';

  @override
  String get helpSupportHint => 'Message us on WhatsApp';

  @override
  String get helpSupportGreeting => 'Hi BEMYTECH, I need help with Raffle';

  @override
  String get promoSemantics =>
      'Ad from BEMYTECH. Castevo: manage your whole business with castevo.com';

  @override
  String get promoLearnMore => 'Learn more';

  @override
  String get promoClose => 'Close ad';

  @override
  String get promoTitle => 'Manage your whole business';

  @override
  String get promoSubtitle => 'with castevo.com';

  @override
  String get promoBy => 'A BEMYTECH product';

  @override
  String get promoCardBody =>
      'Your whole business in one place: sales, inventory and customers.';

  @override
  String get promoVisit => 'Visit castevo.com';

  @override
  String get tutorials => 'Tutorials';

  @override
  String get tutorialsTitle => 'Video tutorials';

  @override
  String get tutorialsHint =>
      'Short videos to help you get the most out of the app.';

  @override
  String get tutorialsLoading => 'Loading tutorials';

  @override
  String get tutorialsLoadError =>
      'The tutorials couldn\'t be loaded. Check your internet connection.';

  @override
  String get tutorialsEmpty => 'Tutorials are coming soon.';

  @override
  String tutorialsViewAll(int count) {
    return 'View all $count tutorials';
  }

  @override
  String get tutorialsViewOnYoutube => 'View all on YouTube';

  @override
  String tutorialSemantics(String title, String date) {
    return 'Video: $title. Published on $date';
  }

  @override
  String get about => 'About';

  @override
  String get aboutTagline => 'Raffles and giveaways';

  @override
  String get aboutDevelopedBy => 'Developed by BeMyTech';

  @override
  String get aboutPrivacy => 'Privacy policy';

  @override
  String get aboutTerms => 'Terms and conditions';

  @override
  String get aboutLocalData =>
      'Your raffle and giveaway data is stored only on this device.';

  @override
  String get raffleSearchHint => 'Search by name or lottery number...';

  @override
  String get raffleFilterAll => 'All';

  @override
  String get raffleStatusActive => 'Active';

  @override
  String get raffleStatusInactive => 'Inactive';

  @override
  String get raffleStatusExpired => 'Expired';

  @override
  String rafflePageOf(int page, int pages, int total) {
    return 'Page $page of $pages ($total raffles)';
  }

  @override
  String raffleRange(int start, int end) {
    return 'Raffles $start-$end';
  }

  @override
  String get raffleNoMatches => 'No raffles match your search.';

  @override
  String get raffleEmpty => 'No raffles yet.';

  @override
  String get raffleDrawnInApp => 'Drawn in the app';

  @override
  String rafflePercentSold(String percent) {
    return '$percent% sold';
  }

  @override
  String get raffleOptions => 'Raffle options';

  @override
  String get raffleActivate => 'Activate';

  @override
  String get rafflePause => 'Pause';

  @override
  String get raffleExpire => 'Mark as expired';

  @override
  String get raffleCreateTooltip => 'Create raffle';

  @override
  String get historyEmpty => 'No history yet.';

  @override
  String get raffleSelectDateError => 'Please select a date';

  @override
  String raffleCreateError(String detail) {
    return 'The raffle couldn\'t be created: $detail';
  }

  @override
  String get raffleCreateTitle => 'Create new raffle';

  @override
  String get raffleAddImage => 'Tap to add an image';

  @override
  String get raffleBasicInfo => 'Basic information';

  @override
  String get raffleName => 'Raffle name';

  @override
  String get raffleNameRequired => 'Please enter a name';

  @override
  String get raffleTicketPrice => 'Price per ticket';

  @override
  String get rafflePriceRequired => 'Please enter a price';

  @override
  String get raffleNumberInvalid => 'Please enter a valid number';

  @override
  String get rafflePricePositive => 'The price must be greater than 0';

  @override
  String get rafflePriceInvalid => 'Please enter a valid price';

  @override
  String get raffleDrawSettings => 'Draw settings';

  @override
  String get raffleDrawType => 'Draw type';

  @override
  String raffleTypeIs(String type) {
    return 'Raffle type: $type';
  }

  @override
  String get raffleTypeApp => 'Drawn in the app';

  @override
  String get raffleTypeLottery => 'National lottery';

  @override
  String get raffleDigitCount => 'Number of digits';

  @override
  String raffleDigitOption(int digits, String range) {
    return '$digits digits ($range)';
  }

  @override
  String get raffleLotteryName => 'Lottery name';

  @override
  String get raffleLotteryNameRequired => 'Please enter the lottery name';

  @override
  String get raffleTotalTickets => 'Total tickets';

  @override
  String get raffleTotalTicketsRequired =>
      'Please enter the total number of tickets';

  @override
  String get raffleMinTickets => 'There must be at least 1 ticket';

  @override
  String raffleMaxTickets(int max) {
    return 'Maximum $max tickets';
  }

  @override
  String get raffleSelectDrawDate => 'Select draw date';

  @override
  String get raffleCreating => 'Creating…';

  @override
  String get raffleCreate => 'Create raffle';

  @override
  String get raffleEditTitle => '✏️ Edit raffle';

  @override
  String raffleSoldCheckError(String detail) {
    return 'The sold numbers couldn\'t be checked: $detail';
  }

  @override
  String get prizeOptional => 'Prize (optional)';

  @override
  String get prizeHint => 'E.g. 2025 Yamaha FZ motorcycle';

  @override
  String get prizeHelper => 'Shown on the ticket and in messages.';

  @override
  String get priceChangeTitle => 'Change the price';

  @override
  String priceChangeCommitted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count numbers sold or reserved',
      one: '1 number sold or reserved',
    );
    return '$_temp0';
  }

  @override
  String priceChangeQuestionMixed(String what) {
    return 'You already have $what at earlier prices. Which price should apply?';
  }

  @override
  String priceChangeQuestion(String what, String price) {
    return 'You already have $what at $price. Which price should apply?';
  }

  @override
  String get priceChangeKeepMixed => 'Keep their prices';

  @override
  String priceChangeKeep(String price) {
    return 'Keep $price';
  }

  @override
  String priceChangeKeepHint(String price) {
    return 'Recommended. Only new sales use $price.';
  }

  @override
  String priceChangeApply(int count, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Change all to $price',
      one: 'Change it to $price',
    );
    return '$_temp0';
  }

  @override
  String get priceChangeApplyHint =>
      'If the earlier price was a mistake. It also changes what was already collected and reserved.';

  @override
  String raffleWinnerIs(String number) {
    return 'Winner: $number';
  }

  @override
  String get raffleShareTooltip => 'Share raffle';

  @override
  String get raffleEditTooltip => 'Edit raffle';

  @override
  String get raffleChangeStatusTooltip => 'Change raffle status';

  @override
  String get raffleDelete => 'Delete raffle';

  @override
  String get raffleDeleteConfirm =>
      'Are you sure you want to delete this raffle? It will be moved to the trash, and you can restore it from there.';

  @override
  String get statusChangeTitle => 'Change status';

  @override
  String get statusChangeHint => 'Select a new status for this raffle';

  @override
  String get statusActiveHint => 'The raffle is active and tickets can be sold';

  @override
  String get statusInactiveHint =>
      'Temporarily paused, no tickets will be sold';

  @override
  String get statusExpiredHint =>
      'The raffle has ended and is no longer available';

  @override
  String get summaryTitle => 'Financial summary';

  @override
  String summaryTickets(int count) {
    return '$count tickets';
  }

  @override
  String get summaryGoal => 'Sales goal: ';

  @override
  String get summaryCollected => 'Collected';

  @override
  String get summaryPending => 'Pending';

  @override
  String summaryTotalSales(String amount) {
    return 'Total sales: $amount';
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
    return 'Financial summary. Sales goal: $goal. Collected: $collected, $collectedPercent. Reserved: $reserved, $reservedPercent. Pending: $pending, $pendingPercent. Total sales: $totalSales. $tickets tickets.';
  }

  @override
  String get buyers => 'Buyers';

  @override
  String get buyersViewList => 'View list';

  @override
  String get buyersSold => 'Sold';

  @override
  String get buyersReserved => 'Reserved';

  @override
  String buyersSemantics(int total, int sold, int reserved) {
    return 'Buyers. Total: $total. Sold: $sold. Reserved: $reserved. View list';
  }

  @override
  String get gridNoTicketsToDraw => 'There are no tickets to draw';

  @override
  String get gridConfirmWinner => 'Confirm winning number';

  @override
  String get gridConfirmWinnerIntro => 'Set this number as the winner?';

  @override
  String gridWinningNumberIs(String number) {
    return 'Winning number: $number';
  }

  @override
  String get gridWinningNumber => 'Winning number';

  @override
  String get gridWinningNumberIntro => 'The winning number is:';

  @override
  String get gridResetDraw => 'Reset draw';

  @override
  String gridTicketRange(String start, String end) {
    return 'Tickets $start-$end';
  }

  @override
  String get gridSelectSeveral => 'Select several';

  @override
  String get gridAddByNumber => 'Add by number';

  @override
  String get gridSearchNumber => 'Find number';

  @override
  String get gridWinner => 'Winner';

  @override
  String get gridViewWinner => 'View winning number';

  @override
  String get gridDrawWinner => 'Draw winning number';

  @override
  String get gridRegisterWinner => 'Enter winning number';

  @override
  String get gridLotteryWinner => 'Lottery winning number';

  @override
  String get gridContinue => 'Continue';

  @override
  String gridExample(String example) {
    return 'For example, $example';
  }

  @override
  String gridDigitsError(int digits) {
    return 'Enter a $digits-digit number';
  }

  @override
  String gridNotInRaffle(String number) {
    return 'Number $number is not in this raffle';
  }

  @override
  String get gridConfirmLotteryIntro =>
      'Is this the number that came up in the lottery?';

  @override
  String gridSelectedSemantics(String label) {
    return '$label, selected';
  }

  @override
  String get gridSoldSemantics => 'sold';

  @override
  String gridSoldToSemantics(String buyer) {
    return 'sold to $buyer';
  }

  @override
  String get gridReservedSemantics => 'reserved';

  @override
  String gridReservedForSemantics(String buyer) {
    return 'reserved for $buyer';
  }

  @override
  String get gridAvailableSemantics => 'available';

  @override
  String gridNumberSemantics(String number, String status) {
    return 'Number $number, $status';
  }

  @override
  String gridNumberWinnerSemantics(String number, String status) {
    return 'Number $number, winner, $status';
  }

  @override
  String get gridOpen => 'Open';

  @override
  String gridNotANumber(String text) {
    return '“$text” is not a number';
  }

  @override
  String gridNotNumbers(String texts) {
    return 'These are not numbers: $texts';
  }

  @override
  String gridQuoted(String text) {
    return '“$text”';
  }

  @override
  String get gridAddHint => 'For example: 5, 12, 40-45';

  @override
  String get gridAddHelper =>
      'Separate them with commas. Use a hyphen for a range: 40-45';

  @override
  String gridAddTooMany(int max) {
    return 'You can add up to $max numbers at a time. Enter them in several parts.';
  }

  @override
  String get gridHolderSold => 'Number sold';

  @override
  String gridHolderSoldTo(String buyer) {
    return 'Sold to $buyer';
  }

  @override
  String get gridHolderReserved => 'Number reserved';

  @override
  String gridHolderReservedFor(String buyer) {
    return 'Reserved for $buyer';
  }

  @override
  String get gridHolderNone => 'This number was not sold';

  @override
  String selectionTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      one: '1 selected',
      zero: 'Select numbers',
    );
    return '$_temp0';
  }

  @override
  String get selectionExit => 'Exit selection';

  @override
  String get selectionHint => 'Tap numbers to select them';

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
  String get selectionAssign => 'Assign to buyer';

  @override
  String get selectionSendTicket => 'Send ticket';

  @override
  String get selectionMarkPaid => 'Mark as paid';

  @override
  String get selectionRelease => 'Release';

  @override
  String numbersAndMore(String numbers, int count) {
    return '$numbers and $count more';
  }

  @override
  String numberNotInRaffle(String number) {
    return '$number is not in this raffle';
  }

  @override
  String numbersNotInRaffle(String numbers) {
    return 'Not in this raffle: $numbers';
  }

  @override
  String numbersAdded(int count, String numbers) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count numbers added',
      one: '1 number added',
    );
    return '$_temp0: $numbers';
  }

  @override
  String conflictLine(int count, String numbers, String buyer) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$numbers belong to $buyer',
      one: '$numbers belongs to $buyer',
    );
    return '$_temp0';
  }

  @override
  String get conflictSomeoneElse => 'someone else';

  @override
  String conflictMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'and $count numbers belonging to other people',
      one: 'and 1 number belonging to other people',
    );
    return '$_temp0';
  }

  @override
  String get assignConflictTitle => 'These numbers already have a buyer';

  @override
  String assignConflictBody(String conflicts, String name) {
    return '$conflicts\n\nReplace them with $name?';
  }

  @override
  String get assignReplace => 'Replace';

  @override
  String assignSoldTo(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count numbers sold to $name',
      one: '1 number sold to $name',
    );
    return '$_temp0';
  }

  @override
  String assignReservedFor(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count numbers reserved for $name',
      one: '1 number reserved for $name',
    );
    return '$_temp0';
  }

  @override
  String releaseTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Release $count numbers',
      one: 'Release 1 number',
    );
    return '$_temp0';
  }

  @override
  String releaseBody(String numbers, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'The name and contact for those numbers will be cleared and they will become available.',
      one:
          'The name and contact for that number will be cleared and it will become available.',
    );
    return '$numbers\n\n$_temp0 You can undo it right after.';
  }

  @override
  String releaseDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count numbers released',
      one: '1 number released',
    );
    return '$_temp0';
  }

  @override
  String markPaidDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count numbers marked as paid',
      one: '1 number marked as paid',
    );
    return '$_temp0';
  }

  @override
  String get undoDone => 'Change undone';

  @override
  String get buyerName => 'Buyer name';

  @override
  String get buyerNameRequired => 'The buyer name is required';

  @override
  String get buyerContact => 'Contact information';

  @override
  String get buyerContactRequired => 'Contact information is required';

  @override
  String assignSummary(int count, String numbers) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count numbers',
      one: '1 number',
    );
    return '$_temp0: $numbers';
  }

  @override
  String get ticketTitle => 'Ticket';

  @override
  String get ticketPreview => 'Preview';

  @override
  String get ticketStatus => 'Ticket status';

  @override
  String ticketBuyerHas(String buyer, int count, String numbers) {
    return '$buyer has $count numbers: $numbers';
  }

  @override
  String get ticketThisBuyer => 'This buyer';

  @override
  String ticketSendAll(int count) {
    return 'Send ticket with all $count';
  }

  @override
  String get ticketSelectAll => 'Select them';

  @override
  String ticketSoldMessage(String number, String buyer) {
    return 'Number $number sold to $buyer. You can share it now.';
  }

  @override
  String ticketReservedMessage(String number, String buyer) {
    return 'Number $number reserved for $buyer. You can share it now.';
  }

  @override
  String ticketReleasedMessage(String number) {
    return 'Number $number released.';
  }

  @override
  String get ticketConfirmSale => 'Confirm sale';

  @override
  String get ticketConfirmReservation => 'Confirm reservation';

  @override
  String get ticketRelease => 'Release ticket';

  @override
  String get ticketLockedWinner =>
      'This raffle already has a winning number. Tickets can only be released, not sold or reserved.';

  @override
  String get ticketLockedInactive =>
      'This raffle is not active. Tickets can only be released, not sold or reserved.';

  @override
  String get ticketAvailableButton => 'AVAILABLE';

  @override
  String get ticketReservedButton => 'RESERVED';

  @override
  String get ticketSoldButton => 'SOLD';

  @override
  String get ticketBuyerSetup => 'Buyer details';

  @override
  String ticketOf(String buyer) {
    return '$buyer\'s ticket';
  }

  @override
  String get ticketGeneric => 'Ticket';

  @override
  String get ticketCaptureError =>
      'The ticket couldn\'t be captured. Try again.';

  @override
  String get ticketImageError => 'The ticket image couldn\'t be generated.';

  @override
  String ticketShareTextError(String detail) {
    return 'The text couldn\'t be shared: $detail';
  }

  @override
  String get ticketThanks => 'Thanks for taking part!';

  @override
  String get ticketThanksUpper => 'THANKS FOR TAKING PART!';

  @override
  String get ticketHeader => 'RAFFLE TICKET';

  @override
  String get ticketBuyerInfo => 'BUYER INFORMATION';

  @override
  String ticketNameIs(String name) {
    return 'Name: $name';
  }

  @override
  String ticketContactIs(String contact) {
    return 'Contact: $contact';
  }

  @override
  String ticketQr(int number, String status, String name, String contact) {
    return 'Ticket #$number\nStatus: $status\nName: $name\nContact: $contact';
  }

  @override
  String get ticketSendAsText => 'Send as text';

  @override
  String get ticketPaid => 'Paid';

  @override
  String get ticketReservedUnpaid => 'Reserved, payment pending';

  @override
  String ticketPaidCount(int count) {
    return 'Paid ($count)';
  }

  @override
  String ticketPendingCount(int count) {
    return 'Pending ($count)';
  }

  @override
  String ticketPricePerNumber(String price) {
    return 'Price per number: $price';
  }

  @override
  String get ticketPaidSemantics => 'paid';

  @override
  String get ticketReservedSemantics => 'reserved';

  @override
  String get ticketFileName => 'ticket';

  @override
  String get ticketFileNumbers => 'numbers';

  @override
  String messageRaffle(String name) {
    return 'Raffle: $name';
  }

  @override
  String messageTicketFor(String name) {
    return 'Raffle ticket: $name';
  }

  @override
  String messagePlaysWith(String lottery) {
    return 'Drawn with: $lottery';
  }

  @override
  String messagePricePerNumber(String price) {
    return 'Price per number: $price';
  }

  @override
  String get messageNoneAvailable => 'There are no numbers left.';

  @override
  String messageAllAvailable(String first, String last) {
    return 'All numbers are available: $first to $last.';
  }

  @override
  String messageAvailableCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count numbers left:',
      one: '1 number left:',
    );
    return '$_temp0';
  }

  @override
  String messageBuyer(String buyer) {
    return 'Buyer: $buyer';
  }

  @override
  String messageNumbers(int count, String numbers) {
    return 'Numbers ($count): $numbers';
  }

  @override
  String messagePaidNumbers(int count, String numbers) {
    return 'Paid ($count): $numbers';
  }

  @override
  String messageReservedNumbers(int count, String numbers) {
    return 'Reserved, payment pending ($count): $numbers';
  }

  @override
  String get messageAllReserved => 'All reserved, payment pending.';

  @override
  String get messageAllPaid => 'All paid.';

  @override
  String messageTotal(String amount) {
    return 'Total: $amount';
  }

  @override
  String messagePaid(String amount) {
    return 'Paid: $amount';
  }

  @override
  String messagePending(String amount) {
    return 'Pending: $amount';
  }

  @override
  String get buyersListTitle => 'Buyers list';

  @override
  String get availableNumbers => 'Available numbers';

  @override
  String buyersLoadAvailableError(String detail) {
    return 'The available numbers couldn\'t be loaded: $detail';
  }

  @override
  String get buyersLoadingAvailable => 'Loading available numbers';

  @override
  String get buyersSearchNumber => 'Search by number';

  @override
  String get buyersSearchName => 'Search by name';

  @override
  String get buyersSearchContact => 'Search by contact';

  @override
  String get buyersSearchAny => 'Search by number, name or contact';

  @override
  String get buyersNoBuyer => 'No buyer';

  @override
  String get buyersNoResults => 'No results for your search';

  @override
  String get buyersNoAvailable => 'No numbers available';

  @override
  String get buyersNoneWithFilter => 'No buyers with this filter';

  @override
  String get buyersFilterAny => 'All';

  @override
  String get buyersFilterAll => 'All';

  @override
  String get exportList => 'Export list';

  @override
  String exportAs(String format) {
    return 'Export $format';
  }

  @override
  String get exportNothing => 'There are no numbers to export with this filter';

  @override
  String exportFormatError(String format, String detail) {
    return '$format export failed: $detail';
  }

  @override
  String get exportFileAvailable => 'available';

  @override
  String get exportFileBuyers => 'buyers';

  @override
  String exportAvailableCount(int count) {
    return 'Available: $count';
  }

  @override
  String exportTicketCount(int count) {
    return 'Total tickets: $count';
  }

  @override
  String exportTotalAvailable(int count) {
    return 'Total available: $count';
  }

  @override
  String get exportSummary => 'Summary:';

  @override
  String exportSoldCount(int count) {
    return 'Sold: $count';
  }

  @override
  String exportReservedCount(int count) {
    return 'Reserved: $count';
  }

  @override
  String exportTotalValue(String amount) {
    return 'Total value: $amount';
  }

  @override
  String trashCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count raffles in the trash',
      one: '1 raffle in the trash',
    );
    return '$_temp0';
  }

  @override
  String get trashEmptyAction => 'Empty';

  @override
  String get trashEmptyTitle => 'Empty trash';

  @override
  String trashEmptyConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count raffles',
      one: '1 raffle',
    );
    return '$_temp0 and all their tickets will be permanently deleted. This can\'t be undone.';
  }

  @override
  String trashSoldOf(int sold, int total) {
    return '$sold sold · $total tickets';
  }

  @override
  String trashDeletedOn(String date) {
    return 'Deleted on $date';
  }

  @override
  String get trashRestore => 'Restore';

  @override
  String get trashDeleteForever => 'Delete permanently';

  @override
  String trashDeleteConfirm(String name, int count) {
    return '\"$name\" and its $count tickets will be deleted forever. This can\'t be undone.';
  }

  @override
  String get trashEmpty => 'The trash is empty';

  @override
  String get trashEmptyHint =>
      'Raffles you delete will appear here\nand you can restore them.';

  @override
  String get posterTitle => 'Share raffle';

  @override
  String get posterDefaultMessage => 'Join our raffle!';

  @override
  String get posterDefaultFont => 'From template';

  @override
  String posterPickImageError(String detail) {
    return 'The image couldn\'t be selected: $detail';
  }

  @override
  String get posterCaptureError =>
      'The preview couldn\'t be captured. Try again.';

  @override
  String posterAvailableSubject(String name) {
    return 'Available numbers - $name';
  }

  @override
  String get posterFilePrefix => 'raffle';

  @override
  String posterResponsibleIs(String name) {
    return 'Organizer: $name';
  }

  @override
  String get posterTemplate => 'Template';

  @override
  String get posterDetails => 'Poster details';

  @override
  String get posterResponsible => 'Organizer';

  @override
  String get posterResponsibleHint => 'Name of the organizer';

  @override
  String get posterPrizeHint => 'E.g. a motorcycle or \$1,000';

  @override
  String get posterContactHint => 'WhatsApp or phone';

  @override
  String get posterPhrase => 'Tagline';

  @override
  String get posterPhraseHint => 'E.g. Drawn on Friday with the state lottery';

  @override
  String get posterBackground => 'Background';

  @override
  String get posterImage => 'Image';

  @override
  String get posterSolidColor => 'Solid color';

  @override
  String get posterBackgroundColor => 'Background color';

  @override
  String get posterImageHint => 'Replaces the color and pattern';

  @override
  String get posterChooseImage => 'Choose background image';

  @override
  String get posterFont => 'Text font';

  @override
  String get posterTicketColors => 'Ticket colors';

  @override
  String get posterTicketColorsHint => 'Background and text by status';

  @override
  String get posterRestore => 'Reset';

  @override
  String get posterText => 'Text';

  @override
  String posterBackgroundOf(String status) {
    return '$status: background';
  }

  @override
  String posterTextOf(String status) {
    return '$status: text';
  }

  @override
  String get posterUseGlobalText => 'Use the global text color';

  @override
  String get posterVisibleElements => 'Visible elements';

  @override
  String get posterShowDate => 'Show date and lottery';

  @override
  String get posterShowPrice => 'Show price';

  @override
  String get posterShowProgress => 'Show progress bar';

  @override
  String get posterShowPercent => 'Show percentage details';

  @override
  String get posterBoldText => 'Bold text';

  @override
  String get posterShowLogo => 'Show logo';

  @override
  String get posterRoundLogo => 'Rounded logo';

  @override
  String get posterLogoSize => 'Logo size';

  @override
  String get posterTitleSize => 'Title size';

  @override
  String get posterTicketOpacity => 'Ticket opacity';

  @override
  String get posterPreview => 'Raffle poster preview';

  @override
  String get posterShareText => 'Share available numbers as text';

  @override
  String get posterCustomize => 'Customize';

  @override
  String get posterTextColor => 'Text color';

  @override
  String get posterShareMessage => 'Message when sharing';

  @override
  String get posterTemplateCustom => 'Custom';

  @override
  String get posterTemplateHearts => 'Hearts';

  @override
  String get posterTemplateElegant => 'Elegant';

  @override
  String get posterTemplateParty => 'Party';

  @override
  String get posterTemplateChristmas => 'Christmas';

  @override
  String get posterTemplateMinimal => 'Minimal';

  @override
  String get posterTemplateOcean => 'Ocean';

  @override
  String get posterTemplateSoccer => 'Soccer';

  @override
  String get posterTemplateBirthday => 'Birthday';

  @override
  String get posterTemplateStars => 'Stars';

  @override
  String get posterTemplateHalloween => 'Halloween';

  @override
  String get posterTemplateSpring => 'Spring';
}
