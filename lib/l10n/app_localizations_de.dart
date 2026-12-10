// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class LDe extends L {
  LDe([String locale = 'de']) : super(locale);

  @override
  String get appName => 'Podróżniczy';

  @override
  String get navPlan => 'Plan';

  @override
  String get navMap => 'Karte';

  @override
  String get navExpenses => 'Ausgaben';

  @override
  String get navProfile => 'Profil';

  @override
  String get loginWithCode => 'Code per E-Mail';

  @override
  String get loginWithPassword => 'Passwort';

  @override
  String get loginIntroCode =>
      'Melde dich mit deiner E-Mail an. Wir schicken dir einen Einmalcode, kein Passwort nötig.';

  @override
  String get loginIntroPassword =>
      'Melde dich mit E-Mail und Passwort an oder erstelle ein neues Konto.';

  @override
  String get emailLabel => 'E-Mail';

  @override
  String get passwordLabel => 'Passwort';

  @override
  String get newPasswordLabel => 'Neues Passwort';

  @override
  String get codeLabel => 'Code aus der E-Mail';

  @override
  String get sendCode => 'Code senden';

  @override
  String get signIn => 'Anmelden';

  @override
  String get createAccount => 'Konto erstellen';

  @override
  String get forgotPassword => 'Passwort vergessen';

  @override
  String get changeEmail => 'E-Mail ändern';

  @override
  String get back => 'Zurück';

  @override
  String codeSentTo(String email) {
    return 'Wir haben einen Code an $email geschickt. Gib ihn unten ein. Schau auch im Spam-Ordner nach.';
  }

  @override
  String confirmSignupTo(String email) {
    return 'Fast geschafft. Gib den Code ein, den wir an $email geschickt haben, um deine Adresse zu bestätigen.';
  }

  @override
  String resetSentTo(String email) {
    return 'Wir haben einen Code an $email geschickt. Gib ihn ein und wähle ein neues Passwort.';
  }

  @override
  String get setNewPassword => 'Neues Passwort festlegen';

  @override
  String get pleaseWait => 'Einen Moment…';

  @override
  String get errEmail => 'Gib eine gültige E-Mail-Adresse ein.';

  @override
  String get errCodeFormat => 'Gib den Code aus der E-Mail ein (nur Ziffern).';

  @override
  String get errPasswordShort =>
      'Das Passwort muss mindestens 8 Zeichen lang sein.';

  @override
  String get errSend =>
      'Die E-Mail konnte nicht gesendet werden. Prüfe deine Verbindung und versuche es erneut. Einen neuen Code kannst du jede Minute anfordern.';

  @override
  String get errTooManyEmails =>
      'Wir haben zu viele E-Mails verschickt. Versuche es in einer Stunde noch einmal.';

  @override
  String get errCode =>
      'Der Code ist falsch oder abgelaufen. Fordere einen neuen an.';

  @override
  String get errWrongPassword => 'Falsche E-Mail oder falsches Passwort.';

  @override
  String get errEmailNotConfirmed =>
      'Diese Adresse ist noch nicht bestätigt. Melde dich mit einem Code per E-Mail an.';

  @override
  String get errAccountExists =>
      'Mit dieser E-Mail gibt es schon ein Konto. Melde dich an oder nutze „Passwort vergessen“.';

  @override
  String get errWeakPassword =>
      'Dieses Passwort ist zu schwach. Nimm ein längeres mit Ziffern oder Sonderzeichen.';

  @override
  String get errGeneric =>
      'Etwas ist schiefgelaufen. Bitte versuche es erneut.';

  @override
  String get onbLanguageTitle => 'Wähle deine Sprache';

  @override
  String get onbLanguageText => 'Du kannst sie später im Profil ändern.';

  @override
  String get onbProfileTitle => 'Wie sollen dich deine Freunde sehen?';

  @override
  String get onbProfileText =>
      'Deinen Spitznamen und dein Foto sehen die Leute, mit denen du Reisen und Ausgaben teilst.';

  @override
  String get nicknameLabel => 'Spitzname';

  @override
  String get errNickname => 'Der Spitzname muss 1 bis 40 Zeichen lang sein.';

  @override
  String get addPhoto => 'Foto hinzufügen';

  @override
  String get changePhoto => 'Foto ändern';

  @override
  String get errPhoto =>
      'Das Foto konnte nicht hochgeladen werden. Wähle ein JPG oder PNG bis 2 MB.';

  @override
  String get next => 'Weiter';

  @override
  String get start => 'Los geht’s';

  @override
  String get save => 'Speichern';

  @override
  String get saving => 'Wird gespeichert…';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get accountSection => 'Konto';

  @override
  String get languageLabel => 'App-Sprache';

  @override
  String get setPassword => 'Passwort festlegen';

  @override
  String get setPasswordText =>
      'Mit einem Passwort kannst du dich mit E-Mail und Passwort anmelden, ohne auf einen Code zu warten.';

  @override
  String get passwordSaved => 'Passwort gespeichert.';

  @override
  String get accountSaved => 'Gespeichert.';

  @override
  String get errSave => 'Speichern fehlgeschlagen. Bitte versuche es erneut.';

  @override
  String get errLoad => 'Deine Daten konnten nicht geladen werden.';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get signOut => 'Abmelden';

  @override
  String get plNewPlan => 'Neuer Plan';

  @override
  String get plIntro =>
      'Der Planer nutzt die Interessen, das Tempo und das Budget aus deinem Profil.';

  @override
  String get plDestination => 'Wohin geht’s?';

  @override
  String get plDestinationHint => 'z. B. Lissabon';

  @override
  String get plDays => 'Anzahl der Tage';

  @override
  String get plFewerDays => 'Weniger Tage';

  @override
  String get plMoreDays => 'Mehr Tage';

  @override
  String get plNotes => 'Sonst noch etwas? (optional)';

  @override
  String get plNotesHint => 'z. B. Reise mit Kind, keine Museen';

  @override
  String get plCreate => 'Plan erstellen';

  @override
  String get plBackToPlan => 'Zurück zum Plan';

  @override
  String plVersion(int version) {
    return 'Plan · Version $version';
  }

  @override
  String plTitle(String title, String days) {
    return '$title, $days';
  }

  @override
  String plCostPerPerson(String amount) {
    return 'ca. $amount / Person';
  }

  @override
  String plDay(int n) {
    return 'Tag $n';
  }

  @override
  String get plTips => 'Reisetipps';

  @override
  String get plCheckHours => 'Prüfe Öffnungszeiten und Preise vor dem Besuch.';

  @override
  String get plFeedbackHint => 'Was soll sich am Plan ändern?';

  @override
  String get plRefine => 'Plan aktualisieren';

  @override
  String plFunFact(String fact) {
    return 'Wusstest du? $fact';
  }

  @override
  String get plWorking => 'Dein Plan wird erstellt…';

  @override
  String get plWorkingHint => 'Das dauert meist ein paar Sekunden.';

  @override
  String plDaysCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String plOpen(String hours) {
    return 'Geöffnet $hours';
  }

  @override
  String get hiddenGem => 'Geheimtipp';

  @override
  String get plErrDailyLimit =>
      'Du hast dein Planlimit für heute erreicht. Versuche es morgen wieder.';

  @override
  String get plErrNotConfigured =>
      'Der KI-Planer ist auf dem Server noch nicht aktiviert.';

  @override
  String get plErrBusy =>
      'Der Planer ist gerade ausgelastet. Versuche es gleich noch einmal.';

  @override
  String get plErrRefused =>
      'So ein Plan ließ sich nicht erstellen. Ändere deine Anfrage.';

  @override
  String get plErrUnauthorized => 'Bitte melde dich erneut an.';

  @override
  String get plErrBadRequest =>
      'Prüfe das Reiseziel und die Anzahl der Tage (1–14).';

  @override
  String get plErrOffline => 'Keine Internetverbindung.';

  @override
  String get mapMyMap => 'Meine Karte';

  @override
  String get mapLoadError => 'Die Karte konnte nicht geladen werden.';

  @override
  String get mapHint =>
      'Ziehen zum Drehen, mit zwei Fingern zoomen. Tippe auf ein Land, um es zu markieren.';

  @override
  String mapWorldShare(int un, int total) {
    return 'der Welt · $un von $total Ländern';
  }

  @override
  String get mapVisited => 'Besucht';

  @override
  String get mapPlanned => 'Geplant';

  @override
  String get mapNotYet => 'Noch nicht';

  @override
  String get mapFind => 'Land finden';

  @override
  String mapPlannedCount(int n) {
    return 'Geplant ($n)';
  }

  @override
  String mapVisitedCount(int n) {
    return 'Besucht ($n)';
  }

  @override
  String mapVisitedTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Länder besucht',
      one: '1 Land besucht',
      zero: 'Markiere, wo du schon warst',
    );
    return '$_temp0';
  }

  @override
  String get mapBeenHere => 'Hier war ich';

  @override
  String get mapRemove => 'Von der Karte entfernen';

  @override
  String get mapSearch => 'Länder suchen';

  @override
  String get mapVisitedShort => 'besucht';

  @override
  String get mapPlannedShort => 'geplant';

  @override
  String get you => 'Du';

  @override
  String get dialogCancel => 'Abbrechen';

  @override
  String get exTitle => 'Ausgaben';

  @override
  String get exIntro => 'Gemeinsame Reisen und wer wem wie viel schuldet.';

  @override
  String get exNoTrips => 'Du hast noch keine Reisen zum Abrechnen.';

  @override
  String get exNewTrip => 'Neue Reise';

  @override
  String get exLoadTripsError => 'Deine Reisen konnten nicht geladen werden.';

  @override
  String get exSaveTripError => 'Die Reise konnte nicht gespeichert werden.';

  @override
  String get exTripName => 'Name';

  @override
  String get exTripNameHint => 'z. B. Lissabon, Mai';

  @override
  String get exWhoGoes => 'Wer kommt mit?';

  @override
  String get exWhoGoesHint => 'Namen mit Komma getrennt, z. B. Ola, Kuba';

  @override
  String get exCreateTrip => 'Reise erstellen';

  @override
  String get exNewExpense => 'Neue Ausgabe';

  @override
  String get exSaveExpenseError =>
      'Die Ausgabe konnte nicht gespeichert werden.';

  @override
  String get exWhat => 'Wofür?';

  @override
  String get exWhatHint => 'z. B. Abendessen';

  @override
  String get exAmount => 'Betrag';

  @override
  String get exWhoPaid => 'Wer hat bezahlt?';

  @override
  String get exEqual => 'Gleichmäßig';

  @override
  String get exParts => 'Nach Beträgen';

  @override
  String get exAllSplit => 'Alles aufgeteilt';

  @override
  String exLeftToSplit(String amount) {
    return 'Noch aufzuteilen: $amount';
  }

  @override
  String exTooMuch(String amount) {
    return '$amount zu viel';
  }

  @override
  String get exSaveExpense => 'Ausgabe speichern';

  @override
  String get catFood => 'Essen';

  @override
  String get catLodging => 'Unterkunft';

  @override
  String get catTransport => 'Transport';

  @override
  String get catTickets => 'Tickets';

  @override
  String get catShopping => 'Einkäufe';

  @override
  String get catOther => 'Sonstiges';

  @override
  String get trMarkPaid => 'Als bezahlt markieren?';

  @override
  String get trPaid => 'Bezahlt';

  @override
  String get trAddPerson => 'Person hinzufügen';

  @override
  String get trName => 'Name';

  @override
  String get trAdd => 'Hinzufügen';

  @override
  String get trAddPersonError => 'Die Person konnte nicht hinzugefügt werden.';

  @override
  String get trDeleteError => 'Die Ausgabe konnte nicht gelöscht werden.';

  @override
  String get trAddExpense => 'Ausgabe hinzufügen';

  @override
  String get trLoadError => 'Laden fehlgeschlagen. Erneut versuchen';

  @override
  String trSummary(int n, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Personen',
      one: '1 Person',
    );
    return '$_temp0 · insgesamt $total';
  }

  @override
  String get trToPay => 'Auszugleichen';

  @override
  String get trExpenses => 'Ausgaben';

  @override
  String get trNoExpenses =>
      'Noch keine Ausgaben. Füge die erste mit dem Button unten hinzu.';

  @override
  String trDeleteQ(String title) {
    return '„$title“ löschen?';
  }

  @override
  String get trDelete => 'Löschen';

  @override
  String trPaidBy(String name, String split) {
    return 'Bezahlt von $name · $split';
  }

  @override
  String get trEqualShort => 'gleichmäßig';

  @override
  String get trPartsShort => 'nach Beträgen';

  @override
  String get trYouGet => 'Du bekommst insgesamt zurück';

  @override
  String get trYouOwe => 'Du schuldest insgesamt';

  @override
  String get trBalance => 'Dein Saldo';

  @override
  String get trSettled => 'Alles ausgeglichen';

  @override
  String get prTitleSmall => 'Reiseprofil';

  @override
  String get prTitle => 'Wie reist du am liebsten?';

  @override
  String get prInterests => 'Interessen';

  @override
  String get prStyle => 'Stil';

  @override
  String prTempo(String label) {
    return 'Tempo: $label';
  }

  @override
  String prBudget(int amount) {
    return 'Tagesbudget: $amount zł';
  }

  @override
  String get prAgeUnknown => 'Alter: nicht angegeben';

  @override
  String prAge(int age) {
    return 'Alter: $age';
  }

  @override
  String get prSave => 'Vorlieben speichern';

  @override
  String get prSaved => 'Vorlieben gespeichert';

  @override
  String get prLoadError => 'Dein Profil konnte nicht geladen werden.';

  @override
  String get tempo1 => 'sehr entspannt';

  @override
  String get tempo2 => 'entspannt';

  @override
  String get tempo3 => 'ausgewogen';

  @override
  String get tempo4 => 'intensiv';

  @override
  String get tempo5 => 'Marathon';

  @override
  String get intFood => 'Essen';

  @override
  String get intViews => 'Aussichten';

  @override
  String get intHistory => 'Geschichte';

  @override
  String get intMuseums => 'Museen';

  @override
  String get intNature => 'Natur';

  @override
  String get intNightlife => 'Nachtleben';

  @override
  String get intBeaches => 'Strände';

  @override
  String get intStreetArt => 'Street-Art';

  @override
  String get styleBackpacker => 'Rucksack';

  @override
  String get styleComfort => 'Komfort';

  @override
  String get styleLuxury => 'Luxus';

  @override
  String get invEmailOptional => 'E-Mail (optional)';

  @override
  String get invEmailHelp =>
      'Gib eine E-Mail an, wenn diese Person die Reise in der App sehen soll.';

  @override
  String invSent(String email) {
    return 'Die Einladung für $email wartet. Bitte die Person, sich mit dieser E-Mail bei Podróżniczy anzumelden.';
  }

  @override
  String get invAlready => 'Diese E-Mail ist schon zu dieser Reise eingeladen.';

  @override
  String get invPending => 'Einladung offen';

  @override
  String invCardFrom(String who, String trip) {
    return '$who hat dich zu „$trip“ eingeladen';
  }

  @override
  String invCard(String trip) {
    return 'Einladung zu „$trip“';
  }

  @override
  String invCardNick(String nick) {
    return 'Dein Spitzname auf dieser Reise: $nick';
  }

  @override
  String get invJoin => 'Beitreten';

  @override
  String get invDecline => 'Ablehnen';

  @override
  String get membersTitle => 'Personen';

  @override
  String get exCurrency => 'Währung';

  @override
  String get exTripCurrency => 'Reisewährung';

  @override
  String get exTripCurrencyHint =>
      'In dieser Währung werden die Salden geführt.';

  @override
  String get exRateLoading => 'Kurs wird geladen…';

  @override
  String exRateSource(String date) {
    return 'EZB-Kurs vom $date. Du kannst ihn ändern, z. B. auf den Kurs deiner Karte.';
  }

  @override
  String get exRateError =>
      'Der Kurs konnte nicht geladen werden. Gib ihn selbst ein.';

  @override
  String exConverted(String amount) {
    return 'In der Reisewährung: $amount';
  }

  @override
  String get exEditExpense => 'Ausgabe bearbeiten';

  @override
  String get exSaveChanges => 'Änderungen speichern';

  @override
  String get budTitle => 'Budget';

  @override
  String get budSet => 'Reisebudget festlegen';

  @override
  String budSpent(String spent, String budget) {
    return '$spent von $budget ausgegeben';
  }

  @override
  String budLeft(String amount) {
    return 'Noch $amount';
  }

  @override
  String budOver(String amount) {
    return '$amount über dem Budget';
  }

  @override
  String get budHint => 'Für die ganze Reise, in der Reisewährung.';

  @override
  String get budRemove => 'Budget entfernen';

  @override
  String get budSave => 'Speichern';

  @override
  String get budError => 'Das Budget konnte nicht gespeichert werden.';

  @override
  String get privacyPolicy => 'Datenschutzerklärung';

  @override
  String get exportData => 'Meine Daten herunterladen';

  @override
  String get exportCopied =>
      'Deine Daten (eine JSON-Datei) sind in der Zwischenablage. Füge sie in eine Notiz oder E-Mail ein.';

  @override
  String get exportError => 'Deine Daten konnten nicht abgerufen werden.';

  @override
  String get deleteAccount => 'Konto löschen';

  @override
  String get deleteTitle => 'Konto endgültig löschen?';

  @override
  String get deleteBody =>
      'Wir löschen dein Profil, dein Foto, die Karte deiner besuchten Länder, deine Reisepläne und Reisen ohne andere Kontoinhaber. Gemeinsame Reisen bleiben bei deinen Mitreisenden, und deine Ausgaben bleiben dort unter deinem Spitznamen, damit die Salden stimmen. Das kann nicht rückgängig gemacht werden.';

  @override
  String get deleteWord => 'LÖSCHEN';

  @override
  String deleteTypeHint(String word) {
    return 'Gib $word ein, um zu bestätigen';
  }

  @override
  String get deleteConfirm => 'Endgültig löschen';

  @override
  String get deleteError =>
      'Das Konto konnte nicht gelöscht werden. Versuche es erneut.';

  @override
  String get deleteDone => 'Dein Konto wurde gelöscht.';

  @override
  String invMailed(String email) {
    return 'Wir haben eine Einladung an $email geschickt.';
  }

  @override
  String get invTooSoon =>
      'Diese Person hat gerade erst eine Einladung bekommen. Versuche es in ein paar Minuten.';

  @override
  String get invShareTitle => 'Einladung selbst senden';

  @override
  String invShareBody(String email) {
    return 'Die E-Mail konnte nicht automatisch gesendet werden. Kopiere die Einladung und schick sie an $email, z. B. per SMS.';
  }

  @override
  String invShareText(String trip, String nick, String email, String url) {
    return 'Komm mit auf meine Reise „$trip“ in Podróżniczy! Dein Spitzname: $nick. Melde dich hier mit $email an: $url und tritt mit einem Tipp bei.';
  }

  @override
  String get invCopy => 'Einladung kopieren';

  @override
  String get invCopied => 'Einladung kopiert.';

  @override
  String get invResend => 'E-Mail erneut senden';

  @override
  String invOptionsTitle(String nick) {
    return 'Einladung für $nick';
  }

  @override
  String get close => 'Schließen';

  @override
  String get exScanReceipt => 'Beleg scannen';

  @override
  String get exScanCamera => 'Foto aufnehmen';

  @override
  String get exScanGallery => 'Aus Galerie wählen';

  @override
  String get exScanning => 'Beleg wird gelesen…';

  @override
  String get exScanCheck => 'Prüfe die Angaben vor dem Speichern.';

  @override
  String get exScanNotReceipt =>
      'Auf dem Foto ist kein Beleg zu erkennen. Versuche ein schärferes Foto.';

  @override
  String get exScanLimit =>
      'Das heutige Scan-Limit ist erreicht. Gib die Ausgabe manuell ein.';

  @override
  String get exScanError =>
      'Der Beleg konnte nicht gelesen werden. Gib die Angaben manuell ein.';

  @override
  String exScanCurrency(String currency) {
    return 'Die Währung des Belegs ($currency) wird nicht unterstützt. Gib den Betrag manuell ein.';
  }

  @override
  String get loginOr => 'oder';

  @override
  String get continueApple => 'Weiter mit Apple';

  @override
  String get continueGoogle => 'Weiter mit Google';

  @override
  String get errSocial =>
      'Die Anmeldung konnte nicht geöffnet werden. Versuche es erneut.';

  @override
  String get mapGlobe => 'Globus';

  @override
  String get mapFlat => 'Karte';

  @override
  String get mapScratch => 'Rubbelkarte';

  @override
  String get mapZoomIn => 'Vergrößern';

  @override
  String get mapZoomOut => 'Verkleinern';

  @override
  String get locTitle => 'Wo wir sind';

  @override
  String get locOpen => 'Zeigen, wo wir sind';

  @override
  String get locNobody => 'Auf dieser Reise teilt noch niemand den Standort.';

  @override
  String get locShareCta => 'Meinen Standort teilen';

  @override
  String get locConsentTitle => 'Standort teilen?';

  @override
  String locConsentBody(String trip) {
    return 'Die Teilnehmenden der Reise „$trip“ sehen deine letzte Position, solange die App geöffnet ist. Wir speichern keinen Verlauf deiner Wege. Du kannst jederzeit pausieren, dich verstecken oder das Teilen beenden.';
  }

  @override
  String get locWhoSees => 'Wer es sieht';

  @override
  String get locWhoSeesMine => 'Wer meinen Standort sieht';

  @override
  String get locNoOneElse =>
      'Noch niemand: Auf dieser Reise gibt es keine anderen Personen mit Konto.';

  @override
  String get locHowLong => 'Wie lange';

  @override
  String get locFor1Day => '1 Tag';

  @override
  String get locFor3Days => '3 Tage';

  @override
  String get locForWeek => 'Eine Woche';

  @override
  String get locFor2Weeks => '2 Wochen';

  @override
  String get locShareConfirm => 'Teilen';

  @override
  String locSharingUntil(String date) {
    return 'Du teilst bis $date';
  }

  @override
  String locPausedUntil(String time) {
    return 'Pausiert bis $time';
  }

  @override
  String get locGhostOn => 'Geistmodus: Andere sehen nur „versteckt“.';

  @override
  String get locPause1h => '1 Std. pausieren';

  @override
  String get locPauseTomorrow => 'Bis morgen pausieren';

  @override
  String get locResume => 'Fortsetzen';

  @override
  String get locGhost => 'Geistmodus';

  @override
  String get locStop => 'Teilen beenden';

  @override
  String get locStopped => 'Teilen beendet. Deine Position wurde gelöscht.';

  @override
  String get locStatusHidden => 'versteckt';

  @override
  String get locStatusPaused => 'pausiert';

  @override
  String get locStatusWaiting => 'wartet auf Position';

  @override
  String get locStatusOff => 'teilt nicht';

  @override
  String get locJustNow => 'gerade eben';

  @override
  String locMinAgo(int n) {
    return 'vor $n Min.';
  }

  @override
  String locHoursAgo(int n) {
    return 'vor $n Std.';
  }

  @override
  String locAway(String distance) {
    return '$distance von dir';
  }

  @override
  String get locPermDenied =>
      'Dein Handy erlaubt der App keinen Standortzugriff. Erlaube ihn in den Einstellungen und versuche es erneut.';

  @override
  String get locServiceOff =>
      'Die Standortdienste sind ausgeschaltet. Schalte sie ein und versuche es erneut.';

  @override
  String get locOpenSettings => 'Einstellungen öffnen';

  @override
  String get locError =>
      'Das Teilen konnte nicht geändert werden. Versuche es erneut.';

  @override
  String get locOnlyOpen =>
      'Deine Position wird nur gesendet, solange die App geöffnet ist.';

  @override
  String get navFacts => 'Wissen';

  @override
  String get factsTitle => 'Wusstest du…';

  @override
  String get factsSubtitle =>
      'Wissenswertes über Länder, die du besuchst und planst.';

  @override
  String get factsPickCountry => 'Land wählen';

  @override
  String get factsSearch => 'Land suchen';

  @override
  String get factsShuffle => 'Zufälliges Land';

  @override
  String get factsOfTheDay => 'Fakt des Tages';

  @override
  String get factsMore => 'Mehr Wissenswertes';

  @override
  String get factsLoadError =>
      'Das Wissenswerte konnte nicht geladen werden. Versuche es erneut.';

  @override
  String get factsDailyLimit =>
      'Das heutige Limit für neue Länder ist erreicht. Komm morgen wieder.';

  @override
  String get factsNotAvailable => 'Zu diesem Land gibt es noch nichts.';

  @override
  String get factsBusy =>
      'Gerade gibt es zu viele Anfragen. Versuche es gleich noch einmal.';

  @override
  String get factsAiNote =>
      'Das Wissenswerte schreibt ein KI-Modell auf Basis bekannter Quellen, daher kann es Fehler enthalten.';

  @override
  String get menuOpen => 'Menü öffnen';

  @override
  String get menuOnBar => 'In der unteren Leiste';

  @override
  String get menuMore => 'Mehr';

  @override
  String get menuSettings => 'Einstellungen';

  @override
  String get menuChangeBar => 'Leiste ändern';

  @override
  String get barTitle => 'Untere Leiste';

  @override
  String get barText =>
      'Wähle 2 bis 5 Tabs, die immer griffbereit sein sollen. Die Reihenfolge änderst du am Griff. Der Rest kommt ins Seitenmenü.';

  @override
  String barCount(int n, int max) {
    return 'In der Leiste ($n von $max)';
  }

  @override
  String get barSettingsNote =>
      '„Einstellungen“ bleiben immer im Seitenmenü, damit du sie nicht verlierst.';

  @override
  String get barReset => 'Standard wiederherstellen';

  @override
  String get barMin => 'Mindestens 2 Tabs müssen in der Leiste bleiben.';

  @override
  String get barMax => 'In die Leiste passen höchstens 5 Tabs.';

  @override
  String get barDrag => 'Ziehen zum Sortieren';

  @override
  String get locPickTrip =>
      'Wähle eine Reise, um zu sehen, wo deine Mitreisenden sind.';

  @override
  String get locNoTrips =>
      'Du hast noch keine Reisen. Lege eine im Tab „Ausgaben“ an.';

  @override
  String get navTravel => 'Flüge & Fahrten';

  @override
  String get trvFlights => 'Flüge';

  @override
  String get trvGround => 'Züge & Busse';

  @override
  String get trvFrom => 'Von';

  @override
  String get trvTo => 'Nach';

  @override
  String get trvSwap => 'Richtung tauschen';

  @override
  String get trvDepart => 'Hinflug';

  @override
  String get trvReturn => 'Rückflug';

  @override
  String get trvAddReturn => 'Rückflug hinzufügen';

  @override
  String get trvNoReturn => 'Ohne Rückflug';

  @override
  String trvPeople(int n) {
    return 'Reisende: $n';
  }

  @override
  String get trvLess => 'Weniger Reisende';

  @override
  String get trvMore => 'Mehr Reisende';

  @override
  String get trvDirect => 'Nur Direktflüge';

  @override
  String get trvSearch => 'Suchen';

  @override
  String get trvPickFirst => 'Wähle Abflug- und Zielort.';

  @override
  String get trvPlaceHint => 'Stadt oder Flughafen';

  @override
  String get trvTypeMore => 'Gib mindestens 2 Buchstaben ein.';

  @override
  String get trvNoPlaces => 'Nichts gefunden.';

  @override
  String get trvPricesNote =>
      'Das sind die günstigsten Preise, die Reisende in den letzten Tagen gefunden haben. Aktuellen Preis und Verfügbarkeit siehst du auf der nächsten Seite.';

  @override
  String get trvCheck => 'Ansehen';

  @override
  String get trvNonStop => 'direkt';

  @override
  String trvStops(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Umstiege',
      one: '1 Umstieg',
    );
    return '$_temp0';
  }

  @override
  String trvDuration(int h, int m) {
    return '$h Std. $m Min.';
  }

  @override
  String get trvNoOffers =>
      'Für diese Strecke und Daten haben wir noch keine Preise. Sieh auf Aviasales nach.';

  @override
  String get trvNotConfigured =>
      'Flugpreise erscheinen bald in der App. Suche vorerst auf Aviasales.';

  @override
  String get trvError =>
      'Preise konnten nicht geladen werden. Versuch es noch einmal.';

  @override
  String get trvOpenAviasales => 'Alle Flüge auf Aviasales';

  @override
  String get trvPartnerNote =>
      'Tickets kaufst du beim Anbieter. Kaufst du über unseren Link, kann die App eine Provision erhalten, ohne Mehrkosten für dich.';

  @override
  String get trvGroundText =>
      'Zug- und Busverbindungen findest du in Google Maps, Tickets in Europa bei Omio.';

  @override
  String get trvCity => 'Stadt';

  @override
  String get trvMaps => 'Verbindungen in Google Maps';

  @override
  String get trvOmio => 'Tickets bei Omio';

  @override
  String get trvPickCities => 'Gib Start und Ziel ein.';

  @override
  String get navWeather => 'Wetter';

  @override
  String get wxIntro =>
      'Vorhersagen für die Orte, an denen du sein wirst. Füge Stadt und Reisedaten hinzu.';

  @override
  String get wxAdd => 'Ort hinzufügen';

  @override
  String get wxDatesHelp => 'Wann bist du dort?';

  @override
  String get wxNoDates => 'ohne Daten';

  @override
  String wxForecastFrom(String date) {
    return 'Die Vorhersage erscheint etwa am $date.';
  }

  @override
  String wxClimate(String month, int tmax, int tmin, int rain) {
    return '$month im Schnitt: $tmax° / $tmin°, Niederschlag $rain mm';
  }

  @override
  String get wxTripOver => 'Dieser Aufenthalt ist vorbei.';

  @override
  String get wxRemove => 'Entfernen';

  @override
  String get wxChangeDates => 'Daten ändern';

  @override
  String get wxOptions => 'Optionen';

  @override
  String get wxError =>
      'Wetter konnte nicht geladen werden. Versuch es noch einmal.';

  @override
  String get wxEmpty =>
      'Noch keine Orte. Füge eine Stadt hinzu, in die du reist.';

  @override
  String get wxSources =>
      'Vorhersage: MET Norway. Mittelwerte: NASA POWER. Lizenz CC BY 4.0.';

  @override
  String get wxLimit =>
      'Du hast schon 30 Orte. Entferne einen, um einen neuen hinzuzufügen.';

  @override
  String get wxNoCoords =>
      'Für diesen Ort fehlen Koordinaten. Wähle einen anderen.';

  @override
  String get wxToday => 'heute';

  @override
  String get wxSkyClear => 'sonnig';

  @override
  String get wxSkyPartly => 'teils bewölkt';

  @override
  String get wxSkyCloudy => 'bewölkt';

  @override
  String get wxSkyRain => 'Regen';

  @override
  String get wxSkySleet => 'Schneeregen';

  @override
  String get wxSkySnow => 'Schnee';

  @override
  String get wxSkyFog => 'Nebel';

  @override
  String get wxSkyStorm => 'Gewitter';

  @override
  String get bestTitle => 'Wann reist man am besten?';

  @override
  String get navBestTime => 'Beste Reisezeit';

  @override
  String get bestIntro =>
      'Wähle einen Ort und wir zeigen die besten Monate: Wetter, Andrang, Preise und Erlebnisse.';

  @override
  String get bestPick => 'Ort wählen';

  @override
  String get bestChange => 'Ort ändern';

  @override
  String get bestPrefWarm => 'Ich mag es heiß';

  @override
  String get bestPrefCrowds => 'Wenig Andrang';

  @override
  String get bestPrefBudget => 'Günstiger';

  @override
  String bestTop(String months) {
    return 'Am besten: $months';
  }

  @override
  String bestWeather(int tmax, int tmin, int rain) {
    return '$tmax° / $tmin°, Niederschlag $rain mm';
  }

  @override
  String get bestCrowds1 => 'wenig Touristen';

  @override
  String get bestCrowds2 => 'mittlerer Andrang';

  @override
  String get bestCrowds3 => 'sehr voll';

  @override
  String get bestPrices1 => 'günstig';

  @override
  String get bestPrices2 => 'mittlere Preise';

  @override
  String get bestPrices3 => 'teuer';

  @override
  String get bestAttr1 => 'ruhig';

  @override
  String get bestAttr2 => 'einiges los';

  @override
  String get bestAttr3 => 'viel los';

  @override
  String get bestNoAi =>
      'Bewertungen für Andrang, Preise und Erlebnisse sind gerade nicht verfügbar, daher zählt nur das Wetter.';

  @override
  String get bestLimit =>
      'Du hast heute schon viele neue Orte geprüft. Andrang und Preise gibt es morgen wieder, jetzt zählt nur das Wetter.';

  @override
  String get bestSources =>
      'Wetter: langjährige Mittelwerte (NASA POWER, CC BY 4.0). Andrang, Preise und Erlebnisse sind KI-Schätzungen: vor der Buchung prüfen.';
}
