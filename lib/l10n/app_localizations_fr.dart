// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class LFr extends L {
  LFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Podróżniczy';

  @override
  String get navPlan => 'Plan';

  @override
  String get navMap => 'Carte';

  @override
  String get navExpenses => 'Dépenses';

  @override
  String get navProfile => 'Profil';

  @override
  String get loginWithCode => 'Code par e-mail';

  @override
  String get loginWithPassword => 'Mot de passe';

  @override
  String get loginIntroCode =>
      'Connecte-toi avec ton e-mail. On t’envoie un code à usage unique, sans mot de passe.';

  @override
  String get loginIntroPassword =>
      'Connecte-toi avec ton e-mail et ton mot de passe, ou crée un compte.';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get passwordLabel => 'Mot de passe';

  @override
  String get newPasswordLabel => 'Nouveau mot de passe';

  @override
  String get codeLabel => 'Code reçu par e-mail';

  @override
  String get sendCode => 'Envoyer le code';

  @override
  String get signIn => 'Se connecter';

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get forgotPassword => 'Mot de passe oublié';

  @override
  String get changeEmail => 'Changer d’e-mail';

  @override
  String get back => 'Retour';

  @override
  String codeSentTo(String email) {
    return 'On a envoyé un code à $email. Saisis-le ci-dessous. Pense à regarder dans les spams.';
  }

  @override
  String confirmSignupTo(String email) {
    return 'Presque fini. Saisis le code envoyé à $email pour confirmer ton adresse.';
  }

  @override
  String resetSentTo(String email) {
    return 'On a envoyé un code à $email. Saisis-le et choisis un nouveau mot de passe.';
  }

  @override
  String get setNewPassword => 'Enregistrer le mot de passe';

  @override
  String get pleaseWait => 'Un instant…';

  @override
  String get errEmail => 'Saisis une adresse e-mail valide.';

  @override
  String get errCodeFormat =>
      'Saisis le code reçu par e-mail (chiffres uniquement).';

  @override
  String get errPasswordShort =>
      'Le mot de passe doit contenir au moins 8 caractères.';

  @override
  String get errSend =>
      'Impossible d’envoyer l’e-mail. Vérifie ta connexion et réessaie. Tu peux demander un nouveau code chaque minute.';

  @override
  String get errTooManyEmails =>
      'On a envoyé trop d’e-mails. Réessaie dans une heure.';

  @override
  String get errCode => 'Le code est faux ou a expiré. Demandes-en un nouveau.';

  @override
  String get errWrongPassword => 'E-mail ou mot de passe incorrect.';

  @override
  String get errEmailNotConfirmed =>
      'Cette adresse n’est pas encore confirmée. Connecte-toi avec un code par e-mail.';

  @override
  String get errAccountExists =>
      'Un compte existe déjà avec cet e-mail. Connecte-toi ou utilise « Mot de passe oublié ».';

  @override
  String get errWeakPassword =>
      'Ce mot de passe est trop faible. Choisis-en un plus long avec des chiffres ou des symboles.';

  @override
  String get errGeneric => 'Un problème est survenu. Réessaie.';

  @override
  String get onbLanguageTitle => 'Choisis ta langue';

  @override
  String get onbLanguageText =>
      'Tu pourras la changer plus tard dans ton profil.';

  @override
  String get onbProfileTitle => 'Comment tes amis doivent-ils te voir ?';

  @override
  String get onbProfileText =>
      'Ton pseudo et ta photo sont visibles par les personnes avec qui tu partages voyages et dépenses.';

  @override
  String get nicknameLabel => 'Pseudo';

  @override
  String get errNickname => 'Le pseudo doit contenir de 1 à 40 caractères.';

  @override
  String get addPhoto => 'Ajouter une photo';

  @override
  String get changePhoto => 'Changer de photo';

  @override
  String get errPhoto =>
      'Impossible d’envoyer la photo. Choisis un JPG ou PNG de 2 Mo maximum.';

  @override
  String get next => 'Suivant';

  @override
  String get start => 'C’est parti';

  @override
  String get save => 'Enregistrer';

  @override
  String get saving => 'Enregistrement…';

  @override
  String get cancel => 'Annuler';

  @override
  String get accountSection => 'Compte';

  @override
  String get languageLabel => 'Langue de l’app';

  @override
  String get setPassword => 'Définir un mot de passe';

  @override
  String get setPasswordText =>
      'Avec un mot de passe, tu peux te connecter par e-mail et mot de passe sans attendre de code.';

  @override
  String get passwordSaved => 'Mot de passe enregistré.';

  @override
  String get accountSaved => 'Enregistré.';

  @override
  String get errSave => 'Impossible d’enregistrer. Réessaie.';

  @override
  String get errLoad => 'Impossible de charger tes données.';

  @override
  String get retry => 'Réessayer';

  @override
  String get signOut => 'Se déconnecter';

  @override
  String get plNewPlan => 'Nouveau plan';

  @override
  String get plIntro =>
      'Le planificateur utilise les centres d’intérêt, le rythme et le budget de ton profil.';

  @override
  String get plDestination => 'Où vas-tu ?';

  @override
  String get plDestinationHint => 'p. ex. Lisbonne';

  @override
  String get plDays => 'Nombre de jours';

  @override
  String get plFewerDays => 'Moins de jours';

  @override
  String get plMoreDays => 'Plus de jours';

  @override
  String get plNotes => 'Autre chose ? (facultatif)';

  @override
  String get plNotesHint => 'p. ex. avec un enfant, pas de musées';

  @override
  String get plCreate => 'Créer le plan';

  @override
  String get plBackToPlan => 'Retour au plan';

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
    return 'env. $amount / personne';
  }

  @override
  String plDay(int n) {
    return 'Jour $n';
  }

  @override
  String get plTips => 'Conseils de voyage';

  @override
  String get plCheckHours =>
      'Vérifie les horaires et les prix avant d’y aller.';

  @override
  String get plFeedbackHint => 'Que faut-il changer dans le plan ?';

  @override
  String get plRefine => 'Mettre à jour le plan';

  @override
  String plFunFact(String fact) {
    return 'Le saviez-vous ? $fact';
  }

  @override
  String get plWorking => 'Création de ton plan…';

  @override
  String get plWorkingHint => 'Cela prend généralement quelques secondes.';

  @override
  String plDaysCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String plOpen(String hours) {
    return 'Ouvert $hours';
  }

  @override
  String get hiddenGem => 'pépite cachée';

  @override
  String get plErrDailyLimit =>
      'Tu as atteint la limite de plans pour aujourd’hui. Réessaie demain.';

  @override
  String get plErrNotConfigured =>
      'Le planificateur IA n’est pas encore activé sur le serveur.';

  @override
  String get plErrBusy =>
      'Le planificateur est occupé. Réessaie dans un instant.';

  @override
  String get plErrRefused =>
      'Impossible de créer ce plan. Essaie de modifier ta demande.';

  @override
  String get plErrUnauthorized => 'Reconnecte-toi.';

  @override
  String get plErrBadRequest =>
      'Vérifie la destination et le nombre de jours (1–14).';

  @override
  String get plErrOffline => 'Pas de connexion internet.';

  @override
  String get mapMyMap => 'Ma carte';

  @override
  String get mapLoadError => 'Impossible de charger la carte.';

  @override
  String get mapHint =>
      'Fais glisser pour tourner le monde, pince pour zoomer. Touche un pays pour le marquer.';

  @override
  String mapWorldShare(int un, int total) {
    return 'du monde · $un sur $total pays';
  }

  @override
  String get mapVisited => 'Visité';

  @override
  String get mapPlanned => 'Prévu';

  @override
  String get mapNotYet => 'Pas encore';

  @override
  String get mapFind => 'Trouver un pays';

  @override
  String mapPlannedCount(int n) {
    return 'Prévus ($n)';
  }

  @override
  String mapVisitedCount(int n) {
    return 'Visités ($n)';
  }

  @override
  String mapVisitedTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pays visités',
      one: '1 pays visité',
      zero: 'Marque les pays visités',
    );
    return '$_temp0';
  }

  @override
  String get mapBeenHere => 'J’y suis allé';

  @override
  String get mapRemove => 'Retirer de la carte';

  @override
  String get mapSearch => 'Rechercher des pays';

  @override
  String get mapVisitedShort => 'visité';

  @override
  String get mapPlannedShort => 'prévu';

  @override
  String get you => 'Toi';

  @override
  String get dialogCancel => 'Annuler';

  @override
  String get exTitle => 'Dépenses';

  @override
  String get exIntro => 'Voyages partagés et qui doit combien à qui.';

  @override
  String get exNoTrips => 'Tu n’as pas encore de voyage à partager.';

  @override
  String get exNewTrip => 'Nouveau voyage';

  @override
  String get exLoadTripsError => 'Impossible de charger tes voyages.';

  @override
  String get exSaveTripError => 'Impossible d’enregistrer le voyage.';

  @override
  String get exTripName => 'Nom';

  @override
  String get exTripNameHint => 'p. ex. Lisbonne, mai';

  @override
  String get exWhoGoes => 'Qui vient avec toi ?';

  @override
  String get exWhoGoesHint =>
      'Prénoms séparés par des virgules, p. ex. Ola, Kuba';

  @override
  String get exCreateTrip => 'Créer le voyage';

  @override
  String get exNewExpense => 'Nouvelle dépense';

  @override
  String get exSaveExpenseError => 'Impossible d’enregistrer la dépense.';

  @override
  String get exWhat => 'Pour quoi ?';

  @override
  String get exWhatHint => 'p. ex. Dîner';

  @override
  String get exAmount => 'Montant';

  @override
  String get exWhoPaid => 'Qui a payé ?';

  @override
  String get exEqual => 'À parts égales';

  @override
  String get exParts => 'Par montants';

  @override
  String get exAllSplit => 'Tout est réparti';

  @override
  String exLeftToSplit(String amount) {
    return 'Reste à répartir : $amount';
  }

  @override
  String exTooMuch(String amount) {
    return '$amount en trop';
  }

  @override
  String get exSaveExpense => 'Enregistrer la dépense';

  @override
  String get catFood => 'Repas';

  @override
  String get catLodging => 'Logement';

  @override
  String get catTransport => 'Transport';

  @override
  String get catTickets => 'Billets';

  @override
  String get catShopping => 'Achats';

  @override
  String get catOther => 'Autre';

  @override
  String get trMarkPaid => 'Marquer comme payé ?';

  @override
  String get trPaid => 'Payé';

  @override
  String get trAddPerson => 'Ajouter une personne';

  @override
  String get trName => 'Nom';

  @override
  String get trAdd => 'Ajouter';

  @override
  String get trAddPersonError => 'Impossible d’ajouter la personne.';

  @override
  String get trDeleteError => 'Impossible de supprimer la dépense.';

  @override
  String get trAddExpense => 'Ajouter une dépense';

  @override
  String get trLoadError => 'Chargement impossible. Réessayer';

  @override
  String trSummary(int n, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n personnes',
      one: '1 personne',
    );
    return '$_temp0 · total $total';
  }

  @override
  String get trToPay => 'À régler';

  @override
  String get trExpenses => 'Dépenses';

  @override
  String get trNoExpenses =>
      'Aucune dépense. Ajoute la première avec le bouton ci-dessous.';

  @override
  String trDeleteQ(String title) {
    return 'Supprimer « $title » ?';
  }

  @override
  String get trDelete => 'Supprimer';

  @override
  String trPaidBy(String name, String split) {
    return 'Payé par $name · $split';
  }

  @override
  String get trEqualShort => 'à parts égales';

  @override
  String get trPartsShort => 'par montants';

  @override
  String get trYouGet => 'On te rembourse au total';

  @override
  String get trYouOwe => 'Tu dois au total';

  @override
  String get trBalance => 'Ton solde';

  @override
  String get trSettled => 'Tout est réglé';

  @override
  String get prTitleSmall => 'Profil de voyageur';

  @override
  String get prTitle => 'Comment aimes-tu voyager ?';

  @override
  String get prInterests => 'Centres d’intérêt';

  @override
  String get prStyle => 'Style';

  @override
  String prTempo(String label) {
    return 'Rythme : $label';
  }

  @override
  String prBudget(int amount) {
    return 'Budget par jour : $amount zł';
  }

  @override
  String get prAgeUnknown => 'Âge : non renseigné';

  @override
  String prAge(int age) {
    return 'Âge : $age';
  }

  @override
  String get prSave => 'Enregistrer mes préférences';

  @override
  String get prSaved => 'Préférences enregistrées';

  @override
  String get prLoadError => 'Impossible de charger ton profil.';

  @override
  String get tempo1 => 'très tranquille';

  @override
  String get tempo2 => 'tranquille';

  @override
  String get tempo3 => 'équilibré';

  @override
  String get tempo4 => 'intense';

  @override
  String get tempo5 => 'marathon';

  @override
  String get intFood => 'Gastronomie';

  @override
  String get intViews => 'Panoramas';

  @override
  String get intHistory => 'Histoire';

  @override
  String get intMuseums => 'Musées';

  @override
  String get intNature => 'Nature';

  @override
  String get intNightlife => 'Vie nocturne';

  @override
  String get intBeaches => 'Plages';

  @override
  String get intStreetArt => 'Street art';

  @override
  String get styleBackpacker => 'Routard';

  @override
  String get styleComfort => 'Confort';

  @override
  String get styleLuxury => 'Luxe';

  @override
  String get invEmailOptional => 'E-mail (facultatif)';

  @override
  String get invEmailHelp =>
      'Ajoute un e-mail si cette personne doit voir le voyage dans l’app.';

  @override
  String invSent(String email) {
    return 'L’invitation pour $email est en attente. Demande-lui de se connecter à Podróżniczy avec cet e-mail.';
  }

  @override
  String get invAlready => 'Cet e-mail est déjà invité à ce voyage.';

  @override
  String get invPending => 'invitation en attente';

  @override
  String invCardFrom(String who, String trip) {
    return '$who t’invite à « $trip »';
  }

  @override
  String invCard(String trip) {
    return 'Invitation à « $trip »';
  }

  @override
  String invCardNick(String nick) {
    return 'Ton pseudo pour ce voyage : $nick';
  }

  @override
  String get invJoin => 'Rejoindre';

  @override
  String get invDecline => 'Refuser';

  @override
  String get membersTitle => 'Participants';

  @override
  String get exCurrency => 'Devise';

  @override
  String get exTripCurrency => 'Devise du voyage';

  @override
  String get exTripCurrencyHint =>
      'Les soldes sont calculés dans cette devise.';

  @override
  String get exRateLoading => 'Récupération du taux…';

  @override
  String exRateSource(String date) {
    return 'Taux BCE du $date. Tu peux le modifier, p. ex. avec celui de ta carte.';
  }

  @override
  String get exRateError =>
      'Impossible de récupérer le taux. Saisis-le toi-même.';

  @override
  String exConverted(String amount) {
    return 'Dans la devise du voyage : $amount';
  }

  @override
  String get exEditExpense => 'Modifier la dépense';

  @override
  String get exSaveChanges => 'Enregistrer les modifications';

  @override
  String get budTitle => 'Budget';

  @override
  String get budSet => 'Fixer un budget de voyage';

  @override
  String budSpent(String spent, String budget) {
    return '$spent dépensés sur $budget';
  }

  @override
  String budLeft(String amount) {
    return 'Il reste $amount';
  }

  @override
  String budOver(String amount) {
    return 'Budget dépassé de $amount';
  }

  @override
  String get budHint => 'Pour tout le voyage, dans la devise du voyage.';

  @override
  String get budRemove => 'Supprimer le budget';

  @override
  String get budSave => 'Enregistrer';

  @override
  String get budError => 'Impossible d’enregistrer le budget.';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get exportData => 'Télécharger mes données';

  @override
  String get exportCopied =>
      'Tes données (un fichier JSON) sont dans le presse-papiers. Colle-les dans une note ou un e-mail.';

  @override
  String get exportError => 'Impossible de récupérer tes données.';

  @override
  String get deleteAccount => 'Supprimer le compte';

  @override
  String get deleteTitle => 'Supprimer ton compte définitivement ?';

  @override
  String get deleteBody =>
      'Nous supprimerons ton profil, ta photo, la carte des pays visités, tes plans de voyage et les voyages sans autre titulaire de compte. Les voyages partagés restent chez tes compagnons, et tes dépenses y restent sous ton pseudo pour que les soldes soient justes. Cette action est irréversible.';

  @override
  String get deleteWord => 'SUPPRIMER';

  @override
  String deleteTypeHint(String word) {
    return 'Saisis $word pour confirmer';
  }

  @override
  String get deleteConfirm => 'Supprimer définitivement';

  @override
  String get deleteError => 'Impossible de supprimer le compte. Réessaie.';

  @override
  String get deleteDone => 'Ton compte a été supprimé.';

  @override
  String invMailed(String email) {
    return 'Nous avons envoyé une invitation à $email.';
  }

  @override
  String get invTooSoon =>
      'Cette personne vient de recevoir une invitation. Réessaie dans quelques minutes.';

  @override
  String get invShareTitle => 'Envoie l’invitation toi-même';

  @override
  String invShareBody(String email) {
    return 'Impossible d’envoyer l’e-mail automatiquement. Copie l’invitation et envoie-la à $email, p. ex. par SMS.';
  }

  @override
  String invShareText(String trip, String nick, String email, String url) {
    return 'Rejoins mon voyage « $trip » sur Podróżniczy ! Ton pseudo : $nick. Connecte-toi avec $email ici : $url et rejoins-nous en un geste.';
  }

  @override
  String get invCopy => 'Copier l’invitation';

  @override
  String get invCopied => 'Invitation copiée.';

  @override
  String get invResend => 'Renvoyer l’e-mail';

  @override
  String invOptionsTitle(String nick) {
    return 'Invitation pour $nick';
  }

  @override
  String get close => 'Fermer';

  @override
  String get exScanReceipt => 'Scanner le ticket';

  @override
  String get exScanCamera => 'Prendre une photo';

  @override
  String get exScanGallery => 'Choisir dans la galerie';

  @override
  String get exScanning => 'Lecture du ticket…';

  @override
  String get exScanCheck => 'Vérifie les données avant d\'enregistrer.';

  @override
  String get exScanNotReceipt =>
      'Aucun ticket visible sur la photo. Essaie une photo plus nette.';

  @override
  String get exScanLimit =>
      'Limite de scans du jour atteinte. Saisis la dépense à la main.';

  @override
  String get exScanError =>
      'Impossible de lire le ticket. Saisis les données à la main.';

  @override
  String exScanCurrency(String currency) {
    return 'La devise du ticket ($currency) n\'est pas prise en charge. Saisis le montant à la main.';
  }

  @override
  String get loginOr => 'ou';

  @override
  String get continueApple => 'Continuer avec Apple';

  @override
  String get continueGoogle => 'Continuer avec Google';

  @override
  String get errSocial => 'Impossible d\'ouvrir la connexion. Réessaie.';

  @override
  String get mapGlobe => 'Globe';

  @override
  String get mapFlat => 'Carte';

  @override
  String get mapScratch => 'Carte à gratter';

  @override
  String get mapZoomIn => 'Zoomer';

  @override
  String get mapZoomOut => 'Dézoomer';

  @override
  String get locTitle => 'Où on est';

  @override
  String get locOpen => 'Voir où on est';

  @override
  String get locNobody =>
      'Personne ne partage encore sa position sur ce voyage.';

  @override
  String get locShareCta => 'Partager ma position';

  @override
  String get locConsentTitle => 'Partager ta position ?';

  @override
  String locConsentBody(String trip) {
    return 'Les participants du voyage « $trip » verront ta dernière position tant que l’app est ouverte. Nous ne gardons pas l’historique de tes trajets. Tu peux mettre en pause, te cacher ou arrêter le partage à tout moment.';
  }

  @override
  String get locWhoSees => 'Qui la verra';

  @override
  String get locWhoSeesMine => 'Qui voit ma position';

  @override
  String get locNoOneElse =>
      'Personne pour l’instant : il n’y a pas d’autres personnes avec un compte sur ce voyage.';

  @override
  String get locHowLong => 'Pour combien de temps';

  @override
  String get locFor1Day => '1 jour';

  @override
  String get locFor3Days => '3 jours';

  @override
  String get locForWeek => 'Une semaine';

  @override
  String get locFor2Weeks => '2 semaines';

  @override
  String get locShareConfirm => 'Partager';

  @override
  String locSharingUntil(String date) {
    return 'Partage jusqu’au $date';
  }

  @override
  String locPausedUntil(String time) {
    return 'En pause jusqu’à $time';
  }

  @override
  String get locGhostOn =>
      'Mode fantôme : les autres voient seulement « cachée ».';

  @override
  String get locPause1h => 'Pause 1 h';

  @override
  String get locPauseTomorrow => 'Pause jusqu’à demain';

  @override
  String get locResume => 'Reprendre';

  @override
  String get locGhost => 'Mode fantôme';

  @override
  String get locStop => 'Arrêter le partage';

  @override
  String get locStopped => 'Partage arrêté. Ta position a été supprimée.';

  @override
  String get locStatusHidden => 'cachée';

  @override
  String get locStatusPaused => 'en pause';

  @override
  String get locStatusWaiting => 'en attente de position';

  @override
  String get locStatusOff => 'ne partage pas';

  @override
  String get locJustNow => 'à l’instant';

  @override
  String locMinAgo(int n) {
    return 'il y a $n min';
  }

  @override
  String locHoursAgo(int n) {
    return 'il y a $n h';
  }

  @override
  String locAway(String distance) {
    return 'à $distance de toi';
  }

  @override
  String get locPermDenied =>
      'Ton téléphone n’autorise pas l’app à utiliser ta position. Autorise-la dans les réglages et réessaie.';

  @override
  String get locServiceOff =>
      'La localisation est désactivée sur ton téléphone. Active-la et réessaie.';

  @override
  String get locOpenSettings => 'Ouvrir les réglages';

  @override
  String get locError => 'Impossible de modifier le partage. Réessaie.';

  @override
  String get locOnlyOpen =>
      'Ta position n’est envoyée que lorsque l’app est ouverte.';

  @override
  String get navFacts => 'Anecdotes';

  @override
  String get factsTitle => 'Le savais-tu…';

  @override
  String get factsSubtitle =>
      'Des anecdotes sur les pays que tu visites et que tu prévois.';

  @override
  String get factsPickCountry => 'Choisis un pays';

  @override
  String get factsSearch => 'Rechercher un pays';

  @override
  String get factsShuffle => 'Pays au hasard';

  @override
  String get factsOfTheDay => 'Anecdote du jour';

  @override
  String get factsMore => 'Plus d’anecdotes';

  @override
  String get factsLoadError => 'Impossible de charger les anecdotes. Réessaie.';

  @override
  String get factsDailyLimit =>
      'Tu as atteint la limite de nouveaux pays pour aujourd’hui. Reviens demain.';

  @override
  String get factsNotAvailable => 'Pas encore d’anecdotes sur ce pays.';

  @override
  String get factsBusy =>
      'Trop de demandes en ce moment. Réessaie dans un instant.';

  @override
  String get factsAiNote =>
      'Les anecdotes sont rédigées par un modèle d’IA à partir de sources connues : elles peuvent contenir des erreurs.';

  @override
  String get menuOpen => 'Ouvrir le menu';

  @override
  String get menuOnBar => 'Dans la barre du bas';

  @override
  String get menuMore => 'Plus';

  @override
  String get menuSettings => 'Réglages';

  @override
  String get menuChangeBar => 'Modifier la barre';

  @override
  String get barTitle => 'Barre du bas';

  @override
  String get barText =>
      'Choisis de 2 à 5 onglets à garder sous la main. Fais glisser la poignée pour changer l’ordre. Le reste sera dans le menu latéral.';

  @override
  String barCount(int n, int max) {
    return 'Dans la barre ($n sur $max)';
  }

  @override
  String get barSettingsNote =>
      '« Réglages » reste toujours dans le menu latéral pour ne pas le perdre.';

  @override
  String get barReset => 'Rétablir par défaut';

  @override
  String get barMin => 'Garde au moins 2 onglets dans la barre.';

  @override
  String get barMax => 'La barre contient au plus 5 onglets.';

  @override
  String get barDrag => 'Fais glisser pour réordonner';

  @override
  String get locPickTrip =>
      'Choisis un voyage pour voir où sont tes compagnons.';

  @override
  String get locNoTrips =>
      'Tu n’as pas encore de voyage. Ajoute-en un dans l’onglet « Dépenses ».';

  @override
  String get navTravel => 'Vols et trajets';

  @override
  String get trvFlights => 'Vols';

  @override
  String get trvGround => 'Trains et bus';

  @override
  String get trvFrom => 'De';

  @override
  String get trvTo => 'À';

  @override
  String get trvSwap => 'Inverser';

  @override
  String get trvDepart => 'Aller';

  @override
  String get trvReturn => 'Retour';

  @override
  String get trvAddReturn => 'Ajouter un retour';

  @override
  String get trvNoReturn => 'Sans retour';

  @override
  String trvPeople(int n) {
    return 'Voyageurs : $n';
  }

  @override
  String get trvLess => 'Moins de voyageurs';

  @override
  String get trvMore => 'Plus de voyageurs';

  @override
  String get trvDirect => 'Vols directs';

  @override
  String get trvSearch => 'Rechercher';

  @override
  String get trvPickFirst => 'Choisis le départ et l’arrivée.';

  @override
  String get trvPlaceHint => 'Ville ou aéroport';

  @override
  String get trvTypeMore => 'Tape au moins 2 lettres.';

  @override
  String get trvNoPlaces => 'Aucun résultat.';

  @override
  String get trvPricesNote =>
      'Ce sont les tarifs les moins chers trouvés par des voyageurs ces derniers jours. Tu verras le prix actuel et les places disponibles à l’étape suivante.';

  @override
  String get trvCheck => 'Voir';

  @override
  String get trvNonStop => 'direct';

  @override
  String trvStops(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n escales',
      one: '1 escale',
    );
    return '$_temp0';
  }

  @override
  String trvDuration(int h, int m) {
    return '$h h $m min';
  }

  @override
  String get trvNoOffers =>
      'Pas encore de tarifs pour ce trajet et ces dates. Regarde sur Aviasales.';

  @override
  String get trvNotConfigured =>
      'Les prix des vols arrivent bientôt dans l’appli. En attendant, cherche sur Aviasales.';

  @override
  String get trvError => 'Impossible de charger les tarifs. Réessaie.';

  @override
  String get trvOpenAviasales => 'Tous les vols sur Aviasales';

  @override
  String get trvPartnerNote =>
      'Tu achètes les billets auprès du vendeur. Si tu passes par notre lien, l’appli peut toucher une commission, sans surcoût pour toi.';

  @override
  String get trvGroundText =>
      'Consulte les horaires de trains et bus dans Google Maps et achète tes billets en Europe sur Omio.';

  @override
  String get trvCity => 'Ville';

  @override
  String get trvMaps => 'Horaires dans Google Maps';

  @override
  String get trvOmio => 'Billets sur Omio';

  @override
  String get trvPickCities => 'Indique le départ et l’arrivée.';

  @override
  String get navWeather => 'Météo';

  @override
  String get wxIntro =>
      'Prévisions pour les lieux où tu seras. Ajoute une ville et tes dates.';

  @override
  String get wxAdd => 'Ajouter un lieu';

  @override
  String get wxDatesHelp => 'Quand y seras-tu ?';

  @override
  String get wxNoDates => 'sans dates';

  @override
  String wxForecastFrom(String date) {
    return 'La prévision apparaîtra vers le $date.';
  }

  @override
  String wxClimate(String month, int tmax, int tmin, int rain) {
    return '$month en moyenne : $tmax° / $tmin°, pluie $rain mm';
  }

  @override
  String get wxTripOver => 'Ce séjour est terminé.';

  @override
  String get wxRemove => 'Supprimer';

  @override
  String get wxChangeDates => 'Modifier les dates';

  @override
  String get wxOptions => 'Options';

  @override
  String get wxError => 'Impossible de charger la météo. Réessaie.';

  @override
  String get wxEmpty =>
      'Aucun lieu pour l’instant. Ajoute une ville où tu vas.';

  @override
  String get wxSources =>
      'Prévisions : MET Norway. Moyennes : NASA POWER. Licence CC BY 4.0.';

  @override
  String get wxLimit => 'Tu as déjà 30 lieux. Supprimes-en un pour en ajouter.';

  @override
  String get wxNoCoords =>
      'Nous n’avons pas les coordonnées de ce lieu. Choisis-en un autre.';

  @override
  String get wxToday => 'aujourd’hui';

  @override
  String get wxSkyClear => 'ensoleillé';

  @override
  String get wxSkyPartly => 'partiellement nuageux';

  @override
  String get wxSkyCloudy => 'nuageux';

  @override
  String get wxSkyRain => 'pluie';

  @override
  String get wxSkySleet => 'neige fondue';

  @override
  String get wxSkySnow => 'neige';

  @override
  String get wxSkyFog => 'brouillard';

  @override
  String get wxSkyStorm => 'orage';

  @override
  String get bestTitle => 'Quand partir ?';

  @override
  String get navBestTime => 'Quand partir';

  @override
  String get bestIntro =>
      'Choisis un lieu et on te suggère les meilleurs mois : météo, affluence, prix et choses à faire.';

  @override
  String get bestPick => 'Choisir un lieu';

  @override
  String get bestChange => 'Changer de lieu';

  @override
  String get bestPrefWarm => 'J’aime la chaleur';

  @override
  String get bestPrefCrowds => 'Sans la foule';

  @override
  String get bestPrefBudget => 'Moins cher';

  @override
  String bestTop(String months) {
    return 'Le mieux : $months';
  }

  @override
  String bestWeather(int tmax, int tmin, int rain) {
    return '$tmax° / $tmin°, pluie $rain mm';
  }

  @override
  String get bestCrowds1 => 'peu de touristes';

  @override
  String get bestCrowds2 => 'affluence moyenne';

  @override
  String get bestCrowds3 => 'beaucoup de monde';

  @override
  String get bestPrices1 => 'prix bas';

  @override
  String get bestPrices2 => 'prix moyens';

  @override
  String get bestPrices3 => 'prix élevés';

  @override
  String get bestAttr1 => 'calme';

  @override
  String get bestAttr2 => 'quelques événements';

  @override
  String get bestAttr3 => 'plein d’animations';

  @override
  String get bestNoAi =>
      'Les notes d’affluence, de prix et d’animations sont indisponibles pour l’instant : on n’utilise que la météo.';

  @override
  String get bestLimit =>
      'Tu as déjà vérifié beaucoup de nouveaux lieux aujourd’hui. Affluence et prix reviennent demain ; pour l’instant, seulement la météo.';

  @override
  String get bestSources =>
      'Météo : moyennes sur plusieurs années (NASA POWER, CC BY 4.0). Affluence, prix et animations sont des estimations de l’IA : vérifie avant de réserver.';
}
