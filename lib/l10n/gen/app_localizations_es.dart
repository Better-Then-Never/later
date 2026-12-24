// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get achievementAnimator => 'Animador';

  @override
  String achievementAnimatorGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Haz $count cápsulas animadas',
      one: 'Haz 1 cápsula animada',
    );
    return '$_temp0';
  }

  @override
  String get achievementChatterbox => 'Charlatán';

  @override
  String achievementChatterboxGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Escribe $count comentarios',
      one: 'Escribe 1 comentario',
    );
    return '$_temp0';
  }

  @override
  String get achievementCollector => 'Coleccionista';

  @override
  String achievementCollectorGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Crea $count cápsulas',
      one: 'Crea 1 cápsula',
    );
    return '$_temp0';
  }

  @override
  String get achievementCrowdPleaser => 'Favorito del público';

  @override
  String achievementCrowdPleaserGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Recibe $count reacciones',
      one: 'Recibe 1 reacción',
    );
    return '$_temp0';
  }

  @override
  String get achievementCurious => 'Curioso';

  @override
  String achievementCuriousGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Abre $count cápsulas de otras personas',
      one: 'Abre 1 cápsula de otra persona',
    );
    return '$_temp0';
  }

  @override
  String get achievementEarlyBird => 'Madrugador';

  @override
  String achievementEarlyBirdGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Crea $count cápsulas entre las 5 y las 8',
      one: 'Crea una cápsula entre las 5 y las 8',
    );
    return '$_temp0';
  }

  @override
  String get achievementExplorer => 'Explorador';

  @override
  String achievementExplorerGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deja cápsulas en $count lugares distintos',
      one: 'Deja una cápsula en 1 lugar',
    );
    return '$_temp0';
  }

  @override
  String get achievementFirstCapsule => 'Primera cápsula';

  @override
  String get achievementFirstCapsuleGoal => 'Crea tu primera cápsula';

  @override
  String get achievementFriendly => 'Sociable';

  @override
  String achievementFriendlyGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Haz $count amigos',
      one: 'Haz 1 amigo',
    );
    return '$_temp0';
  }

  @override
  String get achievementNightOwl => 'Ave nocturna';

  @override
  String achievementNightOwlGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Crea $count cápsulas entre la medianoche y las 5',
      one: 'Crea una cápsula entre la medianoche y las 5',
    );
    return '$_temp0';
  }

  @override
  String get achievementOpenBook => 'Libro abierto';

  @override
  String achievementOpenBookGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Comparte $count cápsulas públicas',
      one: 'Comparte 1 cápsula pública',
    );
    return '$_temp0';
  }

  @override
  String get achievementStreak => 'En racha';

  @override
  String achievementStreakGoal(int count) {
    return 'Mantén una racha de $count días';
  }

  @override
  String get achievementTraveler => 'Viajero';

  @override
  String achievementTravelerGoal(String km) {
    return 'Recorre $km km entre tus cápsulas';
  }

  @override
  String achievementsAllLevels(int count) {
    return 'Los $count niveles logrados';
  }

  @override
  String achievementsCount(int done, int total) {
    return '$done de $total';
  }

  @override
  String get achievementsDescription =>
      'Se desbloquean usando Later, nunca pagando';

  @override
  String get achievementsDone => 'Logrado';

  @override
  String get achievementsGroupCapsules => 'Cápsulas';

  @override
  String get achievementsGroupFriends => 'Amigos';

  @override
  String get achievementsGroupHabits => 'Hábitos';

  @override
  String get achievementsGroupPlaces => 'Lugares';

  @override
  String achievementsLevelPercent(int level, int percent) {
    return 'Nivel $level · $percent %';
  }

  @override
  String get achievementsNoneYet =>
      'El primero está a una cápsula de distancia.';

  @override
  String get achievementsNotStarted => 'Sin empezar';

  @override
  String achievementsPercent(int percent) {
    return '$percent %';
  }

  @override
  String achievementsProgressOf(String value, String goal, String left) {
    return '$value de $goal · faltan $left';
  }

  @override
  String get achievementsSeePassport => 'Ver tus países en el Pasaporte';

  @override
  String achievementsStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Racha de $count días',
      one: 'Racha de 1 día',
    );
    return '$_temp0';
  }

  @override
  String get achievementsStreakKeep => 'Crea una cápsula hoy para no perderla';

  @override
  String get achievementsStreakTodayDone => 'Hoy ya cuenta';

  @override
  String achievementsTier(int tier, int tiers) {
    return 'Nivel $tier de $tiers';
  }

  @override
  String get achievementsTitle => 'Logros';

  @override
  String get appName => 'Later';

  @override
  String get authBackToLogin => 'Volver a iniciar sesión';

  @override
  String get authContinueWithGoogle => 'Continuar con Google';

  @override
  String get authCreateAccount => 'Crear una cuenta';

  @override
  String get authEmailHint => 'Correo electrónico';

  @override
  String get authEnterEmail => 'Escribe tu correo.';

  @override
  String get authEnterPassword => 'Escribe tu contraseña.';

  @override
  String get authEntering => 'Preparando tu mapa…';

  @override
  String get authErrorEmailInUse =>
      'Este correo ya tiene una cuenta. Inicia sesión.';

  @override
  String get authErrorEmailTaken => 'Otra cuenta ya usa este correo.';

  @override
  String get authErrorInvalidCredential =>
      'El correo o la contraseña no son correctos. Inténtalo de nuevo o elige una contraseña nueva.';

  @override
  String get authErrorInvalidEmail => 'El correo electrónico no es válido.';

  @override
  String get authErrorMethodDisabled =>
      'Este método de inicio de sesión no está activado.';

  @override
  String get authErrorPickGoogleAccount =>
      'Elige la cuenta de Google con la que inicias sesión.';

  @override
  String get authErrorRecentLogin =>
      'Confirma que eres tú e inténtalo de nuevo.';

  @override
  String get authErrorTooManyRequests =>
      'Demasiados intentos. Inténtalo más tarde.';

  @override
  String get authErrorUserDisabled => 'Esta cuenta está desactivada.';

  @override
  String get authErrorWeakPassword => 'La contraseña es demasiado débil.';

  @override
  String get authErrorWrongPassword => 'Contraseña incorrecta.';

  @override
  String get authForgotPassword => '¿Olvidaste tu contraseña?';

  @override
  String get authGoToLogIn => 'Iniciar sesión';

  @override
  String get authGoToSignUp => 'Crear una cuenta';

  @override
  String get authGoogleFailed =>
      'No se pudo iniciar sesión con Google. Inténtalo de nuevo.';

  @override
  String get authHaveAccount => '¿Ya tienes una cuenta?';

  @override
  String get authHidePassword => 'Ocultar contraseña';

  @override
  String get authIntroLeaveCaption => 'Cracovia, 4 dic';

  @override
  String get authIntroLeaveText =>
      'Haz una foto, fíjala al lugar y elige quién puede abrirla.';

  @override
  String get authIntroLeaveTitle => 'Deja un momento\ndonde ocurrió';

  @override
  String get authIntroOpenCaption => 'Te espera aquí';

  @override
  String get authIntroOpenFriend => 'Bob está a 350 m';

  @override
  String get authIntroOpenText =>
      'Una cápsula puede esperar en su lugar, hasta una fecha o ambas. Tú decides.';

  @override
  String get authIntroOpenTitle => 'Tus amigos lo abren\nal llegar allí';

  @override
  String get authIntroPassportText =>
      'Deja cápsulas mientras viajas y mira cómo se llena tu Pasaporte.';

  @override
  String get authIntroPassportTitle =>
      'Cada ciudad es un\nsello en tu Pasaporte';

  @override
  String authLegalNotice(String terms, String privacy) {
    return 'Al continuar aceptas los $terms y la $privacy';
  }

  @override
  String get authLinkOpenFailed => 'No se pudo abrir la página.';

  @override
  String get authLogInButton => 'Iniciar sesión';

  @override
  String get authLoginSubtitle =>
      'Inicia sesión para ver tus cápsulas y las de tus amigos.';

  @override
  String get authLoginTitle => 'Hola de nuevo';

  @override
  String get authMailOpenFailed => 'No se pudo abrir tu app de correo.';

  @override
  String get authNoAccount => '¿Nuevo en Later?';

  @override
  String get authOpenMail => 'Abrir mi correo';

  @override
  String get authOr => 'o';

  @override
  String authPasswordHelp(int count) {
    return '$count caracteres o más. Unas cuantas palabras seguidas funcionan bien.';
  }

  @override
  String get authPasswordHint => 'Contraseña';

  @override
  String get authPasswordTooCommon =>
      'Esta contraseña es demasiado fácil de adivinar. Elige otra.';

  @override
  String authPasswordTooShort(int count) {
    return 'Usa $count caracteres o más.';
  }

  @override
  String get authPermissionCameraAllow => 'Permitir la cámara';

  @override
  String get authPermissionCameraText =>
      'Later usa la cámara para las fotos y los vídeos que dejas.';

  @override
  String get authPermissionCameraTitle => 'Las cápsulas empiezan\ncon una foto';

  @override
  String get authPermissionLocationAllow => 'Permitir la ubicación';

  @override
  String get authPermissionLocationText =>
      'Tu ubicación fija una cápsula donde estás y encuentra las que esperan cerca. Solo mientras usas Later.';

  @override
  String get authPermissionLocationTitle => 'Una cápsula vive\nen un lugar';

  @override
  String get authPermissionNotNow => 'Ahora no';

  @override
  String get authPermissionNotificationsAllow => 'Permitir notificaciones';

  @override
  String get authPermissionNotificationsText =>
      'Un aviso cuando un amigo te deja una cápsula, te escribe o te sigue.';

  @override
  String get authPermissionNotificationsTitle =>
      'Entérate cuando una\ncápsula te espera';

  @override
  String get authPrivacyPolicy => 'Política de privacidad';

  @override
  String get authProfileChangeLater => 'Puedes cambiar ambos más tarde.';

  @override
  String get authProfileErrorText => 'Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get authProfileErrorTitle => 'No se pudo cargar tu perfil';

  @override
  String get authProfileSubtitle =>
      'Elige cómo te verán y te encontrarán tus amigos.';

  @override
  String get authProfileTitle => 'Ya casi está';

  @override
  String get authResetDescription =>
      'Escribe tu correo y te enviaremos un enlace para elegir una nueva.';

  @override
  String get authResetNoEmail => '¿No llega? Mira en spam o envíalo de nuevo';

  @override
  String authResetNoEmailIn(String time) {
    return '¿No llega? Mira en spam o envíalo de nuevo en $time';
  }

  @override
  String get authResetSend => 'Enviar el enlace';

  @override
  String authResetSentText(String email) {
    return 'Si hay una cuenta de Later para $email, un enlace para elegir una contraseña nueva está en camino.';
  }

  @override
  String get authResetSentTitle => 'Revisa tu correo';

  @override
  String get authResetTitle => '¿Olvidaste tu contraseña?';

  @override
  String get authSendAgain => 'Enviar de nuevo';

  @override
  String authSendAgainIn(String time) {
    return 'Enviar de nuevo en $time';
  }

  @override
  String get authShowPassword => 'Mostrar contraseña';

  @override
  String get authSignInAgain => 'Vuelve a iniciar sesión.';

  @override
  String get authSignupSubtitle => 'Solo lleva un minuto.';

  @override
  String get authSignupTitle => 'Crea tu cuenta';

  @override
  String authStepOf(int step, int total) {
    return 'Paso $step de $total';
  }

  @override
  String get authStrengthCommon => 'Fácil de adivinar';

  @override
  String get authStrengthFair => 'Contraseña aceptable';

  @override
  String get authStrengthGood => 'Buena contraseña';

  @override
  String get authStrengthShort => 'Muy corta';

  @override
  String get authStrengthStrong => 'Contraseña fuerte';

  @override
  String get authTermsOfUse => 'Términos de uso';

  @override
  String get authVerifyDone => 'Tu correo está confirmado.';

  @override
  String get authVerifySent => 'Enviado. Mira tu bandeja de entrada.';

  @override
  String authVerifyText(String email) {
    return 'Enviamos un enlace a $email. Ábrelo para confirmar que eres tú.';
  }

  @override
  String get authVerifyTitle => 'Confirma tu correo';

  @override
  String get capsulesAdjust => 'Ajustar';

  @override
  String get capsulesAdjustHint => 'Al tocarla se abre la foto entera.';

  @override
  String get capsulesAdjustTitle =>
      'Arrastra para mover, pellizca para ampliar';

  @override
  String get capsulesApproxOffForHere =>
      'Desactivado: abrir solo aquí necesita el lugar exacto';

  @override
  String get capsulesAuthorChip => 'Autor';

  @override
  String capsulesBlockAuthor(String name) {
    return 'Bloquear a $name';
  }

  @override
  String capsulesBy(String name) {
    return 'De $name';
  }

  @override
  String capsulesByWith(String name, String others) {
    return '$name con $others';
  }

  @override
  String get capsulesCalendarNext => 'Mes siguiente';

  @override
  String get capsulesCalendarPrevious => 'Mes anterior';

  @override
  String get capsulesCameraAccessDenied =>
      'Permite el acceso a la cámara en Ajustes para hacer una foto';

  @override
  String get capsulesCameraExposure => 'Brillo';

  @override
  String get capsulesCameraFlashAuto => 'Flash automático';

  @override
  String get capsulesCameraFlashAutoBadge => 'A';

  @override
  String get capsulesCameraFlashOff => 'Flash desactivado';

  @override
  String get capsulesCameraFlashOn => 'Flash activado';

  @override
  String get capsulesCameraFlashTorch => 'Linterna encendida';

  @override
  String get capsulesCameraFlashTorchBadge => 'L';

  @override
  String get capsulesCameraGrid => 'Cuadrícula';

  @override
  String get capsulesCameraHoldForLoop => 'Mantén para un bucle';

  @override
  String get capsulesCameraLoopRelease => 'Suelta para terminar';

  @override
  String get capsulesCameraModeLoop => 'Bucle';

  @override
  String get capsulesCameraModePhoto => 'Foto';

  @override
  String get capsulesCameraStartFailed => 'No se pudo iniciar la cámara';

  @override
  String get capsulesCameraStartLoop => 'Empezar el bucle';

  @override
  String get capsulesCameraStopLoop => 'Parar el bucle';

  @override
  String get capsulesCameraSwitch => 'Cambiar de cámara';

  @override
  String get capsulesCameraTakePhoto => 'Hacer foto';

  @override
  String get capsulesCameraTakePhotoOrLoop =>
      'Hacer foto. Mantén para grabar un bucle';

  @override
  String get capsulesCameraTapForLoop =>
      'Toca para empezar y otra vez para parar';

  @override
  String capsulesCameraTimerHint(int seconds) {
    return 'Foto en $seconds s';
  }

  @override
  String get capsulesCameraTimerOff => 'Temporizador apagado';

  @override
  String capsulesCameraTimerOn(int seconds) {
    return 'Temporizador, $seconds segundos';
  }

  @override
  String capsulesCameraTimerSeconds(int seconds) {
    return '${seconds}s';
  }

  @override
  String get capsulesCameraUnavailable => 'No hay ninguna cámara disponible';

  @override
  String capsulesCameraZoomTo(String zoom) {
    return 'Zoom $zoom×';
  }

  @override
  String get capsulesCoAuthorsDone => 'Listo';

  @override
  String get capsulesCoAuthorsPick => 'Con quién la hiciste';

  @override
  String capsulesCoAuthorsTooMany(int count) {
    return 'Hasta $count coautores';
  }

  @override
  String get capsulesColorBlue => 'Azul';

  @override
  String get capsulesColorGreen => 'Verde';

  @override
  String get capsulesColorOrange => 'Naranja';

  @override
  String get capsulesColorPurple => 'Morado';

  @override
  String get capsulesColorRed => 'Rojo';

  @override
  String get capsulesColorYellow => 'Amarillo';

  @override
  String get capsulesCommentDelete => 'Eliminar comentario';

  @override
  String get capsulesCommentDeleteConfirm => '¿Eliminar este comentario?';

  @override
  String get capsulesCommentDeleteFailed => 'No se pudo eliminar el comentario';

  @override
  String get capsulesCommentFailed => 'No se pudo publicar tu comentario';

  @override
  String get capsulesCommentHint => 'Escribe un comentario...';

  @override
  String get capsulesCommentTooLong =>
      'Los comentarios pueden tener hasta 500 caracteres';

  @override
  String get capsulesComments => 'Comentarios';

  @override
  String get capsulesCommentsEarlier => 'Ver comentarios anteriores';

  @override
  String get capsulesCommentsEmpty => 'Aún no hay comentarios';

  @override
  String get capsulesCommentsEmptyHint => 'Sé el primero en decir algo.';

  @override
  String capsulesCommentsEmptyHintFor(String name) {
    return '$name verá lo que escribas aquí.';
  }

  @override
  String capsulesCommentsPill(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Comentarios · $count',
      zero: 'Comentar',
    );
    return '$_temp0';
  }

  @override
  String get capsulesComposerDone => 'Listo';

  @override
  String get capsulesComposerTitle => 'Descripción';

  @override
  String get capsulesCopied => 'Copiado';

  @override
  String get capsulesCopyText => 'Copiar texto';

  @override
  String get capsulesCreationAllowComments => 'Permitir comentarios';

  @override
  String get capsulesCreationAllowReactions => 'Permitir reacciones';

  @override
  String get capsulesCreationAnytime => 'Cuando quieras';

  @override
  String get capsulesCreationApproximate => 'Ubicación aproximada';

  @override
  String get capsulesCreationApproximateHint =>
      'A un kilómetro aproximado, no en el punto exacto';

  @override
  String get capsulesCreationCoAuthors => 'Hecha con';

  @override
  String capsulesCreationCoAuthorsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count amigos',
      one: '1 amigo',
    );
    return '$_temp0';
  }

  @override
  String get capsulesCreationCoAuthorsNone => 'Solo yo';

  @override
  String get capsulesCreationColor => 'Color';

  @override
  String get capsulesCreationDescriptionHint => 'Añade una descripción...';

  @override
  String get capsulesCreationLeftToday => 'Dejada hoy · ábrela cuando quieras';

  @override
  String get capsulesCreationLeftTodayHere => 'Dejada hoy · se abre aquí';

  @override
  String capsulesCreationLeftTodayOpens(String date) {
    return 'Dejada hoy · se abre el $date';
  }

  @override
  String capsulesCreationLeftTodayOpensHere(String date) {
    return 'Dejada hoy · se abre el $date, aquí';
  }

  @override
  String get capsulesCreationOpenAt => 'Cómo se abre';

  @override
  String get capsulesCreationOptions => 'Opciones';

  @override
  String get capsulesCreationPrivacy => 'Quién la ve';

  @override
  String get capsulesCreationRetake => 'Repetir';

  @override
  String get capsulesCreationSettings => 'Ajustes';

  @override
  String get capsulesCreationShowAuthor => 'Mostrar mi nombre';

  @override
  String get capsulesCreationShowAuthorHint => 'Los demás ven quién la dejó';

  @override
  String get capsulesCreationSpeed => 'Velocidad';

  @override
  String get capsulesCreationSubmit => 'Crear cápsula';

  @override
  String get capsulesCreationTitle => 'Nueva cápsula';

  @override
  String get capsulesCreationTitleHint => 'Título...';

  @override
  String capsulesDatesLeft(String date) {
    return 'Dejada el $date';
  }

  @override
  String capsulesDatesLeftOpened(String left, String opened) {
    return 'Dejada el $left · abierta el $opened';
  }

  @override
  String get capsulesDefaultTitle => 'Cápsula';

  @override
  String get capsulesDeleteCapsule => 'Eliminar cápsula';

  @override
  String get capsulesDraftBadge => 'Sin terminar';

  @override
  String get capsulesDraftContinue => 'Continuar';

  @override
  String get capsulesDraftDiscard => 'Descartar la cápsula sin terminar';

  @override
  String capsulesDraftOpens(String date) {
    return 'se abre el $date';
  }

  @override
  String get capsulesDraftTitle => 'Cápsula sin terminar';

  @override
  String get capsulesErrorHereUnavailable =>
      'Abrir solo aquí aún no está disponible. Elige En cualquier lugar e inténtalo de nuevo.';

  @override
  String get capsulesErrorNoLocation => 'No hemos podido detectar tu ubicación';

  @override
  String get capsulesErrorSaveFailed => 'No se pudo guardar la cápsula';

  @override
  String get capsulesErrorSavedNotSent =>
      'La cápsula se ha guardado, pero no se ha enviado. Vuelve a tocar el botón para intentarlo de nuevo.';

  @override
  String capsulesForFriendTitle(String name) {
    return 'Una cápsula para $name';
  }

  @override
  String capsulesFrameRemove(int number) {
    return 'Quitar fotograma $number';
  }

  @override
  String get capsulesFramesHint => 'mantén y arrastra';

  @override
  String get capsulesFramesTitle => 'Fotogramas';

  @override
  String get capsulesHideReplies => 'Ocultar';

  @override
  String get capsulesHowAnytimeHint => 'Ábrela cuando quieras';

  @override
  String get capsulesHowAnywhere => 'En cualquier lugar';

  @override
  String get capsulesHowAnywhereHint => 'Estés donde estés cuando se abra';

  @override
  String get capsulesHowHere => 'Solo cuando vuelva aquí';

  @override
  String get capsulesHowHereHint => 'A menos de 150 m de este lugar';

  @override
  String get capsulesHowPick => 'Elegir una fecha';

  @override
  String get capsulesHowPickHint => 'Elige un día en el calendario';

  @override
  String get capsulesHowSummaryAnytime =>
      'Se abre cuando quieras. Se queda en el mapa donde la dejaste.';

  @override
  String get capsulesHowSummaryAnytimeHere =>
      'Se abre cuando quieras, solo a menos de 150 m de este lugar.';

  @override
  String capsulesHowSummaryDate(String date) {
    return 'Se abre el $date. Se queda en el mapa donde la dejaste.';
  }

  @override
  String capsulesHowSummaryDateHere(String date) {
    return 'Se abre el $date, solo a menos de 150 m de este lugar.';
  }

  @override
  String get capsulesHowTitle => '¿Cómo se abre?';

  @override
  String get capsulesHowWhen => 'Cuándo';

  @override
  String get capsulesHowWhere => 'Dónde';

  @override
  String get capsulesLeaveCoAuthors => 'Quitarme como coautor';

  @override
  String get capsulesLeftCoAuthors => 'Ya no eres coautor';

  @override
  String get capsulesLinkNotShared => 'Esta cápsula no está compartida contigo';

  @override
  String capsulesLoopBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bucle · $count fotogramas',
      one: 'Bucle · 1 fotograma',
    );
    return '$_temp0';
  }

  @override
  String get capsulesLoopMark => 'Bucle';

  @override
  String get capsulesMore => 'Más';

  @override
  String get capsulesOpenInMonth => 'En un mes';

  @override
  String get capsulesOpenInYear => 'En un año';

  @override
  String get capsulesPinBack => 'Volver a donde estoy';

  @override
  String get capsulesPinHint =>
      'Arrastra el mapa para colocar la cápsula con precisión, hasta 1 km.';

  @override
  String get capsulesPinTitle => 'Mover el pin';

  @override
  String get capsulesPinTooFar => 'Una cápsula queda a 1 km de ti como mucho.';

  @override
  String get capsulesPinUse => 'Ponerla aquí';

  @override
  String get capsulesQueued =>
      'Guardada en tu teléfono. Se subirá cuando vuelvas a tener conexión.';

  @override
  String get capsulesQuickReply => 'Responder al autor';

  @override
  String get capsulesQuickReplyAttached => 'va con tu mensaje';

  @override
  String capsulesQuickReplyHint(String name) {
    return 'Escribe a $name…';
  }

  @override
  String capsulesQuickReplySent(String name) {
    return 'Enviado a $name';
  }

  @override
  String capsulesReactWith(String emoji) {
    return 'Reaccionar con $emoji';
  }

  @override
  String get capsulesReactionFailed => 'No se pudo guardar tu reacción';

  @override
  String get capsulesReply => 'Responder';

  @override
  String capsulesReplyTo(String name) {
    return 'Responder a $name';
  }

  @override
  String capsulesReplyingTo(String name) {
    return 'Respondiendo a $name';
  }

  @override
  String get capsulesReport => 'Denunciar';

  @override
  String get capsulesReportAbuse => 'Acoso u odio';

  @override
  String get capsulesReportCapsule => 'Denunciar cápsula';

  @override
  String get capsulesReportHint =>
      'El equipo de Later lo revisará. El autor no sabrá quién lo denunció.';

  @override
  String get capsulesReportNudity => 'Desnudos';

  @override
  String get capsulesReportOther => 'Otra cosa';

  @override
  String get capsulesReportPrivacy => 'Información privada';

  @override
  String get capsulesReportSent =>
      'Gracias por avisarnos. El equipo de Later lo revisará.';

  @override
  String get capsulesReportSpam => 'Spam';

  @override
  String get capsulesReportTitle => '¿Qué tiene de malo?';

  @override
  String get capsulesReportViolence => 'Violencia';

  @override
  String capsulesSeeReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver $count respuestas',
      one: 'Ver $count respuesta',
    );
    return '$_temp0';
  }

  @override
  String get capsulesShare => 'Compartir';

  @override
  String capsulesShareMessage(String title, String link) {
    return 'Una cápsula del tiempo en Later: $title\n$link';
  }

  @override
  String get capsulesShowOnMap => 'Ver en el mapa';

  @override
  String get capsulesSpeedFast => 'Rápida';

  @override
  String get capsulesSpeedNormal => 'Normal';

  @override
  String get capsulesSpeedSlow => 'Lenta';

  @override
  String get capsulesTo => 'Para';

  @override
  String get capsulesUnsealAlmost => 'Casi…';

  @override
  String get capsulesUnsealInside => 'Hay algo dentro';

  @override
  String get capsulesUnsealKeep => 'Sigue girando…';

  @override
  String capsulesUnsealOpen(String date) {
    return 'ABRIR $date';
  }

  @override
  String get capsulesUnsealPlate => 'CÁPSULA DEL TIEMPO';

  @override
  String capsulesUnsealSealed(String date) {
    return 'SELLADA $date';
  }

  @override
  String get capsulesUnsealTouch => 'Toca la tapa';

  @override
  String get capsulesUnsealTurn => 'Gírala para abrir';

  @override
  String get capsulesUnsealTurnHint =>
      'Dibuja círculos en la tapa, en sentido antihorario';

  @override
  String get capsulesUnsealUnroll => 'Desenróllalo';

  @override
  String get capsulesUnsealUnrollHint => 'Tira del rollo hacia abajo';

  @override
  String get capsulesWhoEveryone => 'Todos';

  @override
  String get capsulesWhoFriends => 'Amigos';

  @override
  String get capsulesWhoOnlyMe => 'Solo yo';

  @override
  String capsulesWith(String names) {
    return 'Con $names';
  }

  @override
  String capsulesWrapFrom(String name) {
    return 'De $name';
  }

  @override
  String get capsulesWrapFromYou => 'De ti';

  @override
  String get capsulesWrapOpen => 'Abrir la cápsula';

  @override
  String capsulesWrapWaited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Esperó $count días',
      one: 'Esperó 1 día',
    );
    return '$_temp0';
  }

  @override
  String get capsulesYou => 'Tú';

  @override
  String get commonBack => 'Atrás';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String commonCharCounter(int count, int max) {
    return '$count / $max';
  }

  @override
  String get commonConfirm => 'Confirmar';

  @override
  String get commonContinue => 'Continuar';

  @override
  String get commonDelete => 'Eliminar';

  @override
  String get commonErrorGeneric => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get commonLoading => 'Cargando...';

  @override
  String commonNewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nuevos',
      one: '$count nuevo',
    );
    return '$_temp0';
  }

  @override
  String get commonNoConnection => 'Sin conexión. Inténtalo de nuevo.';

  @override
  String get commonRetry => 'Reintentar';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonSearchHint => 'Buscar...';

  @override
  String commonSizeBytes(String size) {
    return '$size B';
  }

  @override
  String commonSizeGigabytes(String size) {
    return '$size GB';
  }

  @override
  String commonSizeKilobytes(String size) {
    return '$size KB';
  }

  @override
  String commonSizeMegabytes(String size) {
    return '$size MB';
  }

  @override
  String get commonSlowLoading => 'Sigue cargando. La conexión parece lenta.';

  @override
  String get commonTapToRetry => 'Toca para reintentar';

  @override
  String get commonUndo => 'Deshacer';

  @override
  String get commonUnknownUser => 'Usuario desconocido';

  @override
  String get commonUnknownUsername => 'desconocido';

  @override
  String get commonUntitled => 'Sin título';

  @override
  String get commonUsernameRequired => 'Escribe un nombre de usuario';

  @override
  String get commonUsernameRules =>
      'Usa de 3 a 30 letras (a-z), números, puntos, guiones o guiones bajos';

  @override
  String get commonUsernameTaken => 'Ese nombre de usuario ya está en uso';

  @override
  String get editProfileAboutYou => 'Sobre ti';

  @override
  String get editProfileAdd => 'Añadir';

  @override
  String get editProfileChange => 'Cambiar';

  @override
  String get editProfileCover => 'Foto de portada';

  @override
  String get editProfileHomeTown => 'Ciudad';

  @override
  String get editProfileHomeTownFailed =>
      'No se pudo guardar tu ciudad. Inténtalo de nuevo.';

  @override
  String get editProfileHomeTownHint => 'Varsovia';

  @override
  String get editProfileHomeTownNote =>
      'Aparece en tu postal y en tu pasaporte.';

  @override
  String get editProfileHomeTownUpdated => 'Ciudad actualizada';

  @override
  String get editProfilePhoto => 'Tu foto';

  @override
  String get editProfileStamp => 'Sello';

  @override
  String editProfileStampValue(String shape, String colour) {
    return '$shape · $colour';
  }

  @override
  String get editProfileTitle => 'Editar perfil';

  @override
  String get editProfileYourPostcard => 'Tu postal';

  @override
  String get failureNotFound => 'Este elemento ya no existe.';

  @override
  String get failurePermission => 'No tienes permiso para hacer eso.';

  @override
  String get followersEmptyHint =>
      'Aquí aparecerán las personas que siguen tus cápsulas.';

  @override
  String get followersEmptyHintOther =>
      'Aquí aparecerán las personas que siguen sus cápsulas.';

  @override
  String get followersEmptyTitle => 'Aún no hay seguidores';

  @override
  String get followingEmptyHint =>
      'Aquí aparecerán las personas a las que sigues.';

  @override
  String get followingEmptyHintOther =>
      'Aquí aparecerán las personas a las que sigue.';

  @override
  String get followingEmptyTitle => 'Aún no sigue a nadie';

  @override
  String get friendsAccept => 'Aceptar';

  @override
  String get friendsAcceptRequestLabel => 'Aceptar solicitud de amistad';

  @override
  String get friendsAdd => 'Añadir amigo';

  @override
  String get friendsAddPlus => '+ Añadir';

  @override
  String get friendsAddTitle => 'Añadir amigos';

  @override
  String get friendsAskedToBeFriend => 'Quieren ser tus amigos';

  @override
  String get friendsBlock => 'Bloquear';

  @override
  String friendsBlockConfirmBody(String name) {
    return '$name no verá tu perfil ni tus cápsulas y no podrá escribirte. Puedes desbloquear en Ajustes, Usuarios bloqueados.';
  }

  @override
  String friendsBlockConfirmTitle(String name) {
    return '¿Bloquear a $name?';
  }

  @override
  String friendsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count amigos',
      one: '1 amigo',
    );
    return '$_temp0';
  }

  @override
  String get friendsDone => 'Listo';

  @override
  String get friendsEdit => 'Editar';

  @override
  String get friendsEmpty => 'Aún no has añadido amigos';

  @override
  String get friendsEmptyHint =>
      'Busca por @usuario o escanea el código QR de un amigo. Aquí aparecen las personas que conocen tus amigos.';

  @override
  String get friendsErrorAcceptRequest => 'No se pudo aceptar la solicitud';

  @override
  String get friendsErrorBlock => 'No se pudo bloquear al usuario';

  @override
  String get friendsErrorCancelRequest => 'No se pudo cancelar la solicitud';

  @override
  String get friendsErrorFollow => 'No se pudo seguir a este usuario';

  @override
  String get friendsErrorLoadUsers => 'No se pudieron cargar los usuarios';

  @override
  String get friendsErrorRejectRequest => 'No se pudo rechazar la solicitud';

  @override
  String get friendsErrorRemoveFriend => 'No se pudo eliminar de tus amigos';

  @override
  String get friendsErrorSendRequest =>
      'No se pudo enviar la solicitud de amistad';

  @override
  String get friendsErrorUnblock => 'No se pudo desbloquear al usuario';

  @override
  String get friendsErrorUnfollow =>
      'No se pudo dejar de seguir a este usuario';

  @override
  String get friendsFindByUsernameHint =>
      'Busca por @usuario o escanea el código QR de un amigo. Aquí aparecerán personas que conocen tus amigos.';

  @override
  String get friendsFollow => 'Seguir';

  @override
  String friendsFollowRow(String name) {
    return 'Avisos de las cápsulas de $name';
  }

  @override
  String get friendsFollowed =>
      '¡Siguiendo! Recibirás notificaciones de sus cápsulas';

  @override
  String get friendsFollowing => 'Siguiendo';

  @override
  String get friendsFriendCapsulesEmpty =>
      'Aquí aparecerán las cápsulas de tu amigo';

  @override
  String get friendsFriendCapsulesTitle => 'Cápsulas de tu amigo';

  @override
  String get friendsFromContacts => 'De tus contactos';

  @override
  String get friendsFromContactsDenied =>
      'Para esto Later necesita acceso a tus contactos';

  @override
  String get friendsFromContactsExplain =>
      'Later lee las direcciones de correo de tus contactos en este teléfono y solo envía huellas cifradas de ellas. Verás a quienes aceptaron ser encontrados; no se guarda nada de tus contactos. Una vez por hora.';

  @override
  String get friendsFromContactsFailed => 'No se pudo buscar amigos ahora';

  @override
  String get friendsFromContactsGo => 'Buscar amigos';

  @override
  String get friendsFromContactsNone =>
      'Aún no se puede encontrar a ninguno de tus contactos en Later';

  @override
  String get friendsFromContactsTooSoon =>
      'Acabas de buscar. Inténtalo dentro de una hora.';

  @override
  String get friendsHideSuggestionLabel => 'Ocultar sugerencia';

  @override
  String friendsMoreFor(String name) {
    return 'Más sobre $name';
  }

  @override
  String friendsMutualCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count amigos en común',
      one: '1 amigo en común',
    );
    return '$_temp0';
  }

  @override
  String get friendsMyFriendsTitle => 'Mis amigos';

  @override
  String get friendsMyProfile => 'Mi perfil';

  @override
  String get friendsNoMatches => 'Ningún amigo coincide con tu búsqueda';

  @override
  String get friendsNoRequestsHint =>
      'Cuando alguien quiera ser tu amigo, aparecerá aquí';

  @override
  String get friendsNoSuggestions => 'No hay más sugerencias';

  @override
  String get friendsNotNow => 'Ahora no';

  @override
  String get friendsOpenChat => 'Abrir chat';

  @override
  String get friendsPeopleYouMayKnow => 'Personas que quizá conozcas';

  @override
  String friendsPinSheetCount(int pinned, int max) {
    return '$pinned de $max fijados';
  }

  @override
  String get friendsPinSheetSearch => 'Buscar un amigo';

  @override
  String get friendsPinSheetTitle => 'Fijar en tu perfil';

  @override
  String get friendsPinToProfile => 'Fijar en mi perfil';

  @override
  String get friendsPinnedOnProfile => 'Fijados en tu perfil';

  @override
  String get friendsQrHint => 'Apunta a un código de Later';

  @override
  String get friendsQrInvalid =>
      'Código QR no válido. Escanea el código QR de un perfil de Later.';

  @override
  String get friendsQrTitle => 'Escanear código QR';

  @override
  String get friendsReject => 'Rechazar';

  @override
  String get friendsRemoveAction => 'Eliminar';

  @override
  String friendsRemoveConfirmBody(String name) {
    return 'Puedes volver a añadir a $name más tarde.';
  }

  @override
  String friendsRemoveConfirmTitle(String name) {
    return '¿Eliminar a $name de tus amigos?';
  }

  @override
  String get friendsRemoveFriend => 'Eliminar amigo';

  @override
  String get friendsReport => 'Denunciar';

  @override
  String get friendsRequestAccepted => '¡Solicitud de amistad aceptada!';

  @override
  String get friendsRequestAlreadyExists =>
      'Ya enviaste una solicitud de amistad';

  @override
  String get friendsRequestCancelled => 'Solicitud de amistad cancelada';

  @override
  String get friendsRequestRejected => 'Solicitud de amistad rechazada';

  @override
  String get friendsRequestSent => '¡Solicitud de amistad enviada!';

  @override
  String get friendsRequested => 'Solicitado';

  @override
  String get friendsRequestsEmptySubtitle =>
      'Cuando alguien quiera ser tu amigo, aparecerá aquí';

  @override
  String get friendsRequestsEmptyTitle => 'Aún no hay solicitudes';

  @override
  String friendsRequestsReceivedTabCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Recibidas ($count)',
      zero: 'Recibidas',
    );
    return '$_temp0';
  }

  @override
  String friendsRequestsSentTabCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enviadas ($count)',
      zero: 'Enviadas',
    );
    return '$_temp0';
  }

  @override
  String friendsRequestsTab(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Solicitudes ($count)',
      zero: 'Solicitudes',
    );
    return '$_temp0';
  }

  @override
  String get friendsRequestsTitle => 'Solicitudes de amistad';

  @override
  String get friendsScanTile => 'Escanea el código de un amigo';

  @override
  String get friendsSearchHint => 'Buscar entre tus amigos';

  @override
  String get friendsSearchPeopleHint => 'Nombre o @usuario';

  @override
  String get friendsSearchResults => 'Encontrados';

  @override
  String get friendsSendCapsule => 'Enviar cápsula';

  @override
  String get friendsSendRequestLabel => 'Enviar solicitud de amistad';

  @override
  String get friendsSentByYou => 'Enviadas por ti';

  @override
  String get friendsSentEmptySubtitle =>
      'Aquí aparecerán las solicitudes\nque envíes';

  @override
  String get friendsSentEmptyTitle => 'No hay solicitudes enviadas';

  @override
  String get friendsShareCardTile => 'Comparte tu tarjeta de Later';

  @override
  String get friendsShareProfile => 'Compartir perfil';

  @override
  String friendsShareTheirCard(String name) {
    return 'Compartir la tarjeta de $name';
  }

  @override
  String get friendsSuggestedTab => 'Sugerencias';

  @override
  String get friendsSuggestionRemoved => '¡Sugerencia eliminada de la lista!';

  @override
  String get friendsThisIsYou => 'Esta es tu cuenta';

  @override
  String get friendsUnfollowed => 'Ya no sigues a este usuario';

  @override
  String get friendsViewProfile => 'Ver perfil';

  @override
  String get historyAddToFavorites => 'Añadir a favoritos';

  @override
  String historyAgainHint(String distance) {
    return 'Estás a $distance. Ve hasta allí y la cámara se abrirá con la foto antigua como guía tenue, para que la nueva coincida con ella.';
  }

  @override
  String get historyAgainHintHere =>
      'Estás justo aquí. La cámara se abrirá con la foto antigua como guía tenue, para que la nueva coincida con ella.';

  @override
  String historyAgainSubtitle(String place) {
    return '$place · un lugar, año tras año';
  }

  @override
  String get historyAllCapsulesHere => 'Todas las cápsulas de aquí';

  @override
  String get historyByTime => 'Por fecha';

  @override
  String historyCapsulesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cápsulas',
      one: '1 cápsula',
    );
    return '$_temp0';
  }

  @override
  String get historyChipAll => 'Todas';

  @override
  String historyChipCount(String label, int count) {
    return '$label $count';
  }

  @override
  String get historyChipFavourites => 'Favoritas';

  @override
  String get historyChipNearMe => 'Cerca';

  @override
  String get historyChipOpened => 'Abiertas';

  @override
  String get historyChooseSeveral => 'Elegir varias';

  @override
  String get historyClear => 'Quitar';

  @override
  String get historyColorBlue => 'Azul';

  @override
  String get historyColorGreen => 'Verde';

  @override
  String get historyColorOrange => 'Naranja';

  @override
  String get historyColorPurple => 'Morado';

  @override
  String get historyColorRed => 'Rojo';

  @override
  String get historyColorYellow => 'Amarillo';

  @override
  String get historyCreateFirst => 'Crear una cápsula';

  @override
  String historyDayRange(String from, String to) {
    return '$from a $to';
  }

  @override
  String historyDeleteConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¿Eliminar $count cápsulas?',
      one: '¿Eliminar $count cápsula?',
    );
    return '$_temp0';
  }

  @override
  String historyDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cápsulas eliminadas',
      one: '$count cápsula eliminada',
    );
    return '$_temp0';
  }

  @override
  String historyDistanceKm(String km) {
    return '$km km';
  }

  @override
  String historyDistanceMetres(int metres) {
    return '$metres m';
  }

  @override
  String get historyEmpty => 'Aún no tienes cápsulas';

  @override
  String get historyEmptySubtitle =>
      'Haz una foto, déjala en un lugar y elige cuándo se abre.';

  @override
  String get historyErrorDelete => 'No se pudieron eliminar las cápsulas';

  @override
  String get historyErrorFavorites => 'No se pudieron actualizar los favoritos';

  @override
  String get historyFartherAway => 'Más lejos';

  @override
  String historyFavoriteAdded(String title) {
    return '«$title» se añadió a favoritos';
  }

  @override
  String historyFavoriteRemoved(String title) {
    return '«$title» se quitó de favoritos';
  }

  @override
  String get historyFavouritesOnly => 'Solo favoritas';

  @override
  String get historyFilterAny => 'Todas';

  @override
  String get historyFilterButton => 'Ordenar y filtrar';

  @override
  String get historyFilterBy => 'Filtrar';

  @override
  String get historyFilterFavorite => 'Favoritas';

  @override
  String get historyFilterMade => 'Hecha';

  @override
  String get historyFilterOpens => 'Se abre';

  @override
  String get historyFilterPinColour => 'Color del pin';

  @override
  String get historyFilterState => 'Estado';

  @override
  String get historyFilterWho => 'Quién la ve';

  @override
  String historyFirstOneIn(String month) {
    return 'la primera fue en $month';
  }

  @override
  String get historyGetLater => 'Consigue Later';

  @override
  String historyInTowns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'en $count ciudades',
      one: 'en 1 ciudad',
    );
    return '$_temp0';
  }

  @override
  String historyLastOne(String date) {
    return 'La última, el $date';
  }

  @override
  String get historyLeaveCapsule => 'Salir de la cápsula';

  @override
  String get historyLeaveHere => 'Deja una cápsula';

  @override
  String get historyLeaveToday => 'Deja una hoy';

  @override
  String get historyLeftToday => 'Dejada hoy';

  @override
  String get historyLoadError => 'No se pudieron cargar tus cápsulas';

  @override
  String get historyLocationOff => 'La ubicación está desactivada';

  @override
  String get historyLocationOffHint => 'Actívala para ver qué hay cerca';

  @override
  String get historyMadeAlone => 'Solo por mí';

  @override
  String get historyMadeWithFriends => 'Con amigos';

  @override
  String historyMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cápsulas encontradas',
      one: '1 cápsula encontrada',
    );
    return '$_temp0';
  }

  @override
  String historyMatchesFor(int count, String query) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cápsulas para «$query»',
      one: '1 cápsula para «$query»',
    );
    return '$_temp0';
  }

  @override
  String historyMonthRange(String from, String to) {
    return '$from a $to';
  }

  @override
  String historyMonthsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meses',
      one: '1 mes',
    );
    return '$_temp0';
  }

  @override
  String get historyMostFirst => 'Primero con más cápsulas';

  @override
  String historyNearFromYou(String distance) {
    return 'A $distance de ti';
  }

  @override
  String get historyNearestFirst => 'primero las cercanas';

  @override
  String historyNextToOpen(String date) {
    return 'La próxima · $date';
  }

  @override
  String historyNoCapsulesIn(String months) {
    return 'Sin cápsulas: $months';
  }

  @override
  String get historyNoMatches => 'Ninguna cápsula coincide con tu búsqueda';

  @override
  String get historyNoMatchesSubtitle =>
      'Prueba otra palabra o restablece los filtros.';

  @override
  String get historyNothingNear => 'Aquí no hay nada';

  @override
  String get historyNothingToday => 'Hoy aún nada';

  @override
  String get historyOldPhoto => 'Foto antigua';

  @override
  String get historyOnThisDay => 'Un día como hoy';

  @override
  String historyOnThisDayWhere(String ago, String town) {
    return '$ago, $town';
  }

  @override
  String get historyOpenCamera => 'Abrir la cámara';

  @override
  String historyOpenYear(String year) {
    return 'Abrir $year';
  }

  @override
  String get historyOpenedToday => 'Abierta hoy';

  @override
  String get historyOpensAtOnce => 'Al momento';

  @override
  String get historyOpensAtPlace => 'En un lugar';

  @override
  String get historyOpensBoth => 'Ambos';

  @override
  String get historyOpensOnDay => 'Un día';

  @override
  String historyOtherMonths(String year) {
    return 'Otros meses de $year';
  }

  @override
  String historyOtherPlaces(int count) {
    return 'Otros lugares $count';
  }

  @override
  String get historyOtherTowns => 'Otras ciudades';

  @override
  String get historyOtherYears => 'Otros años';

  @override
  String get historyPhotosLeftAtPlaces => 'fotos dejadas en lugares';

  @override
  String get historyPickMonth => 'Elige un mes';

  @override
  String historyPlacesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lugares',
      one: '1 lugar',
    );
    return '$_temp0';
  }

  @override
  String get historyPlacesTitle => 'Mis lugares';

  @override
  String get historyPrivacyFriends => 'Amigos';

  @override
  String get historyPrivacyPrivate => 'Privada';

  @override
  String get historyPrivacyPublic => 'Pública';

  @override
  String historyRemoveFilter(String filter) {
    return 'Quitar $filter';
  }

  @override
  String get historyRemoveFromFavorites => 'Quitar de favoritos';

  @override
  String get historyReset => 'Restablecer';

  @override
  String historyRowLeft(String date) {
    return 'dejada el $date';
  }

  @override
  String historyRowOpened(String date) {
    return 'abierta el $date';
  }

  @override
  String historyRowToday(String time) {
    return 'hoy, $time';
  }

  @override
  String historyRowWith(String names) {
    return 'con $names';
  }

  @override
  String get historySearchHint => 'Buscar cápsulas...';

  @override
  String historySeeAllWaiting(int count) {
    return 'Ver las $count que esperan';
  }

  @override
  String get historySeeWaiting => 'Ver las que esperan';

  @override
  String historySeeWholeYear(String year) {
    return 'Ver todo $year';
  }

  @override
  String historySelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seleccionadas',
      one: '$count seleccionada',
    );
    return '$_temp0';
  }

  @override
  String get historyShareIt => 'Compartir';

  @override
  String historyShareYear(String year) {
    return 'Compartir $year en cuadros';
  }

  @override
  String historyShowAllFrom(int count, String month) {
    return 'Ver las $count de $month';
  }

  @override
  String historyShowAllIn(int count, String town) {
    return 'Ver las $count de $town';
  }

  @override
  String historyShowAllTowns(int count) {
    return 'Ver las $count ciudades';
  }

  @override
  String historyShowCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver $count cápsulas',
      one: 'Ver 1 cápsula',
    );
    return '$_temp0';
  }

  @override
  String get historyShowTheWay => 'Cómo llegar';

  @override
  String get historySortBy => 'Ordenar';

  @override
  String get historySortClosest => 'Más cercanas';

  @override
  String get historySortFarthest => 'Más lejanas';

  @override
  String get historySortNewest => 'Más recientes';

  @override
  String get historySortOldest => 'Más antiguas';

  @override
  String get historySortShortFarthest => 'Lejanas';

  @override
  String get historySortShortNearest => 'Cercanas';

  @override
  String get historySortShortNewest => 'Recientes';

  @override
  String get historySortShortOldest => 'Antiguas';

  @override
  String get historySortTitle => 'Ordenar y filtrar';

  @override
  String get historyStateOpen => 'Abierta';

  @override
  String historyStateOpensInOn(String time, String date) {
    return 'En $time · el $date';
  }

  @override
  String historyStillWaiting(int count) {
    return '$count aún esperan';
  }

  @override
  String historyStoodHere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aquí hace $count años',
      one: 'Aquí hace 1 año',
    );
    return '$_temp0';
  }

  @override
  String historyStreakEnds(int hours) {
    return 'Termina en $hours h';
  }

  @override
  String get historyStreakKeep => 'Mantén tu racha';

  @override
  String historyStreakSafe(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Racha a salvo · $count días',
      one: 'Racha a salvo · 1 día',
    );
    return '$_temp0';
  }

  @override
  String get historyTakeAgain => 'Hazla otra vez';

  @override
  String get historyTakeYearPhoto => 'Foto de este año';

  @override
  String get historyTapMonth => 'Toca un mes para abrirlo';

  @override
  String get historyTitle => 'Mis cápsulas';

  @override
  String get historyTodayLabel => 'Hoy';

  @override
  String get historyTodayOnMap => 'Abrir en el mapa';

  @override
  String get historyTodayOpenIt => 'Abrir';

  @override
  String historyTodayOpens(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Esperó $count días',
      one: 'Esperó 1 día',
      zero: 'Se abre hoy',
    );
    return '$_temp0';
  }

  @override
  String historyTodayYours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Esperó $count días',
      one: 'Esperó 1 día',
      zero: 'Lista para abrir',
    );
    return '$_temp0';
  }

  @override
  String historyTownsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ciudades',
      one: '1 ciudad',
    );
    return '$_temp0';
  }

  @override
  String get historyTurnOn => 'Activar';

  @override
  String get historyUploadingLabel => 'Aún sin enviar';

  @override
  String get historyVisibilityFriends => 'Para amigos';

  @override
  String get historyVisibilityPrivate => 'Privada';

  @override
  String get historyVisibilityPublic => 'Pública';

  @override
  String historyWaitingCount(int count) {
    return '$count esperan';
  }

  @override
  String historyWaitingLabel(int count) {
    return 'Esperan · $count';
  }

  @override
  String get historyWaitingLater => 'Más adelante';

  @override
  String get historyWaitingThisMonth => 'Este mes';

  @override
  String get historyWaitingThisWeek => 'Esta semana';

  @override
  String get historyWaitingTitle => 'Esperan';

  @override
  String get historyWaitingUpload => 'Esperando conexión';

  @override
  String get historyWaitingWhenThere => 'Cuando estés allí';

  @override
  String get historyWaitingWifi => 'Esperando Wi-Fi';

  @override
  String historyWholeYear(String year) {
    return 'Todo $year';
  }

  @override
  String historyWholeYearHint(String count) {
    return 'Todas las cápsulas del año en una página · $count';
  }

  @override
  String historyYearInSquares(String year) {
    return '$year en cuadros';
  }

  @override
  String historyYearShareText(String year) {
    return 'Mi $year en Later';
  }

  @override
  String get historyYearToKeep => 'Tu año, para guardar o compartir';

  @override
  String historyYearsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hace $count años',
      one: 'Hace 1 año',
    );
    return '$_temp0';
  }

  @override
  String historyYearsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count años',
      one: '1 año',
    );
    return '$_temp0';
  }

  @override
  String get historyYouAreHere => 'Estás aquí';

  @override
  String get laterCardBack =>
      'El reverso de tu tarjeta: tus palabras, tu sello y tu código';

  @override
  String get laterCardPost => 'LATER POST';

  @override
  String get laterCardScanFriend => 'Escanear el código de un amigo';

  @override
  String get laterCardScanMe => 'Escanea para añadirme en Later';

  @override
  String laterCardSide(int number) {
    return 'Cara $number de 2';
  }

  @override
  String get laterCardTitle => 'Tu tarjeta de Later';

  @override
  String get laterCardTurn => 'Toca la tarjeta para darle la vuelta';

  @override
  String get laterCardTurnBack => 'Toca para volver';

  @override
  String mapCapsuleAwayKm(String km) {
    return 'A $km km';
  }

  @override
  String mapCapsuleAwayMetres(int metres) {
    return 'A $metres m';
  }

  @override
  String get mapCapsuleBeThere => 'Ve allí para abrirla';

  @override
  String get mapCapsuleGoThere => 'Ir allí';

  @override
  String mapCapsuleLeftBy(String name, String date) {
    return 'De $name · $date';
  }

  @override
  String mapCapsuleLeftOn(String date) {
    return 'Dejada el $date';
  }

  @override
  String get mapCapsuleLocked => 'Bloqueada';

  @override
  String get mapCapsuleOpen => 'Abrir';

  @override
  String get mapCapsuleOpenAnytime => 'Ábrela cuando quieras';

  @override
  String get mapCapsuleOpenedOnLabel => 'Abierta el';

  @override
  String get mapCapsuleOpenedToday => 'Abierta hoy';

  @override
  String get mapCapsuleOpenedYesterday => 'Abierta ayer';

  @override
  String mapCapsuleOpensIn(String time) {
    return 'En $time';
  }

  @override
  String mapCapsuleOpensOn(String date) {
    return 'Se abre el $date';
  }

  @override
  String mapCapsuleOpensOnHere(String date) {
    return 'Se abre el $date, aquí';
  }

  @override
  String get mapCapsuleUnavailable => 'Esta cápsula ya no está disponible';

  @override
  String get mapCapsuleUnlockFailed => 'No se pudo abrir. Inténtalo de nuevo.';

  @override
  String get mapCapsuleUnlockNoLocation =>
      'Se necesita tu ubicación para abrirla aquí.';

  @override
  String get mapCapsuleUnlockNotYet => 'Todavía no se puede abrir.';

  @override
  String mapCapsuleUnlockTooFar(int metres) {
    return 'Estás a $metres m. Acércate a menos de 150 m para abrirla.';
  }

  @override
  String get mapCapsuleWhereUnknown =>
      'Activa la ubicación para ver la distancia';

  @override
  String get mapCapsuleYouAreHere => 'Estás aquí';

  @override
  String get mapCapsuleYoursToOpen => 'Te espera';

  @override
  String get mapCompass => 'Orientar el mapa al norte';

  @override
  String get mapCreditsButton => 'Datos del mapa y créditos';

  @override
  String get mapCreditsDescription =>
      'El mapa se crea con estas fuentes. Toca una para abrirla.';

  @override
  String get mapCreditsImprove => 'Mejorar este mapa';

  @override
  String get mapCreditsRenderer => 'Mapa representado con MapLibre';

  @override
  String get mapCreditsTitle => 'Datos del mapa';

  @override
  String mapDurationDays(int count) {
    return '${count}d';
  }

  @override
  String mapDurationHours(int count) {
    return '${count}h';
  }

  @override
  String mapDurationMinutes(int count) {
    return '${count}min';
  }

  @override
  String mapDurationSeconds(int count) {
    return '${count}s';
  }

  @override
  String get mapFilter => 'Filtrar el mapa';

  @override
  String mapFilterActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filtrar el mapa, $count opciones activas',
      one: 'Filtrar el mapa, 1 opción activa',
    );
    return '$_temp0';
  }

  @override
  String get mapFilterColors => 'Color del pin';

  @override
  String get mapFilterFriends => 'De amigos';

  @override
  String get mapFilterLocked => 'Se abren más tarde';

  @override
  String get mapFilterMine => 'Mías';

  @override
  String get mapFilterOpen => 'Abiertas';

  @override
  String get mapFilterOthers => 'De otros';

  @override
  String get mapFilterReset => 'Mostrar todo';

  @override
  String get mapFilterState => 'Abiertas o no';

  @override
  String get mapFilterTitle => 'En el mapa';

  @override
  String get mapFilterWhose => 'De quién';

  @override
  String get mapFirstCapsuleBody => 'Haz una foto aquí y elige cuándo se abre.';

  @override
  String get mapFirstCapsuleTitle => 'Deja tu primera cápsula';

  @override
  String get mapLocationDenied =>
      'Permite el acceso a tu ubicación para ver cápsulas cerca de ti';

  @override
  String get mapLocationServiceOff =>
      'Activa la ubicación para ver cápsulas cerca de ti';

  @override
  String get mapLocationUnknown => 'No hemos podido detectar tu ubicación';

  @override
  String get mapMyLocation => 'Mi ubicación';

  @override
  String get mapZoomIn => 'Acercar';

  @override
  String get mapZoomOut => 'Alejar';

  @override
  String get messagesBlockedByYou => 'Has bloqueado a este usuario';

  @override
  String get messagesCantSend => 'No puedes enviar mensajes a este usuario';

  @override
  String get messagesCapsuleLabel => 'Cápsula';

  @override
  String get messagesCapsuleUnavailable => 'Esta cápsula ya no está disponible';

  @override
  String get messagesChatFallbackTitle => 'Chat';

  @override
  String get messagesChatOptions => 'Opciones del chat';

  @override
  String get messagesChatsLoadError => 'No se pudieron cargar tus chats';

  @override
  String get messagesCheckConnection =>
      'Revisa tu conexión e inténtalo de nuevo';

  @override
  String get messagesChoosePhoto => 'Elegir de la galería';

  @override
  String get messagesClearConfirm => 'Borrar';

  @override
  String get messagesClearConfirmTitle =>
      '¿Seguro que quieres borrar el historial del chat?';

  @override
  String get messagesClearFailed => 'No se pudo borrar el historial';

  @override
  String get messagesCopied => 'Copiado';

  @override
  String get messagesCopy => 'Copiar';

  @override
  String get messagesDeleteConfirmTitle =>
      '¿Eliminar este mensaje para los dos?';

  @override
  String get messagesDeleteFailed => 'No se pudo eliminar el mensaje';

  @override
  String get messagesDeleteForEveryone => 'Eliminar para todos';

  @override
  String get messagesDeleteForMe => 'Eliminar para mí';

  @override
  String messagesEmptySubtitle(String name) {
    return '¡Saluda a $name!';
  }

  @override
  String get messagesEmptyTitle => 'Aún no hay mensajes';

  @override
  String get messagesFindChatsHint => 'Buscar chats';

  @override
  String messagesFindPeople(String query) {
    return 'Buscar personas: «$query»';
  }

  @override
  String get messagesForward => 'Reenviar';

  @override
  String get messagesForwardTo => 'Reenviar a';

  @override
  String get messagesForwarded => 'Reenviado';

  @override
  String messagesForwardedTo(String name) {
    return 'Reenviado a $name';
  }

  @override
  String get messagesGroupAddPeople => 'Añadir personas';

  @override
  String get messagesGroupCreate => 'Crear';

  @override
  String get messagesGroupFailed =>
      'Algo salió mal con el grupo. Inténtalo de nuevo.';

  @override
  String get messagesGroupHello => 'Saluda a todos';

  @override
  String get messagesGroupInvited =>
      'Invitados. Tus amigos se unirán en un momento.';

  @override
  String get messagesGroupLeave => 'Salir del grupo';

  @override
  String messagesGroupLeaveConfirm(String name) {
    return '¿Salir de «$name»? Sus mensajes ya no se verán aquí.';
  }

  @override
  String get messagesGroupLeft => 'Ya no estás en este grupo';

  @override
  String messagesGroupMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count miembros',
      one: '1 miembro',
    );
    return '$_temp0';
  }

  @override
  String get messagesGroupMembersTitle => 'Miembros';

  @override
  String get messagesGroupName => 'Nombre del grupo';

  @override
  String get messagesGroupNameTooLong =>
      'El nombre del grupo puede tener 60 caracteres como máximo';

  @override
  String get messagesGroupNeedsName => 'Ponle un nombre al grupo';

  @override
  String get messagesGroupNeedsPeople => 'Elige al menos un amigo';

  @override
  String get messagesGroupRename => 'Cambiar el nombre del grupo';

  @override
  String get messagesGroupSave => 'Guardar';

  @override
  String get messagesGroupTooMany => 'Un grupo tiene como máximo 20 personas';

  @override
  String get messagesGroupWho => '¿Quién está?';

  @override
  String get messagesInputHint => 'Escribe un mensaje...';

  @override
  String get messagesLoadError => 'No se pudieron cargar los mensajes';

  @override
  String get messagesMenuBlock => 'Bloquear usuario';

  @override
  String get messagesMenuClearHistory => 'Borrar historial';

  @override
  String get messagesMenuMute => 'Silenciar chat';

  @override
  String get messagesMenuSearch => 'Buscar';

  @override
  String get messagesMenuUnblock => 'Desbloquear usuario';

  @override
  String get messagesMenuUnmute => 'Activar sonido';

  @override
  String get messagesMicPermission =>
      'Permite el micrófono para enviar mensajes de voz';

  @override
  String get messagesMutedToast => 'Chat silenciado';

  @override
  String get messagesNewChatFindFriends => 'Encontrar amigos';

  @override
  String get messagesNewChatNoFriends => 'Aún no tienes amigos';

  @override
  String get messagesNewChatNoFriendsSubtitle =>
      '¡Añade amigos para empezar a chatear!';

  @override
  String get messagesNewChatNoMatch => 'No se encontraron amigos';

  @override
  String get messagesNewChatSearchHint => 'Buscar amigos';

  @override
  String get messagesNewChatTitle => 'Nuevo chat';

  @override
  String get messagesNewGroup => 'Nuevo grupo';

  @override
  String get messagesNoChatsFound => 'No se encontraron chats';

  @override
  String get messagesNoChatsSubtitle =>
      '¡Toca el botón de nuevo mensaje para empezar a chatear con tus amigos!';

  @override
  String get messagesNoChatsTitle => 'Aún no tienes conversaciones';

  @override
  String get messagesNoMatchTitle => 'No se encontraron mensajes';

  @override
  String messagesNothingMatches(String query) {
    return 'Nada coincide con «$query»';
  }

  @override
  String get messagesNotificationsMuted => 'Chat silenciado';

  @override
  String messagesOpenCapsule(String title) {
    return 'Abrir la cápsula «$title»';
  }

  @override
  String messagesOpenGroup(String name) {
    return 'Abrir el grupo $name';
  }

  @override
  String get messagesOpenPhoto => 'Abrir foto';

  @override
  String get messagesPauseVoice => 'Pausa';

  @override
  String get messagesPhoto => 'Foto';

  @override
  String get messagesPhotoCaption => 'Añade un texto…';

  @override
  String get messagesPhotoUnreadable => 'No se puede enviar esta imagen';

  @override
  String get messagesPin => 'Fijar arriba';

  @override
  String messagesPinLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Puedes fijar hasta $count chats',
      one: 'Puedes fijar 1 chat',
    );
    return '$_temp0';
  }

  @override
  String get messagesPinned => 'Fijado';

  @override
  String get messagesPlayVoice => 'Reproducir mensaje de voz';

  @override
  String get messagesQuoteGone => 'Ese mensaje ya no está en este chat';

  @override
  String get messagesReactFailed => 'No se pudo guardar tu reacción';

  @override
  String get messagesReceiptFailed => 'No enviado · Toca para reintentar';

  @override
  String get messagesReceiptRead => 'Leído';

  @override
  String get messagesReceiptSending => 'Enviando…';

  @override
  String get messagesReceiptSent => 'Enviado';

  @override
  String get messagesRecordVoice => 'Grabar un mensaje de voz';

  @override
  String get messagesReport => 'Denunciar';

  @override
  String get messagesReportFailed =>
      'No se pudo enviar la denuncia. Inténtalo de nuevo.';

  @override
  String get messagesScrollToLatest => 'Ir al último mensaje';

  @override
  String get messagesSearchHint => 'Buscar mensajes';

  @override
  String get messagesSend => 'Enviar';

  @override
  String get messagesSendCapsule => 'Enviar una cápsula';

  @override
  String get messagesSendFailed => 'No se pudo enviar el mensaje';

  @override
  String get messagesSendPhoto => 'Enviar una foto';

  @override
  String get messagesSignedOut => 'Has cerrado sesión';

  @override
  String messagesStartChatWith(String name) {
    return 'Empezar un chat con $name';
  }

  @override
  String get messagesStickers => 'Stickers';

  @override
  String get messagesStickersFaces => 'Caras';

  @override
  String get messagesStickersHands => 'Gestos';

  @override
  String get messagesStickersHearts => 'Corazones y fiestas';

  @override
  String get messagesStickersNature => 'Naturaleza';

  @override
  String get messagesStickersPlaces => 'Lugares y cosas';

  @override
  String get messagesStickersRecent => 'Usados recientemente';

  @override
  String get messagesTakePhoto => 'Hacer una foto';

  @override
  String get messagesTitle => 'Mis Laters';

  @override
  String get messagesToday => 'Hoy';

  @override
  String get messagesTooLong => 'Este mensaje es demasiado largo';

  @override
  String get messagesTyping => 'escribiendo';

  @override
  String messagesTypingMany(int count) {
    return '$count personas están escribiendo';
  }

  @override
  String messagesTypingName(String name) {
    return '$name está escribiendo';
  }

  @override
  String get messagesUnmutedToast => 'Sonido del chat activado';

  @override
  String get messagesUnpin => 'Desfijar';

  @override
  String get messagesUnreadDivider => 'Mensajes sin leer';

  @override
  String get messagesViewProfile => 'Ver perfil';

  @override
  String get messagesVoice => 'Mensaje de voz';

  @override
  String get messagesVoiceCancel => 'Cancelar la grabación';

  @override
  String get messagesVoiceFailed =>
      'No se puede reproducir este mensaje de voz';

  @override
  String get messagesVoiceRecording => 'Grabando';

  @override
  String get messagesVoiceSend => 'Enviar mensaje de voz';

  @override
  String get messagesVoiceTooShort => 'Demasiado corto para enviar';

  @override
  String get messagesYesterday => 'Ayer';

  @override
  String messagesYouPrefix(String message) {
    return 'Tú: $message';
  }

  @override
  String get momentsAchievementLabel => 'Logro desbloqueado';

  @override
  String momentsAchievementMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'y $count más',
      one: 'y 1 más',
    );
    return '$_temp0';
  }

  @override
  String get momentsStreakBody => 'Una cápsula cada día. ¡Hasta mañana!';

  @override
  String get momentsStreakLabel => 'Tu racha crece';

  @override
  String get navMap => 'Mapa';

  @override
  String get navMessages => 'Mensajes';

  @override
  String get navMyCapsules => 'Mis cápsulas';

  @override
  String get navNewCapsule => 'Nueva cápsula';

  @override
  String get navProfile => 'Perfil';

  @override
  String notificationsAchievementBody(String name) {
    return '$name: desbloqueaste un logro nuevo';
  }

  @override
  String notificationsCapsuleBody(String name) {
    return '$name creó una nueva cápsula';
  }

  @override
  String notificationsCapsuleOpenBody(String title, String name) {
    return 'La cápsula «$title» de $name está abierta';
  }

  @override
  String notificationsCapsuleReadyBody(
    String title,
    String name,
    String place,
  ) {
    return 'La cápsula «$title» de $name está lista. Te espera en $place';
  }

  @override
  String notificationsCapsuleReadyHereBody(String title, String name) {
    return 'La cápsula «$title» de $name está lista. Te espera donde la dejaron';
  }

  @override
  String get notificationsChannelActivity => 'Actividad';

  @override
  String get notificationsChannelActivityDescription =>
      'Seguidores, solicitudes de amistad, reacciones, comentarios y cápsulas nuevas';

  @override
  String get notificationsChannelActivityNoVibration =>
      'Actividad (sin vibración)';

  @override
  String get notificationsChannelActivitySilent => 'Actividad (en silencio)';

  @override
  String get notificationsChannelActivitySilentDescription =>
      'Actividad sin sonido ni vibración';

  @override
  String get notificationsChannelMessages => 'Mensajes';

  @override
  String get notificationsChannelMessagesDescription =>
      'Mensajes nuevos de tus amigos';

  @override
  String get notificationsChannelMessagesNoVibration =>
      'Mensajes (sin vibración)';

  @override
  String get notificationsChannelMessagesSilent => 'Mensajes (en silencio)';

  @override
  String get notificationsChannelMessagesSilentDescription =>
      'Mensajes nuevos sin sonido ni vibración';

  @override
  String get notificationsChannelOther => 'Otras notificaciones';

  @override
  String get notificationsChannelOtherDescription =>
      'Otras notificaciones de Later';

  @override
  String get notificationsCoAuthorAccepted => 'Ahora eres coautor';

  @override
  String get notificationsCoAuthorAnswerFailed =>
      'No se pudo guardar tu respuesta. Inténtalo de nuevo.';

  @override
  String notificationsCoAuthorBody(String name) {
    return '$name hizo una cápsula contigo';
  }

  @override
  String get notificationsCoAuthorDeclined => 'Rechazada';

  @override
  String notificationsCoAuthorInviteBody(String name) {
    return '$name quiere añadirte como coautor';
  }

  @override
  String notificationsCommentBody(String name) {
    return '$name comentó tu cápsula';
  }

  @override
  String notificationsCommentBodyWithText(String name, String text) {
    return '$name comentó: $text';
  }

  @override
  String notificationsDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count días',
      one: 'hace $count día',
    );
    return '$_temp0';
  }

  @override
  String notificationsDeleteConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¿Eliminar $count notificaciones?',
      one: '¿Eliminar $count notificación?',
    );
    return '$_temp0';
  }

  @override
  String notificationsDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notificaciones eliminadas',
      one: '$count notificación eliminada',
    );
    return '$_temp0';
  }

  @override
  String get notificationsEarlier => 'Antes';

  @override
  String get notificationsEmptyAll =>
      'Aquí aparecerán tus notificaciones y tu actividad';

  @override
  String get notificationsEmptyCapsules =>
      'Aquí aparecerán reacciones, comentarios y cápsulas abiertas';

  @override
  String get notificationsEmptyFriends =>
      'Aquí aparecerán tus nuevos seguidores y amigos';

  @override
  String get notificationsEmptyPlaces =>
      'Aquí aparecerán las cápsulas que te esperan en sus lugares';

  @override
  String get notificationsEmptyTitle => 'Nada nuevo todavía';

  @override
  String get notificationsFilterCapsules => 'Cápsulas';

  @override
  String get notificationsFilterFriends => 'Amigos';

  @override
  String get notificationsFilterPlaces => 'Lugares';

  @override
  String get notificationsFollowBack => 'Seguir también';

  @override
  String notificationsFollowBody(String name) {
    return '$name empezó a seguirte';
  }

  @override
  String notificationsFriendAcceptedBody(String name) {
    return '$name aceptó tu solicitud de amistad';
  }

  @override
  String notificationsFriendRequestBody(String name) {
    return '$name quiere ser tu amigo';
  }

  @override
  String notificationsFriendRequests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count solicitudes de amistad',
      one: '$count solicitud de amistad',
    );
    return '$_temp0';
  }

  @override
  String get notificationsFromLater => 'Del equipo de Later';

  @override
  String notificationsHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count horas',
      one: 'hace $count hora',
    );
    return '$_temp0';
  }

  @override
  String get notificationsJustNow => 'Ahora mismo';

  @override
  String get notificationsMarkAsRead => 'Marcar como leídas';

  @override
  String notificationsMarkedRead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notificaciones marcadas como leídas',
      one: '$count notificación marcada como leída',
    );
    return '$_temp0';
  }

  @override
  String notificationsMessageBody(String name) {
    return '$name te envió un mensaje';
  }

  @override
  String notificationsMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count minutos',
      one: 'hace $count minuto',
    );
    return '$_temp0';
  }

  @override
  String get notificationsNowFriends => 'Ahora sois amigos';

  @override
  String notificationsReactionBody(String name) {
    return '$name reaccionó a tu cápsula';
  }

  @override
  String notificationsReactionBodyWithTitle(String name, String title) {
    return '$name reaccionó a tu cápsula «$title»';
  }

  @override
  String notificationsReplyBody(String name) {
    return '$name te respondió';
  }

  @override
  String notificationsReplyBodyWithText(String name, String text) {
    return '$name respondió: $text';
  }

  @override
  String notificationsRequestNamesMore(String first, String second, int count) {
    return '$first, $second y $count más';
  }

  @override
  String notificationsRequestNamesTwo(String first, String second) {
    return '$first y $second';
  }

  @override
  String notificationsSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seleccionadas',
      one: '$count seleccionada',
    );
    return '$_temp0';
  }

  @override
  String get notificationsTabAll => 'Todas';

  @override
  String get notificationsTitle => 'Notificaciones';

  @override
  String get notificationsToday => 'Hoy';

  @override
  String get notificationsTypeAchievement => 'Logro';

  @override
  String get notificationsTypeCapsule => 'Nueva cápsula';

  @override
  String get notificationsTypeCapsuleNearby => 'Cápsula cerca';

  @override
  String get notificationsTypeCapsuleOpen => 'Cápsula abierta';

  @override
  String get notificationsTypeCapsuleReady => 'Cápsula lista';

  @override
  String get notificationsTypeCoAuthor => 'Juntos';

  @override
  String get notificationsTypeCoAuthorInvite => 'Solicitud de coautoría';

  @override
  String get notificationsTypeComment => 'Nuevo comentario';

  @override
  String get notificationsTypeFollow => 'Nuevo seguidor';

  @override
  String get notificationsTypeFriendAccepted => 'Nuevo amigo';

  @override
  String get notificationsTypeFriendRequest => 'Solicitud de amistad';

  @override
  String get notificationsTypeMessage => 'Nuevo mensaje';

  @override
  String get notificationsTypeNewCountry => 'Nuevo país';

  @override
  String get notificationsTypeOther => 'Notificación';

  @override
  String get notificationsTypeReaction => 'Nueva reacción';

  @override
  String get notificationsTypeReply => 'Nueva respuesta';

  @override
  String notificationsUnreadBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notificaciones sin leer',
      one: '$count notificación sin leer',
    );
    return '$_temp0';
  }

  @override
  String get passportBothNote => 'los dos:';

  @override
  String get passportCapsShort => 'CÁPS.';

  @override
  String get passportCapsulesLabel => 'CÁPSULAS';

  @override
  String passportCapsulesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cápsulas dejadas',
      one: '1 cápsula dejada',
    );
    return '$_temp0';
  }

  @override
  String passportCapsulesThereNow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ahora hay $count cápsulas allí',
      one: 'Ahora hay 1 cápsula allí',
      zero: 'Ahora no hay cápsulas allí',
    );
    return '$_temp0';
  }

  @override
  String passportCountriesInCommon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count países en común',
      one: '1 país en común',
      zero: 'Aún no hay países en común',
    );
    return '$_temp0';
  }

  @override
  String get passportCountriesLabel => 'PAÍSES';

  @override
  String get passportCountryLabel => 'PAÍS';

  @override
  String get passportCoverBrand => 'LATER';

  @override
  String get passportCoverTitle => 'PASAPORTE';

  @override
  String get passportEmptyBody =>
      'Deja una cápsula en una ciudad y su sello se estampa justo aquí.';

  @override
  String passportEmptyFriend(String name) {
    return '$name aún no tiene sellos.';
  }

  @override
  String get passportEmptyHint => 'Tu pasaporte crece página a página';

  @override
  String get passportEmptySub =>
      'Cada ciudad tiene su sello. Cada país, un visado.';

  @override
  String get passportEmptyTitle => 'Tu primer sello';

  @override
  String get passportFirstEntry => 'PRIMERA ENTRADA';

  @override
  String get passportFirstStamp => 'PRIMER SELLO';

  @override
  String get passportFirstVisitLabel => 'PRIMERA VISITA';

  @override
  String passportFirstVisitOn(String date) {
    return 'primera visita $date';
  }

  @override
  String passportFriendHint(String name) {
    return 'Desliza para ver las páginas de $name';
  }

  @override
  String get passportGivenNames => 'NOMBRES';

  @override
  String get passportHomeTown => 'CIUDAD NATAL';

  @override
  String get passportLastVisit => 'ÚLTIMA VISITA';

  @override
  String get passportMakeCapsule => 'Dejar una cápsula';

  @override
  String get passportMostInOneTown => 'MÁS CÁPSULAS EN UNA CIUDAD';

  @override
  String get passportName => 'NOMBRE';

  @override
  String get passportNewLabel => 'NUEVOS';

  @override
  String get passportNewStamp => '¡nuevo!';

  @override
  String get passportNothingShared => 'Aún no hay ciudades en común';

  @override
  String get passportOpenCapsules => 'Abrir cápsulas';

  @override
  String get passportPhotoLabel => 'PASSPORT · PASAPORTE';

  @override
  String get passportSeeOnMap => 'Ver en el mapa';

  @override
  String get passportShare => 'Compartir esta página';

  @override
  String get passportShareText => 'Una página de un pasaporte de Later';

  @override
  String get passportSignature => 'FIRMA DEL TITULAR';

  @override
  String passportStampFirstIn(String country, String date) {
    return 'Primera cápsula en $country el $date';
  }

  @override
  String get passportStampsHint => 'Toca un sello · desliza para pasar';

  @override
  String get passportSurname => 'APELLIDOS';

  @override
  String get passportSwipeHint => 'Desliza para pasar la página';

  @override
  String get passportTapToOpen => 'Toca o desliza para abrir';

  @override
  String get passportTiltHint =>
      'Inclina: el laminado brilla · desliza para pasar';

  @override
  String passportTogetherLabel(String name) {
    return 'TÚ Y $name';
  }

  @override
  String get passportTownsLabel => 'CIUDADES';

  @override
  String get passportUsername => 'USUARIO';

  @override
  String get passportVisa => 'VISADO';

  @override
  String get passportVisasHint => 'Toca un visado para ver sus ciudades';

  @override
  String get passportVisasLabel => 'VISADOS';

  @override
  String get passportYearInLater => 'UN AÑO EN LATER';

  @override
  String get passportYearLabel => 'TU AÑO';

  @override
  String get passportYou => 'TÚ';

  @override
  String get placeNoLocation => 'Sin ubicación';

  @override
  String get placeUnknown => 'Lugar desconocido';

  @override
  String get placesLeaveCapsule => 'Dejar una cápsula';

  @override
  String placesNearbyBody(int metres) {
    return 'Está a $metres m. Mantén pulsado para abrirla allí.';
  }

  @override
  String placesNearbyTitle(String title) {
    return 'Estás cerca de $title';
  }

  @override
  String get placesWelcomeBody => 'Llevas 2 horas aquí. ¿Dejas un recuerdo?';

  @override
  String placesWelcomeTitle(String country) {
    return 'Te damos la bienvenida a $country';
  }

  @override
  String get profileAboutPrompt => 'Añade unas palabras sobre ti';

  @override
  String get profileAddCover => 'Añadir foto de portada';

  @override
  String get profileAddFriends => 'Añadir amigos';

  @override
  String get profileAllAchievements => 'Todos los logros';

  @override
  String get profileBackgroundDelete => 'Eliminar imagen de fondo';

  @override
  String get profileBackgroundTitle => 'Imagen de fondo';

  @override
  String get profileBackgroundUpdated => '¡Imagen de fondo actualizada!';

  @override
  String profileCapsulesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cápsulas',
      one: '1 cápsula',
    );
    return '$_temp0';
  }

  @override
  String profileCapsulesLine(int places, int together) {
    String _temp0 = intl.Intl.pluralLogic(
      places,
      locale: localeName,
      other: 'en $places lugares',
      one: 'en 1 lugar',
    );
    return '$_temp0 · $together con amigos';
  }

  @override
  String get profileChoosePinned => 'Fijar amigos';

  @override
  String get profileCopyLink => 'Copiar enlace';

  @override
  String profileCountries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count países',
      one: '1 país',
    );
    return '$_temp0';
  }

  @override
  String profileCountriesTowns(String countries, String towns) {
    return '$countries · $towns';
  }

  @override
  String get profileCoverSeenBy => 'Lo ve todo el que abre tu perfil';

  @override
  String get profileErrorCopyLink => 'No se pudo copiar el enlace';

  @override
  String get profileErrorDeleteBackground =>
      'No se pudo eliminar la imagen de fondo';

  @override
  String get profileErrorDeletePicture =>
      'No se pudo eliminar la foto de perfil';

  @override
  String get profileErrorShare => 'No se pudo compartir el perfil';

  @override
  String get profileErrorUploadBackground =>
      'No se pudo subir la imagen de fondo';

  @override
  String get profileErrorUploadPicture => 'No se pudo subir la foto de perfil';

  @override
  String profileFollowers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seguidores',
      one: '1 seguidor',
    );
    return '$_temp0';
  }

  @override
  String profileFollowing(int count) {
    return '$count seguidos';
  }

  @override
  String profileFriendCapsules(String name) {
    return 'Cápsulas de $name';
  }

  @override
  String profileFriendPassport(String name) {
    return 'Pasaporte de $name';
  }

  @override
  String get profileFriendsSection => 'Amigos';

  @override
  String get profileImageFromGallery => 'Elegir de la galería';

  @override
  String get profileImageTakePhoto => 'Hacer una foto';

  @override
  String get profileLinkCopied => '¡Enlace copiado!';

  @override
  String profileMutualFriendsNames(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count amigos en común: $names',
      one: '1 amigo en común: $names',
    );
    return '$_temp0';
  }

  @override
  String get profileMyCapsules => 'Mis cápsulas';

  @override
  String get profileMyFriends => 'Mis amigos';

  @override
  String get profileNewCapsule => 'Nueva cápsula';

  @override
  String get profileNoCapsules => 'Aún no hay cápsulas';

  @override
  String get profileNoCapsulesHint => 'Tu primera aparecerá aquí';

  @override
  String get profileNoFriends => 'Aún no tienes amigos';

  @override
  String get profileNoFriendsAction => 'Encuentra a gente que conoces';

  @override
  String get profileOpenMap => 'Abrir el mapa';

  @override
  String get profilePictureDelete => 'Eliminar foto de perfil';

  @override
  String get profilePictureTitle => 'Foto de perfil';

  @override
  String get profilePictureUpdated => '¡Foto de perfil actualizada!';

  @override
  String get profilePin => 'Fijar';

  @override
  String profilePinLimit(int count) {
    return 'Hasta $count amigos fijados';
  }

  @override
  String profilePinned(String name) {
    return 'Fijado: $name';
  }

  @override
  String get profilePinnedUpdated => '¡Amigos fijados actualizados!';

  @override
  String get profilePlacesSection => 'Lugares';

  @override
  String get profilePostcardOpen =>
      'Desliza hacia abajo para ver la foto entera';

  @override
  String get profileQuickCapsule => 'Enviar una cápsula';

  @override
  String get profileQuickMessage => 'Mensaje';

  @override
  String get profileShare => 'Compartir';

  @override
  String profileShareMessage(String name, String link) {
    return '¡Mira el perfil de $name en Later!\n$link';
  }

  @override
  String profileShareSubject(String name) {
    return 'Conecta con $name en Later';
  }

  @override
  String profileStampLabel(String name) {
    return 'Sello de $name';
  }

  @override
  String get profileStampsHint => 'Los sellos llegan con tus cápsulas';

  @override
  String profileTowns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ciudades',
      one: '1 ciudad',
    );
    return '$_temp0';
  }

  @override
  String profileUnpinned(String name) {
    return 'Desfijado: $name';
  }

  @override
  String get profileUpdating => 'Actualizando...';

  @override
  String get profileVerified => 'Cuenta verificada';

  @override
  String get profileViewFull => 'Ver completa';

  @override
  String get profileViewPhoto => 'Ver foto';

  @override
  String get profileViewProfile => 'Ver perfil';

  @override
  String get settingsAbout => 'Sobre mí';

  @override
  String get settingsAboutDescription =>
      'Unas palabras bajo tu nombre para quien abra tu perfil.';

  @override
  String get settingsAboutHint => 'Coleccionando atardeceres desde 2019';

  @override
  String get settingsAboutLater => 'Acerca de Later';

  @override
  String get settingsAboutLicenses => 'Licencias de código abierto';

  @override
  String get settingsAboutOpenFailed => 'No se pudo abrir la página.';

  @override
  String get settingsAboutPrivacy => 'Política de privacidad';

  @override
  String get settingsAboutTerms => 'Términos de uso';

  @override
  String settingsAboutTooLong(int count) {
    return 'Como máximo $count caracteres';
  }

  @override
  String get settingsAboutUpdated => 'Se actualizó «Sobre mí»';

  @override
  String get settingsAboutVersion => 'Versión';

  @override
  String get settingsAboutVersionUnknown => 'desconocida';

  @override
  String get settingsAppPermissions => 'Permisos de la app';

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get settingsAppearanceDescription =>
      'Cómo se ve Later en este teléfono';

  @override
  String settingsBlockedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bloqueados',
      one: '$count bloqueado',
    );
    return '$_temp0';
  }

  @override
  String get settingsBlockedDescription =>
      'No pueden escribirte ni enviarte solicitudes de amistad';

  @override
  String get settingsBlockedEmpty => 'No has bloqueado a nadie';

  @override
  String get settingsBlockedEmptyHint =>
      'Bloquea a alguien desde su perfil\no desde un chat';

  @override
  String get settingsBlockedNobody => 'Nadie';

  @override
  String get settingsBlockedUsers => 'Usuarios bloqueados';

  @override
  String get settingsCameraBack => 'Cámara trasera';

  @override
  String get settingsCameraFooter =>
      'La cámara que se abre cuando creas una cápsula.';

  @override
  String get settingsCameraFront => 'Cámara frontal';

  @override
  String get settingsDataAndStorage => 'Datos y almacenamiento';

  @override
  String get settingsDeleteAccount => 'Eliminar cuenta';

  @override
  String get settingsDeleteButton => 'Eliminar mi cuenta';

  @override
  String get settingsDeleteConfirm =>
      '¿Eliminar tu cuenta? No se puede deshacer.';

  @override
  String get settingsDeleteDescription =>
      'Elimina tu cuenta y todo lo que contiene';

  @override
  String get settingsDeleteNote =>
      'Al eliminar tu cuenta se borran tu perfil, fotos, cápsulas, chats, amigos y seguidores. Tus amigos ya no te verán a ti ni tus mensajes. No se puede deshacer.';

  @override
  String get settingsDeletedAccount => 'Cuenta eliminada';

  @override
  String get settingsDeviceDescription =>
      'Cómo se ve y funciona Later en este teléfono';

  @override
  String get settingsDownloadData => 'Descargar mis datos';

  @override
  String get settingsDownloadDataFailed => 'No se pudieron preparar tus datos';

  @override
  String get settingsDownloadDataHint =>
      'Tu perfil, ajustes, cápsulas, amigos y chats en un archivo (fotos como enlaces).';

  @override
  String get settingsEmail => 'Correo electrónico';

  @override
  String settingsEmailDescription(String email) {
    return 'Inicias sesión en Later con $email';
  }

  @override
  String settingsEmailGoogleDescription(String email) {
    return 'Inicias sesión con Google como $email';
  }

  @override
  String get settingsEmailGoogleNote =>
      'Tu correo viene de tu cuenta de Google. Para usar otro, cámbialo en tu cuenta de Google.';

  @override
  String settingsEmailLinkSent(String newEmail, String currentEmail) {
    return 'Te enviamos un enlace a $newEmail. Ábrelo para confirmar: entonces cambiará tu correo. Hasta entonces, sigue iniciando sesión con $currentEmail.';
  }

  @override
  String get settingsEmailNewHint => 'Nuevo correo';

  @override
  String get settingsEmailSendLink => 'Enviar enlace';

  @override
  String get settingsErrorChatUpdateFailed => 'No se pudo actualizar el chat.';

  @override
  String get settingsErrorCouldNotSave =>
      'No se pudo guardar. Inténtalo de nuevo.';

  @override
  String get settingsErrorCurrentPassword => 'Escribe tu contraseña actual.';

  @override
  String get settingsErrorEnterName => 'Escribe tu nombre.';

  @override
  String get settingsErrorEnterNewName => '¡Escribe un nombre nuevo!';

  @override
  String get settingsErrorEnterNewUsername =>
      '¡Escribe un nombre de usuario nuevo!';

  @override
  String get settingsErrorEnterPassword => 'Escribe tu contraseña.';

  @override
  String get settingsErrorInvalidEmail =>
      'Escribe un correo electrónico válido.';

  @override
  String get settingsErrorNameFailed => '¡No se pudo actualizar el nombre!';

  @override
  String get settingsErrorPasswordSame =>
      'La nueva contraseña es igual a la actual.';

  @override
  String settingsErrorPasswordTooShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'La nueva contraseña necesita al menos $count caracteres.',
      one: 'La nueva contraseña necesita al menos $count carácter.',
    );
    return '$_temp0';
  }

  @override
  String get settingsErrorPasswordsMismatch =>
      'Las nuevas contraseñas no coinciden.';

  @override
  String get settingsErrorSameEmail => 'Este ya es tu correo.';

  @override
  String get settingsErrorSaveFailed => 'No se pudieron guardar los ajustes.';

  @override
  String get settingsErrorSignInAgain => 'Vuelve a iniciar sesión.';

  @override
  String get settingsErrorUsernameFailed =>
      '¡No se pudo actualizar el nombre de usuario!';

  @override
  String get settingsFaqBlockAnswer =>
      'Bloquéalo desde su perfil o desde el menú del chat. Puedes desbloquearlo en Ajustes > Usuarios bloqueados.';

  @override
  String get settingsFaqBlockQuestion => '¿Cómo evito que alguien me contacte?';

  @override
  String get settingsFaqCapsuleAnswer =>
      'Una foto con un título y una nota, fijada en el mapa donde la hiciste. Puedes elegir una fecha: hasta entonces, la cápsula sigue cerrada.';

  @override
  String get settingsFaqCapsuleQuestion => '¿Qué es una cápsula?';

  @override
  String get settingsFaqDeleteAnswer =>
      'Ajustes > Eliminar cuenta. Todo lo que creaste se borra y no se puede recuperar.';

  @override
  String get settingsFaqDeleteQuestion => '¿Cómo elimino mi cuenta?';

  @override
  String get settingsFaqFriendsAnswer =>
      'Busca su nombre de usuario en Amigos, escanea su código QR o comparte el enlace de tu perfil.';

  @override
  String get settingsFaqFriendsQuestion => '¿Cómo añado amigos?';

  @override
  String get settingsFaqNotificationsAnswer =>
      'Revisa Ajustes > Notificaciones: el teléfono debe permitir que Later te avise y las notificaciones push deben estar activadas. Las horas de silencio y los chats silenciados también bloquean los avisos.';

  @override
  String get settingsFaqNotificationsQuestion => 'No me llegan notificaciones';

  @override
  String get settingsFaqVisibilityAnswer =>
      'Lo eliges al crearla: solo tú (Privada), tus amigos (Amigos) o todo el mundo (Pública).';

  @override
  String get settingsFaqVisibilityQuestion => '¿Quién puede ver mis cápsulas?';

  @override
  String get settingsGoogleConfirmsNote =>
      'Google confirmará que eres tú: elige tu cuenta cuando te lo pida.';

  @override
  String get settingsHelp => 'Ayuda';

  @override
  String settingsHelpContactFooter(String email) {
    return 'Los correos enviados desde la app incluyen la versión de la app y datos de tu teléfono. También puedes escribirnos a $email.';
  }

  @override
  String get settingsHelpContactSupport => 'Contactar con soporte';

  @override
  String get settingsHelpCopied =>
      'Copiado. Pégalo en tu mensaje para nosotros.';

  @override
  String get settingsHelpCopyInfo => 'Copiar información de la app';

  @override
  String get settingsHelpDescription => 'Respuestas y formas de contactarnos';

  @override
  String settingsHelpNoEmailApp(String email) {
    return 'No hay ninguna app de correo. Escríbenos a $email';
  }

  @override
  String get settingsHelpReportProblem => 'Informar de un problema';

  @override
  String get settingsHelpSubjectProblem => 'Later: informe de un problema';

  @override
  String get settingsHelpSubjectQuestion => 'Later: pregunta';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageDescription =>
      'El idioma de la app y de tus notificaciones';

  @override
  String get settingsLanguageFooter =>
      'Las notificaciones de Later también llegarán en este idioma.';

  @override
  String get settingsLanguageSystem => 'Idioma del teléfono';

  @override
  String settingsLanguageSystemHint(String language) {
    return 'Ahora: $language';
  }

  @override
  String get settingsLogOut => 'Cerrar sesión';

  @override
  String get settingsLogOutConfirm => '¿Seguro que quieres cerrar sesión?';

  @override
  String get settingsMapAndCamera => 'Mapa y cámara';

  @override
  String get settingsMapData => 'Datos del mapa y licencias';

  @override
  String get settingsMapLookHybrid => 'Satélite con etiquetas';

  @override
  String get settingsMapLookSatellite => 'Satélite';

  @override
  String get settingsMapLookStandard => 'Estándar';

  @override
  String get settingsName => 'Nombre';

  @override
  String get settingsNameDescription =>
      'Así te verán en Later. Elige un nombre con el que tus amigos te reconozcan';

  @override
  String get settingsNameHint => 'Nuevo nombre';

  @override
  String get settingsNameUpdated => '¡Nombre actualizado!';

  @override
  String get settingsNotifications => 'Notificaciones';

  @override
  String get settingsNotificationsAchievements => 'Logros';

  @override
  String get settingsNotificationsAllow => 'Permitir notificaciones';

  @override
  String get settingsNotificationsBlockedFooter =>
      'Tu teléfono no permite que Later muestre notificaciones, así que no te llegará ninguna, elijas lo que elijas abajo.';

  @override
  String get settingsNotificationsCapsules => 'Nuevas cápsulas';

  @override
  String get settingsNotificationsCapsulesHint =>
      'De personas que sigues con las notificaciones activadas';

  @override
  String get settingsNotificationsComments => 'Comentarios';

  @override
  String get settingsNotificationsCommentsHint =>
      'En tus cápsulas y respuestas para ti';

  @override
  String get settingsNotificationsDescription => 'Elige de qué te avisa Later';

  @override
  String get settingsNotificationsFollowers => 'Nuevos seguidores';

  @override
  String get settingsNotificationsFriendRequests => 'Solicitudes de amistad';

  @override
  String get settingsNotificationsFriendRequestsHint => 'Recibidas y aceptadas';

  @override
  String get settingsNotificationsMessages => 'Mensajes';

  @override
  String get settingsNotificationsMuteHint =>
      'Silencia un chat concreto desde su menú en Mensajes.';

  @override
  String get settingsNotificationsNews => 'Novedades de Later';

  @override
  String get settingsNotificationsNewsHint => 'Anuncios ocasionales del equipo';

  @override
  String get settingsNotificationsOff => 'Desactivadas';

  @override
  String get settingsNotificationsOffInPhone =>
      'Desactivadas en los ajustes del teléfono';

  @override
  String get settingsNotificationsOn => 'Activadas';

  @override
  String get settingsNotificationsPreview => 'Mostrar el texto del mensaje';

  @override
  String get settingsNotificationsPreviewOff =>
      'Los avisos solo dicen «Nuevo mensaje»';

  @override
  String get settingsNotificationsPush => 'Notificaciones push';

  @override
  String get settingsNotificationsPushOff =>
      'No recibes notificaciones push de Later';

  @override
  String get settingsNotificationsReactions => 'Reacciones';

  @override
  String get settingsNotificationsSound => 'Sonido y vibración';

  @override
  String get settingsNotificationsStreak => 'Recordatorio de racha';

  @override
  String get settingsNotificationsVibrate => 'Vibración';

  @override
  String get settingsNotificationsVibrateNeedsSound => 'Va junto con el sonido';

  @override
  String get settingsPassword => 'Contraseña';

  @override
  String get settingsPasswordChanged => 'Contraseña cambiada';

  @override
  String get settingsPasswordConfirmsNote =>
      'Tu contraseña confirma que eres tú.';

  @override
  String get settingsPasswordCurrent => 'Contraseña actual';

  @override
  String get settingsPasswordDescription =>
      'Elige una contraseña que no uses en ningún otro sitio';

  @override
  String get settingsPasswordForgot => '¿Olvidaste tu contraseña?';

  @override
  String get settingsPasswordGoogleDescription => 'Inicias sesión con Google';

  @override
  String get settingsPasswordGoogleNote =>
      'Tu cuenta no tiene contraseña de Later: Google confirma que eres tú. Cambia tu contraseña en tu cuenta de Google.';

  @override
  String settingsPasswordNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nueva contraseña (mín. $count caracteres)',
      one: 'Nueva contraseña (mín. $count carácter)',
    );
    return '$_temp0';
  }

  @override
  String get settingsPasswordRepeat => 'Repite la nueva contraseña';

  @override
  String get settingsPasswordResetFailed =>
      'No se pudo enviar el enlace. Inténtalo de nuevo.';

  @override
  String settingsPasswordResetSent(String email) {
    return 'Te enviamos un enlace para restablecerla a $email';
  }

  @override
  String get settingsPermissionCamera => 'Cámara';

  @override
  String get settingsPermissionCameraDescription =>
      'Acceso a la cámara para crear cápsulas del tiempo';

  @override
  String get settingsPermissionDenied => 'Denegado';

  @override
  String get settingsPermissionGranted => 'Concedido';

  @override
  String get settingsPermissionLimited => 'Limitado';

  @override
  String get settingsPermissionLocation => 'Ubicación';

  @override
  String get settingsPermissionLocationDescription =>
      'Cápsulas cercanas y funciones basadas en la ubicación';

  @override
  String get settingsPermissionNotificationsDescription =>
      'Novedades sobre seguidores y cápsulas';

  @override
  String get settingsPermissionOpenSettings => 'Abrir ajustes';

  @override
  String get settingsPermissionPermanentlyDenied => 'Denegado para siempre';

  @override
  String get settingsPermissionProvisional => 'Provisional';

  @override
  String get settingsPermissionRequiredBody =>
      'Este permiso se ha denegado para siempre. Actívalo en los ajustes de tu dispositivo.';

  @override
  String get settingsPermissionRequiredTitle => 'Permiso necesario';

  @override
  String get settingsPermissionRestricted => 'Restringido';

  @override
  String get settingsPermissionRevokeBody =>
      'Para revocar este permiso, ve a los ajustes de tu dispositivo. Las funciones relacionadas de la app dejarán de funcionar.';

  @override
  String get settingsPermissionRevokeTitle => 'Revocar permiso';

  @override
  String get settingsPermissionsDescription =>
      'Qué puede usar Later en este teléfono';

  @override
  String get settingsPhotoQualityHigh => 'Alta (más nítida, más pesada)';

  @override
  String get settingsPhotoQualityStandard => 'Estándar (se envía más rápido)';

  @override
  String get settingsPlacesAlwaysContinue => 'Continuar';

  @override
  String get settingsPlacesAlwaysDenied =>
      'Permite la ubicación «Todo el tiempo» en Ajustes para activarlo.';

  @override
  String get settingsPlacesAlwaysMessage =>
      'Para avisarte de cápsulas y países con Later cerrada, Android debe dejarle usar tu ubicación siempre. Elige «Permitir todo el tiempo» a continuación.';

  @override
  String get settingsPlacesAlwaysTitle => 'Ubicación siempre';

  @override
  String get settingsPlacesCountry => 'Bienvenida a un nuevo país';

  @override
  String get settingsPlacesCountryHint =>
      'Tras dos horas en un país que visitas';

  @override
  String get settingsPlacesFooter =>
      'Tu teléfono comprueba dónde está cada media hora, incluso con Later cerrada. Later no guarda ni comparte tu ubicación.';

  @override
  String get settingsPlacesNearby => 'Cápsulas cerca de ti';

  @override
  String get settingsPlacesNearbyHint =>
      'A menos de 200 m de una que puedes abrir';

  @override
  String get settingsPlacesThisPhoneOnly => 'Solo este teléfono';

  @override
  String get settingsPrivacy => 'Privacidad';

  @override
  String get settingsPrivacyAchievements => 'Mostrar mis logros';

  @override
  String get settingsPrivacyAchievementsHint =>
      'Tus amigos los ven en tu perfil';

  @override
  String get settingsPrivacyApproximate => 'Ubicación aproximada';

  @override
  String get settingsPrivacyApproximateHint =>
      'Coloca las cápsulas nuevas a un kilómetro aproximado, no en el punto exacto';

  @override
  String get settingsPrivacyDescription =>
      'Qué ven los demás y cómo empiezan las cápsulas nuevas';

  @override
  String get settingsPrivacyFindByContacts => 'Me encuentran por mi correo';

  @override
  String get settingsPrivacyFindByContactsHint =>
      'Quien tenga tu correo en sus contactos puede verte como sugerencia. Solo se guarda una huella de una dirección confirmada.';

  @override
  String get settingsPrivacyFindByName => 'Encontrarme por nombre';

  @override
  String get settingsPrivacyFindByNameHint =>
      'Pueden buscar tu nombre. Por nombre de usuario, siempre.';

  @override
  String get settingsPrivacyNewCapsulesFooter =>
      'Puedes cambiar ambas opciones en cada cápsula al crearla.';

  @override
  String get settingsPrivacyReadReceipts => 'Confirmaciones de lectura';

  @override
  String get settingsPrivacyReadReceiptsHint =>
      'Si las desactivas, tus amigos no verán cuándo leíste sus mensajes y tú tampoco verás los suyos';

  @override
  String get settingsQuietFrom => 'Silencio desde';

  @override
  String get settingsQuietHours => 'Horas de silencio';

  @override
  String get settingsQuietHoursFooter =>
      'Sin notificaciones push durante estas horas. Los mensajes siguen llegando a la app.';

  @override
  String get settingsQuietHoursFrom => 'Desde';

  @override
  String get settingsQuietHoursUntil => 'Hasta';

  @override
  String get settingsQuietUntil => 'Silencio hasta';

  @override
  String get settingsSaveToGallery =>
      'Guardar las fotos de las cápsulas en la galería';

  @override
  String get settingsSaveToGalleryHint =>
      'En Pictures/Later, una vez creada la cápsula.';

  @override
  String get settingsSectionAccount => 'MI CUENTA';

  @override
  String get settingsSectionCamera => 'CÁMARA';

  @override
  String get settingsSectionContact => 'CONTACTO';

  @override
  String get settingsSectionDistances => 'DISTANCIAS';

  @override
  String get settingsSectionHow => 'CÓMO';

  @override
  String get settingsSectionMap => 'MAPA';

  @override
  String get settingsSectionMoreActivity => 'ACTIVIDAD';

  @override
  String get settingsSectionNewCapsules => 'CÁPSULAS NUEVAS';

  @override
  String get settingsSectionNotificationsPrivacy =>
      'NOTIFICACIONES Y PRIVACIDAD';

  @override
  String get settingsSectionNotifyAbout => 'AVÍSAME DE';

  @override
  String get settingsSectionPhotos => 'FOTOS';

  @override
  String get settingsSectionPlaces => 'LUGARES';

  @override
  String get settingsSectionQuestions => 'PREGUNTAS';

  @override
  String get settingsSectionQuietHours => 'HORAS DE SILENCIO';

  @override
  String get settingsSectionSize => 'TAMAÑO';

  @override
  String get settingsSectionSnowAmount => 'CANTIDAD';

  @override
  String get settingsSectionSnowSpeed => 'VELOCIDAD';

  @override
  String get settingsSectionStreak => 'RACHA';

  @override
  String get settingsSectionSupport => 'SOPORTE';

  @override
  String get settingsSectionTheme => 'TEMA';

  @override
  String get settingsSectionThisPhone => 'ESTE TELÉFONO';

  @override
  String get settingsSectionVisibility => 'QUÉ VEN LOS DEMÁS';

  @override
  String get settingsSignInEmail => 'Correo y contraseña';

  @override
  String get settingsSignInMethods => 'Métodos de inicio de sesión';

  @override
  String get settingsSizeFooter =>
      'Hace todo lo que hay en pantalla más pequeño o más grande, también el texto.';

  @override
  String get settingsSizeLarge => 'Grande';

  @override
  String get settingsSizeSmall => 'Pequeño';

  @override
  String get settingsSizeStandard => 'Estándar';

  @override
  String get settingsSnow => 'Nieve';

  @override
  String get settingsSnowAmountAuto => 'Automática';

  @override
  String get settingsSnowAmountAutoHint =>
      'Toda la que este teléfono pueda mostrar con fluidez';

  @override
  String get settingsSnowAmountHeavy => 'Mucha';

  @override
  String get settingsSnowAmountLight => 'Poca';

  @override
  String get settingsSnowAmountNormal => 'Normal';

  @override
  String get settingsSnowDescription =>
      'Cae desde el 1 de diciembre hasta finales de febrero';

  @override
  String get settingsSnowMotionReduced =>
      'Tu teléfono reduce las animaciones, así que no cae nieve.';

  @override
  String get settingsSnowMovement => 'Reaccionar al movimiento';

  @override
  String get settingsSnowMovementHint =>
      'Inclina el teléfono y la nieve se moverá con él. Gasta un poco más de batería.';

  @override
  String get settingsSnowOff => 'Desactivada';

  @override
  String get settingsSnowOn => 'Activada';

  @override
  String get settingsSnowPilesUp => 'La nieve se acumula';

  @override
  String get settingsSnowPilesUpHint =>
      'En el menú y en el campo de mensaje. Quítala con el dedo.';

  @override
  String get settingsSnowSpeedBrisk => 'Rápida';

  @override
  String get settingsSnowSpeedCalm => 'Tranquila';

  @override
  String get settingsSnowSpeedNormal => 'Normal';

  @override
  String get settingsSoon => 'Pronto';

  @override
  String get settingsStorageCache => 'Caché';

  @override
  String get settingsStorageClear => 'Borrar';

  @override
  String get settingsStorageClearCache => 'Borrar caché';

  @override
  String get settingsStorageClearConfirm =>
      '¿Borrar la caché? Las imágenes se volverán a cargar cuando las necesites.';

  @override
  String get settingsStorageCleared => 'Caché borrada';

  @override
  String get settingsStorageClearing => 'Borrando...';

  @override
  String get settingsStorageDescription =>
      'Espacio que ocupa Later en este teléfono';

  @override
  String get settingsStorageFooter =>
      'Fotos hechas o elegidas para cápsulas e imágenes cargadas desde internet. Tus cápsulas, chats y cuenta se quedan.';

  @override
  String get settingsStreakFooter =>
      'Solo este teléfono: el recordatorio llega desde este teléfono, incluso sin conexión, y no desde tus otros dispositivos.';

  @override
  String settingsStreakReminderHint(String time) {
    return 'Cada día a las $time, salvo si hoy ya cuenta una cápsula';
  }

  @override
  String get settingsStreakReminderTime => 'Hora';

  @override
  String settingsSupportInfoApp(String version) {
    return 'App: Later $version';
  }

  @override
  String settingsSupportInfoPhone(String system) {
    return 'Teléfono: $system';
  }

  @override
  String settingsSupportInfoUserId(String uid) {
    return 'ID de usuario: $uid';
  }

  @override
  String get settingsThemeDark => 'Oscuro';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeSystem => 'Igual que el teléfono';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsUnblock => 'Desbloquear';

  @override
  String get settingsUnblocking => 'Desbloqueando...';

  @override
  String get settingsUnitsKilometres => 'Kilómetros';

  @override
  String get settingsUnitsMiles => 'Millas';

  @override
  String get settingsUploadsWifiOnly => 'Subir solo con Wi-Fi';

  @override
  String get settingsUploadsWifiOnlyHint =>
      'Las cápsulas hechas sin Wi-Fi esperan en el teléfono hasta tener Wi-Fi.';

  @override
  String get settingsUsername => 'Nombre de usuario';

  @override
  String settingsUsernameAvailable(String username) {
    return '$username está libre';
  }

  @override
  String get settingsUsernameDescription =>
      'Así te encuentran y te añaden tus amigos en Later';

  @override
  String get settingsUsernameHint => 'Nuevo nombre de usuario';

  @override
  String settingsUsernameTaken(String username) {
    return '$username está ocupado';
  }

  @override
  String get settingsUsernameUpdated => '¡Nombre de usuario actualizado!';

  @override
  String get settingsVisibilityFriends => 'Amigos';

  @override
  String get settingsVisibilityFriendsHint => 'Solo tus amigos';

  @override
  String get settingsVisibilityPrivate => 'Privada';

  @override
  String get settingsVisibilityPrivateHint => 'Solo tú';

  @override
  String get settingsVisibilityPublic => 'Pública';

  @override
  String get settingsVisibilityPublicHint => 'Todos en el mapa';

  @override
  String get settingsYourPassword => 'Tu contraseña';

  @override
  String get stampChangePhoto => 'Cambiar foto';

  @override
  String get stampColour => 'Color';

  @override
  String get stampColourAny => 'Cualquier color';

  @override
  String get stampColourBlack => 'Negro';

  @override
  String get stampColourBlue => 'Azul';

  @override
  String get stampColourForest => 'Bosque';

  @override
  String get stampColourGreen => 'Verde';

  @override
  String get stampColourHex => 'Código de color';

  @override
  String get stampColourOrange => 'Naranja';

  @override
  String get stampColourPaper => 'Papel';

  @override
  String get stampColourRecent => 'Recientes';

  @override
  String get stampColourRed => 'Rojo';

  @override
  String get stampColourWhite => 'Blanco';

  @override
  String get stampColourYellow => 'Amarillo';

  @override
  String get stampDone => 'Listo';

  @override
  String get stampPreview => 'Vista previa';

  @override
  String get stampSaveFailed =>
      'No se pudo guardar tu sello. Inténtalo de nuevo.';

  @override
  String get stampSeenWhere =>
      'Tus amigos lo ven en tu postal y en su tarjeta de amigos';

  @override
  String get stampShapeClassic => 'Clásico';

  @override
  String get stampShapeLabel => 'Forma';

  @override
  String get stampShapePolaroid => 'Polaroid';

  @override
  String get stampShapeRound => 'Redondo';

  @override
  String get stampShapeRounded => 'Redondeado';

  @override
  String get stampShapeSoft => 'Suave';

  @override
  String get stampShapeTicket => 'Billete';

  @override
  String get stampTitle => 'Tu sello';

  @override
  String get stampsLater => 'Luego';

  @override
  String get stampsNew => 'Nuevo sello';

  @override
  String get stampsOpenPassport => 'Abrir pasaporte';

  @override
  String get stampsPageLabel => 'SELLOS';

  @override
  String stampsTownNumber(String town, String ordinal) {
    return '$town, tu $ordinal ciudad';
  }

  @override
  String get streakAtRisk =>
      'Hoy aún no cuenta: deja una cápsula antes de medianoche para mantener tu racha.';

  @override
  String get streakBest => 'Mejor racha';

  @override
  String streakDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String streakKeepHoursLeft(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Quedan $hours horas.',
      one: 'Queda 1 hora.',
    );
    return 'Crea una cápsula hoy para mantenerla. $_temp0';
  }

  @override
  String streakLongest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return 'La más larga: $_temp0';
  }

  @override
  String get streakMakeCapsule => 'Crear una cápsula';

  @override
  String get streakNoneTitle => 'Aún no hay racha';

  @override
  String get streakPageTitle => 'Racha';

  @override
  String streakRemindAt(String time) {
    return 'Recordarme a las $time';
  }

  @override
  String get streakReminderDenied =>
      'Permite las notificaciones de Later en los ajustes del teléfono para recibir el recordatorio';

  @override
  String streakReminderKeepBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Tu racha de $count días termina a medianoche. Una cápsula hoy la mantiene.',
      one:
          'Tu racha de 1 día termina a medianoche. Una cápsula hoy la mantiene.',
    );
    return '$_temp0';
  }

  @override
  String get streakReminderKeepTitle => 'Mantén tu racha';

  @override
  String get streakReminderPushOff =>
      'Las notificaciones están desactivadas en Ajustes';

  @override
  String get streakReminderStartTitle => '¿Una cápsula hoy?';

  @override
  String get streakReminderTimeTitle => 'Recordarme a las';

  @override
  String get streakSafe => 'Hoy cuenta. ¡Hasta mañana!';

  @override
  String get streakStartToday => 'Crea una cápsula hoy para empezar una racha';

  @override
  String get streakThisWeek => 'Esta semana';

  @override
  String get viewerChange => 'Cambiar';

  @override
  String get viewerCoverPhoto => 'Foto de portada';

  @override
  String get viewerStamp => 'Sello';

  @override
  String get viewerSwipeDown => 'Desliza hacia abajo para cerrar';

  @override
  String worldCapsules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cápsulas',
      one: '1 cápsula',
    );
    return '$_temp0';
  }

  @override
  String get worldTitle => 'Pasaporte';
}
