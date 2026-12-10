// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class LEn extends L {
  LEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Podróżniczy';

  @override
  String get navPlan => 'Plan';

  @override
  String get navMap => 'Map';

  @override
  String get navExpenses => 'Expenses';

  @override
  String get navProfile => 'Profile';

  @override
  String get loginWithCode => 'Email code';

  @override
  String get loginWithPassword => 'Password';

  @override
  String get loginIntroCode =>
      'Sign in with your email. We will send you a one-time code, no password needed.';

  @override
  String get loginIntroPassword =>
      'Sign in with your email and password, or create a new account.';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get codeLabel => 'Code from the email';

  @override
  String get sendCode => 'Send code';

  @override
  String get signIn => 'Sign in';

  @override
  String get createAccount => 'Create account';

  @override
  String get forgotPassword => 'Forgot password';

  @override
  String get changeEmail => 'Change email';

  @override
  String get back => 'Back';

  @override
  String codeSentTo(String email) {
    return 'We sent a code to $email. Enter it below. Check your spam folder too.';
  }

  @override
  String confirmSignupTo(String email) {
    return 'Almost done. Enter the code we sent to $email to confirm your address.';
  }

  @override
  String resetSentTo(String email) {
    return 'We sent a code to $email. Enter it and choose a new password.';
  }

  @override
  String get setNewPassword => 'Set new password';

  @override
  String get pleaseWait => 'One moment…';

  @override
  String get errEmail => 'Enter a valid email address.';

  @override
  String get errCodeFormat => 'Enter the code from the email (digits only).';

  @override
  String get errPasswordShort =>
      'The password must be at least 8 characters long.';

  @override
  String get errSend =>
      'Could not send the email. Check your connection and try again. You can request a new one every minute.';

  @override
  String get errTooManyEmails =>
      'We have sent too many emails. Please try again in an hour.';

  @override
  String get errCode => 'The code is wrong or has expired. Request a new one.';

  @override
  String get errWrongPassword => 'Wrong email or password.';

  @override
  String get errEmailNotConfirmed =>
      'This address is not confirmed yet. Sign in with an email code.';

  @override
  String get errAccountExists =>
      'An account with this email already exists. Sign in or use “Forgot password”.';

  @override
  String get errWeakPassword =>
      'This password is too weak. Use a longer one with digits or symbols.';

  @override
  String get errGeneric => 'Something went wrong. Please try again.';

  @override
  String get onbLanguageTitle => 'Choose your language';

  @override
  String get onbLanguageText => 'You can change it later in your profile.';

  @override
  String get onbProfileTitle => 'How should your friends see you?';

  @override
  String get onbProfileText =>
      'Your nickname and photo are visible to people you share trips and expenses with.';

  @override
  String get nicknameLabel => 'Nickname';

  @override
  String get errNickname => 'The nickname must be 1 to 40 characters long.';

  @override
  String get addPhoto => 'Add photo';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get errPhoto =>
      'Could not upload the photo. Choose a JPG or PNG up to 2 MB.';

  @override
  String get next => 'Next';

  @override
  String get start => 'Let’s go';

  @override
  String get save => 'Save';

  @override
  String get saving => 'Saving…';

  @override
  String get cancel => 'Cancel';

  @override
  String get accountSection => 'Account';

  @override
  String get languageLabel => 'App language';

  @override
  String get setPassword => 'Set password';

  @override
  String get setPasswordText =>
      'With a password you can sign in with email and password, without waiting for a code.';

  @override
  String get passwordSaved => 'Password saved.';

  @override
  String get accountSaved => 'Saved.';

  @override
  String get errSave => 'Could not save. Please try again.';

  @override
  String get errLoad => 'Could not load your data.';

  @override
  String get retry => 'Try again';

  @override
  String get signOut => 'Sign out';

  @override
  String get plNewPlan => 'New plan';

  @override
  String get plIntro =>
      'The planner uses the interests, pace and budget from your profile.';

  @override
  String get plDestination => 'Where are you going?';

  @override
  String get plDestinationHint => 'e.g. Lisbon';

  @override
  String get plDays => 'Number of days';

  @override
  String get plFewerDays => 'Fewer days';

  @override
  String get plMoreDays => 'More days';

  @override
  String get plNotes => 'Anything else? (optional)';

  @override
  String get plNotesHint => 'e.g. travelling with a child, no museums';

  @override
  String get plCreate => 'Create plan';

  @override
  String get plBackToPlan => 'Back to plan';

  @override
  String plVersion(int version) {
    return 'Plan · version $version';
  }

  @override
  String plTitle(String title, String days) {
    return '$title, $days';
  }

  @override
  String plCostPerPerson(String amount) {
    return 'approx. $amount / person';
  }

  @override
  String plDay(int n) {
    return 'Day $n';
  }

  @override
  String get plTips => 'Travel tips';

  @override
  String get plCheckHours => 'Check opening hours and prices before you go.';

  @override
  String get plFeedbackHint => 'What should change in the plan?';

  @override
  String get plRefine => 'Update plan';

  @override
  String plFunFact(String fact) {
    return 'Fun fact: $fact';
  }

  @override
  String get plWorking => 'Creating your plan…';

  @override
  String get plWorkingHint => 'This usually takes a few seconds.';

  @override
  String plDaysCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String plOpen(String hours) {
    return 'Open $hours';
  }

  @override
  String get hiddenGem => 'hidden gem';

  @override
  String get plErrDailyLimit =>
      'You have used today’s plan limit. Try again tomorrow.';

  @override
  String get plErrNotConfigured =>
      'The AI planner is not enabled on the server yet.';

  @override
  String get plErrBusy =>
      'The planner is busy right now. Try again in a moment.';

  @override
  String get plErrRefused =>
      'Could not create such a plan. Try changing your request.';

  @override
  String get plErrUnauthorized => 'Please sign in again.';

  @override
  String get plErrBadRequest =>
      'Check the destination and number of days (1–14).';

  @override
  String get plErrOffline => 'No internet connection.';

  @override
  String get mapMyMap => 'My map';

  @override
  String get mapLoadError => 'Could not load the map.';

  @override
  String get mapHint =>
      'Drag to turn the world, pinch to zoom. Tap a country to mark it.';

  @override
  String mapWorldShare(int un, int total) {
    return 'of the world · $un of $total countries';
  }

  @override
  String get mapVisited => 'Visited';

  @override
  String get mapPlanned => 'Planned';

  @override
  String get mapNotYet => 'Not yet';

  @override
  String get mapFind => 'Find a country';

  @override
  String mapPlannedCount(int n) {
    return 'Planned ($n)';
  }

  @override
  String mapVisitedCount(int n) {
    return 'Visited ($n)';
  }

  @override
  String mapVisitedTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n countries visited',
      one: '1 country visited',
      zero: 'Mark where you have been',
    );
    return '$_temp0';
  }

  @override
  String get mapBeenHere => 'I’ve been here';

  @override
  String get mapRemove => 'Remove from map';

  @override
  String get mapSearch => 'Search countries';

  @override
  String get mapVisitedShort => 'visited';

  @override
  String get mapPlannedShort => 'planned';

  @override
  String get you => 'You';

  @override
  String get dialogCancel => 'Cancel';

  @override
  String get exTitle => 'Expenses';

  @override
  String get exIntro => 'Shared trips and who owes whom.';

  @override
  String get exNoTrips => 'You have no trips to split yet.';

  @override
  String get exNewTrip => 'New trip';

  @override
  String get exLoadTripsError => 'Could not load your trips.';

  @override
  String get exSaveTripError => 'Could not save the trip.';

  @override
  String get exTripName => 'Name';

  @override
  String get exTripNameHint => 'e.g. Lisbon, May';

  @override
  String get exWhoGoes => 'Who is coming with you?';

  @override
  String get exWhoGoesHint => 'Names separated by commas, e.g. Ola, Kuba';

  @override
  String get exCreateTrip => 'Create trip';

  @override
  String get exNewExpense => 'New expense';

  @override
  String get exSaveExpenseError => 'Could not save the expense.';

  @override
  String get exWhat => 'What for?';

  @override
  String get exWhatHint => 'e.g. Dinner';

  @override
  String get exAmount => 'Amount';

  @override
  String get exWhoPaid => 'Who paid?';

  @override
  String get exEqual => 'Equally';

  @override
  String get exParts => 'By amounts';

  @override
  String get exAllSplit => 'Everything is split';

  @override
  String exLeftToSplit(String amount) {
    return 'Left to split: $amount';
  }

  @override
  String exTooMuch(String amount) {
    return 'Too much by $amount';
  }

  @override
  String get exSaveExpense => 'Save expense';

  @override
  String get catFood => 'Food';

  @override
  String get catLodging => 'Lodging';

  @override
  String get catTransport => 'Transport';

  @override
  String get catTickets => 'Tickets';

  @override
  String get catShopping => 'Shopping';

  @override
  String get catOther => 'Other';

  @override
  String get trMarkPaid => 'Mark as paid?';

  @override
  String get trPaid => 'Paid';

  @override
  String get trAddPerson => 'Add person';

  @override
  String get trName => 'Name';

  @override
  String get trAdd => 'Add';

  @override
  String get trAddPersonError => 'Could not add the person.';

  @override
  String get trDeleteError => 'Could not delete the expense.';

  @override
  String get trAddExpense => 'Add expense';

  @override
  String get trLoadError => 'Could not load. Try again';

  @override
  String trSummary(int n, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n people',
      one: '1 person',
    );
    return '$_temp0 · total $total';
  }

  @override
  String get trToPay => 'To settle';

  @override
  String get trExpenses => 'Expenses';

  @override
  String get trNoExpenses =>
      'No expenses yet. Add the first one with the button below.';

  @override
  String trDeleteQ(String title) {
    return 'Delete “$title”?';
  }

  @override
  String get trDelete => 'Delete';

  @override
  String trPaidBy(String name, String split) {
    return 'Paid by $name · $split';
  }

  @override
  String get trEqualShort => 'equally';

  @override
  String get trPartsShort => 'by amounts';

  @override
  String get trYouGet => 'You get back in total';

  @override
  String get trYouOwe => 'You owe in total';

  @override
  String get trBalance => 'Your balance';

  @override
  String get trSettled => 'All settled';

  @override
  String get prTitleSmall => 'Traveller profile';

  @override
  String get prTitle => 'How do you like to travel?';

  @override
  String get prInterests => 'Interests';

  @override
  String get prStyle => 'Style';

  @override
  String prTempo(String label) {
    return 'Pace: $label';
  }

  @override
  String prBudget(int amount) {
    return 'Daily budget: $amount zł';
  }

  @override
  String get prAgeUnknown => 'Age: not set';

  @override
  String prAge(int age) {
    return 'Age: $age';
  }

  @override
  String get prSave => 'Save preferences';

  @override
  String get prSaved => 'Preferences saved';

  @override
  String get prLoadError => 'Could not load your profile.';

  @override
  String get tempo1 => 'very relaxed';

  @override
  String get tempo2 => 'relaxed';

  @override
  String get tempo3 => 'balanced';

  @override
  String get tempo4 => 'intense';

  @override
  String get tempo5 => 'marathon';

  @override
  String get intFood => 'Food';

  @override
  String get intViews => 'Views';

  @override
  String get intHistory => 'History';

  @override
  String get intMuseums => 'Museums';

  @override
  String get intNature => 'Nature';

  @override
  String get intNightlife => 'Nightlife';

  @override
  String get intBeaches => 'Beaches';

  @override
  String get intStreetArt => 'Street art';

  @override
  String get styleBackpacker => 'Backpacker';

  @override
  String get styleComfort => 'Comfort';

  @override
  String get styleLuxury => 'Luxury';

  @override
  String get invEmailOptional => 'Email (optional)';

  @override
  String get invEmailHelp =>
      'Add an email if this person should see the trip in the app.';

  @override
  String invSent(String email) {
    return 'The invite for $email is waiting. Ask them to sign in to Podróżniczy with this email.';
  }

  @override
  String get invAlready => 'This email is already invited to this trip.';

  @override
  String get invPending => 'invite pending';

  @override
  String invCardFrom(String who, String trip) {
    return '$who invited you to “$trip”';
  }

  @override
  String invCard(String trip) {
    return 'Invitation to “$trip”';
  }

  @override
  String invCardNick(String nick) {
    return 'Your nickname on this trip: $nick';
  }

  @override
  String get invJoin => 'Join';

  @override
  String get invDecline => 'Decline';

  @override
  String get membersTitle => 'People';

  @override
  String get exCurrency => 'Currency';

  @override
  String get exTripCurrency => 'Trip currency';

  @override
  String get exTripCurrencyHint => 'Balances are kept in this currency.';

  @override
  String get exRateLoading => 'Getting the rate…';

  @override
  String exRateSource(String date) {
    return 'ECB rate from $date. You can change it, e.g. to your card\'s rate.';
  }

  @override
  String get exRateError => 'Could not get the rate. Enter it yourself.';

  @override
  String exConverted(String amount) {
    return 'In the trip currency: $amount';
  }

  @override
  String get exEditExpense => 'Edit expense';

  @override
  String get exSaveChanges => 'Save changes';

  @override
  String get budTitle => 'Budget';

  @override
  String get budSet => 'Set a trip budget';

  @override
  String budSpent(String spent, String budget) {
    return 'Spent $spent of $budget';
  }

  @override
  String budLeft(String amount) {
    return '$amount left';
  }

  @override
  String budOver(String amount) {
    return 'Over budget by $amount';
  }

  @override
  String get budHint => 'For the whole trip, in the trip currency.';

  @override
  String get budRemove => 'Remove budget';

  @override
  String get budSave => 'Save';

  @override
  String get budError => 'Could not save the budget.';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get exportData => 'Download my data';

  @override
  String get exportCopied =>
      'Your data (a JSON file) is on the clipboard. Paste it into a note or an email.';

  @override
  String get exportError => 'Could not get your data.';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteTitle => 'Delete your account for good?';

  @override
  String get deleteBody =>
      'We will delete your profile, photo, map of visited countries, trip plans and trips with no other account holders. Shared trips stay with your companions, and your expenses stay there under your nickname so the balances add up. This cannot be undone.';

  @override
  String get deleteWord => 'DELETE';

  @override
  String deleteTypeHint(String word) {
    return 'Type $word to confirm';
  }

  @override
  String get deleteConfirm => 'Delete for good';

  @override
  String get deleteError => 'Could not delete the account. Try again.';

  @override
  String get deleteDone => 'Your account has been deleted.';

  @override
  String invMailed(String email) {
    return 'We sent an invitation to $email.';
  }

  @override
  String get invTooSoon =>
      'An invitation to this person went out a moment ago. Try again in a few minutes.';

  @override
  String get invShareTitle => 'Send the invitation yourself';

  @override
  String invShareBody(String email) {
    return 'We couldn\'t send the e-mail automatically. Copy the invitation and send it to $email, e.g. by text message.';
  }

  @override
  String invShareText(String trip, String nick, String email, String url) {
    return 'Join my trip “$trip” on Podróżniczy! Your nickname: $nick. Sign in with $email here: $url and join with one tap.';
  }

  @override
  String get invCopy => 'Copy invitation';

  @override
  String get invCopied => 'Invitation copied.';

  @override
  String get invResend => 'Send the e-mail again';

  @override
  String invOptionsTitle(String nick) {
    return 'Invitation for $nick';
  }

  @override
  String get close => 'Close';

  @override
  String get exScanReceipt => 'Scan receipt';

  @override
  String get exScanCamera => 'Take photo';

  @override
  String get exScanGallery => 'Choose from gallery';

  @override
  String get exScanning => 'Reading receipt…';

  @override
  String get exScanCheck => 'Check the details before saving.';

  @override
  String get exScanNotReceipt =>
      'No receipt found in the photo. Try a clearer one.';

  @override
  String get exScanLimit =>
      'You\'ve reached today\'s scan limit. Enter the expense manually.';

  @override
  String get exScanError =>
      'Couldn\'t read the receipt. Enter the details manually.';

  @override
  String exScanCurrency(String currency) {
    return 'The receipt currency ($currency) isn\'t supported. Enter the amount manually.';
  }

  @override
  String get loginOr => 'or';

  @override
  String get continueApple => 'Continue with Apple';

  @override
  String get continueGoogle => 'Continue with Google';

  @override
  String get errSocial => 'Couldn\'t open sign-in. Please try again.';

  @override
  String get mapGlobe => 'Globe';

  @override
  String get mapFlat => 'Map';

  @override
  String get mapScratch => 'Scratch map';

  @override
  String get mapZoomIn => 'Zoom in';

  @override
  String get mapZoomOut => 'Zoom out';

  @override
  String get locTitle => 'Where we are';

  @override
  String get locOpen => 'Show where we are';

  @override
  String get locNobody => 'Nobody is sharing their location on this trip yet.';

  @override
  String get locShareCta => 'Share my location';

  @override
  String get locConsentTitle => 'Share your location?';

  @override
  String locConsentBody(String trip) {
    return 'People on the trip “$trip” will see your latest position while the app is open. We don’t keep a history of your routes. You can pause, hide or stop sharing at any time.';
  }

  @override
  String get locWhoSees => 'Who will see it';

  @override
  String get locWhoSeesMine => 'Who can see my location';

  @override
  String get locNoOneElse =>
      'Nobody yet: there are no other people with an account on this trip.';

  @override
  String get locHowLong => 'For how long';

  @override
  String get locFor1Day => '1 day';

  @override
  String get locFor3Days => '3 days';

  @override
  String get locForWeek => 'A week';

  @override
  String get locFor2Weeks => '2 weeks';

  @override
  String get locShareConfirm => 'Share';

  @override
  String locSharingUntil(String date) {
    return 'Sharing until $date';
  }

  @override
  String locPausedUntil(String time) {
    return 'Paused until $time';
  }

  @override
  String get locGhostOn => 'Ghost mode: others only see “hidden”.';

  @override
  String get locPause1h => 'Pause 1 h';

  @override
  String get locPauseTomorrow => 'Pause until tomorrow';

  @override
  String get locResume => 'Resume';

  @override
  String get locGhost => 'Ghost mode';

  @override
  String get locStop => 'Stop sharing';

  @override
  String get locStopped => 'Sharing stopped. Your position has been deleted.';

  @override
  String get locStatusHidden => 'hidden';

  @override
  String get locStatusPaused => 'paused';

  @override
  String get locStatusWaiting => 'waiting for position';

  @override
  String get locStatusOff => 'not sharing';

  @override
  String get locJustNow => 'just now';

  @override
  String locMinAgo(int n) {
    return '$n min ago';
  }

  @override
  String locHoursAgo(int n) {
    return '$n h ago';
  }

  @override
  String locAway(String distance) {
    return '$distance from you';
  }

  @override
  String get locPermDenied =>
      'Your phone doesn’t let the app use your location. Allow it in settings and try again.';

  @override
  String get locServiceOff =>
      'Location is turned off on your phone. Turn it on and try again.';

  @override
  String get locOpenSettings => 'Open settings';

  @override
  String get locError => 'Couldn’t change sharing. Please try again.';

  @override
  String get locOnlyOpen => 'Your position is only sent while the app is open.';

  @override
  String get navFacts => 'Facts';

  @override
  String get factsTitle => 'Did you know…';

  @override
  String get factsSubtitle =>
      'Fun facts about the countries you visit and plan to see.';

  @override
  String get factsPickCountry => 'Choose a country';

  @override
  String get factsSearch => 'Search for a country';

  @override
  String get factsShuffle => 'Random country';

  @override
  String get factsOfTheDay => 'Fact of the day';

  @override
  String get factsMore => 'More facts';

  @override
  String get factsLoadError => 'Couldn’t load the facts. Please try again.';

  @override
  String get factsDailyLimit =>
      'You’ve reached today’s limit of new countries. Come back tomorrow.';

  @override
  String get factsNotAvailable =>
      'Facts about this country aren’t available yet.';

  @override
  String get factsBusy => 'Too many requests right now. Try again in a moment.';

  @override
  String get factsAiNote =>
      'The facts are written by an AI model from well-known sources, so they may contain mistakes.';

  @override
  String get menuOpen => 'Open menu';

  @override
  String get menuOnBar => 'On the bottom bar';

  @override
  String get menuMore => 'More';

  @override
  String get menuSettings => 'Settings';

  @override
  String get menuChangeBar => 'Change bar';

  @override
  String get barTitle => 'Bottom bar';

  @override
  String get barText =>
      'Pick 2 to 5 tabs to keep within reach. Drag the handle to change the order. The rest will be in the side menu.';

  @override
  String barCount(int n, int max) {
    return 'On the bar ($n of $max)';
  }

  @override
  String get barSettingsNote =>
      '“Settings” always stay in the side menu so you can’t lose them.';

  @override
  String get barReset => 'Restore defaults';

  @override
  String get barMin => 'Keep at least 2 tabs on the bar.';

  @override
  String get barMax => 'The bar fits at most 5 tabs.';

  @override
  String get barDrag => 'Drag to reorder';

  @override
  String get locPickTrip => 'Pick a trip to see where your companions are.';

  @override
  String get locNoTrips =>
      'You have no trips yet. Add one in the “Expenses” tab.';

  @override
  String get navTravel => 'Flights & transport';

  @override
  String get trvFlights => 'Flights';

  @override
  String get trvGround => 'Trains & buses';

  @override
  String get trvFrom => 'From';

  @override
  String get trvTo => 'To';

  @override
  String get trvSwap => 'Swap direction';

  @override
  String get trvDepart => 'Departure';

  @override
  String get trvReturn => 'Return';

  @override
  String get trvAddReturn => 'Add return';

  @override
  String get trvNoReturn => 'No return';

  @override
  String trvPeople(int n) {
    return 'Travellers: $n';
  }

  @override
  String get trvLess => 'Fewer travellers';

  @override
  String get trvMore => 'More travellers';

  @override
  String get trvDirect => 'Non-stop only';

  @override
  String get trvSearch => 'Search';

  @override
  String get trvPickFirst => 'Choose where you fly from and to.';

  @override
  String get trvPlaceHint => 'City or airport';

  @override
  String get trvTypeMore => 'Type at least 2 letters.';

  @override
  String get trvNoPlaces => 'Nothing found.';

  @override
  String get trvPricesNote =>
      'These are the cheapest fares travellers found in recent days. You’ll see the current price and availability on the next page.';

  @override
  String get trvCheck => 'Check';

  @override
  String get trvNonStop => 'non-stop';

  @override
  String trvStops(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n stops',
      one: '1 stop',
    );
    return '$_temp0';
  }

  @override
  String trvDuration(int h, int m) {
    return '$h h $m min';
  }

  @override
  String get trvNoOffers =>
      'We don’t have fares for this route and dates yet. Check them on Aviasales.';

  @override
  String get trvNotConfigured =>
      'Flight prices will appear in the app soon. For now, search on Aviasales.';

  @override
  String get trvError => 'Couldn’t load fares. Try again.';

  @override
  String get trvOpenAviasales => 'All flights on Aviasales';

  @override
  String get trvPartnerNote =>
      'You buy tickets from the seller. If you buy through our link, the app may earn a commission at no extra cost to you.';

  @override
  String get trvGroundText =>
      'Check train and bus times in Google Maps, and buy tickets in Europe on Omio.';

  @override
  String get trvCity => 'City';

  @override
  String get trvMaps => 'Times in Google Maps';

  @override
  String get trvOmio => 'Tickets on Omio';

  @override
  String get trvPickCities => 'Enter where you’re travelling from and to.';

  @override
  String get navWeather => 'Weather';

  @override
  String get wxIntro =>
      'Forecasts for the places you’ll be. Add a city and your dates.';

  @override
  String get wxAdd => 'Add place';

  @override
  String get wxDatesHelp => 'When will you be there?';

  @override
  String get wxNoDates => 'no dates';

  @override
  String wxForecastFrom(String date) {
    return 'The forecast will appear around $date.';
  }

  @override
  String wxClimate(String month, int tmax, int tmin, int rain) {
    return '$month on average: $tmax° / $tmin°, rain $rain mm';
  }

  @override
  String get wxTripOver => 'This stay is over.';

  @override
  String get wxRemove => 'Remove';

  @override
  String get wxChangeDates => 'Change dates';

  @override
  String get wxOptions => 'Place options';

  @override
  String get wxError => 'Couldn’t load the weather. Try again.';

  @override
  String get wxEmpty => 'No places yet. Add a city you’re travelling to.';

  @override
  String get wxSources =>
      'Forecast: MET Norway. Averages: NASA POWER. Licence CC BY 4.0.';

  @override
  String get wxLimit =>
      'You already have 30 places. Remove one to add another.';

  @override
  String get wxNoCoords =>
      'We don’t have coordinates for this place. Pick another from the list.';

  @override
  String get wxToday => 'today';

  @override
  String get wxSkyClear => 'sunny';

  @override
  String get wxSkyPartly => 'partly cloudy';

  @override
  String get wxSkyCloudy => 'cloudy';

  @override
  String get wxSkyRain => 'rain';

  @override
  String get wxSkySleet => 'sleet';

  @override
  String get wxSkySnow => 'snow';

  @override
  String get wxSkyFog => 'fog';

  @override
  String get wxSkyStorm => 'thunderstorm';

  @override
  String get bestTitle => 'When is the best time to go?';

  @override
  String get navBestTime => 'Best time to go';

  @override
  String get bestIntro =>
      'Pick a place and we’ll suggest the best months to go: weather, crowds, prices and things to do.';

  @override
  String get bestPick => 'Pick a place';

  @override
  String get bestChange => 'Change place';

  @override
  String get bestPrefWarm => 'I like it hot';

  @override
  String get bestPrefCrowds => 'Avoid crowds';

  @override
  String get bestPrefBudget => 'Cheaper';

  @override
  String bestTop(String months) {
    return 'Best: $months';
  }

  @override
  String bestWeather(int tmax, int tmin, int rain) {
    return '$tmax° / $tmin°, rain $rain mm';
  }

  @override
  String get bestCrowds1 => 'few tourists';

  @override
  String get bestCrowds2 => 'some tourists';

  @override
  String get bestCrowds3 => 'crowded';

  @override
  String get bestPrices1 => 'low prices';

  @override
  String get bestPrices2 => 'average prices';

  @override
  String get bestPrices3 => 'high prices';

  @override
  String get bestAttr1 => 'quiet';

  @override
  String get bestAttr2 => 'some events';

  @override
  String get bestAttr3 => 'lots going on';

  @override
  String get bestNoAi =>
      'Crowd, price and event ratings are unavailable right now, so we only use the weather.';

  @override
  String get bestLimit =>
      'You’ve checked many new places today. Crowd and price ratings return tomorrow; for now we only use the weather.';

  @override
  String get bestSources =>
      'Weather: long-term averages (NASA POWER, CC BY 4.0). Crowds, prices and events are AI estimates: check before booking.';
}
