// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class LEs extends L {
  LEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Podróżniczy';

  @override
  String get navPlan => 'Plan';

  @override
  String get navMap => 'Mapa';

  @override
  String get navExpenses => 'Gastos';

  @override
  String get navProfile => 'Perfil';

  @override
  String get loginWithCode => 'Código por email';

  @override
  String get loginWithPassword => 'Contraseña';

  @override
  String get loginIntroCode =>
      'Entra con tu email. Te enviaremos un código de un solo uso, sin contraseña.';

  @override
  String get loginIntroPassword =>
      'Entra con tu email y contraseña, o crea una cuenta nueva.';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Contraseña';

  @override
  String get newPasswordLabel => 'Nueva contraseña';

  @override
  String get codeLabel => 'Código del email';

  @override
  String get sendCode => 'Enviar código';

  @override
  String get signIn => 'Entrar';

  @override
  String get createAccount => 'Crear cuenta';

  @override
  String get forgotPassword => 'He olvidado la contraseña';

  @override
  String get changeEmail => 'Cambiar email';

  @override
  String get back => 'Atrás';

  @override
  String codeSentTo(String email) {
    return 'Hemos enviado un código a $email. Escríbelo abajo. Revisa también la carpeta de spam.';
  }

  @override
  String confirmSignupTo(String email) {
    return 'Casi listo. Escribe el código que enviamos a $email para confirmar tu dirección.';
  }

  @override
  String resetSentTo(String email) {
    return 'Hemos enviado un código a $email. Escríbelo y elige una contraseña nueva.';
  }

  @override
  String get setNewPassword => 'Guardar nueva contraseña';

  @override
  String get pleaseWait => 'Un momento…';

  @override
  String get errEmail => 'Escribe un email válido.';

  @override
  String get errCodeFormat => 'Escribe el código del email (solo números).';

  @override
  String get errPasswordShort =>
      'La contraseña debe tener al menos 8 caracteres.';

  @override
  String get errSend =>
      'No se pudo enviar el email. Revisa tu conexión e inténtalo de nuevo. Puedes pedir un código nuevo cada minuto.';

  @override
  String get errTooManyEmails =>
      'Hemos enviado demasiados emails. Inténtalo dentro de una hora.';

  @override
  String get errCode =>
      'El código es incorrecto o ha caducado. Pide uno nuevo.';

  @override
  String get errWrongPassword => 'Email o contraseña incorrectos.';

  @override
  String get errEmailNotConfirmed =>
      'Esta dirección aún no está confirmada. Entra con un código por email.';

  @override
  String get errAccountExists =>
      'Ya existe una cuenta con este email. Entra o usa «He olvidado la contraseña».';

  @override
  String get errWeakPassword =>
      'Esta contraseña es demasiado débil. Usa una más larga con números o símbolos.';

  @override
  String get errGeneric => 'Algo ha fallado. Inténtalo de nuevo.';

  @override
  String get onbLanguageTitle => 'Elige tu idioma';

  @override
  String get onbLanguageText => 'Puedes cambiarlo después en tu perfil.';

  @override
  String get onbProfileTitle => '¿Cómo quieres que te vean tus amigos?';

  @override
  String get onbProfileText =>
      'Tu apodo y tu foto los ven las personas con las que compartes viajes y gastos.';

  @override
  String get nicknameLabel => 'Apodo';

  @override
  String get errNickname => 'El apodo debe tener entre 1 y 40 caracteres.';

  @override
  String get addPhoto => 'Añadir foto';

  @override
  String get changePhoto => 'Cambiar foto';

  @override
  String get errPhoto =>
      'No se pudo subir la foto. Elige un JPG o PNG de hasta 2 MB.';

  @override
  String get next => 'Siguiente';

  @override
  String get start => '¡Vamos!';

  @override
  String get save => 'Guardar';

  @override
  String get saving => 'Guardando…';

  @override
  String get cancel => 'Cancelar';

  @override
  String get accountSection => 'Cuenta';

  @override
  String get languageLabel => 'Idioma de la app';

  @override
  String get setPassword => 'Crear contraseña';

  @override
  String get setPasswordText =>
      'Con una contraseña puedes entrar con email y contraseña, sin esperar un código.';

  @override
  String get passwordSaved => 'Contraseña guardada.';

  @override
  String get accountSaved => 'Guardado.';

  @override
  String get errSave => 'No se pudo guardar. Inténtalo de nuevo.';

  @override
  String get errLoad => 'No se pudieron cargar tus datos.';

  @override
  String get retry => 'Reintentar';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get plNewPlan => 'Nuevo plan';

  @override
  String get plIntro =>
      'El planificador usa los intereses, el ritmo y el presupuesto de tu perfil.';

  @override
  String get plDestination => '¿Adónde vas?';

  @override
  String get plDestinationHint => 'p. ej. Lisboa';

  @override
  String get plDays => 'Número de días';

  @override
  String get plFewerDays => 'Menos días';

  @override
  String get plMoreDays => 'Más días';

  @override
  String get plNotes => '¿Algo más? (opcional)';

  @override
  String get plNotesHint => 'p. ej. viajo con un niño, sin museos';

  @override
  String get plCreate => 'Crear plan';

  @override
  String get plBackToPlan => 'Volver al plan';

  @override
  String plVersion(int version) {
    return 'Plan · versión $version';
  }

  @override
  String plTitle(String title, String days) {
    return '$title, $days';
  }

  @override
  String plCostPerPerson(String amount) {
    return 'aprox. $amount / persona';
  }

  @override
  String plDay(int n) {
    return 'Día $n';
  }

  @override
  String get plTips => 'Consejos de viaje';

  @override
  String get plCheckHours => 'Comprueba horarios y precios antes de ir.';

  @override
  String get plFeedbackHint => '¿Qué quieres cambiar del plan?';

  @override
  String get plRefine => 'Actualizar plan';

  @override
  String plFunFact(String fact) {
    return 'Curiosidad: $fact';
  }

  @override
  String get plWorking => 'Creando tu plan…';

  @override
  String get plWorkingHint => 'Suele tardar unos segundos.';

  @override
  String plDaysCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String plOpen(String hours) {
    return 'Abierto $hours';
  }

  @override
  String get hiddenGem => 'joya escondida';

  @override
  String get plErrDailyLimit =>
      'Has usado el límite de planes de hoy. Vuelve a intentarlo mañana.';

  @override
  String get plErrNotConfigured =>
      'El planificador con IA aún no está activado en el servidor.';

  @override
  String get plErrBusy =>
      'El planificador está ocupado. Inténtalo en un momento.';

  @override
  String get plErrRefused =>
      'No se pudo crear ese plan. Prueba a cambiar tu petición.';

  @override
  String get plErrUnauthorized => 'Vuelve a iniciar sesión.';

  @override
  String get plErrBadRequest => 'Revisa el destino y el número de días (1–14).';

  @override
  String get plErrOffline => 'Sin conexión a internet.';

  @override
  String get mapMyMap => 'Mi mapa';

  @override
  String get mapLoadError => 'No se pudo cargar el mapa.';

  @override
  String get mapHint =>
      'Arrastra para girar el mundo, pellizca para hacer zoom. Toca un país para marcarlo.';

  @override
  String mapWorldShare(int un, int total) {
    return 'del mundo · $un de $total países';
  }

  @override
  String get mapVisited => 'Visitado';

  @override
  String get mapPlanned => 'Planeado';

  @override
  String get mapNotYet => 'Todavía no';

  @override
  String get mapFind => 'Buscar un país';

  @override
  String mapPlannedCount(int n) {
    return 'Planeados ($n)';
  }

  @override
  String mapVisitedCount(int n) {
    return 'Visitados ($n)';
  }

  @override
  String mapVisitedTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n países visitados',
      one: '1 país visitado',
      zero: 'Marca dónde has estado',
    );
    return '$_temp0';
  }

  @override
  String get mapBeenHere => 'He estado aquí';

  @override
  String get mapRemove => 'Quitar del mapa';

  @override
  String get mapSearch => 'Buscar países';

  @override
  String get mapVisitedShort => 'visitado';

  @override
  String get mapPlannedShort => 'planeado';

  @override
  String get you => 'Tú';

  @override
  String get dialogCancel => 'Cancelar';

  @override
  String get exTitle => 'Gastos';

  @override
  String get exIntro => 'Viajes compartidos y quién debe cuánto a quién.';

  @override
  String get exNoTrips => 'Aún no tienes viajes para repartir.';

  @override
  String get exNewTrip => 'Nuevo viaje';

  @override
  String get exLoadTripsError => 'No se pudieron cargar tus viajes.';

  @override
  String get exSaveTripError => 'No se pudo guardar el viaje.';

  @override
  String get exTripName => 'Nombre';

  @override
  String get exTripNameHint => 'p. ej. Lisboa, mayo';

  @override
  String get exWhoGoes => '¿Quién viene contigo?';

  @override
  String get exWhoGoesHint => 'Nombres separados por comas, p. ej. Ola, Kuba';

  @override
  String get exCreateTrip => 'Crear viaje';

  @override
  String get exNewExpense => 'Nuevo gasto';

  @override
  String get exSaveExpenseError => 'No se pudo guardar el gasto.';

  @override
  String get exWhat => '¿En qué?';

  @override
  String get exWhatHint => 'p. ej. Cena';

  @override
  String get exAmount => 'Importe';

  @override
  String get exWhoPaid => '¿Quién pagó?';

  @override
  String get exEqual => 'A partes iguales';

  @override
  String get exParts => 'Por importes';

  @override
  String get exAllSplit => 'Todo repartido';

  @override
  String exLeftToSplit(String amount) {
    return 'Falta repartir: $amount';
  }

  @override
  String exTooMuch(String amount) {
    return 'Sobran $amount';
  }

  @override
  String get exSaveExpense => 'Guardar gasto';

  @override
  String get catFood => 'Comida';

  @override
  String get catLodging => 'Alojamiento';

  @override
  String get catTransport => 'Transporte';

  @override
  String get catTickets => 'Entradas';

  @override
  String get catShopping => 'Compras';

  @override
  String get catOther => 'Otros';

  @override
  String get trMarkPaid => '¿Marcar como pagado?';

  @override
  String get trPaid => 'Pagado';

  @override
  String get trAddPerson => 'Añadir persona';

  @override
  String get trName => 'Nombre';

  @override
  String get trAdd => 'Añadir';

  @override
  String get trAddPersonError => 'No se pudo añadir a la persona.';

  @override
  String get trDeleteError => 'No se pudo borrar el gasto.';

  @override
  String get trAddExpense => 'Añadir gasto';

  @override
  String get trLoadError => 'No se pudo cargar. Reintentar';

  @override
  String trSummary(int n, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n personas',
      one: '1 persona',
    );
    return '$_temp0 · total $total';
  }

  @override
  String get trToPay => 'Por saldar';

  @override
  String get trExpenses => 'Gastos';

  @override
  String get trNoExpenses =>
      'Aún no hay gastos. Añade el primero con el botón de abajo.';

  @override
  String trDeleteQ(String title) {
    return '¿Borrar «$title»?';
  }

  @override
  String get trDelete => 'Borrar';

  @override
  String trPaidBy(String name, String split) {
    return 'Pagó $name · $split';
  }

  @override
  String get trEqualShort => 'a partes iguales';

  @override
  String get trPartsShort => 'por importes';

  @override
  String get trYouGet => 'Te devuelven en total';

  @override
  String get trYouOwe => 'Debes en total';

  @override
  String get trBalance => 'Tu saldo';

  @override
  String get trSettled => 'Todo saldado';

  @override
  String get prTitleSmall => 'Perfil de viajero';

  @override
  String get prTitle => '¿Cómo te gusta viajar?';

  @override
  String get prInterests => 'Intereses';

  @override
  String get prStyle => 'Estilo';

  @override
  String prTempo(String label) {
    return 'Ritmo: $label';
  }

  @override
  String prBudget(int amount) {
    return 'Presupuesto diario: $amount zł';
  }

  @override
  String get prAgeUnknown => 'Edad: sin indicar';

  @override
  String prAge(int age) {
    return 'Edad: $age';
  }

  @override
  String get prSave => 'Guardar preferencias';

  @override
  String get prSaved => 'Preferencias guardadas';

  @override
  String get prLoadError => 'No se pudo cargar tu perfil.';

  @override
  String get tempo1 => 'muy tranquilo';

  @override
  String get tempo2 => 'tranquilo';

  @override
  String get tempo3 => 'equilibrado';

  @override
  String get tempo4 => 'intenso';

  @override
  String get tempo5 => 'maratón';

  @override
  String get intFood => 'Comida';

  @override
  String get intViews => 'Vistas';

  @override
  String get intHistory => 'Historia';

  @override
  String get intMuseums => 'Museos';

  @override
  String get intNature => 'Naturaleza';

  @override
  String get intNightlife => 'Vida nocturna';

  @override
  String get intBeaches => 'Playas';

  @override
  String get intStreetArt => 'Arte urbano';

  @override
  String get styleBackpacker => 'Mochilero';

  @override
  String get styleComfort => 'Confort';

  @override
  String get styleLuxury => 'Lujo';

  @override
  String get invEmailOptional => 'Email (opcional)';

  @override
  String get invEmailHelp =>
      'Añade un email si esta persona debe ver el viaje en la app.';

  @override
  String invSent(String email) {
    return 'La invitación para $email está pendiente. Pídele que entre en Podróżniczy con este email.';
  }

  @override
  String get invAlready => 'Este email ya está invitado a este viaje.';

  @override
  String get invPending => 'invitación pendiente';

  @override
  String invCardFrom(String who, String trip) {
    return '$who te ha invitado a «$trip»';
  }

  @override
  String invCard(String trip) {
    return 'Invitación a «$trip»';
  }

  @override
  String invCardNick(String nick) {
    return 'Tu apodo en este viaje: $nick';
  }

  @override
  String get invJoin => 'Unirme';

  @override
  String get invDecline => 'Rechazar';

  @override
  String get membersTitle => 'Personas';

  @override
  String get exCurrency => 'Moneda';

  @override
  String get exTripCurrency => 'Moneda del viaje';

  @override
  String get exTripCurrencyHint => 'Los saldos se calculan en esta moneda.';

  @override
  String get exRateLoading => 'Obteniendo el tipo de cambio…';

  @override
  String exRateSource(String date) {
    return 'Tipo del BCE del $date. Puedes cambiarlo, p. ej. por el de tu tarjeta.';
  }

  @override
  String get exRateError =>
      'No se pudo obtener el tipo de cambio. Escríbelo tú.';

  @override
  String exConverted(String amount) {
    return 'En la moneda del viaje: $amount';
  }

  @override
  String get exEditExpense => 'Editar gasto';

  @override
  String get exSaveChanges => 'Guardar cambios';

  @override
  String get budTitle => 'Presupuesto';

  @override
  String get budSet => 'Fijar presupuesto del viaje';

  @override
  String budSpent(String spent, String budget) {
    return 'Gastado $spent de $budget';
  }

  @override
  String budLeft(String amount) {
    return 'Quedan $amount';
  }

  @override
  String budOver(String amount) {
    return '$amount por encima del presupuesto';
  }

  @override
  String get budHint => 'Para todo el viaje, en la moneda del viaje.';

  @override
  String get budRemove => 'Quitar presupuesto';

  @override
  String get budSave => 'Guardar';

  @override
  String get budError => 'No se pudo guardar el presupuesto.';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get exportData => 'Descargar mis datos';

  @override
  String get exportCopied =>
      'Tus datos (un archivo JSON) están en el portapapeles. Pégalos en una nota o un email.';

  @override
  String get exportError => 'No se pudieron obtener tus datos.';

  @override
  String get deleteAccount => 'Eliminar cuenta';

  @override
  String get deleteTitle => '¿Eliminar tu cuenta para siempre?';

  @override
  String get deleteBody =>
      'Eliminaremos tu perfil, tu foto, el mapa de países visitados, tus planes de viaje y los viajes sin otros titulares de cuenta. Los viajes compartidos se quedan con tus compañeros, y tus gastos siguen ahí con tu apodo para que los saldos cuadren. No se puede deshacer.';

  @override
  String get deleteWord => 'ELIMINAR';

  @override
  String deleteTypeHint(String word) {
    return 'Escribe $word para confirmar';
  }

  @override
  String get deleteConfirm => 'Eliminar para siempre';

  @override
  String get deleteError =>
      'No se pudo eliminar la cuenta. Inténtalo de nuevo.';

  @override
  String get deleteDone => 'Tu cuenta se ha eliminado.';

  @override
  String invMailed(String email) {
    return 'Hemos enviado una invitación a $email.';
  }

  @override
  String get invTooSoon =>
      'Esta persona acaba de recibir una invitación. Inténtalo en unos minutos.';

  @override
  String get invShareTitle => 'Envía la invitación tú';

  @override
  String invShareBody(String email) {
    return 'No pudimos enviar el email automáticamente. Copia la invitación y envíala a $email, p. ej. por mensaje.';
  }

  @override
  String invShareText(String trip, String nick, String email, String url) {
    return '¡Únete a mi viaje «$trip» en Podróżniczy! Tu apodo: $nick. Entra con $email aquí: $url y únete con un toque.';
  }

  @override
  String get invCopy => 'Copiar invitación';

  @override
  String get invCopied => 'Invitación copiada.';

  @override
  String get invResend => 'Reenviar el email';

  @override
  String invOptionsTitle(String nick) {
    return 'Invitación para $nick';
  }

  @override
  String get close => 'Cerrar';

  @override
  String get exScanReceipt => 'Escanear ticket';

  @override
  String get exScanCamera => 'Hacer foto';

  @override
  String get exScanGallery => 'Elegir de la galería';

  @override
  String get exScanning => 'Leyendo el ticket…';

  @override
  String get exScanCheck => 'Revisa los datos antes de guardar.';

  @override
  String get exScanNotReceipt =>
      'No se ve ningún ticket en la foto. Prueba con una más nítida.';

  @override
  String get exScanLimit =>
      'Has alcanzado el límite de escaneos de hoy. Introduce el gasto a mano.';

  @override
  String get exScanError =>
      'No se pudo leer el ticket. Introduce los datos a mano.';

  @override
  String exScanCurrency(String currency) {
    return 'La moneda del ticket ($currency) no es compatible. Introduce el importe a mano.';
  }

  @override
  String get loginOr => 'o';

  @override
  String get continueApple => 'Continuar con Apple';

  @override
  String get continueGoogle => 'Continuar con Google';

  @override
  String get errSocial =>
      'No se pudo abrir el inicio de sesión. Inténtalo de nuevo.';

  @override
  String get mapGlobe => 'Globo';

  @override
  String get mapFlat => 'Mapa';

  @override
  String get mapScratch => 'Mapa rascable';

  @override
  String get mapZoomIn => 'Acercar';

  @override
  String get mapZoomOut => 'Alejar';

  @override
  String get locTitle => 'Dónde estamos';

  @override
  String get locOpen => 'Ver dónde estamos';

  @override
  String get locNobody => 'Nadie comparte todavía su ubicación en este viaje.';

  @override
  String get locShareCta => 'Compartir mi ubicación';

  @override
  String get locConsentTitle => '¿Compartir tu ubicación?';

  @override
  String locConsentBody(String trip) {
    return 'Quienes van al viaje «$trip» verán tu última posición mientras tengas la app abierta. No guardamos el historial de tus rutas. Puedes pausar, ocultarte o dejar de compartir cuando quieras.';
  }

  @override
  String get locWhoSees => 'Quién la verá';

  @override
  String get locWhoSeesMine => 'Quién ve mi ubicación';

  @override
  String get locNoOneElse =>
      'Nadie por ahora: no hay otras personas con cuenta en este viaje.';

  @override
  String get locHowLong => 'Durante cuánto tiempo';

  @override
  String get locFor1Day => '1 día';

  @override
  String get locFor3Days => '3 días';

  @override
  String get locForWeek => 'Una semana';

  @override
  String get locFor2Weeks => '2 semanas';

  @override
  String get locShareConfirm => 'Compartir';

  @override
  String locSharingUntil(String date) {
    return 'Compartes hasta el $date';
  }

  @override
  String locPausedUntil(String time) {
    return 'En pausa hasta las $time';
  }

  @override
  String get locGhostOn => 'Modo fantasma: los demás solo ven «oculta».';

  @override
  String get locPause1h => 'Pausa 1 h';

  @override
  String get locPauseTomorrow => 'Pausa hasta mañana';

  @override
  String get locResume => 'Reanudar';

  @override
  String get locGhost => 'Modo fantasma';

  @override
  String get locStop => 'Dejar de compartir';

  @override
  String get locStopped =>
      'Has dejado de compartir. Tu posición se ha borrado.';

  @override
  String get locStatusHidden => 'oculta';

  @override
  String get locStatusPaused => 'en pausa';

  @override
  String get locStatusWaiting => 'esperando la posición';

  @override
  String get locStatusOff => 'no comparte';

  @override
  String get locJustNow => 'hace un momento';

  @override
  String locMinAgo(int n) {
    return 'hace $n min';
  }

  @override
  String locHoursAgo(int n) {
    return 'hace $n h';
  }

  @override
  String locAway(String distance) {
    return 'a $distance de ti';
  }

  @override
  String get locPermDenied =>
      'Tu teléfono no deja que la app use la ubicación. Permítelo en los ajustes e inténtalo de nuevo.';

  @override
  String get locServiceOff =>
      'La ubicación del teléfono está desactivada. Actívala e inténtalo de nuevo.';

  @override
  String get locOpenSettings => 'Abrir ajustes';

  @override
  String get locError =>
      'No se pudo cambiar el uso compartido. Inténtalo de nuevo.';

  @override
  String get locOnlyOpen =>
      'Tu posición solo se envía mientras la app está abierta.';

  @override
  String get navFacts => 'Curiosidades';

  @override
  String get factsTitle => '¿Sabías que…?';

  @override
  String get factsSubtitle =>
      'Curiosidades de los países que visitas y planeas.';

  @override
  String get factsPickCountry => 'Elige un país';

  @override
  String get factsSearch => 'Buscar país';

  @override
  String get factsShuffle => 'País al azar';

  @override
  String get factsOfTheDay => 'Curiosidad del día';

  @override
  String get factsMore => 'Más curiosidades';

  @override
  String get factsLoadError =>
      'No se pudieron cargar las curiosidades. Inténtalo de nuevo.';

  @override
  String get factsDailyLimit =>
      'Has llegado al límite de países nuevos de hoy. Vuelve mañana.';

  @override
  String get factsNotAvailable => 'Todavía no hay curiosidades de este país.';

  @override
  String get factsBusy =>
      'Hay demasiadas solicitudes ahora. Inténtalo en un momento.';

  @override
  String get factsAiNote =>
      'Las curiosidades las escribe un modelo de IA a partir de fuentes conocidas, así que pueden tener errores.';

  @override
  String get menuOpen => 'Abrir menú';

  @override
  String get menuOnBar => 'En la barra inferior';

  @override
  String get menuMore => 'Más';

  @override
  String get menuSettings => 'Ajustes';

  @override
  String get menuChangeBar => 'Cambiar barra';

  @override
  String get barTitle => 'Barra inferior';

  @override
  String get barText =>
      'Elige de 2 a 5 pestañas para tener siempre a mano. Cambia el orden arrastrando el asa. El resto estará en el menú lateral.';

  @override
  String barCount(int n, int max) {
    return 'En la barra ($n de $max)';
  }

  @override
  String get barSettingsNote =>
      '«Ajustes» está siempre en el menú lateral para que no lo pierdas.';

  @override
  String get barReset => 'Restaurar predeterminados';

  @override
  String get barMin => 'Deja al menos 2 pestañas en la barra.';

  @override
  String get barMax => 'En la barra caben como máximo 5 pestañas.';

  @override
  String get barDrag => 'Arrastra para reordenar';

  @override
  String get locPickTrip =>
      'Elige un viaje para ver dónde están tus compañeros.';

  @override
  String get locNoTrips =>
      'Aún no tienes viajes. Añade uno en la pestaña «Gastos».';

  @override
  String get navTravel => 'Vuelos y transporte';

  @override
  String get trvFlights => 'Vuelos';

  @override
  String get trvGround => 'Trenes y buses';

  @override
  String get trvFrom => 'Desde';

  @override
  String get trvTo => 'A';

  @override
  String get trvSwap => 'Invertir dirección';

  @override
  String get trvDepart => 'Ida';

  @override
  String get trvReturn => 'Vuelta';

  @override
  String get trvAddReturn => 'Añadir vuelta';

  @override
  String get trvNoReturn => 'Sin vuelta';

  @override
  String trvPeople(int n) {
    return 'Viajeros: $n';
  }

  @override
  String get trvLess => 'Menos viajeros';

  @override
  String get trvMore => 'Más viajeros';

  @override
  String get trvDirect => 'Solo directos';

  @override
  String get trvSearch => 'Buscar';

  @override
  String get trvPickFirst => 'Elige origen y destino.';

  @override
  String get trvPlaceHint => 'Ciudad o aeropuerto';

  @override
  String get trvTypeMore => 'Escribe al menos 2 letras.';

  @override
  String get trvNoPlaces => 'No se encontró nada.';

  @override
  String get trvPricesNote =>
      'Son las tarifas más baratas que encontraron otros viajeros en los últimos días. Verás el precio actual y la disponibilidad en la página siguiente.';

  @override
  String get trvCheck => 'Ver';

  @override
  String get trvNonStop => 'directo';

  @override
  String trvStops(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n escalas',
      one: '1 escala',
    );
    return '$_temp0';
  }

  @override
  String trvDuration(int h, int m) {
    return '$h h $m min';
  }

  @override
  String get trvNoOffers =>
      'Aún no tenemos tarifas para esta ruta y fechas. Consúltalas en Aviasales.';

  @override
  String get trvNotConfigured =>
      'Los precios de vuelos llegarán pronto a la app. Por ahora, busca en Aviasales.';

  @override
  String get trvError =>
      'No se pudieron cargar las tarifas. Inténtalo de nuevo.';

  @override
  String get trvOpenAviasales => 'Todos los vuelos en Aviasales';

  @override
  String get trvPartnerNote =>
      'Compras los billetes al vendedor. Si compras con nuestro enlace, la app puede recibir una comisión sin coste extra para ti.';

  @override
  String get trvGroundText =>
      'Consulta horarios de trenes y buses en Google Maps y compra billetes en Europa en Omio.';

  @override
  String get trvCity => 'Ciudad';

  @override
  String get trvMaps => 'Horarios en Google Maps';

  @override
  String get trvOmio => 'Billetes en Omio';

  @override
  String get trvPickCities => 'Escribe origen y destino.';

  @override
  String get navWeather => 'Tiempo';

  @override
  String get wxIntro =>
      'Previsión para los lugares donde estarás. Añade la ciudad y tus fechas.';

  @override
  String get wxAdd => 'Añadir lugar';

  @override
  String get wxDatesHelp => '¿Cuándo estarás allí?';

  @override
  String get wxNoDates => 'sin fechas';

  @override
  String wxForecastFrom(String date) {
    return 'La previsión aparecerá hacia el $date.';
  }

  @override
  String wxClimate(String month, int tmax, int tmin, int rain) {
    return '$month de media: $tmax° / $tmin°, lluvia $rain mm';
  }

  @override
  String get wxTripOver => 'Esta estancia ya pasó.';

  @override
  String get wxRemove => 'Eliminar';

  @override
  String get wxChangeDates => 'Cambiar fechas';

  @override
  String get wxOptions => 'Opciones';

  @override
  String get wxError => 'No se pudo cargar el tiempo. Inténtalo de nuevo.';

  @override
  String get wxEmpty => 'Aún no hay lugares. Añade una ciudad a la que viajas.';

  @override
  String get wxSources =>
      'Previsión: MET Norway. Medias: NASA POWER. Licencia CC BY 4.0.';

  @override
  String get wxLimit => 'Ya tienes 30 lugares. Elimina uno para añadir otro.';

  @override
  String get wxNoCoords => 'No tenemos coordenadas de este lugar. Elige otro.';

  @override
  String get wxToday => 'hoy';

  @override
  String get wxSkyClear => 'soleado';

  @override
  String get wxSkyPartly => 'parcialmente nublado';

  @override
  String get wxSkyCloudy => 'nublado';

  @override
  String get wxSkyRain => 'lluvia';

  @override
  String get wxSkySleet => 'aguanieve';

  @override
  String get wxSkySnow => 'nieve';

  @override
  String get wxSkyFog => 'niebla';

  @override
  String get wxSkyStorm => 'tormenta';

  @override
  String get bestTitle => '¿Cuándo es mejor ir?';

  @override
  String get navBestTime => 'Cuándo ir';

  @override
  String get bestIntro =>
      'Elige un lugar y te sugerimos los mejores meses: tiempo, gente, precios y qué hacer.';

  @override
  String get bestPick => 'Elegir lugar';

  @override
  String get bestChange => 'Cambiar lugar';

  @override
  String get bestPrefWarm => 'Me gusta el calor';

  @override
  String get bestPrefCrowds => 'Sin multitudes';

  @override
  String get bestPrefBudget => 'Más barato';

  @override
  String bestTop(String months) {
    return 'Mejor: $months';
  }

  @override
  String bestWeather(int tmax, int tmin, int rain) {
    return '$tmax° / $tmin°, lluvia $rain mm';
  }

  @override
  String get bestCrowds1 => 'pocos turistas';

  @override
  String get bestCrowds2 => 'bastantes turistas';

  @override
  String get bestCrowds3 => 'mucha gente';

  @override
  String get bestPrices1 => 'precios bajos';

  @override
  String get bestPrices2 => 'precios medios';

  @override
  String get bestPrices3 => 'precios altos';

  @override
  String get bestAttr1 => 'tranquilo';

  @override
  String get bestAttr2 => 'algo de ambiente';

  @override
  String get bestAttr3 => 'mucho ambiente';

  @override
  String get bestNoAi =>
      'Las valoraciones de gente, precios y ambiente no están disponibles ahora; solo usamos el tiempo.';

  @override
  String get bestLimit =>
      'Hoy ya has consultado muchos lugares nuevos. Gente y precios vuelven mañana; ahora solo usamos el tiempo.';

  @override
  String get bestSources =>
      'Tiempo: medias de muchos años (NASA POWER, CC BY 4.0). Gente, precios y ambiente son estimaciones de IA: compruébalo antes de reservar.';
}
