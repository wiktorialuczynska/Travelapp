// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class LIt extends L {
  LIt([String locale = 'it']) : super(locale);

  @override
  String get appName => 'Podróżniczy';

  @override
  String get navPlan => 'Piano';

  @override
  String get navMap => 'Mappa';

  @override
  String get navExpenses => 'Spese';

  @override
  String get navProfile => 'Profilo';

  @override
  String get loginWithCode => 'Codice via email';

  @override
  String get loginWithPassword => 'Password';

  @override
  String get loginIntroCode =>
      'Accedi con la tua email. Ti mandiamo un codice monouso, senza password.';

  @override
  String get loginIntroPassword =>
      'Accedi con email e password, oppure crea un nuovo account.';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get newPasswordLabel => 'Nuova password';

  @override
  String get codeLabel => 'Codice dall’email';

  @override
  String get sendCode => 'Invia codice';

  @override
  String get signIn => 'Accedi';

  @override
  String get createAccount => 'Crea account';

  @override
  String get forgotPassword => 'Password dimenticata';

  @override
  String get changeEmail => 'Cambia email';

  @override
  String get back => 'Indietro';

  @override
  String codeSentTo(String email) {
    return 'Abbiamo inviato un codice a $email. Inseriscilo qui sotto. Controlla anche lo spam.';
  }

  @override
  String confirmSignupTo(String email) {
    return 'Quasi fatto. Inserisci il codice inviato a $email per confermare l’indirizzo.';
  }

  @override
  String resetSentTo(String email) {
    return 'Abbiamo inviato un codice a $email. Inseriscilo e scegli una nuova password.';
  }

  @override
  String get setNewPassword => 'Salva la nuova password';

  @override
  String get pleaseWait => 'Un momento…';

  @override
  String get errEmail => 'Inserisci un indirizzo email valido.';

  @override
  String get errCodeFormat => 'Inserisci il codice dall’email (solo cifre).';

  @override
  String get errPasswordShort => 'La password deve avere almeno 8 caratteri.';

  @override
  String get errSend =>
      'Impossibile inviare l’email. Controlla la connessione e riprova. Puoi chiedere un nuovo codice ogni minuto.';

  @override
  String get errTooManyEmails =>
      'Abbiamo inviato troppe email. Riprova tra un’ora.';

  @override
  String get errCode => 'Il codice è errato o scaduto. Richiedine uno nuovo.';

  @override
  String get errWrongPassword => 'Email o password errate.';

  @override
  String get errEmailNotConfirmed =>
      'Questo indirizzo non è ancora confermato. Accedi con un codice via email.';

  @override
  String get errAccountExists =>
      'Esiste già un account con questa email. Accedi o usa «Password dimenticata».';

  @override
  String get errWeakPassword =>
      'Questa password è troppo debole. Usane una più lunga con cifre o simboli.';

  @override
  String get errGeneric => 'Qualcosa è andato storto. Riprova.';

  @override
  String get onbLanguageTitle => 'Scegli la lingua';

  @override
  String get onbLanguageText => 'Potrai cambiarla più tardi nel profilo.';

  @override
  String get onbProfileTitle => 'Come ti vedranno i tuoi amici?';

  @override
  String get onbProfileText =>
      'Il tuo nickname e la tua foto sono visibili alle persone con cui condividi viaggi e spese.';

  @override
  String get nicknameLabel => 'Nickname';

  @override
  String get errNickname => 'Il nickname deve avere da 1 a 40 caratteri.';

  @override
  String get addPhoto => 'Aggiungi foto';

  @override
  String get changePhoto => 'Cambia foto';

  @override
  String get errPhoto =>
      'Impossibile caricare la foto. Scegli un JPG o PNG fino a 2 MB.';

  @override
  String get next => 'Avanti';

  @override
  String get start => 'Si parte';

  @override
  String get save => 'Salva';

  @override
  String get saving => 'Salvataggio…';

  @override
  String get cancel => 'Annulla';

  @override
  String get accountSection => 'Account';

  @override
  String get languageLabel => 'Lingua dell’app';

  @override
  String get setPassword => 'Imposta password';

  @override
  String get setPasswordText =>
      'Con una password puoi accedere con email e password, senza aspettare un codice.';

  @override
  String get passwordSaved => 'Password salvata.';

  @override
  String get accountSaved => 'Salvato.';

  @override
  String get errSave => 'Impossibile salvare. Riprova.';

  @override
  String get errLoad => 'Impossibile caricare i tuoi dati.';

  @override
  String get retry => 'Riprova';

  @override
  String get signOut => 'Esci';

  @override
  String get plNewPlan => 'Nuovo piano';

  @override
  String get plIntro =>
      'Il pianificatore usa interessi, ritmo e budget del tuo profilo.';

  @override
  String get plDestination => 'Dove vai?';

  @override
  String get plDestinationHint => 'es. Lisbona';

  @override
  String get plDays => 'Numero di giorni';

  @override
  String get plFewerDays => 'Meno giorni';

  @override
  String get plMoreDays => 'Più giorni';

  @override
  String get plNotes => 'Altro? (facoltativo)';

  @override
  String get plNotesHint => 'es. viaggio con un bambino, niente musei';

  @override
  String get plCreate => 'Crea piano';

  @override
  String get plBackToPlan => 'Torna al piano';

  @override
  String plVersion(int version) {
    return 'Piano · versione $version';
  }

  @override
  String plTitle(String title, String days) {
    return '$title, $days';
  }

  @override
  String plCostPerPerson(String amount) {
    return 'circa $amount / persona';
  }

  @override
  String plDay(int n) {
    return 'Giorno $n';
  }

  @override
  String get plTips => 'Consigli di viaggio';

  @override
  String get plCheckHours => 'Controlla orari e prezzi prima di andare.';

  @override
  String get plFeedbackHint => 'Cosa vuoi cambiare nel piano?';

  @override
  String get plRefine => 'Aggiorna piano';

  @override
  String plFunFact(String fact) {
    return 'Curiosità: $fact';
  }

  @override
  String get plWorking => 'Sto creando il tuo piano…';

  @override
  String get plWorkingHint => 'Di solito ci vogliono pochi secondi.';

  @override
  String plDaysCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n giorni',
      one: '1 giorno',
    );
    return '$_temp0';
  }

  @override
  String plOpen(String hours) {
    return 'Aperto $hours';
  }

  @override
  String get hiddenGem => 'chicca nascosta';

  @override
  String get plErrDailyLimit =>
      'Hai usato il limite di piani di oggi. Riprova domani.';

  @override
  String get plErrNotConfigured =>
      'Il pianificatore IA non è ancora attivo sul server.';

  @override
  String get plErrBusy => 'Il pianificatore è occupato. Riprova tra poco.';

  @override
  String get plErrRefused =>
      'Impossibile creare questo piano. Prova a cambiare la richiesta.';

  @override
  String get plErrUnauthorized => 'Accedi di nuovo.';

  @override
  String get plErrBadRequest =>
      'Controlla la destinazione e il numero di giorni (1–14).';

  @override
  String get plErrOffline => 'Nessuna connessione a internet.';

  @override
  String get mapMyMap => 'La mia mappa';

  @override
  String get mapLoadError => 'Impossibile caricare la mappa.';

  @override
  String get mapHint =>
      'Trascina per ruotare il mondo, pizzica per lo zoom. Tocca un paese per segnarlo.';

  @override
  String mapWorldShare(int un, int total) {
    return 'del mondo · $un su $total paesi';
  }

  @override
  String get mapVisited => 'Visitato';

  @override
  String get mapPlanned => 'In programma';

  @override
  String get mapNotYet => 'Non ancora';

  @override
  String get mapFind => 'Trova un paese';

  @override
  String mapPlannedCount(int n) {
    return 'In programma ($n)';
  }

  @override
  String mapVisitedCount(int n) {
    return 'Visitati ($n)';
  }

  @override
  String mapVisitedTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n paesi visitati',
      one: '1 paese visitato',
      zero: 'Segna i paesi visitati',
    );
    return '$_temp0';
  }

  @override
  String get mapBeenHere => 'Ci sono stato';

  @override
  String get mapRemove => 'Togli dalla mappa';

  @override
  String get mapSearch => 'Cerca paesi';

  @override
  String get mapVisitedShort => 'visitato';

  @override
  String get mapPlannedShort => 'in programma';

  @override
  String get you => 'Tu';

  @override
  String get dialogCancel => 'Annulla';

  @override
  String get exTitle => 'Spese';

  @override
  String get exIntro => 'Viaggi condivisi e chi deve quanto a chi.';

  @override
  String get exNoTrips => 'Non hai ancora viaggi da dividere.';

  @override
  String get exNewTrip => 'Nuovo viaggio';

  @override
  String get exLoadTripsError => 'Impossibile caricare i tuoi viaggi.';

  @override
  String get exSaveTripError => 'Impossibile salvare il viaggio.';

  @override
  String get exTripName => 'Nome';

  @override
  String get exTripNameHint => 'es. Lisbona, maggio';

  @override
  String get exWhoGoes => 'Chi viene con te?';

  @override
  String get exWhoGoesHint => 'Nomi separati da virgole, es. Ola, Kuba';

  @override
  String get exCreateTrip => 'Crea viaggio';

  @override
  String get exNewExpense => 'Nuova spesa';

  @override
  String get exSaveExpenseError => 'Impossibile salvare la spesa.';

  @override
  String get exWhat => 'Per cosa?';

  @override
  String get exWhatHint => 'es. Cena';

  @override
  String get exAmount => 'Importo';

  @override
  String get exWhoPaid => 'Chi ha pagato?';

  @override
  String get exEqual => 'In parti uguali';

  @override
  String get exParts => 'Per importi';

  @override
  String get exAllSplit => 'Tutto diviso';

  @override
  String exLeftToSplit(String amount) {
    return 'Da dividere: $amount';
  }

  @override
  String exTooMuch(String amount) {
    return '$amount di troppo';
  }

  @override
  String get exSaveExpense => 'Salva spesa';

  @override
  String get catFood => 'Cibo';

  @override
  String get catLodging => 'Alloggio';

  @override
  String get catTransport => 'Trasporti';

  @override
  String get catTickets => 'Biglietti';

  @override
  String get catShopping => 'Shopping';

  @override
  String get catOther => 'Altro';

  @override
  String get trMarkPaid => 'Segnare come pagato?';

  @override
  String get trPaid => 'Pagato';

  @override
  String get trAddPerson => 'Aggiungi persona';

  @override
  String get trName => 'Nome';

  @override
  String get trAdd => 'Aggiungi';

  @override
  String get trAddPersonError => 'Impossibile aggiungere la persona.';

  @override
  String get trDeleteError => 'Impossibile eliminare la spesa.';

  @override
  String get trAddExpense => 'Aggiungi spesa';

  @override
  String get trLoadError => 'Caricamento non riuscito. Riprova';

  @override
  String trSummary(int n, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n persone',
      one: '1 persona',
    );
    return '$_temp0 · totale $total';
  }

  @override
  String get trToPay => 'Da saldare';

  @override
  String get trExpenses => 'Spese';

  @override
  String get trNoExpenses =>
      'Nessuna spesa. Aggiungi la prima con il pulsante qui sotto.';

  @override
  String trDeleteQ(String title) {
    return 'Eliminare «$title»?';
  }

  @override
  String get trDelete => 'Elimina';

  @override
  String trPaidBy(String name, String split) {
    return 'Ha pagato $name · $split';
  }

  @override
  String get trEqualShort => 'in parti uguali';

  @override
  String get trPartsShort => 'per importi';

  @override
  String get trYouGet => 'Ti devono in totale';

  @override
  String get trYouOwe => 'Devi in totale';

  @override
  String get trBalance => 'Il tuo saldo';

  @override
  String get trSettled => 'Tutto saldato';

  @override
  String get prTitleSmall => 'Profilo di viaggio';

  @override
  String get prTitle => 'Come ti piace viaggiare?';

  @override
  String get prInterests => 'Interessi';

  @override
  String get prStyle => 'Stile';

  @override
  String prTempo(String label) {
    return 'Ritmo: $label';
  }

  @override
  String prBudget(int amount) {
    return 'Budget giornaliero: $amount zł';
  }

  @override
  String get prAgeUnknown => 'Età: non indicata';

  @override
  String prAge(int age) {
    return 'Età: $age';
  }

  @override
  String get prSave => 'Salva preferenze';

  @override
  String get prSaved => 'Preferenze salvate';

  @override
  String get prLoadError => 'Impossibile caricare il profilo.';

  @override
  String get tempo1 => 'molto rilassato';

  @override
  String get tempo2 => 'rilassato';

  @override
  String get tempo3 => 'equilibrato';

  @override
  String get tempo4 => 'intenso';

  @override
  String get tempo5 => 'maratona';

  @override
  String get intFood => 'Cibo';

  @override
  String get intViews => 'Panorami';

  @override
  String get intHistory => 'Storia';

  @override
  String get intMuseums => 'Musei';

  @override
  String get intNature => 'Natura';

  @override
  String get intNightlife => 'Vita notturna';

  @override
  String get intBeaches => 'Spiagge';

  @override
  String get intStreetArt => 'Street art';

  @override
  String get styleBackpacker => 'Zaino in spalla';

  @override
  String get styleComfort => 'Comfort';

  @override
  String get styleLuxury => 'Lusso';

  @override
  String get invEmailOptional => 'Email (facoltativa)';

  @override
  String get invEmailHelp =>
      'Aggiungi un’email se questa persona deve vedere il viaggio nell’app.';

  @override
  String invSent(String email) {
    return 'L’invito per $email è in attesa. Chiedi a questa persona di accedere a Podróżniczy con questa email.';
  }

  @override
  String get invAlready => 'Questa email è già invitata a questo viaggio.';

  @override
  String get invPending => 'invito in attesa';

  @override
  String invCardFrom(String who, String trip) {
    return '$who ti ha invitato a «$trip»';
  }

  @override
  String invCard(String trip) {
    return 'Invito a «$trip»';
  }

  @override
  String invCardNick(String nick) {
    return 'Il tuo nickname in questo viaggio: $nick';
  }

  @override
  String get invJoin => 'Partecipa';

  @override
  String get invDecline => 'Rifiuta';

  @override
  String get membersTitle => 'Persone';

  @override
  String get exCurrency => 'Valuta';

  @override
  String get exTripCurrency => 'Valuta del viaggio';

  @override
  String get exTripCurrencyHint => 'I saldi sono calcolati in questa valuta.';

  @override
  String get exRateLoading => 'Recupero il cambio…';

  @override
  String exRateSource(String date) {
    return 'Cambio BCE del $date. Puoi modificarlo, es. con quello della tua carta.';
  }

  @override
  String get exRateError => 'Impossibile recuperare il cambio. Inseriscilo tu.';

  @override
  String exConverted(String amount) {
    return 'Nella valuta del viaggio: $amount';
  }

  @override
  String get exEditExpense => 'Modifica spesa';

  @override
  String get exSaveChanges => 'Salva modifiche';

  @override
  String get budTitle => 'Budget';

  @override
  String get budSet => 'Imposta un budget per il viaggio';

  @override
  String budSpent(String spent, String budget) {
    return 'Spesi $spent su $budget';
  }

  @override
  String budLeft(String amount) {
    return 'Restano $amount';
  }

  @override
  String budOver(String amount) {
    return 'Budget superato di $amount';
  }

  @override
  String get budHint => 'Per tutto il viaggio, nella valuta del viaggio.';

  @override
  String get budRemove => 'Rimuovi budget';

  @override
  String get budSave => 'Salva';

  @override
  String get budError => 'Impossibile salvare il budget.';

  @override
  String get privacyPolicy => 'Informativa sulla privacy';

  @override
  String get exportData => 'Scarica i miei dati';

  @override
  String get exportCopied =>
      'I tuoi dati (un file JSON) sono negli appunti. Incollali in una nota o in un’email.';

  @override
  String get exportError => 'Impossibile recuperare i tuoi dati.';

  @override
  String get deleteAccount => 'Elimina account';

  @override
  String get deleteTitle => 'Eliminare l’account per sempre?';

  @override
  String get deleteBody =>
      'Elimineremo il tuo profilo, la foto, la mappa dei paesi visitati, i piani di viaggio e i viaggi senza altri titolari di account. I viaggi condivisi restano ai tuoi compagni, e le tue spese restano lì con il tuo nickname perché i saldi tornino. L’operazione non si può annullare.';

  @override
  String get deleteWord => 'ELIMINA';

  @override
  String deleteTypeHint(String word) {
    return 'Scrivi $word per confermare';
  }

  @override
  String get deleteConfirm => 'Elimina per sempre';

  @override
  String get deleteError => 'Impossibile eliminare l’account. Riprova.';

  @override
  String get deleteDone => 'Il tuo account è stato eliminato.';

  @override
  String invMailed(String email) {
    return 'Abbiamo inviato un invito a $email.';
  }

  @override
  String get invTooSoon =>
      'Questa persona ha appena ricevuto un invito. Riprova tra qualche minuto.';

  @override
  String get invShareTitle => 'Invia tu l’invito';

  @override
  String invShareBody(String email) {
    return 'Non siamo riusciti a inviare l’email in automatico. Copia l’invito e mandalo a $email, es. via messaggio.';
  }

  @override
  String invShareText(String trip, String nick, String email, String url) {
    return 'Unisciti al mio viaggio «$trip» su Podróżniczy! Il tuo nickname: $nick. Accedi con $email qui: $url e partecipa con un tocco.';
  }

  @override
  String get invCopy => 'Copia invito';

  @override
  String get invCopied => 'Invito copiato.';

  @override
  String get invResend => 'Invia di nuovo l’email';

  @override
  String invOptionsTitle(String nick) {
    return 'Invito per $nick';
  }

  @override
  String get close => 'Chiudi';

  @override
  String get exScanReceipt => 'Scansiona scontrino';

  @override
  String get exScanCamera => 'Scatta una foto';

  @override
  String get exScanGallery => 'Scegli dalla galleria';

  @override
  String get exScanning => 'Lettura dello scontrino…';

  @override
  String get exScanCheck => 'Controlla i dati prima di salvare.';

  @override
  String get exScanNotReceipt =>
      'Nella foto non si vede uno scontrino. Prova con una foto più nitida.';

  @override
  String get exScanLimit =>
      'Hai raggiunto il limite di scansioni di oggi. Inserisci la spesa a mano.';

  @override
  String get exScanError =>
      'Impossibile leggere lo scontrino. Inserisci i dati a mano.';

  @override
  String exScanCurrency(String currency) {
    return 'La valuta dello scontrino ($currency) non è supportata. Inserisci l\'importo a mano.';
  }

  @override
  String get loginOr => 'oppure';

  @override
  String get continueApple => 'Continua con Apple';

  @override
  String get continueGoogle => 'Continua con Google';

  @override
  String get errSocial => 'Impossibile aprire l\'accesso. Riprova.';

  @override
  String get mapGlobe => 'Globo';

  @override
  String get mapFlat => 'Mappa';

  @override
  String get mapScratch => 'Mappa da grattare';

  @override
  String get mapZoomIn => 'Ingrandisci';

  @override
  String get mapZoomOut => 'Riduci';

  @override
  String get locTitle => 'Dove siamo';

  @override
  String get locOpen => 'Mostra dove siamo';

  @override
  String get locNobody =>
      'Nessuno condivide ancora la posizione in questo viaggio.';

  @override
  String get locShareCta => 'Condividi la mia posizione';

  @override
  String get locConsentTitle => 'Condividere la posizione?';

  @override
  String locConsentBody(String trip) {
    return 'I partecipanti al viaggio «$trip» vedranno la tua ultima posizione mentre l’app è aperta. Non conserviamo la cronologia dei tuoi percorsi. Puoi mettere in pausa, nasconderti o smettere di condividere in qualsiasi momento.';
  }

  @override
  String get locWhoSees => 'Chi la vedrà';

  @override
  String get locWhoSeesMine => 'Chi vede la mia posizione';

  @override
  String get locNoOneElse =>
      'Nessuno per ora: in questo viaggio non ci sono altre persone con un account.';

  @override
  String get locHowLong => 'Per quanto tempo';

  @override
  String get locFor1Day => '1 giorno';

  @override
  String get locFor3Days => '3 giorni';

  @override
  String get locForWeek => 'Una settimana';

  @override
  String get locFor2Weeks => '2 settimane';

  @override
  String get locShareConfirm => 'Condividi';

  @override
  String locSharingUntil(String date) {
    return 'Condividi fino al $date';
  }

  @override
  String locPausedUntil(String time) {
    return 'In pausa fino alle $time';
  }

  @override
  String get locGhostOn =>
      'Modalità fantasma: gli altri vedono solo «nascosta».';

  @override
  String get locPause1h => 'Pausa 1 h';

  @override
  String get locPauseTomorrow => 'Pausa fino a domani';

  @override
  String get locResume => 'Riprendi';

  @override
  String get locGhost => 'Modalità fantasma';

  @override
  String get locStop => 'Smetti di condividere';

  @override
  String get locStopped =>
      'Condivisione interrotta. La tua posizione è stata eliminata.';

  @override
  String get locStatusHidden => 'nascosta';

  @override
  String get locStatusPaused => 'in pausa';

  @override
  String get locStatusWaiting => 'in attesa della posizione';

  @override
  String get locStatusOff => 'non condivide';

  @override
  String get locJustNow => 'proprio ora';

  @override
  String locMinAgo(int n) {
    return '$n min fa';
  }

  @override
  String locHoursAgo(int n) {
    return '$n h fa';
  }

  @override
  String locAway(String distance) {
    return 'a $distance da te';
  }

  @override
  String get locPermDenied =>
      'Il telefono non consente all’app di usare la posizione. Consentila nelle impostazioni e riprova.';

  @override
  String get locServiceOff =>
      'La localizzazione del telefono è disattivata. Attivala e riprova.';

  @override
  String get locOpenSettings => 'Apri impostazioni';

  @override
  String get locError => 'Impossibile modificare la condivisione. Riprova.';

  @override
  String get locOnlyOpen =>
      'La posizione viene inviata solo mentre l’app è aperta.';

  @override
  String get navFacts => 'Curiosità';

  @override
  String get factsTitle => 'Lo sapevi…';

  @override
  String get factsSubtitle =>
      'Curiosità sui paesi che visiti e che hai in programma.';

  @override
  String get factsPickCountry => 'Scegli un paese';

  @override
  String get factsSearch => 'Cerca un paese';

  @override
  String get factsShuffle => 'Paese a caso';

  @override
  String get factsOfTheDay => 'Curiosità del giorno';

  @override
  String get factsMore => 'Altre curiosità';

  @override
  String get factsLoadError => 'Impossibile caricare le curiosità. Riprova.';

  @override
  String get factsDailyLimit =>
      'Hai raggiunto il limite di nuovi paesi per oggi. Torna domani.';

  @override
  String get factsNotAvailable =>
      'Non ci sono ancora curiosità su questo paese.';

  @override
  String get factsBusy =>
      'Troppe richieste in questo momento. Riprova tra poco.';

  @override
  String get factsAiNote =>
      'Le curiosità sono scritte da un modello di IA basandosi su fonti note, quindi possono contenere errori.';

  @override
  String get menuOpen => 'Apri menu';

  @override
  String get menuOnBar => 'Nella barra in basso';

  @override
  String get menuMore => 'Altro';

  @override
  String get menuSettings => 'Impostazioni';

  @override
  String get menuChangeBar => 'Cambia barra';

  @override
  String get barTitle => 'Barra in basso';

  @override
  String get barText =>
      'Scegli da 2 a 5 schede da avere sempre a portata di mano. Trascina la maniglia per cambiare l’ordine. Il resto sarà nel menu laterale.';

  @override
  String barCount(int n, int max) {
    return 'Nella barra ($n su $max)';
  }

  @override
  String get barSettingsNote =>
      '«Impostazioni» resta sempre nel menu laterale, così non la perdi.';

  @override
  String get barReset => 'Ripristina predefiniti';

  @override
  String get barMin => 'Lascia almeno 2 schede nella barra.';

  @override
  String get barMax => 'Nella barra stanno al massimo 5 schede.';

  @override
  String get barDrag => 'Trascina per riordinare';

  @override
  String get locPickTrip =>
      'Scegli un viaggio per vedere dove sono i tuoi compagni.';

  @override
  String get locNoTrips =>
      'Non hai ancora viaggi. Aggiungine uno nella scheda «Spese».';

  @override
  String get navTravel => 'Voli e trasporti';

  @override
  String get trvFlights => 'Voli';

  @override
  String get trvGround => 'Treni e bus';

  @override
  String get trvFrom => 'Da';

  @override
  String get trvTo => 'A';

  @override
  String get trvSwap => 'Inverti direzione';

  @override
  String get trvDepart => 'Andata';

  @override
  String get trvReturn => 'Ritorno';

  @override
  String get trvAddReturn => 'Aggiungi ritorno';

  @override
  String get trvNoReturn => 'Senza ritorno';

  @override
  String trvPeople(int n) {
    return 'Viaggiatori: $n';
  }

  @override
  String get trvLess => 'Meno viaggiatori';

  @override
  String get trvMore => 'Più viaggiatori';

  @override
  String get trvDirect => 'Solo diretti';

  @override
  String get trvSearch => 'Cerca';

  @override
  String get trvPickFirst => 'Scegli partenza e destinazione.';

  @override
  String get trvPlaceHint => 'Città o aeroporto';

  @override
  String get trvTypeMore => 'Scrivi almeno 2 lettere.';

  @override
  String get trvNoPlaces => 'Nessun risultato.';

  @override
  String get trvPricesNote =>
      'Sono le tariffe più basse trovate dai viaggiatori negli ultimi giorni. Prezzo attuale e disponibilità li vedrai nella pagina successiva.';

  @override
  String get trvCheck => 'Vedi';

  @override
  String get trvNonStop => 'diretto';

  @override
  String trvStops(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n scali',
      one: '1 scalo',
    );
    return '$_temp0';
  }

  @override
  String trvDuration(int h, int m) {
    return '$h h $m min';
  }

  @override
  String get trvNoOffers =>
      'Non abbiamo ancora tariffe per questa tratta e date. Controlla su Aviasales.';

  @override
  String get trvNotConfigured =>
      'I prezzi dei voli arriveranno presto nell’app. Per ora cerca su Aviasales.';

  @override
  String get trvError => 'Impossibile caricare le tariffe. Riprova.';

  @override
  String get trvOpenAviasales => 'Tutti i voli su Aviasales';

  @override
  String get trvPartnerNote =>
      'Compri i biglietti dal venditore. Se acquisti dal nostro link, l’app può ricevere una commissione senza costi in più per te.';

  @override
  String get trvGroundText =>
      'Controlla gli orari di treni e bus su Google Maps e compra i biglietti in Europa su Omio.';

  @override
  String get trvCity => 'Città';

  @override
  String get trvMaps => 'Orari su Google Maps';

  @override
  String get trvOmio => 'Biglietti su Omio';

  @override
  String get trvPickCities => 'Scrivi partenza e destinazione.';

  @override
  String get navWeather => 'Meteo';

  @override
  String get wxIntro =>
      'Previsioni per i posti in cui sarai. Aggiungi città e date.';

  @override
  String get wxAdd => 'Aggiungi luogo';

  @override
  String get wxDatesHelp => 'Quando ci sarai?';

  @override
  String get wxNoDates => 'senza date';

  @override
  String wxForecastFrom(String date) {
    return 'La previsione apparirà verso il $date.';
  }

  @override
  String wxClimate(String month, int tmax, int tmin, int rain) {
    return '$month in media: $tmax° / $tmin°, pioggia $rain mm';
  }

  @override
  String get wxTripOver => 'Questo soggiorno è passato.';

  @override
  String get wxRemove => 'Rimuovi';

  @override
  String get wxChangeDates => 'Cambia date';

  @override
  String get wxOptions => 'Opzioni';

  @override
  String get wxError => 'Impossibile caricare il meteo. Riprova.';

  @override
  String get wxEmpty => 'Ancora nessun luogo. Aggiungi una città dove andrai.';

  @override
  String get wxSources =>
      'Previsioni: MET Norway. Medie: NASA POWER. Licenza CC BY 4.0.';

  @override
  String get wxLimit =>
      'Hai già 30 luoghi. Rimuovine uno per aggiungerne un altro.';

  @override
  String get wxNoCoords =>
      'Non abbiamo le coordinate di questo luogo. Scegline un altro.';

  @override
  String get wxToday => 'oggi';

  @override
  String get wxSkyClear => 'soleggiato';

  @override
  String get wxSkyPartly => 'parzialmente nuvoloso';

  @override
  String get wxSkyCloudy => 'nuvoloso';

  @override
  String get wxSkyRain => 'pioggia';

  @override
  String get wxSkySleet => 'nevischio';

  @override
  String get wxSkySnow => 'neve';

  @override
  String get wxSkyFog => 'nebbia';

  @override
  String get wxSkyStorm => 'temporale';

  @override
  String get bestTitle => 'Quando conviene andare?';

  @override
  String get navBestTime => 'Quando andare';

  @override
  String get bestIntro =>
      'Scegli un luogo e ti suggeriamo i mesi migliori: meteo, folla, prezzi e cose da fare.';

  @override
  String get bestPick => 'Scegli un luogo';

  @override
  String get bestChange => 'Cambia luogo';

  @override
  String get bestPrefWarm => 'Amo il caldo';

  @override
  String get bestPrefCrowds => 'Senza folla';

  @override
  String get bestPrefBudget => 'Più economico';

  @override
  String bestTop(String months) {
    return 'Meglio: $months';
  }

  @override
  String bestWeather(int tmax, int tmin, int rain) {
    return '$tmax° / $tmin°, pioggia $rain mm';
  }

  @override
  String get bestCrowds1 => 'pochi turisti';

  @override
  String get bestCrowds2 => 'turisti nella media';

  @override
  String get bestCrowds3 => 'affollato';

  @override
  String get bestPrices1 => 'prezzi bassi';

  @override
  String get bestPrices2 => 'prezzi medi';

  @override
  String get bestPrices3 => 'prezzi alti';

  @override
  String get bestAttr1 => 'tranquillo';

  @override
  String get bestAttr2 => 'qualche evento';

  @override
  String get bestAttr3 => 'tanti eventi';

  @override
  String get bestNoAi =>
      'Le valutazioni di folla, prezzi ed eventi non sono disponibili ora: usiamo solo il meteo.';

  @override
  String get bestLimit =>
      'Oggi hai già controllato molti luoghi nuovi. Folla e prezzi tornano domani; per ora usiamo solo il meteo.';

  @override
  String get bestSources =>
      'Meteo: medie pluriennali (NASA POWER, CC BY 4.0). Folla, prezzi ed eventi sono stime dell’IA: verifica prima di prenotare.';
}
