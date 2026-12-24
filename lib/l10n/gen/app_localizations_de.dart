// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get achievementAnimator => 'Animator';

  @override
  String achievementAnimatorGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Erstelle $count Loop-Kapseln',
      one: 'Erstelle 1 Loop-Kapsel',
    );
    return '$_temp0';
  }

  @override
  String get achievementChatterbox => 'Plaudertasche';

  @override
  String achievementChatterboxGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Schreibe $count Kommentare',
      one: 'Schreibe 1 Kommentar',
    );
    return '$_temp0';
  }

  @override
  String get achievementCollector => 'Sammler';

  @override
  String achievementCollectorGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Erstelle $count Kapseln',
      one: 'Erstelle 1 Kapsel',
    );
    return '$_temp0';
  }

  @override
  String get achievementCrowdPleaser => 'Publikumsliebling';

  @override
  String achievementCrowdPleaserGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Erhalte $count Reaktionen',
      one: 'Erhalte 1 Reaktion',
    );
    return '$_temp0';
  }

  @override
  String get achievementCurious => 'Neugierig';

  @override
  String achievementCuriousGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Öffne $count Kapseln von anderen',
      one: 'Öffne 1 Kapsel von anderen',
    );
    return '$_temp0';
  }

  @override
  String get achievementEarlyBird => 'Frühaufsteher';

  @override
  String achievementEarlyBirdGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Erstelle $count Kapseln zwischen 5 und 8 Uhr',
      one: 'Erstelle eine Kapsel zwischen 5 und 8 Uhr',
    );
    return '$_temp0';
  }

  @override
  String get achievementExplorer => 'Entdecker';

  @override
  String achievementExplorerGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hinterlasse Kapseln an $count verschiedenen Orten',
      one: 'Hinterlasse eine Kapsel an 1 Ort',
    );
    return '$_temp0';
  }

  @override
  String get achievementFirstCapsule => 'Erste Kapsel';

  @override
  String get achievementFirstCapsuleGoal => 'Erstelle deine erste Kapsel';

  @override
  String get achievementFriendly => 'Gesellig';

  @override
  String achievementFriendlyGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Finde $count Freunde',
      one: 'Finde 1 Freund',
    );
    return '$_temp0';
  }

  @override
  String get achievementNightOwl => 'Nachteule';

  @override
  String achievementNightOwlGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Erstelle $count Kapseln zwischen Mitternacht und 5 Uhr',
      one: 'Erstelle eine Kapsel zwischen Mitternacht und 5 Uhr',
    );
    return '$_temp0';
  }

  @override
  String get achievementOpenBook => 'Offenes Buch';

  @override
  String achievementOpenBookGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Teile $count öffentliche Kapseln',
      one: 'Teile 1 öffentliche Kapsel',
    );
    return '$_temp0';
  }

  @override
  String get achievementStreak => 'Feuer und Flamme';

  @override
  String achievementStreakGoal(int count) {
    return 'Halte eine Serie von $count Tagen';
  }

  @override
  String get achievementTraveler => 'Weltenbummler';

  @override
  String achievementTravelerGoal(String km) {
    return 'Lege $km km zwischen deinen Kapseln zurück';
  }

  @override
  String achievementsAllLevels(int count) {
    return 'Alle $count Stufen geschafft';
  }

  @override
  String achievementsCount(int done, int total) {
    return '$done von $total';
  }

  @override
  String get achievementsDescription =>
      'Freigeschaltet durch Nutzung von Later, nie durch Bezahlen';

  @override
  String get achievementsDone => 'Geschafft';

  @override
  String get achievementsGroupCapsules => 'Kapseln';

  @override
  String get achievementsGroupFriends => 'Freunde';

  @override
  String get achievementsGroupHabits => 'Gewohnheiten';

  @override
  String get achievementsGroupPlaces => 'Orte';

  @override
  String achievementsLevelPercent(int level, int percent) {
    return 'Stufe $level · $percent %';
  }

  @override
  String get achievementsNoneYet => 'Dein erster ist nur eine Kapsel entfernt.';

  @override
  String get achievementsNotStarted => 'Noch nicht begonnen';

  @override
  String achievementsPercent(int percent) {
    return '$percent %';
  }

  @override
  String achievementsProgressOf(String value, String goal, String left) {
    return '$value von $goal · noch $left';
  }

  @override
  String get achievementsSeePassport => 'Deine Länder im Pass ansehen';

  @override
  String achievementsStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Serie: $count Tage',
      one: 'Serie: 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get achievementsStreakKeep =>
      'Erstelle heute eine Kapsel, um sie zu halten';

  @override
  String get achievementsStreakTodayDone => 'Heute zählt schon';

  @override
  String achievementsTier(int tier, int tiers) {
    return 'Stufe $tier von $tiers';
  }

  @override
  String get achievementsTitle => 'Erfolge';

  @override
  String get appName => 'Later';

  @override
  String get authBackToLogin => 'Zurück zur Anmeldung';

  @override
  String get authContinueWithGoogle => 'Weiter mit Google';

  @override
  String get authCreateAccount => 'Konto erstellen';

  @override
  String get authEmailHint => 'E-Mail';

  @override
  String get authEnterEmail => 'Gib deine E-Mail-Adresse ein.';

  @override
  String get authEnterPassword => 'Gib dein Passwort ein.';

  @override
  String get authEntering => 'Deine Karte wird vorbereitet…';

  @override
  String get authErrorEmailInUse =>
      'Zu dieser E-Mail gibt es schon ein Konto. Melde dich an.';

  @override
  String get authErrorEmailTaken =>
      'Diese E-Mail-Adresse wird schon von einem anderen Konto verwendet.';

  @override
  String get authErrorInvalidCredential =>
      'E-Mail oder Passwort stimmt nicht. Versuch es noch einmal oder wähle ein neues Passwort.';

  @override
  String get authErrorInvalidEmail => 'Die E-Mail-Adresse ist ungültig.';

  @override
  String get authErrorMethodDisabled =>
      'Diese Anmeldemethode ist nicht aktiviert.';

  @override
  String get authErrorPickGoogleAccount =>
      'Bitte wähle das Google-Konto, mit dem du dich anmeldest.';

  @override
  String get authErrorRecentLogin =>
      'Bitte bestätige, dass du es bist, und versuche es erneut.';

  @override
  String get authErrorTooManyRequests =>
      'Zu viele Versuche. Bitte versuche es später erneut.';

  @override
  String get authErrorUserDisabled => 'Dieses Konto wurde deaktiviert.';

  @override
  String get authErrorWeakPassword => 'Das Passwort ist zu schwach.';

  @override
  String get authErrorWrongPassword => 'Falsches Passwort.';

  @override
  String get authForgotPassword => 'Passwort vergessen?';

  @override
  String get authGoToLogIn => 'Anmelden';

  @override
  String get authGoToSignUp => 'Konto erstellen';

  @override
  String get authGoogleFailed =>
      'Anmeldung mit Google fehlgeschlagen. Bitte versuche es erneut.';

  @override
  String get authHaveAccount => 'Schon ein Konto?';

  @override
  String get authHidePassword => 'Passwort verbergen';

  @override
  String get authIntroLeaveCaption => 'Krakau, 4. Dez.';

  @override
  String get authIntroLeaveText =>
      'Mach ein Foto, hefte es an den Ort und wähle, wer es öffnen darf.';

  @override
  String get authIntroLeaveTitle => 'Lass einen Moment\ndort, wo er war';

  @override
  String get authIntroOpenCaption => 'Wartet hier auf dich';

  @override
  String get authIntroOpenFriend => 'Bob ist 350 m entfernt';

  @override
  String get authIntroOpenText =>
      'Eine Kapsel wartet an ihrem Ort, bis zu einem Datum oder beides. Du entscheidest.';

  @override
  String get authIntroOpenTitle => 'Freunde öffnen ihn,\nwenn sie dort sind';

  @override
  String get authIntroPassportText =>
      'Hinterlasse Kapseln auf Reisen und sieh zu, wie sich dein Pass füllt.';

  @override
  String get authIntroPassportTitle => 'Jede Stadt ist ein\nStempel im Pass';

  @override
  String authLegalNotice(String terms, String privacy) {
    return 'Mit dem Fortfahren akzeptierst du die $terms und die $privacy';
  }

  @override
  String get authLinkOpenFailed => 'Die Seite konnte nicht geöffnet werden.';

  @override
  String get authLogInButton => 'Anmelden';

  @override
  String get authLoginSubtitle =>
      'Melde dich an, um deine Kapseln und die deiner Freunde zu sehen.';

  @override
  String get authLoginTitle => 'Willkommen zurück';

  @override
  String get authMailOpenFailed => 'Die E-Mail-App ließ sich nicht öffnen.';

  @override
  String get authNoAccount => 'Neu bei Later?';

  @override
  String get authOpenMail => 'E-Mails öffnen';

  @override
  String get authOr => 'oder';

  @override
  String authPasswordHelp(int count) {
    return 'Mindestens $count Zeichen. Ein paar Wörter hintereinander eignen sich gut.';
  }

  @override
  String get authPasswordHint => 'Passwort';

  @override
  String get authPasswordTooCommon =>
      'Dieses Passwort ist zu leicht zu erraten. Wähle ein anderes.';

  @override
  String authPasswordTooShort(int count) {
    return 'Verwende mindestens $count Zeichen.';
  }

  @override
  String get authPermissionCameraAllow => 'Kamera erlauben';

  @override
  String get authPermissionCameraText =>
      'Later nutzt die Kamera für die Fotos und Videos, die du hinterlässt.';

  @override
  String get authPermissionCameraTitle => 'Kapseln beginnen\nmit einem Foto';

  @override
  String get authPermissionLocationAllow => 'Standort erlauben';

  @override
  String get authPermissionLocationText =>
      'Dein Standort heftet eine Kapsel dort an, wo du bist, und findet die in der Nähe. Nur während du Later nutzt.';

  @override
  String get authPermissionLocationTitle => 'Eine Kapsel lebt\nan einem Ort';

  @override
  String get authPermissionNotNow => 'Nicht jetzt';

  @override
  String get authPermissionNotificationsAllow => 'Mitteilungen erlauben';

  @override
  String get authPermissionNotificationsText =>
      'Eine Nachricht, wenn dir ein Freund eine Kapsel hinterlässt, schreibt oder folgt.';

  @override
  String get authPermissionNotificationsTitle =>
      'Erfahre, wenn eine\nKapsel auf dich wartet';

  @override
  String get authPrivacyPolicy => 'Datenschutzerklärung';

  @override
  String get authProfileChangeLater => 'Beides kannst du später ändern.';

  @override
  String get authProfileErrorText =>
      'Prüfe deine Verbindung und versuch es noch einmal.';

  @override
  String get authProfileErrorTitle => 'Profil konnte nicht geladen werden';

  @override
  String get authProfileSubtitle =>
      'Wähle, wie deine Freunde dich sehen und finden.';

  @override
  String get authProfileTitle => 'Fast geschafft';

  @override
  String get authResetDescription =>
      'Gib deine E-Mail ein und wir schicken dir einen Link für ein neues.';

  @override
  String get authResetNoEmail =>
      'Keine E-Mail? Schau im Spam nach oder sende sie erneut';

  @override
  String authResetNoEmailIn(String time) {
    return 'Keine E-Mail? Schau im Spam nach oder sende sie in $time erneut';
  }

  @override
  String get authResetSend => 'Link senden';

  @override
  String authResetSentText(String email) {
    return 'Falls es für $email ein Later-Konto gibt, ist ein Link für ein neues Passwort unterwegs.';
  }

  @override
  String get authResetSentTitle => 'Schau in dein Postfach';

  @override
  String get authResetTitle => 'Passwort vergessen?';

  @override
  String get authSendAgain => 'Erneut senden';

  @override
  String authSendAgainIn(String time) {
    return 'Erneut senden in $time';
  }

  @override
  String get authShowPassword => 'Passwort anzeigen';

  @override
  String get authSignInAgain => 'Bitte melde dich erneut an.';

  @override
  String get authSignupSubtitle => 'Das dauert eine Minute.';

  @override
  String get authSignupTitle => 'Konto erstellen';

  @override
  String authStepOf(int step, int total) {
    return 'Schritt $step von $total';
  }

  @override
  String get authStrengthCommon => 'Leicht zu erraten';

  @override
  String get authStrengthFair => 'Passables Passwort';

  @override
  String get authStrengthGood => 'Gutes Passwort';

  @override
  String get authStrengthShort => 'Zu kurz';

  @override
  String get authStrengthStrong => 'Starkes Passwort';

  @override
  String get authTermsOfUse => 'Nutzungsbedingungen';

  @override
  String get authVerifyDone => 'Deine E-Mail ist bestätigt.';

  @override
  String get authVerifySent => 'Gesendet. Schau in deinen Posteingang.';

  @override
  String authVerifyText(String email) {
    return 'Wir haben einen Link an $email geschickt. Öffne ihn, um zu bestätigen, dass du es bist.';
  }

  @override
  String get authVerifyTitle => 'Bestätige deine E-Mail';

  @override
  String get capsulesAdjust => 'Anpassen';

  @override
  String get capsulesAdjustHint => 'Mit einem Tipp öffnet sich das ganze Foto.';

  @override
  String get capsulesAdjustTitle =>
      'Ziehen zum Verschieben, zwei Finger zum Zoomen';

  @override
  String get capsulesApproxOffForHere =>
      'Aus: Nur hier öffnen braucht den genauen Ort';

  @override
  String get capsulesAuthorChip => 'Autor';

  @override
  String capsulesBlockAuthor(String name) {
    return '$name blockieren';
  }

  @override
  String capsulesBy(String name) {
    return 'Von $name';
  }

  @override
  String capsulesByWith(String name, String others) {
    return '$name mit $others';
  }

  @override
  String get capsulesCalendarNext => 'Nächster Monat';

  @override
  String get capsulesCalendarPrevious => 'Vorheriger Monat';

  @override
  String get capsulesCameraAccessDenied =>
      'Erlaube den Kamerazugriff in den Einstellungen, um ein Foto aufzunehmen';

  @override
  String get capsulesCameraExposure => 'Helligkeit';

  @override
  String get capsulesCameraFlashAuto => 'Blitz automatisch';

  @override
  String get capsulesCameraFlashAutoBadge => 'A';

  @override
  String get capsulesCameraFlashOff => 'Blitz aus';

  @override
  String get capsulesCameraFlashOn => 'Blitz an';

  @override
  String get capsulesCameraFlashTorch => 'Licht an';

  @override
  String get capsulesCameraFlashTorchBadge => 'L';

  @override
  String get capsulesCameraGrid => 'Raster';

  @override
  String get capsulesCameraHoldForLoop => 'Halten für einen Loop';

  @override
  String get capsulesCameraLoopRelease => 'Loslassen zum Beenden';

  @override
  String get capsulesCameraModeLoop => 'Loop';

  @override
  String get capsulesCameraModePhoto => 'Foto';

  @override
  String get capsulesCameraStartFailed =>
      'Die Kamera konnte nicht gestartet werden';

  @override
  String get capsulesCameraStartLoop => 'Loop starten';

  @override
  String get capsulesCameraStopLoop => 'Loop stoppen';

  @override
  String get capsulesCameraSwitch => 'Kamera wechseln';

  @override
  String get capsulesCameraTakePhoto => 'Foto aufnehmen';

  @override
  String get capsulesCameraTakePhotoOrLoop =>
      'Foto aufnehmen. Halten für einen Loop';

  @override
  String get capsulesCameraTapForLoop =>
      'Tippen zum Starten, nochmal zum Stoppen';

  @override
  String capsulesCameraTimerHint(int seconds) {
    return 'Foto in $seconds s';
  }

  @override
  String get capsulesCameraTimerOff => 'Timer aus';

  @override
  String capsulesCameraTimerOn(int seconds) {
    return 'Timer, $seconds Sekunden';
  }

  @override
  String capsulesCameraTimerSeconds(int seconds) {
    return '${seconds}s';
  }

  @override
  String get capsulesCameraUnavailable => 'Keine Kamera verfügbar';

  @override
  String capsulesCameraZoomTo(String zoom) {
    return 'Zoom $zoom×';
  }

  @override
  String get capsulesCoAuthorsDone => 'Fertig';

  @override
  String get capsulesCoAuthorsPick => 'Mit wem du sie gemacht hast';

  @override
  String capsulesCoAuthorsTooMany(int count) {
    return 'Höchstens $count Mitautoren';
  }

  @override
  String get capsulesColorBlue => 'Blau';

  @override
  String get capsulesColorGreen => 'Grün';

  @override
  String get capsulesColorOrange => 'Orange';

  @override
  String get capsulesColorPurple => 'Lila';

  @override
  String get capsulesColorRed => 'Rot';

  @override
  String get capsulesColorYellow => 'Gelb';

  @override
  String get capsulesCommentDelete => 'Kommentar löschen';

  @override
  String get capsulesCommentDeleteConfirm => 'Diesen Kommentar löschen?';

  @override
  String get capsulesCommentDeleteFailed =>
      'Der Kommentar konnte nicht gelöscht werden';

  @override
  String get capsulesCommentFailed =>
      'Dein Kommentar konnte nicht gesendet werden';

  @override
  String get capsulesCommentHint => 'Kommentar schreiben...';

  @override
  String get capsulesCommentTooLong =>
      'Kommentare dürfen höchstens 500 Zeichen lang sein';

  @override
  String get capsulesComments => 'Kommentare';

  @override
  String get capsulesCommentsEarlier => 'Frühere Kommentare zeigen';

  @override
  String get capsulesCommentsEmpty => 'Noch keine Kommentare';

  @override
  String get capsulesCommentsEmptyHint => 'Schreib als Erstes etwas.';

  @override
  String capsulesCommentsEmptyHintFor(String name) {
    return '$name sieht, was du hier schreibst.';
  }

  @override
  String capsulesCommentsPill(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kommentare · $count',
      zero: 'Kommentieren',
    );
    return '$_temp0';
  }

  @override
  String get capsulesComposerDone => 'Fertig';

  @override
  String get capsulesComposerTitle => 'Beschreibung';

  @override
  String get capsulesCopied => 'Kopiert';

  @override
  String get capsulesCopyText => 'Text kopieren';

  @override
  String get capsulesCreationAllowComments => 'Kommentare erlauben';

  @override
  String get capsulesCreationAllowReactions => 'Reaktionen erlauben';

  @override
  String get capsulesCreationAnytime => 'Jederzeit';

  @override
  String get capsulesCreationApproximate => 'Ungefährer Standort';

  @override
  String get capsulesCreationApproximateHint =>
      'Etwa einen Kilometer daneben, nicht genau';

  @override
  String get capsulesCreationCoAuthors => 'Gemacht mit';

  @override
  String capsulesCreationCoAuthorsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Freunde',
      one: '1 Freund',
    );
    return '$_temp0';
  }

  @override
  String get capsulesCreationCoAuthorsNone => 'Nur ich';

  @override
  String get capsulesCreationColor => 'Farbe';

  @override
  String get capsulesCreationDescriptionHint => 'Beschreibung hinzufügen...';

  @override
  String get capsulesCreationLeftToday =>
      'Heute hinterlassen · jederzeit zu öffnen';

  @override
  String get capsulesCreationLeftTodayHere =>
      'Heute hinterlassen · öffnet sich hier';

  @override
  String capsulesCreationLeftTodayOpens(String date) {
    return 'Heute hinterlassen · öffnet sich am $date';
  }

  @override
  String capsulesCreationLeftTodayOpensHere(String date) {
    return 'Heute hinterlassen · öffnet sich am $date, hier';
  }

  @override
  String get capsulesCreationOpenAt => 'Wie sie sich öffnet';

  @override
  String get capsulesCreationOptions => 'Optionen';

  @override
  String get capsulesCreationPrivacy => 'Wer sie sieht';

  @override
  String get capsulesCreationRetake => 'Neu aufnehmen';

  @override
  String get capsulesCreationSettings => 'Einstellungen';

  @override
  String get capsulesCreationShowAuthor => 'Meinen Namen zeigen';

  @override
  String get capsulesCreationShowAuthorHint =>
      'Andere sehen, wer sie hinterlassen hat';

  @override
  String get capsulesCreationSpeed => 'Tempo';

  @override
  String get capsulesCreationSubmit => 'Kapsel erstellen';

  @override
  String get capsulesCreationTitle => 'Neue Kapsel';

  @override
  String get capsulesCreationTitleHint => 'Titel...';

  @override
  String capsulesDatesLeft(String date) {
    return 'Hinterlassen am $date';
  }

  @override
  String capsulesDatesLeftOpened(String left, String opened) {
    return 'Hinterlassen am $left · geöffnet am $opened';
  }

  @override
  String get capsulesDefaultTitle => 'Kapsel';

  @override
  String get capsulesDeleteCapsule => 'Kapsel löschen';

  @override
  String get capsulesDraftBadge => 'Unfertig';

  @override
  String get capsulesDraftContinue => 'Weiter';

  @override
  String get capsulesDraftDiscard => 'Unfertige Kapsel verwerfen';

  @override
  String capsulesDraftOpens(String date) {
    return 'öffnet sich am $date';
  }

  @override
  String get capsulesDraftTitle => 'Unfertige Kapsel';

  @override
  String get capsulesErrorHereUnavailable =>
      'Nur hier öffnen ist noch nicht verfügbar. Wähle Überall und versuche es noch einmal.';

  @override
  String get capsulesErrorNoLocation =>
      'Wir konnten deinen Standort nicht ermitteln';

  @override
  String get capsulesErrorSaveFailed =>
      'Die Kapsel konnte nicht gespeichert werden';

  @override
  String get capsulesErrorSavedNotSent =>
      'Die Kapsel wurde gespeichert, aber nicht gesendet. Tippe noch einmal auf den Button, um es erneut zu versuchen.';

  @override
  String capsulesForFriendTitle(String name) {
    return 'Eine Kapsel für $name';
  }

  @override
  String capsulesFrameRemove(int number) {
    return 'Bild $number entfernen';
  }

  @override
  String get capsulesFramesHint => 'halten und ziehen';

  @override
  String get capsulesFramesTitle => 'Bilder';

  @override
  String get capsulesHideReplies => 'Ausblenden';

  @override
  String get capsulesHowAnytimeHint => 'Öffne sie, wann du willst';

  @override
  String get capsulesHowAnywhere => 'Überall';

  @override
  String get capsulesHowAnywhereHint => 'Wo auch immer du gerade bist';

  @override
  String get capsulesHowHere => 'Nur wenn ich wieder hier bin';

  @override
  String get capsulesHowHereHint => 'Im Umkreis von 150 m um diesen Ort';

  @override
  String get capsulesHowPick => 'Datum wählen';

  @override
  String get capsulesHowPickHint => 'Wähle einen Tag im Kalender';

  @override
  String get capsulesHowSummaryAnytime =>
      'Jederzeit zu öffnen. Sie bleibt auf der Karte, wo du sie hinterlassen hast.';

  @override
  String get capsulesHowSummaryAnytimeHere =>
      'Öffnet sich jederzeit, aber nur im Umkreis von 150 m um diesen Ort.';

  @override
  String capsulesHowSummaryDate(String date) {
    return 'Öffnet sich am $date. Sie bleibt auf der Karte, wo du sie hinterlassen hast.';
  }

  @override
  String capsulesHowSummaryDateHere(String date) {
    return 'Öffnet sich am $date, nur im Umkreis von 150 m um diesen Ort.';
  }

  @override
  String get capsulesHowTitle => 'Wie öffnet sie sich?';

  @override
  String get capsulesHowWhen => 'Wann';

  @override
  String get capsulesHowWhere => 'Wo';

  @override
  String get capsulesLeaveCoAuthors => 'Mich als Mitautor entfernen';

  @override
  String get capsulesLeftCoAuthors => 'Du bist kein Mitautor mehr';

  @override
  String get capsulesLinkNotShared => 'Diese Kapsel ist nicht mit dir geteilt';

  @override
  String capsulesLoopBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Loop · $count Bilder',
      one: 'Loop · 1 Bild',
    );
    return '$_temp0';
  }

  @override
  String get capsulesLoopMark => 'Loop';

  @override
  String get capsulesMore => 'Mehr';

  @override
  String get capsulesOpenInMonth => 'In einem Monat';

  @override
  String get capsulesOpenInYear => 'In einem Jahr';

  @override
  String get capsulesPinBack => 'Zurück zu mir';

  @override
  String get capsulesPinHint =>
      'Zieh die Karte, um die Kapsel genau zu setzen, bis 1 km.';

  @override
  String get capsulesPinTitle => 'Pin verschieben';

  @override
  String get capsulesPinTooFar =>
      'Eine Kapsel bleibt höchstens 1 km von dir entfernt.';

  @override
  String get capsulesPinUse => 'Hier setzen';

  @override
  String get capsulesQueued =>
      'Auf deinem Handy gespeichert. Wird hochgeladen, sobald du wieder online bist.';

  @override
  String get capsulesQuickReply => 'Dem Autor antworten';

  @override
  String get capsulesQuickReplyAttached => 'geht mit deiner Nachricht mit';

  @override
  String capsulesQuickReplyHint(String name) {
    return 'Schreib $name…';
  }

  @override
  String capsulesQuickReplySent(String name) {
    return 'An $name gesendet';
  }

  @override
  String capsulesReactWith(String emoji) {
    return 'Mit $emoji reagieren';
  }

  @override
  String get capsulesReactionFailed =>
      'Deine Reaktion konnte nicht gespeichert werden';

  @override
  String get capsulesReply => 'Antworten';

  @override
  String capsulesReplyTo(String name) {
    return '$name antworten';
  }

  @override
  String capsulesReplyingTo(String name) {
    return 'Antwort an $name';
  }

  @override
  String get capsulesReport => 'Melden';

  @override
  String get capsulesReportAbuse => 'Belästigung oder Hass';

  @override
  String get capsulesReportCapsule => 'Kapsel melden';

  @override
  String get capsulesReportHint =>
      'Das Later-Team sieht es sich an. Der Autor erfährt nicht, wer es gemeldet hat.';

  @override
  String get capsulesReportNudity => 'Nacktheit';

  @override
  String get capsulesReportOther => 'Etwas anderes';

  @override
  String get capsulesReportPrivacy => 'Private Informationen';

  @override
  String get capsulesReportSent =>
      'Danke für den Hinweis. Das Later-Team sieht es sich an.';

  @override
  String get capsulesReportSpam => 'Spam';

  @override
  String get capsulesReportTitle => 'Was stimmt damit nicht?';

  @override
  String get capsulesReportViolence => 'Gewalt';

  @override
  String capsulesSeeReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Antworten ansehen',
      one: '$count Antwort ansehen',
    );
    return '$_temp0';
  }

  @override
  String get capsulesShare => 'Teilen';

  @override
  String capsulesShareMessage(String title, String link) {
    return 'Eine Zeitkapsel in Later: $title\n$link';
  }

  @override
  String get capsulesShowOnMap => 'Auf der Karte zeigen';

  @override
  String get capsulesSpeedFast => 'Schnell';

  @override
  String get capsulesSpeedNormal => 'Normal';

  @override
  String get capsulesSpeedSlow => 'Langsam';

  @override
  String get capsulesTo => 'An';

  @override
  String get capsulesUnsealAlmost => 'Fast…';

  @override
  String get capsulesUnsealInside => 'Da ist etwas drin';

  @override
  String get capsulesUnsealKeep => 'Weiterdrehen…';

  @override
  String capsulesUnsealOpen(String date) {
    return 'ÖFFNEN $date';
  }

  @override
  String get capsulesUnsealPlate => 'ZEITKAPSEL';

  @override
  String capsulesUnsealSealed(String date) {
    return 'VERSIEGELT $date';
  }

  @override
  String get capsulesUnsealTouch => 'Tippe auf den Deckel';

  @override
  String get capsulesUnsealTurn => 'Dreh ihn auf';

  @override
  String get capsulesUnsealTurnHint =>
      'Zeichne Kreise auf dem Deckel, gegen den Uhrzeigersinn';

  @override
  String get capsulesUnsealUnroll => 'Roll sie auf';

  @override
  String get capsulesUnsealUnrollHint => 'Zieh die Rolle nach unten';

  @override
  String get capsulesWhoEveryone => 'Alle';

  @override
  String get capsulesWhoFriends => 'Freunde';

  @override
  String get capsulesWhoOnlyMe => 'Nur ich';

  @override
  String capsulesWith(String names) {
    return 'Mit $names';
  }

  @override
  String capsulesWrapFrom(String name) {
    return 'Von $name';
  }

  @override
  String get capsulesWrapFromYou => 'Von dir';

  @override
  String get capsulesWrapOpen => 'Kapsel öffnen';

  @override
  String capsulesWrapWaited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage gewartet',
      one: '1 Tag gewartet',
    );
    return '$_temp0';
  }

  @override
  String get capsulesYou => 'Du';

  @override
  String get commonBack => 'Zurück';

  @override
  String get commonCancel => 'Abbrechen';

  @override
  String commonCharCounter(int count, int max) {
    return '$count / $max';
  }

  @override
  String get commonConfirm => 'Bestätigen';

  @override
  String get commonContinue => 'Weiter';

  @override
  String get commonDelete => 'Löschen';

  @override
  String get commonErrorGeneric =>
      'Etwas ist schiefgelaufen. Bitte versuche es erneut.';

  @override
  String get commonLoading => 'Wird geladen...';

  @override
  String commonNewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neu',
      one: '$count neu',
    );
    return '$_temp0';
  }

  @override
  String get commonNoConnection =>
      'Keine Verbindung. Bitte versuche es erneut.';

  @override
  String get commonRetry => 'Erneut versuchen';

  @override
  String get commonSave => 'Speichern';

  @override
  String get commonSearchHint => 'Suchen...';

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
  String get commonSlowLoading =>
      'Lädt noch. Die Verbindung scheint langsam zu sein.';

  @override
  String get commonTapToRetry => 'Zum Wiederholen tippen';

  @override
  String get commonUndo => 'Rückgängig';

  @override
  String get commonUnknownUser => 'Unbekannter Nutzer';

  @override
  String get commonUnknownUsername => 'unbekannt';

  @override
  String get commonUntitled => 'Ohne Titel';

  @override
  String get commonUsernameRequired => 'Gib einen Benutzernamen ein';

  @override
  String get commonUsernameRules =>
      'Verwende 3 bis 30 Buchstaben (a–z), Ziffern, Punkte, Bindestriche oder Unterstriche';

  @override
  String get commonUsernameTaken => 'Dieser Benutzername ist schon vergeben';

  @override
  String get editProfileAboutYou => 'Über dich';

  @override
  String get editProfileAdd => 'Hinzufügen';

  @override
  String get editProfileChange => 'Ändern';

  @override
  String get editProfileCover => 'Titelbild';

  @override
  String get editProfileHomeTown => 'Heimatort';

  @override
  String get editProfileHomeTownFailed =>
      'Dein Heimatort konnte nicht gespeichert werden. Bitte versuche es erneut.';

  @override
  String get editProfileHomeTownHint => 'Warschau';

  @override
  String get editProfileHomeTownNote =>
      'Steht auf deiner Postkarte und in deinem Reisepass.';

  @override
  String get editProfileHomeTownUpdated => 'Heimatstadt aktualisiert';

  @override
  String get editProfilePhoto => 'Dein Foto';

  @override
  String get editProfileStamp => 'Briefmarke';

  @override
  String editProfileStampValue(String shape, String colour) {
    return '$shape · $colour';
  }

  @override
  String get editProfileTitle => 'Profil bearbeiten';

  @override
  String get editProfileYourPostcard => 'Deine Postkarte';

  @override
  String get failureNotFound => 'Dieses Element gibt es nicht mehr.';

  @override
  String get failurePermission => 'Das darfst du nicht.';

  @override
  String get followersEmptyHint =>
      'Hier erscheinen die Leute, die deinen Kapseln folgen.';

  @override
  String get followersEmptyHintOther =>
      'Hier erscheinen die Leute, die den Kapseln dieser Person folgen.';

  @override
  String get followersEmptyTitle => 'Noch keine Follower';

  @override
  String get followingEmptyHint =>
      'Hier erscheinen die Leute, denen du folgst.';

  @override
  String get followingEmptyHintOther =>
      'Hier erscheinen die Leute, denen diese Person folgt.';

  @override
  String get followingEmptyTitle => 'Folgt noch niemandem';

  @override
  String get friendsAccept => 'Annehmen';

  @override
  String get friendsAcceptRequestLabel => 'Freundschaftsanfrage annehmen';

  @override
  String get friendsAdd => 'Freund hinzufügen';

  @override
  String get friendsAddPlus => '+ Hinzufügen';

  @override
  String get friendsAddTitle => 'Freunde hinzufügen';

  @override
  String get friendsAskedToBeFriend => 'Möchten mit dir befreundet sein';

  @override
  String get friendsBlock => 'Blockieren';

  @override
  String friendsBlockConfirmBody(String name) {
    return '$name sieht dein Profil und deine Kapseln nicht mehr und kann dir nicht schreiben. Entblocken kannst du in den Einstellungen unter Blockierte Nutzer.';
  }

  @override
  String friendsBlockConfirmTitle(String name) {
    return '$name blockieren?';
  }

  @override
  String friendsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Freunde',
      one: '1 Freund',
    );
    return '$_temp0';
  }

  @override
  String get friendsDone => 'Fertig';

  @override
  String get friendsEdit => 'Bearbeiten';

  @override
  String get friendsEmpty => 'Du hast noch keine Freunde hinzugefügt';

  @override
  String get friendsEmptyHint =>
      'Suche nach @Benutzername oder scanne den QR-Code eines Freundes. Leute, die deine Freunde kennen, erscheinen hier.';

  @override
  String get friendsErrorAcceptRequest =>
      'Anfrage konnte nicht angenommen werden';

  @override
  String get friendsErrorBlock => 'Blockieren hat nicht geklappt';

  @override
  String get friendsErrorCancelRequest =>
      'Anfrage konnte nicht zurückgezogen werden';

  @override
  String get friendsErrorFollow => 'Folgen hat nicht geklappt';

  @override
  String get friendsErrorLoadUsers => 'Nutzer konnten nicht geladen werden';

  @override
  String get friendsErrorRejectRequest =>
      'Anfrage konnte nicht abgelehnt werden';

  @override
  String get friendsErrorRemoveFriend => 'Entfernen hat nicht geklappt';

  @override
  String get friendsErrorSendRequest =>
      'Freundschaftsanfrage konnte nicht gesendet werden';

  @override
  String get friendsErrorUnblock =>
      'Blockierung konnte nicht aufgehoben werden';

  @override
  String get friendsErrorUnfollow => 'Entfolgen hat nicht geklappt';

  @override
  String get friendsFindByUsernameHint =>
      'Suche nach @Nutzername oder scanne den QR-Code eines Freundes. Hier erscheinen Leute, die deine Freunde kennen.';

  @override
  String get friendsFollow => 'Folgen';

  @override
  String friendsFollowRow(String name) {
    return 'Benachrichtigungen zu Kapseln von $name';
  }

  @override
  String get friendsFollowed =>
      'Du folgst jetzt! Du bekommst Benachrichtigungen über neue Kapseln';

  @override
  String get friendsFollowing => 'Gefolgt';

  @override
  String get friendsFriendCapsulesEmpty =>
      'Hier erscheinen die Kapseln deines Freundes';

  @override
  String get friendsFriendCapsulesTitle => 'Kapseln deines Freundes';

  @override
  String get friendsFromContacts => 'Aus deinen Kontakten';

  @override
  String get friendsFromContactsDenied =>
      'Dafür braucht Later Zugriff auf deine Kontakte';

  @override
  String get friendsFromContactsExplain =>
      'Later liest die E-Mail-Adressen in den Kontakten auf diesem Telefon und sendet nur verschlüsselte Fingerabdrücke davon. Du siehst die Leute, die gefunden werden wollen; aus deinen Kontakten wird nichts gespeichert. Einmal pro Stunde.';

  @override
  String get friendsFromContactsFailed => 'Die Suche hat gerade nicht geklappt';

  @override
  String get friendsFromContactsGo => 'Freunde suchen';

  @override
  String get friendsFromContactsNone =>
      'Noch keiner deiner Kontakte ist in Later auffindbar';

  @override
  String get friendsFromContactsTooSoon =>
      'Du hast gerade erst gesucht. Versuch es in einer Stunde.';

  @override
  String get friendsHideSuggestionLabel => 'Vorschlag ausblenden';

  @override
  String friendsMoreFor(String name) {
    return 'Mehr zu $name';
  }

  @override
  String friendsMutualCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gemeinsame Freunde',
      one: '1 gemeinsamer Freund',
    );
    return '$_temp0';
  }

  @override
  String get friendsMyFriendsTitle => 'Meine Freunde';

  @override
  String get friendsMyProfile => 'Mein Profil';

  @override
  String get friendsNoMatches => 'Keine Freunde passen zu deiner Suche';

  @override
  String get friendsNoRequestsHint =>
      'Wenn dir jemand eine Freundschaftsanfrage schickt, erscheint sie hier';

  @override
  String get friendsNoSuggestions => 'Keine weiteren Vorschläge';

  @override
  String get friendsNotNow => 'Nicht jetzt';

  @override
  String get friendsOpenChat => 'Chat öffnen';

  @override
  String get friendsPeopleYouMayKnow => 'Leute, die du kennen könntest';

  @override
  String friendsPinSheetCount(int pinned, int max) {
    return '$pinned von $max angeheftet';
  }

  @override
  String get friendsPinSheetSearch => 'Freund finden';

  @override
  String get friendsPinSheetTitle => 'An dein Profil heften';

  @override
  String get friendsPinToProfile => 'An mein Profil heften';

  @override
  String get friendsPinnedOnProfile => 'Auf deinem Profil angeheftet';

  @override
  String get friendsQrHint => 'Auf einen Later-Code richten';

  @override
  String get friendsQrInvalid =>
      'Ungültiger QR-Code. Scanne den QR-Code eines Later-Profils.';

  @override
  String get friendsQrTitle => 'QR-Code scannen';

  @override
  String get friendsReject => 'Ablehnen';

  @override
  String get friendsRemoveAction => 'Entfernen';

  @override
  String friendsRemoveConfirmBody(String name) {
    return 'Du kannst $name später wieder hinzufügen.';
  }

  @override
  String friendsRemoveConfirmTitle(String name) {
    return '$name aus deinen Freunden entfernen?';
  }

  @override
  String get friendsRemoveFriend => 'Freund entfernen';

  @override
  String get friendsReport => 'Melden';

  @override
  String get friendsRequestAccepted => 'Freundschaftsanfrage angenommen!';

  @override
  String get friendsRequestAlreadyExists =>
      'Du hast schon eine Freundschaftsanfrage gesendet';

  @override
  String get friendsRequestCancelled => 'Freundschaftsanfrage zurückgezogen';

  @override
  String get friendsRequestRejected => 'Freundschaftsanfrage abgelehnt';

  @override
  String get friendsRequestSent => 'Freundschaftsanfrage gesendet!';

  @override
  String get friendsRequested => 'Angefragt';

  @override
  String get friendsRequestsEmptySubtitle =>
      'Wenn jemand deine Freundschaft anfragt, erscheint es hier';

  @override
  String get friendsRequestsEmptyTitle => 'Noch keine Anfragen';

  @override
  String friendsRequestsReceivedTabCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Erhalten ($count)',
      zero: 'Erhalten',
    );
    return '$_temp0';
  }

  @override
  String friendsRequestsSentTabCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gesendet ($count)',
      zero: 'Gesendet',
    );
    return '$_temp0';
  }

  @override
  String friendsRequestsTab(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Anfragen ($count)',
      zero: 'Anfragen',
    );
    return '$_temp0';
  }

  @override
  String get friendsRequestsTitle => 'Freundschaftsanfragen';

  @override
  String get friendsScanTile => 'Code eines Freundes scannen';

  @override
  String get friendsSearchHint => 'Freunde durchsuchen';

  @override
  String get friendsSearchPeopleHint => 'Name oder @Nutzername';

  @override
  String get friendsSearchResults => 'Gefunden';

  @override
  String get friendsSendCapsule => 'Kapsel senden';

  @override
  String get friendsSendRequestLabel => 'Freundschaftsanfrage senden';

  @override
  String get friendsSentByYou => 'Von dir gesendet';

  @override
  String get friendsSentEmptySubtitle =>
      'Hier siehst du die Freundschaftsanfragen,\ndie du sendest';

  @override
  String get friendsSentEmptyTitle => 'Keine gesendeten Anfragen';

  @override
  String get friendsShareCardTile => 'Deine Later-Karte teilen';

  @override
  String get friendsShareProfile => 'Profil teilen';

  @override
  String friendsShareTheirCard(String name) {
    return 'Karte von $name teilen';
  }

  @override
  String get friendsSuggestedTab => 'Vorschläge';

  @override
  String get friendsSuggestionRemoved => 'Vorschlag aus der Liste entfernt!';

  @override
  String get friendsThisIsYou => 'Das ist dein Konto';

  @override
  String get friendsUnfollowed => 'Du folgst dieser Person nicht mehr';

  @override
  String get friendsViewProfile => 'Profil ansehen';

  @override
  String get historyAddToFavorites => 'Zu Favoriten hinzufügen';

  @override
  String historyAgainHint(String distance) {
    return 'Du bist $distance entfernt. Geh hin: Die Kamera zeigt das alte Foto blass als Hilfe, damit das neue dazu passt.';
  }

  @override
  String get historyAgainHintHere =>
      'Du bist genau hier. Die Kamera zeigt das alte Foto blass als Hilfe, damit das neue dazu passt.';

  @override
  String historyAgainSubtitle(String place) {
    return '$place · ein Ort, Jahr für Jahr';
  }

  @override
  String get historyAllCapsulesHere => 'Alle Kapseln hier';

  @override
  String get historyByTime => 'Nach Zeit';

  @override
  String historyCapsulesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kapseln',
      one: '1 Kapsel',
    );
    return '$_temp0';
  }

  @override
  String get historyChipAll => 'Alle';

  @override
  String historyChipCount(String label, int count) {
    return '$label $count';
  }

  @override
  String get historyChipFavourites => 'Favoriten';

  @override
  String get historyChipNearMe => 'In der Nähe';

  @override
  String get historyChipOpened => 'Offen';

  @override
  String get historyChooseSeveral => 'Mehrere auswählen';

  @override
  String get historyClear => 'Löschen';

  @override
  String get historyColorBlue => 'Blau';

  @override
  String get historyColorGreen => 'Grün';

  @override
  String get historyColorOrange => 'Orange';

  @override
  String get historyColorPurple => 'Lila';

  @override
  String get historyColorRed => 'Rot';

  @override
  String get historyColorYellow => 'Gelb';

  @override
  String get historyCreateFirst => 'Kapsel erstellen';

  @override
  String historyDayRange(String from, String to) {
    return '$from. bis $to';
  }

  @override
  String historyDeleteConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kapseln löschen?',
      one: '$count Kapsel löschen?',
    );
    return '$_temp0';
  }

  @override
  String historyDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kapseln gelöscht',
      one: '$count Kapsel gelöscht',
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
  String get historyEmpty => 'Noch keine Kapseln';

  @override
  String get historyEmptySubtitle =>
      'Mach ein Foto, lass es an einem Ort und wähle, wann es sich öffnet.';

  @override
  String get historyErrorDelete => 'Kapseln konnten nicht gelöscht werden';

  @override
  String get historyErrorFavorites =>
      'Favoriten konnten nicht aktualisiert werden';

  @override
  String get historyFartherAway => 'Weiter weg';

  @override
  String historyFavoriteAdded(String title) {
    return '„$title“ zu Favoriten hinzugefügt';
  }

  @override
  String historyFavoriteRemoved(String title) {
    return '„$title“ aus Favoriten entfernt';
  }

  @override
  String get historyFavouritesOnly => 'Nur Favoriten';

  @override
  String get historyFilterAny => 'Alle';

  @override
  String get historyFilterButton => 'Sortieren und filtern';

  @override
  String get historyFilterBy => 'Filtern';

  @override
  String get historyFilterFavorite => 'Favoriten';

  @override
  String get historyFilterMade => 'Gemacht';

  @override
  String get historyFilterOpens => 'Öffnet sich';

  @override
  String get historyFilterPinColour => 'Farbe der Nadel';

  @override
  String get historyFilterState => 'Zustand';

  @override
  String get historyFilterWho => 'Wer sie sieht';

  @override
  String historyFirstOneIn(String month) {
    return 'die erste war im $month';
  }

  @override
  String get historyGetLater => 'Later holen';

  @override
  String historyInTowns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'an $count Orten',
      one: 'an 1 Ort',
    );
    return '$_temp0';
  }

  @override
  String historyLastOne(String date) {
    return 'Zuletzt am $date';
  }

  @override
  String get historyLeaveCapsule => 'Kapsel verlassen';

  @override
  String get historyLeaveHere => 'Kapsel hinterlassen';

  @override
  String get historyLeaveToday => 'Jetzt hinterlassen';

  @override
  String get historyLeftToday => 'Heute hinterlassen';

  @override
  String get historyLoadError => 'Deine Kapseln konnten nicht geladen werden';

  @override
  String get historyLocationOff => 'Standort ist aus';

  @override
  String get historyLocationOffHint =>
      'Schalte ihn ein, um zu sehen, was in der Nähe ist';

  @override
  String get historyMadeAlone => 'Von mir allein';

  @override
  String get historyMadeWithFriends => 'Mit Freunden';

  @override
  String historyMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kapseln gefunden',
      one: '1 Kapsel gefunden',
    );
    return '$_temp0';
  }

  @override
  String historyMatchesFor(int count, String query) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kapseln für „$query“',
      one: '1 Kapsel für „$query“',
    );
    return '$_temp0';
  }

  @override
  String historyMonthRange(String from, String to) {
    return '$from bis $to';
  }

  @override
  String historyMonthsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Monate',
      one: '1 Monat',
    );
    return '$_temp0';
  }

  @override
  String get historyMostFirst => 'Meiste Kapseln zuerst';

  @override
  String historyNearFromYou(String distance) {
    return '$distance entfernt';
  }

  @override
  String get historyNearestFirst => 'nächste zuerst';

  @override
  String historyNextToOpen(String date) {
    return 'Als Nächste · $date';
  }

  @override
  String historyNoCapsulesIn(String months) {
    return 'Keine Kapseln: $months';
  }

  @override
  String get historyNoMatches => 'Keine Kapsel passt zu deiner Suche';

  @override
  String get historyNoMatchesSubtitle =>
      'Versuche ein anderes Wort oder setze die Filter zurück.';

  @override
  String get historyNothingNear => 'Hier ist nichts';

  @override
  String get historyNothingToday => 'Heute noch nichts';

  @override
  String get historyOldPhoto => 'Altes Foto';

  @override
  String get historyOnThisDay => 'An diesem Tag';

  @override
  String historyOnThisDayWhere(String ago, String town) {
    return '$ago, $town';
  }

  @override
  String get historyOpenCamera => 'Kamera öffnen';

  @override
  String historyOpenYear(String year) {
    return '$year öffnen';
  }

  @override
  String get historyOpenedToday => 'Heute geöffnet';

  @override
  String get historyOpensAtOnce => 'Sofort';

  @override
  String get historyOpensAtPlace => 'An einem Ort';

  @override
  String get historyOpensBoth => 'Beides';

  @override
  String get historyOpensOnDay => 'An einem Tag';

  @override
  String historyOtherMonths(String year) {
    return 'Andere Monate $year';
  }

  @override
  String historyOtherPlaces(int count) {
    return 'Weitere Orte $count';
  }

  @override
  String get historyOtherTowns => 'Andere Städte';

  @override
  String get historyOtherYears => 'Andere Jahre';

  @override
  String get historyPhotosLeftAtPlaces => 'Fotos, an Orten hinterlassen';

  @override
  String get historyPickMonth => 'Monat wählen';

  @override
  String historyPlacesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Orte',
      one: '1 Ort',
    );
    return '$_temp0';
  }

  @override
  String get historyPlacesTitle => 'Meine Orte';

  @override
  String get historyPrivacyFriends => 'Freunde';

  @override
  String get historyPrivacyPrivate => 'Privat';

  @override
  String get historyPrivacyPublic => 'Öffentlich';

  @override
  String historyRemoveFilter(String filter) {
    return '$filter entfernen';
  }

  @override
  String get historyRemoveFromFavorites => 'Aus Favoriten entfernen';

  @override
  String get historyReset => 'Zurücksetzen';

  @override
  String historyRowLeft(String date) {
    return 'hinterlassen am $date';
  }

  @override
  String historyRowOpened(String date) {
    return 'geöffnet am $date';
  }

  @override
  String historyRowToday(String time) {
    return 'heute, $time';
  }

  @override
  String historyRowWith(String names) {
    return 'mit $names';
  }

  @override
  String get historySearchHint => 'Kapseln suchen...';

  @override
  String historySeeAllWaiting(int count) {
    return 'Alle $count wartenden';
  }

  @override
  String get historySeeWaiting => 'Alle wartenden';

  @override
  String historySeeWholeYear(String year) {
    return 'Das ganze Jahr $year ansehen';
  }

  @override
  String historySelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ausgewählt',
      one: '$count ausgewählt',
    );
    return '$_temp0';
  }

  @override
  String get historyShareIt => 'Teilen';

  @override
  String historyShareYear(String year) {
    return '$year in Quadraten teilen';
  }

  @override
  String historyShowAllFrom(int count, String month) {
    return 'Alle $count im $month zeigen';
  }

  @override
  String historyShowAllIn(int count, String town) {
    return 'Alle $count aus $town zeigen';
  }

  @override
  String historyShowAllTowns(int count) {
    return 'Alle $count Städte zeigen';
  }

  @override
  String historyShowCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kapseln zeigen',
      one: '1 Kapsel zeigen',
    );
    return '$_temp0';
  }

  @override
  String get historyShowTheWay => 'Weg zeigen';

  @override
  String get historySortBy => 'Sortieren';

  @override
  String get historySortClosest => 'Nächste zuerst';

  @override
  String get historySortFarthest => 'Fernste zuerst';

  @override
  String get historySortNewest => 'Neueste zuerst';

  @override
  String get historySortOldest => 'Älteste zuerst';

  @override
  String get historySortShortFarthest => 'Fernste';

  @override
  String get historySortShortNearest => 'Nächste';

  @override
  String get historySortShortNewest => 'Neueste';

  @override
  String get historySortShortOldest => 'Älteste';

  @override
  String get historySortTitle => 'Sortieren und filtern';

  @override
  String get historyStateOpen => 'Offen';

  @override
  String historyStateOpensInOn(String time, String date) {
    return 'In $time · am $date';
  }

  @override
  String historyStillWaiting(int count) {
    return '$count warten noch';
  }

  @override
  String historyStoodHere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hier warst du vor $count Jahren',
      one: 'Hier warst du vor 1 Jahr',
    );
    return '$_temp0';
  }

  @override
  String historyStreakEnds(int hours) {
    return 'Endet in $hours Std.';
  }

  @override
  String get historyStreakKeep => 'Serie halten';

  @override
  String historyStreakSafe(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Serie hält · $count Tage',
      one: 'Serie hält · 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get historyTakeAgain => 'Neu aufnehmen';

  @override
  String get historyTakeYearPhoto => 'Foto für dieses Jahr';

  @override
  String get historyTapMonth => 'Tippe auf einen Monat, um ihn zu öffnen';

  @override
  String get historyTitle => 'Meine Kapseln';

  @override
  String get historyTodayLabel => 'Heute';

  @override
  String get historyTodayOnMap => 'Auf der Karte';

  @override
  String get historyTodayOpenIt => 'Öffnen';

  @override
  String historyTodayOpens(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wartete $count Tage',
      one: 'Wartete 1 Tag',
      zero: 'Öffnet heute',
    );
    return '$_temp0';
  }

  @override
  String historyTodayYours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wartete $count Tage',
      one: 'Wartete 1 Tag',
      zero: 'Bereit zum Öffnen',
    );
    return '$_temp0';
  }

  @override
  String historyTownsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Orte',
      one: '1 Ort',
    );
    return '$_temp0';
  }

  @override
  String get historyTurnOn => 'Einschalten';

  @override
  String get historyUploadingLabel => 'Noch nicht gesendet';

  @override
  String get historyVisibilityFriends => 'Für Freunde';

  @override
  String get historyVisibilityPrivate => 'Privat';

  @override
  String get historyVisibilityPublic => 'Öffentlich';

  @override
  String historyWaitingCount(int count) {
    return '$count warten';
  }

  @override
  String historyWaitingLabel(int count) {
    return 'Warten · $count';
  }

  @override
  String get historyWaitingLater => 'Später';

  @override
  String get historyWaitingThisMonth => 'Diesen Monat';

  @override
  String get historyWaitingThisWeek => 'Diese Woche';

  @override
  String get historyWaitingTitle => 'Warten';

  @override
  String get historyWaitingUpload => 'Wartet auf Verbindung';

  @override
  String get historyWaitingWhenThere => 'Wenn du dort bist';

  @override
  String get historyWaitingWifi => 'Wartet auf WLAN';

  @override
  String historyWholeYear(String year) {
    return 'Das ganze Jahr $year';
  }

  @override
  String historyWholeYearHint(String count) {
    return 'Alle Kapseln des Jahres auf einer Seite · $count';
  }

  @override
  String historyYearInSquares(String year) {
    return '$year in Quadraten';
  }

  @override
  String historyYearShareText(String year) {
    return 'Mein $year in Later';
  }

  @override
  String get historyYearToKeep => 'Dein Jahr, zum Behalten oder Teilen';

  @override
  String historyYearsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vor $count Jahren',
      one: 'Vor einem Jahr',
    );
    return '$_temp0';
  }

  @override
  String historyYearsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Jahre',
      one: '1 Jahr',
    );
    return '$_temp0';
  }

  @override
  String get historyYouAreHere => 'Du bist hier';

  @override
  String get laterCardBack =>
      'Die Rückseite deiner Karte: deine Worte, deine Briefmarke und dein Code';

  @override
  String get laterCardPost => 'LATER POST';

  @override
  String get laterCardScanFriend => 'Code eines Freundes scannen';

  @override
  String get laterCardScanMe => 'Scannen, um mich auf Later hinzuzufügen';

  @override
  String laterCardSide(int number) {
    return 'Seite $number von 2';
  }

  @override
  String get laterCardTitle => 'Deine Later-Karte';

  @override
  String get laterCardTurn => 'Tippe auf die Karte, um sie umzudrehen';

  @override
  String get laterCardTurnBack => 'Tippe, um sie zurückzudrehen';

  @override
  String mapCapsuleAwayKm(String km) {
    return '$km km entfernt';
  }

  @override
  String mapCapsuleAwayMetres(int metres) {
    return '$metres m entfernt';
  }

  @override
  String get mapCapsuleBeThere => 'Vor Ort öffnen';

  @override
  String get mapCapsuleGoThere => 'Hinführen';

  @override
  String mapCapsuleLeftBy(String name, String date) {
    return 'Von $name · $date';
  }

  @override
  String mapCapsuleLeftOn(String date) {
    return 'Hinterlassen am $date';
  }

  @override
  String get mapCapsuleLocked => 'Gesperrt';

  @override
  String get mapCapsuleOpen => 'Öffnen';

  @override
  String get mapCapsuleOpenAnytime => 'Jederzeit zu öffnen';

  @override
  String get mapCapsuleOpenedOnLabel => 'Geöffnet am';

  @override
  String get mapCapsuleOpenedToday => 'Heute geöffnet';

  @override
  String get mapCapsuleOpenedYesterday => 'Gestern geöffnet';

  @override
  String mapCapsuleOpensIn(String time) {
    return 'In $time';
  }

  @override
  String mapCapsuleOpensOn(String date) {
    return 'Öffnet am $date';
  }

  @override
  String mapCapsuleOpensOnHere(String date) {
    return 'Öffnet sich am $date, hier';
  }

  @override
  String get mapCapsuleUnavailable => 'Diese Kapsel ist nicht mehr verfügbar';

  @override
  String get mapCapsuleUnlockFailed =>
      'Öffnen fehlgeschlagen. Versuche es noch einmal.';

  @override
  String get mapCapsuleUnlockNoLocation =>
      'Dein Standort wird gebraucht, um sie hier zu öffnen.';

  @override
  String get mapCapsuleUnlockNotYet => 'Sie lässt sich noch nicht öffnen.';

  @override
  String mapCapsuleUnlockTooFar(int metres) {
    return 'Du bist $metres m entfernt. Komm bis auf 150 m heran, um sie zu öffnen.';
  }

  @override
  String get mapCapsuleWhereUnknown =>
      'Standort einschalten, um die Entfernung zu sehen';

  @override
  String get mapCapsuleYouAreHere => 'Du bist hier';

  @override
  String get mapCapsuleYoursToOpen => 'Wartet auf dich';

  @override
  String get mapCompass => 'Karte nach Norden drehen';

  @override
  String get mapCreditsButton => 'Kartendaten und Quellen';

  @override
  String get mapCreditsDescription =>
      'Die Karte entsteht aus diesen Quellen. Tippe auf eine, um sie zu öffnen.';

  @override
  String get mapCreditsImprove => 'Diese Karte verbessern';

  @override
  String get mapCreditsRenderer => 'Karte dargestellt mit MapLibre';

  @override
  String get mapCreditsTitle => 'Kartendaten';

  @override
  String mapDurationDays(int count) {
    return '${count}T';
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
  String get mapFilter => 'Karte filtern';

  @override
  String mapFilterActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Karte filtern, $count Auswahlen aktiv',
      one: 'Karte filtern, 1 Auswahl aktiv',
    );
    return '$_temp0';
  }

  @override
  String get mapFilterColors => 'Pin-Farbe';

  @override
  String get mapFilterFriends => 'Von Freunden';

  @override
  String get mapFilterLocked => 'Öffnen später';

  @override
  String get mapFilterMine => 'Meine';

  @override
  String get mapFilterOpen => 'Offen';

  @override
  String get mapFilterOthers => 'Von anderen';

  @override
  String get mapFilterReset => 'Alles zeigen';

  @override
  String get mapFilterState => 'Offen oder nicht';

  @override
  String get mapFilterTitle => 'Auf der Karte';

  @override
  String get mapFilterWhose => 'Von wem';

  @override
  String get mapFirstCapsuleBody =>
      'Mach hier ein Foto und wähle, wann es sich öffnet.';

  @override
  String get mapFirstCapsuleTitle => 'Hinterlasse deine erste Kapsel';

  @override
  String get mapLocationDenied =>
      'Erlaube den Standortzugriff, um Kapseln in deiner Nähe zu sehen';

  @override
  String get mapLocationServiceOff =>
      'Schalte die Ortung ein, um Kapseln in deiner Nähe zu sehen';

  @override
  String get mapLocationUnknown =>
      'Wir konnten deinen Standort nicht ermitteln';

  @override
  String get mapMyLocation => 'Mein Standort';

  @override
  String get mapZoomIn => 'Vergrößern';

  @override
  String get mapZoomOut => 'Verkleinern';

  @override
  String get messagesBlockedByYou => 'Du hast diesen Nutzer blockiert';

  @override
  String get messagesCantSend =>
      'Du kannst diesem Nutzer keine Nachrichten senden';

  @override
  String get messagesCapsuleLabel => 'Kapsel';

  @override
  String get messagesCapsuleUnavailable =>
      'Diese Kapsel ist nicht mehr verfügbar';

  @override
  String get messagesChatFallbackTitle => 'Chat';

  @override
  String get messagesChatOptions => 'Chat-Optionen';

  @override
  String get messagesChatsLoadError =>
      'Deine Chats konnten nicht geladen werden';

  @override
  String get messagesCheckConnection =>
      'Prüf deine Verbindung und versuch es noch mal';

  @override
  String get messagesChoosePhoto => 'Aus der Galerie wählen';

  @override
  String get messagesClearConfirm => 'Löschen';

  @override
  String get messagesClearConfirmTitle =>
      'Möchtest du den Chatverlauf wirklich löschen?';

  @override
  String get messagesClearFailed => 'Verlauf konnte nicht gelöscht werden';

  @override
  String get messagesCopied => 'Kopiert';

  @override
  String get messagesCopy => 'Kopieren';

  @override
  String get messagesDeleteConfirmTitle =>
      'Diese Nachricht für euch beide löschen?';

  @override
  String get messagesDeleteFailed =>
      'Die Nachricht konnte nicht gelöscht werden';

  @override
  String get messagesDeleteForEveryone => 'Für alle löschen';

  @override
  String get messagesDeleteForMe => 'Für mich löschen';

  @override
  String messagesEmptySubtitle(String name) {
    return 'Sag $name Hallo!';
  }

  @override
  String get messagesEmptyTitle => 'Noch keine Nachrichten';

  @override
  String get messagesFindChatsHint => 'Chats suchen';

  @override
  String messagesFindPeople(String query) {
    return 'Personen finden: „$query“';
  }

  @override
  String get messagesForward => 'Weiterleiten';

  @override
  String get messagesForwardTo => 'Weiterleiten an';

  @override
  String get messagesForwarded => 'Weitergeleitet';

  @override
  String messagesForwardedTo(String name) {
    return 'Weitergeleitet an $name';
  }

  @override
  String get messagesGroupAddPeople => 'Personen hinzufügen';

  @override
  String get messagesGroupCreate => 'Erstellen';

  @override
  String get messagesGroupFailed =>
      'Bei der Gruppe ist etwas schiefgegangen. Versuch es noch einmal.';

  @override
  String get messagesGroupHello => 'Sag allen Hallo';

  @override
  String get messagesGroupInvited =>
      'Eingeladen. Deine Freunde sind gleich dabei.';

  @override
  String get messagesGroupLeave => 'Gruppe verlassen';

  @override
  String messagesGroupLeaveConfirm(String name) {
    return '„$name“ verlassen? Ihre Nachrichten werden hier nicht mehr angezeigt.';
  }

  @override
  String get messagesGroupLeft => 'Du bist nicht mehr in dieser Gruppe';

  @override
  String messagesGroupMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Mitglieder',
      one: '1 Mitglied',
    );
    return '$_temp0';
  }

  @override
  String get messagesGroupMembersTitle => 'Mitglieder';

  @override
  String get messagesGroupName => 'Gruppenname';

  @override
  String get messagesGroupNameTooLong =>
      'Ein Gruppenname hat höchstens 60 Zeichen';

  @override
  String get messagesGroupNeedsName => 'Gib der Gruppe einen Namen';

  @override
  String get messagesGroupNeedsPeople => 'Wähle mindestens einen Freund aus';

  @override
  String get messagesGroupRename => 'Gruppe umbenennen';

  @override
  String get messagesGroupSave => 'Speichern';

  @override
  String get messagesGroupTooMany => 'Eine Gruppe hat höchstens 20 Personen';

  @override
  String get messagesGroupWho => 'Wer ist dabei?';

  @override
  String get messagesInputHint => 'Schreib eine Nachricht...';

  @override
  String get messagesLoadError =>
      'Die Nachrichten konnten nicht geladen werden';

  @override
  String get messagesMenuBlock => 'Nutzer blockieren';

  @override
  String get messagesMenuClearHistory => 'Verlauf löschen';

  @override
  String get messagesMenuMute => 'Stummschalten';

  @override
  String get messagesMenuSearch => 'Suchen';

  @override
  String get messagesMenuUnblock => 'Blockierung aufheben';

  @override
  String get messagesMenuUnmute => 'Stummschaltung aufheben';

  @override
  String get messagesMicPermission =>
      'Erlaube das Mikrofon, um Sprachnachrichten zu senden';

  @override
  String get messagesMutedToast => 'Chat stummgeschaltet';

  @override
  String get messagesNewChatFindFriends => 'Freunde finden';

  @override
  String get messagesNewChatNoFriends => 'Noch keine Freunde';

  @override
  String get messagesNewChatNoFriendsSubtitle =>
      'Füge Freunde hinzu und leg los mit dem Chatten!';

  @override
  String get messagesNewChatNoMatch => 'Keine Freunde gefunden';

  @override
  String get messagesNewChatSearchHint => 'Freunde suchen';

  @override
  String get messagesNewChatTitle => 'Neuer Chat';

  @override
  String get messagesNewGroup => 'Neue Gruppe';

  @override
  String get messagesNoChatsFound => 'Keine Chats gefunden';

  @override
  String get messagesNoChatsSubtitle =>
      'Tippe auf den Button für eine neue Nachricht und chatte mit deinen Freunden!';

  @override
  String get messagesNoChatsTitle => 'Noch keine Unterhaltungen';

  @override
  String get messagesNoMatchTitle => 'Keine Nachrichten gefunden';

  @override
  String messagesNothingMatches(String query) {
    return 'Keine Treffer für „$query“';
  }

  @override
  String get messagesNotificationsMuted => 'Stummgeschaltet';

  @override
  String messagesOpenCapsule(String title) {
    return 'Kapsel „$title“ öffnen';
  }

  @override
  String messagesOpenGroup(String name) {
    return 'Gruppe $name öffnen';
  }

  @override
  String get messagesOpenPhoto => 'Foto öffnen';

  @override
  String get messagesPauseVoice => 'Pause';

  @override
  String get messagesPhoto => 'Foto';

  @override
  String get messagesPhotoCaption => 'Bildunterschrift hinzufügen…';

  @override
  String get messagesPhotoUnreadable =>
      'Dieses Bild kann nicht gesendet werden';

  @override
  String get messagesPin => 'Anheften';

  @override
  String messagesPinLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Du kannst bis zu $count Chats anheften',
      one: 'Du kannst 1 Chat anheften',
    );
    return '$_temp0';
  }

  @override
  String get messagesPinned => 'Angeheftet';

  @override
  String get messagesPlayVoice => 'Sprachnachricht abspielen';

  @override
  String get messagesQuoteGone =>
      'Diese Nachricht gibt es in diesem Chat nicht mehr';

  @override
  String get messagesReactFailed =>
      'Deine Reaktion konnte nicht gespeichert werden';

  @override
  String get messagesReceiptFailed => 'Nicht gesendet · Tippen zum Wiederholen';

  @override
  String get messagesReceiptRead => 'Gelesen';

  @override
  String get messagesReceiptSending => 'Wird gesendet…';

  @override
  String get messagesReceiptSent => 'Gesendet';

  @override
  String get messagesRecordVoice => 'Sprachnachricht aufnehmen';

  @override
  String get messagesReport => 'Melden';

  @override
  String get messagesReportFailed =>
      'Die Meldung konnte nicht gesendet werden. Versuch es noch einmal.';

  @override
  String get messagesScrollToLatest => 'Zur neuesten Nachricht scrollen';

  @override
  String get messagesSearchHint => 'Nachrichten suchen';

  @override
  String get messagesSend => 'Senden';

  @override
  String get messagesSendCapsule => 'Kapsel senden';

  @override
  String get messagesSendFailed => 'Nachricht konnte nicht gesendet werden';

  @override
  String get messagesSendPhoto => 'Foto senden';

  @override
  String get messagesSignedOut => 'Du bist abgemeldet';

  @override
  String messagesStartChatWith(String name) {
    return 'Chat mit $name starten';
  }

  @override
  String get messagesStickers => 'Sticker';

  @override
  String get messagesStickersFaces => 'Gesichter';

  @override
  String get messagesStickersHands => 'Gesten';

  @override
  String get messagesStickersHearts => 'Herzen und Feste';

  @override
  String get messagesStickersNature => 'Natur';

  @override
  String get messagesStickersPlaces => 'Orte und Dinge';

  @override
  String get messagesStickersRecent => 'Zuletzt verwendet';

  @override
  String get messagesTakePhoto => 'Foto aufnehmen';

  @override
  String get messagesTitle => 'Meine Laters';

  @override
  String get messagesToday => 'Heute';

  @override
  String get messagesTooLong => 'Diese Nachricht ist zu lang';

  @override
  String get messagesTyping => 'schreibt';

  @override
  String messagesTypingMany(int count) {
    return '$count Personen schreiben';
  }

  @override
  String messagesTypingName(String name) {
    return '$name schreibt';
  }

  @override
  String get messagesUnmutedToast => 'Stummschaltung aufgehoben';

  @override
  String get messagesUnpin => 'Lösen';

  @override
  String get messagesUnreadDivider => 'Ungelesene Nachrichten';

  @override
  String get messagesViewProfile => 'Profil ansehen';

  @override
  String get messagesVoice => 'Sprachnachricht';

  @override
  String get messagesVoiceCancel => 'Aufnahme abbrechen';

  @override
  String get messagesVoiceFailed =>
      'Diese Sprachnachricht lässt sich nicht abspielen';

  @override
  String get messagesVoiceRecording => 'Aufnahme';

  @override
  String get messagesVoiceSend => 'Sprachnachricht senden';

  @override
  String get messagesVoiceTooShort => 'Zu kurz zum Senden';

  @override
  String get messagesYesterday => 'Gestern';

  @override
  String messagesYouPrefix(String message) {
    return 'Du: $message';
  }

  @override
  String get momentsAchievementLabel => 'Erfolg freigeschaltet';

  @override
  String momentsAchievementMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'und $count weitere',
      one: 'und 1 weiterer',
    );
    return '$_temp0';
  }

  @override
  String get momentsStreakBody => 'Jeden Tag eine Kapsel. Bis morgen!';

  @override
  String get momentsStreakLabel => 'Deine Serie wächst';

  @override
  String get navMap => 'Karte';

  @override
  String get navMessages => 'Nachrichten';

  @override
  String get navMyCapsules => 'Meine Kapseln';

  @override
  String get navNewCapsule => 'Neue Kapsel';

  @override
  String get navProfile => 'Profil';

  @override
  String notificationsAchievementBody(String name) {
    return '$name: Du hast einen neuen Erfolg freigeschaltet';
  }

  @override
  String notificationsCapsuleBody(String name) {
    return '$name hat eine neue Kapsel erstellt';
  }

  @override
  String notificationsCapsuleOpenBody(String title, String name) {
    return 'Die Kapsel „$title“ von $name ist offen';
  }

  @override
  String notificationsCapsuleReadyBody(
    String title,
    String name,
    String place,
  ) {
    return 'Die Kapsel „$title“ von $name ist bereit. Sie wartet in $place';
  }

  @override
  String notificationsCapsuleReadyHereBody(String title, String name) {
    return 'Die Kapsel „$title“ von $name ist bereit. Sie wartet dort, wo sie hinterlassen wurde';
  }

  @override
  String get notificationsChannelActivity => 'Aktivität';

  @override
  String get notificationsChannelActivityDescription =>
      'Follower, Freundschaftsanfragen, Reaktionen, Kommentare und neue Kapseln';

  @override
  String get notificationsChannelActivityNoVibration =>
      'Aktivität (ohne Vibration)';

  @override
  String get notificationsChannelActivitySilent => 'Aktivität (lautlos)';

  @override
  String get notificationsChannelActivitySilentDescription =>
      'Aktivität ohne Ton und Vibration';

  @override
  String get notificationsChannelMessages => 'Nachrichten';

  @override
  String get notificationsChannelMessagesDescription =>
      'Neue Nachrichten von deinen Freunden';

  @override
  String get notificationsChannelMessagesNoVibration =>
      'Nachrichten (ohne Vibration)';

  @override
  String get notificationsChannelMessagesSilent => 'Nachrichten (lautlos)';

  @override
  String get notificationsChannelMessagesSilentDescription =>
      'Neue Nachrichten ohne Ton und Vibration';

  @override
  String get notificationsChannelOther => 'Andere Benachrichtigungen';

  @override
  String get notificationsChannelOtherDescription =>
      'Andere Benachrichtigungen von Later';

  @override
  String get notificationsCoAuthorAccepted => 'Du bist jetzt Mitautor';

  @override
  String get notificationsCoAuthorAnswerFailed =>
      'Deine Antwort konnte nicht gespeichert werden. Versuch es noch einmal.';

  @override
  String notificationsCoAuthorBody(String name) {
    return '$name hat eine Kapsel mit dir gemacht';
  }

  @override
  String get notificationsCoAuthorDeclined => 'Abgelehnt';

  @override
  String notificationsCoAuthorInviteBody(String name) {
    return '$name möchte dich als Mitautor hinzufügen';
  }

  @override
  String notificationsCommentBody(String name) {
    return '$name hat deine Kapsel kommentiert';
  }

  @override
  String notificationsCommentBodyWithText(String name, String text) {
    return '$name hat kommentiert: $text';
  }

  @override
  String notificationsDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Tagen',
      one: 'vor $count Tag',
    );
    return '$_temp0';
  }

  @override
  String notificationsDeleteConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Benachrichtigungen löschen?',
      one: '$count Benachrichtigung löschen?',
    );
    return '$_temp0';
  }

  @override
  String notificationsDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Benachrichtigungen gelöscht',
      one: '$count Benachrichtigung gelöscht',
    );
    return '$_temp0';
  }

  @override
  String get notificationsEarlier => 'Früher';

  @override
  String get notificationsEmptyAll =>
      'Hier erscheinen deine Benachrichtigungen und Aktivitäten';

  @override
  String get notificationsEmptyCapsules =>
      'Reaktionen, Kommentare und geöffnete Kapseln erscheinen hier';

  @override
  String get notificationsEmptyFriends =>
      'Neue Follower und Freunde erscheinen hier';

  @override
  String get notificationsEmptyPlaces =>
      'Kapseln, die an ihren Orten auf dich warten, erscheinen hier';

  @override
  String get notificationsEmptyTitle => 'Noch nichts Neues';

  @override
  String get notificationsFilterCapsules => 'Kapseln';

  @override
  String get notificationsFilterFriends => 'Freunde';

  @override
  String get notificationsFilterPlaces => 'Orte';

  @override
  String get notificationsFollowBack => 'Zurückfolgen';

  @override
  String notificationsFollowBody(String name) {
    return '$name folgt dir jetzt';
  }

  @override
  String notificationsFriendAcceptedBody(String name) {
    return '$name hat deine Freundschaftsanfrage angenommen';
  }

  @override
  String notificationsFriendRequestBody(String name) {
    return '$name möchte mit dir befreundet sein';
  }

  @override
  String notificationsFriendRequests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Freundschaftsanfragen',
      one: '$count Freundschaftsanfrage',
    );
    return '$_temp0';
  }

  @override
  String get notificationsFromLater => 'Vom Later-Team';

  @override
  String notificationsHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Stunden',
      one: 'vor $count Stunde',
    );
    return '$_temp0';
  }

  @override
  String get notificationsJustNow => 'Gerade eben';

  @override
  String get notificationsMarkAsRead => 'Als gelesen markieren';

  @override
  String notificationsMarkedRead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Benachrichtigungen als gelesen markiert',
      one: '$count Benachrichtigung als gelesen markiert',
    );
    return '$_temp0';
  }

  @override
  String notificationsMessageBody(String name) {
    return '$name hat dir eine Nachricht geschickt';
  }

  @override
  String notificationsMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Minuten',
      one: 'vor $count Minute',
    );
    return '$_temp0';
  }

  @override
  String get notificationsNowFriends => 'Ihr seid jetzt Freunde';

  @override
  String notificationsReactionBody(String name) {
    return '$name hat auf deine Kapsel reagiert';
  }

  @override
  String notificationsReactionBodyWithTitle(String name, String title) {
    return '$name hat auf deine Kapsel „$title“ reagiert';
  }

  @override
  String notificationsReplyBody(String name) {
    return '$name hat dir geantwortet';
  }

  @override
  String notificationsReplyBodyWithText(String name, String text) {
    return '$name hat geantwortet: $text';
  }

  @override
  String notificationsRequestNamesMore(String first, String second, int count) {
    return '$first, $second und $count weitere';
  }

  @override
  String notificationsRequestNamesTwo(String first, String second) {
    return '$first und $second';
  }

  @override
  String notificationsSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ausgewählt',
      one: '$count ausgewählt',
    );
    return '$_temp0';
  }

  @override
  String get notificationsTabAll => 'Alle';

  @override
  String get notificationsTitle => 'Benachrichtigungen';

  @override
  String get notificationsToday => 'Heute';

  @override
  String get notificationsTypeAchievement => 'Erfolg';

  @override
  String get notificationsTypeCapsule => 'Neue Kapsel';

  @override
  String get notificationsTypeCapsuleNearby => 'Kapsel in der Nähe';

  @override
  String get notificationsTypeCapsuleOpen => 'Kapsel offen';

  @override
  String get notificationsTypeCapsuleReady => 'Kapsel bereit';

  @override
  String get notificationsTypeCoAuthor => 'Gemeinsam';

  @override
  String get notificationsTypeCoAuthorInvite => 'Mitautor-Anfrage';

  @override
  String get notificationsTypeComment => 'Neuer Kommentar';

  @override
  String get notificationsTypeFollow => 'Neuer Follower';

  @override
  String get notificationsTypeFriendAccepted => 'Neuer Freund';

  @override
  String get notificationsTypeFriendRequest => 'Freundschaftsanfrage';

  @override
  String get notificationsTypeMessage => 'Neue Nachricht';

  @override
  String get notificationsTypeNewCountry => 'Neues Land';

  @override
  String get notificationsTypeOther => 'Benachrichtigung';

  @override
  String get notificationsTypeReaction => 'Neue Reaktion';

  @override
  String get notificationsTypeReply => 'Neue Antwort';

  @override
  String notificationsUnreadBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ungelesene Benachrichtigungen',
      one: '$count ungelesene Benachrichtigung',
    );
    return '$_temp0';
  }

  @override
  String get passportBothNote => 'beide:';

  @override
  String get passportCapsShort => 'KAPS.';

  @override
  String get passportCapsulesLabel => 'KAPSELN';

  @override
  String passportCapsulesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kapseln hinterlassen',
      one: '1 Kapsel hinterlassen',
    );
    return '$_temp0';
  }

  @override
  String passportCapsulesThereNow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dort gerade $count Kapseln',
      one: 'Dort gerade 1 Kapsel',
      zero: 'Dort gerade keine Kapseln',
    );
    return '$_temp0';
  }

  @override
  String passportCountriesInCommon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gemeinsame Länder',
      one: '1 gemeinsames Land',
      zero: 'Noch keine gemeinsamen Länder',
    );
    return '$_temp0';
  }

  @override
  String get passportCountriesLabel => 'LÄNDER';

  @override
  String get passportCountryLabel => 'LAND';

  @override
  String get passportCoverBrand => 'LATER';

  @override
  String get passportCoverTitle => 'REISEPASS';

  @override
  String get passportEmptyBody =>
      'Hinterlasse eine Kapsel in einer Stadt und ihr Stempel landet genau hier.';

  @override
  String passportEmptyFriend(String name) {
    return '$name hat noch keine Stempel.';
  }

  @override
  String get passportEmptyHint => 'Dein Pass wächst Seite um Seite';

  @override
  String get passportEmptySub =>
      'Jede Stadt bekommt ihren Stempel. Jedes Land ein Visum.';

  @override
  String get passportEmptyTitle => 'Dein erster Stempel';

  @override
  String get passportFirstEntry => 'ERSTE EINREISE';

  @override
  String get passportFirstStamp => 'ERSTER STEMPEL';

  @override
  String get passportFirstVisitLabel => 'ERSTER BESUCH';

  @override
  String passportFirstVisitOn(String date) {
    return 'erster Besuch $date';
  }

  @override
  String passportFriendHint(String name) {
    return 'Wische zu den Seiten von $name';
  }

  @override
  String get passportGivenNames => 'VORNAMEN';

  @override
  String get passportHomeTown => 'HEIMATORT';

  @override
  String get passportLastVisit => 'LETZTER BESUCH';

  @override
  String get passportMakeCapsule => 'Kapsel hinterlassen';

  @override
  String get passportMostInOneTown => 'DIE MEISTEN KAPSELN IN EINER STADT';

  @override
  String get passportName => 'NAME';

  @override
  String get passportNewLabel => 'NEU';

  @override
  String get passportNewStamp => 'neu!';

  @override
  String get passportNothingShared => 'Noch keine gemeinsamen Orte';

  @override
  String get passportOpenCapsules => 'Kapseln öffnen';

  @override
  String get passportPhotoLabel => 'PASSPORT · REISEPASS';

  @override
  String get passportSeeOnMap => 'Auf der Karte';

  @override
  String get passportShare => 'Diese Seite teilen';

  @override
  String get passportShareText => 'Eine Seite aus einem Later-Pass';

  @override
  String get passportSignature => 'UNTERSCHRIFT';

  @override
  String passportStampFirstIn(String country, String date) {
    return 'Erste Kapsel in $country am $date';
  }

  @override
  String get passportStampsHint => 'Stempel antippen · wischen zum Blättern';

  @override
  String get passportSurname => 'NACHNAME';

  @override
  String get passportSwipeHint => 'Wische, um umzublättern';

  @override
  String get passportTapToOpen => 'Tippen oder wischen zum Öffnen';

  @override
  String get passportTiltHint =>
      'Neigen: das Laminat glänzt · wischen zum Blättern';

  @override
  String passportTogetherLabel(String name) {
    return 'DU & $name';
  }

  @override
  String get passportTownsLabel => 'ORTE';

  @override
  String get passportUsername => 'BENUTZERNAME';

  @override
  String get passportVisa => 'VISUM';

  @override
  String get passportVisasHint => 'Tippe auf ein Visum, um seine Orte zu sehen';

  @override
  String get passportVisasLabel => 'VISA';

  @override
  String get passportYearInLater => 'EIN JAHR IN LATER';

  @override
  String get passportYearLabel => 'DEIN JAHR';

  @override
  String get passportYou => 'DU';

  @override
  String get placeNoLocation => 'Kein Standort';

  @override
  String get placeUnknown => 'Unbekannter Ort';

  @override
  String get placesLeaveCapsule => 'Kapsel hinterlassen';

  @override
  String placesNearbyBody(int metres) {
    return 'Sie ist $metres m entfernt. Halte gedrückt, um sie dort zu öffnen.';
  }

  @override
  String placesNearbyTitle(String title) {
    return 'Du bist in der Nähe von $title';
  }

  @override
  String get placesWelcomeBody =>
      'Du bist seit 2 Stunden hier. Hinterlässt du eine Erinnerung?';

  @override
  String placesWelcomeTitle(String country) {
    return 'Willkommen in $country';
  }

  @override
  String get profileAboutPrompt => 'Schreib ein paar Worte über dich';

  @override
  String get profileAddCover => 'Titelbild hinzufügen';

  @override
  String get profileAddFriends => 'Freunde hinzufügen';

  @override
  String get profileAllAchievements => 'Alle Erfolge';

  @override
  String get profileBackgroundDelete => 'Hintergrundbild löschen';

  @override
  String get profileBackgroundTitle => 'Hintergrundbild';

  @override
  String get profileBackgroundUpdated => 'Hintergrundbild aktualisiert!';

  @override
  String profileCapsulesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kapseln',
      one: '1 Kapsel',
    );
    return '$_temp0';
  }

  @override
  String profileCapsulesLine(int places, int together) {
    String _temp0 = intl.Intl.pluralLogic(
      places,
      locale: localeName,
      other: 'an $places Orten',
      one: 'an 1 Ort',
    );
    return '$_temp0 · $together mit Freunden';
  }

  @override
  String get profileChoosePinned => 'Freunde anpinnen';

  @override
  String get profileCopyLink => 'Kopieren';

  @override
  String profileCountries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Länder',
      one: '1 Land',
    );
    return '$_temp0';
  }

  @override
  String profileCountriesTowns(String countries, String towns) {
    return '$countries · $towns';
  }

  @override
  String get profileCoverSeenBy => 'Alle, die dein Profil öffnen, sehen es';

  @override
  String get profileErrorCopyLink => 'Link konnte nicht kopiert werden';

  @override
  String get profileErrorDeleteBackground =>
      'Hintergrundbild konnte nicht gelöscht werden';

  @override
  String get profileErrorDeletePicture =>
      'Profilbild konnte nicht gelöscht werden';

  @override
  String get profileErrorShare => 'Profil konnte nicht geteilt werden';

  @override
  String get profileErrorUploadBackground =>
      'Hintergrundbild konnte nicht hochgeladen werden';

  @override
  String get profileErrorUploadPicture =>
      'Profilbild konnte nicht hochgeladen werden';

  @override
  String profileFollowers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Follower',
      one: '1 Follower',
    );
    return '$_temp0';
  }

  @override
  String profileFollowing(int count) {
    return '$count folgt';
  }

  @override
  String profileFriendCapsules(String name) {
    return 'Kapseln von $name';
  }

  @override
  String profileFriendPassport(String name) {
    return 'Reisepass von $name';
  }

  @override
  String get profileFriendsSection => 'Freunde';

  @override
  String get profileImageFromGallery => 'Aus Galerie wählen';

  @override
  String get profileImageTakePhoto => 'Foto aufnehmen';

  @override
  String get profileLinkCopied => 'Link kopiert!';

  @override
  String profileMutualFriendsNames(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gemeinsame Freunde: $names',
      one: '1 gemeinsamer Freund: $names',
    );
    return '$_temp0';
  }

  @override
  String get profileMyCapsules => 'Meine Kapseln';

  @override
  String get profileMyFriends => 'Meine Freunde';

  @override
  String get profileNewCapsule => 'Neue Kapsel';

  @override
  String get profileNoCapsules => 'Noch keine Kapseln';

  @override
  String get profileNoCapsulesHint => 'Deine erste erscheint hier';

  @override
  String get profileNoFriends => 'Du hast noch keine Freunde';

  @override
  String get profileNoFriendsAction => 'Finde Leute, die du kennst';

  @override
  String get profileOpenMap => 'Karte öffnen';

  @override
  String get profilePictureDelete => 'Profilbild löschen';

  @override
  String get profilePictureTitle => 'Profilbild';

  @override
  String get profilePictureUpdated => 'Profilbild aktualisiert!';

  @override
  String get profilePin => 'Anheften';

  @override
  String profilePinLimit(int count) {
    return 'Höchstens $count angeheftete Freunde';
  }

  @override
  String profilePinned(String name) {
    return '$name angeheftet';
  }

  @override
  String get profilePinnedUpdated => 'Angepinnte Freunde aktualisiert!';

  @override
  String get profilePlacesSection => 'Orte';

  @override
  String get profilePostcardOpen =>
      'Nach unten ziehen, um das ganze Foto zu sehen';

  @override
  String get profileQuickCapsule => 'Kapsel senden';

  @override
  String get profileQuickMessage => 'Nachricht';

  @override
  String get profileShare => 'Teilen';

  @override
  String profileShareMessage(String name, String link) {
    return 'Schau dir $name auf Later an!\n$link';
  }

  @override
  String profileShareSubject(String name) {
    return 'Vernetze dich mit $name auf Later';
  }

  @override
  String profileStampLabel(String name) {
    return 'Briefmarke von $name';
  }

  @override
  String get profileStampsHint => 'Stempel kommen mit deinen Kapseln';

  @override
  String profileTowns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Orte',
      one: '1 Ort',
    );
    return '$_temp0';
  }

  @override
  String profileUnpinned(String name) {
    return '$name gelöst';
  }

  @override
  String get profileUpdating => 'Aktualisiere...';

  @override
  String get profileVerified => 'Verifiziertes Konto';

  @override
  String get profileViewFull => 'Ganz ansehen';

  @override
  String get profileViewPhoto => 'Foto ansehen';

  @override
  String get profileViewProfile => 'Profil ansehen';

  @override
  String get settingsAbout => 'Über mich';

  @override
  String get settingsAboutDescription =>
      'Ein paar Worte unter deinem Namen für alle, die dein Profil öffnen.';

  @override
  String get settingsAboutHint => 'Sammle Sonnenuntergänge seit 2019';

  @override
  String get settingsAboutLater => 'Über Later';

  @override
  String get settingsAboutLicenses => 'Open-Source-Lizenzen';

  @override
  String get settingsAboutOpenFailed => 'Die Seite ließ sich nicht öffnen.';

  @override
  String get settingsAboutPrivacy => 'Datenschutzerklärung';

  @override
  String get settingsAboutTerms => 'Nutzungsbedingungen';

  @override
  String settingsAboutTooLong(int count) {
    return 'Höchstens $count Zeichen';
  }

  @override
  String get settingsAboutUpdated => '„Über mich“ aktualisiert';

  @override
  String get settingsAboutVersion => 'Version';

  @override
  String get settingsAboutVersionUnknown => 'unbekannt';

  @override
  String get settingsAppPermissions => 'App-Berechtigungen';

  @override
  String get settingsAppearance => 'Darstellung';

  @override
  String get settingsAppearanceDescription =>
      'Wie Later auf diesem Handy aussieht';

  @override
  String settingsBlockedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count blockiert',
      one: '$count blockiert',
    );
    return '$_temp0';
  }

  @override
  String get settingsBlockedDescription =>
      'Sie können dir nicht schreiben und keine Freundschaftsanfragen schicken';

  @override
  String get settingsBlockedEmpty => 'Du hast niemanden blockiert';

  @override
  String get settingsBlockedEmptyHint =>
      'Blockieren kannst du über ein Profil\noder in einem Chat';

  @override
  String get settingsBlockedNobody => 'Niemand';

  @override
  String get settingsBlockedUsers => 'Blockierte Nutzer';

  @override
  String get settingsCameraBack => 'Rückkamera';

  @override
  String get settingsCameraFooter =>
      'Die Kamera, die sich öffnet, wenn du eine Kapsel erstellst.';

  @override
  String get settingsCameraFront => 'Frontkamera';

  @override
  String get settingsDataAndStorage => 'Daten und Speicher';

  @override
  String get settingsDeleteAccount => 'Konto löschen';

  @override
  String get settingsDeleteButton => 'Mein Konto löschen';

  @override
  String get settingsDeleteConfirm =>
      'Konto löschen? Das kann nicht rückgängig gemacht werden.';

  @override
  String get settingsDeleteDescription => 'Entfernt dein Konto und alles darin';

  @override
  String get settingsDeleteNote =>
      'Wenn du dein Konto löschst, verschwinden dein Profil, deine Bilder, Kapseln, Chats, Freunde und Follower. Deine Freunde sehen dich und deine Nachrichten dann nicht mehr. Das kann nicht rückgängig gemacht werden.';

  @override
  String get settingsDeletedAccount => 'Gelöschtes Konto';

  @override
  String get settingsDeviceDescription =>
      'Wie Later auf diesem Handy aussieht und funktioniert';

  @override
  String get settingsDownloadData => 'Meine Daten herunterladen';

  @override
  String get settingsDownloadDataFailed =>
      'Daten konnten nicht vorbereitet werden';

  @override
  String get settingsDownloadDataHint =>
      'Profil, Einstellungen, Kapseln, Freunde und Chats als eine Datei (Fotos als Links).';

  @override
  String get settingsEmail => 'E-Mail';

  @override
  String settingsEmailDescription(String email) {
    return 'Du meldest dich bei Later mit $email an';
  }

  @override
  String settingsEmailGoogleDescription(String email) {
    return 'Du meldest dich mit Google als $email an';
  }

  @override
  String get settingsEmailGoogleNote =>
      'Deine E-Mail-Adresse kommt aus deinem Google-Konto. Wenn du eine andere nutzen willst, ändere sie dort.';

  @override
  String settingsEmailLinkSent(String newEmail, String currentEmail) {
    return 'Wir haben einen Link an $newEmail geschickt. Öffne ihn zur Bestätigung, dann ändert sich deine E-Mail-Adresse. Bis dahin meldest du dich weiter mit $currentEmail an.';
  }

  @override
  String get settingsEmailNewHint => 'Neue E-Mail-Adresse';

  @override
  String get settingsEmailSendLink => 'Link senden';

  @override
  String get settingsErrorChatUpdateFailed =>
      'Chat konnte nicht aktualisiert werden.';

  @override
  String get settingsErrorCouldNotSave =>
      'Speichern hat nicht geklappt. Versuch es noch mal.';

  @override
  String get settingsErrorCurrentPassword => 'Gib dein aktuelles Passwort ein.';

  @override
  String get settingsErrorEnterName => 'Gib deinen Namen ein.';

  @override
  String get settingsErrorEnterNewName => 'Gib einen neuen Namen ein!';

  @override
  String get settingsErrorEnterNewUsername =>
      'Gib einen neuen Benutzernamen ein!';

  @override
  String get settingsErrorEnterPassword => 'Gib dein Passwort ein.';

  @override
  String get settingsErrorInvalidEmail =>
      'Gib eine gültige E-Mail-Adresse ein.';

  @override
  String get settingsErrorNameFailed => 'Name konnte nicht geändert werden!';

  @override
  String get settingsErrorPasswordSame =>
      'Das neue Passwort ist dasselbe wie das aktuelle.';

  @override
  String settingsErrorPasswordTooShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Das neue Passwort braucht mindestens $count Zeichen.',
      one: 'Das neue Passwort braucht mindestens $count Zeichen.',
    );
    return '$_temp0';
  }

  @override
  String get settingsErrorPasswordsMismatch =>
      'Die neuen Passwörter stimmen nicht überein.';

  @override
  String get settingsErrorSameEmail => 'Das ist schon deine E-Mail-Adresse.';

  @override
  String get settingsErrorSaveFailed =>
      'Einstellungen konnten nicht gespeichert werden.';

  @override
  String get settingsErrorSignInAgain => 'Bitte melde dich erneut an.';

  @override
  String get settingsErrorUsernameFailed =>
      'Benutzername konnte nicht geändert werden!';

  @override
  String get settingsFaqBlockAnswer =>
      'Blockiere die Person über ihr Profil oder das Chat-Menü. Aufheben kannst du das unter Einstellungen > Blockierte Nutzer.';

  @override
  String get settingsFaqBlockQuestion =>
      'Wie verhindere ich, dass mich jemand kontaktiert?';

  @override
  String get settingsFaqCapsuleAnswer =>
      'Ein Foto mit Titel und Notiz, angepinnt auf der Karte genau dort, wo du es gemacht hast. Du kannst ein Datum festlegen: Bis dahin bleibt die Kapsel verschlossen.';

  @override
  String get settingsFaqCapsuleQuestion => 'Was ist eine Kapsel?';

  @override
  String get settingsFaqDeleteAnswer =>
      'Einstellungen > Konto löschen. Alles, was du erstellt hast, wird gelöscht und lässt sich nicht wiederherstellen.';

  @override
  String get settingsFaqDeleteQuestion => 'Wie lösche ich mein Konto?';

  @override
  String get settingsFaqFriendsAnswer =>
      'Such unter Freunde nach dem Benutzernamen, scanne den QR-Code der Person oder teile den Link zu deinem Profil.';

  @override
  String get settingsFaqFriendsQuestion => 'Wie füge ich Freunde hinzu?';

  @override
  String get settingsFaqNotificationsAnswer =>
      'Schau unter Einstellungen > Benachrichtigungen nach: Dein Handy muss Later Benachrichtigungen erlauben und Push-Benachrichtigungen müssen an sein. Auch Ruhezeiten und stummgeschaltete Chats halten Pushes zurück.';

  @override
  String get settingsFaqNotificationsQuestion =>
      'Ich bekomme keine Benachrichtigungen';

  @override
  String get settingsFaqVisibilityAnswer =>
      'Das legst du beim Erstellen fest: nur du (Privat), deine Freunde (Freunde) oder alle (Öffentlich).';

  @override
  String get settingsFaqVisibilityQuestion => 'Wer kann meine Kapseln sehen?';

  @override
  String get settingsGoogleConfirmsNote =>
      'Google bestätigt, dass du es bist: Wähle dein Konto aus, wenn du gefragt wirst.';

  @override
  String get settingsHelp => 'Hilfe';

  @override
  String settingsHelpContactFooter(String email) {
    return 'E-Mails aus der App enthalten deine App-Version und Infos zu deinem Handy. Du kannst uns auch an $email schreiben.';
  }

  @override
  String get settingsHelpContactSupport => 'Support kontaktieren';

  @override
  String get settingsHelpCopied =>
      'Kopiert. Füg es in deine Nachricht an uns ein.';

  @override
  String get settingsHelpCopyInfo => 'App-Infos kopieren';

  @override
  String get settingsHelpDescription => 'Antworten und Kontakt zu uns';

  @override
  String settingsHelpNoEmailApp(String email) {
    return 'Keine E-Mail-App gefunden. Schreib uns an $email';
  }

  @override
  String get settingsHelpReportProblem => 'Problem melden';

  @override
  String get settingsHelpSubjectProblem => 'Later: Problembericht';

  @override
  String get settingsHelpSubjectQuestion => 'Later: Frage';

  @override
  String get settingsLanguage => 'Sprache';

  @override
  String get settingsLanguageDescription =>
      'Die Sprache der App und deiner Benachrichtigungen';

  @override
  String get settingsLanguageFooter =>
      'Benachrichtigungen von Later kommen auch in dieser Sprache.';

  @override
  String get settingsLanguageSystem => 'Sprache des Handys';

  @override
  String settingsLanguageSystemHint(String language) {
    return 'Jetzt: $language';
  }

  @override
  String get settingsLogOut => 'Abmelden';

  @override
  String get settingsLogOutConfirm => 'Willst du dich wirklich abmelden?';

  @override
  String get settingsMapAndCamera => 'Karte und Kamera';

  @override
  String get settingsMapData => 'Kartendaten und Lizenzen';

  @override
  String get settingsMapLookHybrid => 'Satellit mit Beschriftung';

  @override
  String get settingsMapLookSatellite => 'Satellit';

  @override
  String get settingsMapLookStandard => 'Standard';

  @override
  String get settingsName => 'Name';

  @override
  String get settingsNameDescription =>
      'So wirst du auf Later angezeigt. Wähle einen Namen, an dem dich deine Freunde erkennen';

  @override
  String get settingsNameHint => 'Neuer Name';

  @override
  String get settingsNameUpdated => 'Name geändert!';

  @override
  String get settingsNotifications => 'Benachrichtigungen';

  @override
  String get settingsNotificationsAchievements => 'Erfolge';

  @override
  String get settingsNotificationsAllow => 'Benachrichtigungen erlauben';

  @override
  String get settingsNotificationsBlockedFooter =>
      'Dein Handy erlaubt Later keine Benachrichtigungen. Deshalb kommt keine an, egal was du unten auswählst.';

  @override
  String get settingsNotificationsCapsules => 'Neue Kapseln';

  @override
  String get settingsNotificationsCapsulesHint =>
      'Von Leuten, denen du mit Benachrichtigungen folgst';

  @override
  String get settingsNotificationsComments => 'Kommentare';

  @override
  String get settingsNotificationsCommentsHint =>
      'Zu deinen Kapseln und Antworten an dich';

  @override
  String get settingsNotificationsDescription =>
      'Wähle, worüber Later dich informiert';

  @override
  String get settingsNotificationsFollowers => 'Neue Follower';

  @override
  String get settingsNotificationsFriendRequests => 'Freundschaftsanfragen';

  @override
  String get settingsNotificationsFriendRequestsHint =>
      'Erhalten und angenommen';

  @override
  String get settingsNotificationsMessages => 'Nachrichten';

  @override
  String get settingsNotificationsMuteHint =>
      'Einzelne Chats schaltest du über ihr Menü in Nachrichten stumm.';

  @override
  String get settingsNotificationsNews => 'Neuigkeiten von Later';

  @override
  String get settingsNotificationsNewsHint => 'Seltene Ankündigungen vom Team';

  @override
  String get settingsNotificationsOff => 'Aus';

  @override
  String get settingsNotificationsOffInPhone =>
      'In den Handy-Einstellungen aus';

  @override
  String get settingsNotificationsOn => 'An';

  @override
  String get settingsNotificationsPreview => 'Nachrichtentext anzeigen';

  @override
  String get settingsNotificationsPreviewOff =>
      'Pushes zeigen nur „Neue Nachricht“';

  @override
  String get settingsNotificationsPush => 'Push-Benachrichtigungen';

  @override
  String get settingsNotificationsPushOff =>
      'Du bekommst keine Pushes von Later';

  @override
  String get settingsNotificationsReactions => 'Reaktionen';

  @override
  String get settingsNotificationsSound => 'Ton und Vibration';

  @override
  String get settingsNotificationsStreak => 'Serien-Erinnerung';

  @override
  String get settingsNotificationsVibrate => 'Vibration';

  @override
  String get settingsNotificationsVibrateNeedsSound =>
      'Nur zusammen mit dem Ton';

  @override
  String get settingsPassword => 'Passwort';

  @override
  String get settingsPasswordChanged => 'Passwort geändert';

  @override
  String get settingsPasswordConfirmsNote =>
      'Dein Passwort bestätigt, dass du es bist.';

  @override
  String get settingsPasswordCurrent => 'Aktuelles Passwort';

  @override
  String get settingsPasswordDescription =>
      'Wähle ein Passwort, das du sonst nirgends nutzt';

  @override
  String get settingsPasswordForgot => 'Passwort vergessen?';

  @override
  String get settingsPasswordGoogleDescription =>
      'Du meldest dich mit Google an';

  @override
  String get settingsPasswordGoogleNote =>
      'Dein Konto hat kein Later-Passwort: Google bestätigt, dass du es bist. Dein Passwort änderst du in deinem Google-Konto.';

  @override
  String settingsPasswordNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Neues Passwort (mind. $count Zeichen)',
      one: 'Neues Passwort (mind. $count Zeichen)',
    );
    return '$_temp0';
  }

  @override
  String get settingsPasswordRepeat => 'Neues Passwort wiederholen';

  @override
  String get settingsPasswordResetFailed =>
      'Der Link konnte nicht gesendet werden. Versuch es noch mal.';

  @override
  String settingsPasswordResetSent(String email) {
    return 'Wir haben einen Link zum Zurücksetzen an $email geschickt';
  }

  @override
  String get settingsPermissionCamera => 'Kamera';

  @override
  String get settingsPermissionCameraDescription =>
      'Kamerazugriff, um Zeitkapseln zu erstellen';

  @override
  String get settingsPermissionDenied => 'Abgelehnt';

  @override
  String get settingsPermissionGranted => 'Erlaubt';

  @override
  String get settingsPermissionLimited => 'Begrenzt';

  @override
  String get settingsPermissionLocation => 'Standort';

  @override
  String get settingsPermissionLocationDescription =>
      'Kapseln in der Nähe und standortbasierte Funktionen';

  @override
  String get settingsPermissionNotificationsDescription =>
      'Neuigkeiten zu Followern und Kapseln';

  @override
  String get settingsPermissionOpenSettings => 'Einstellungen öffnen';

  @override
  String get settingsPermissionPermanentlyDenied => 'Dauerhaft abgelehnt';

  @override
  String get settingsPermissionProvisional => 'Vorläufig';

  @override
  String get settingsPermissionRequiredBody =>
      'Diese Berechtigung wurde dauerhaft abgelehnt. Aktiviere sie in den Einstellungen deines Geräts.';

  @override
  String get settingsPermissionRequiredTitle => 'Berechtigung nötig';

  @override
  String get settingsPermissionRestricted => 'Eingeschränkt';

  @override
  String get settingsPermissionRevokeBody =>
      'Um diese Berechtigung zu entziehen, geh in die Einstellungen deines Geräts. Die zugehörigen Funktionen der App sind dann aus.';

  @override
  String get settingsPermissionRevokeTitle => 'Berechtigung entziehen';

  @override
  String get settingsPermissionsDescription =>
      'Was Later auf diesem Handy nutzen darf';

  @override
  String get settingsPhotoQualityHigh => 'Hoch (schärfer, größer)';

  @override
  String get settingsPhotoQualityStandard => 'Standard (schneller gesendet)';

  @override
  String get settingsPlacesAlwaysContinue => 'Weiter';

  @override
  String get settingsPlacesAlwaysDenied =>
      'Erlaube den Standort in den Einstellungen „Immer“, um das einzuschalten.';

  @override
  String get settingsPlacesAlwaysMessage =>
      'Damit Later dich auch geschlossen auf Kapseln und Länder hinweisen kann, muss Android den Standort immer erlauben. Wähle als Nächstes „Immer zulassen“.';

  @override
  String get settingsPlacesAlwaysTitle => 'Standort immer';

  @override
  String get settingsPlacesCountry => 'Willkommen in einem neuen Land';

  @override
  String get settingsPlacesCountryHint =>
      'Nach zwei Stunden in einem Land, das du besuchst';

  @override
  String get settingsPlacesFooter =>
      'Dein Handy prüft etwa jede halbe Stunde, wo es ist, auch wenn Later geschlossen ist. Later speichert oder teilt deinen Standort nicht.';

  @override
  String get settingsPlacesNearby => 'Kapseln in deiner Nähe';

  @override
  String get settingsPlacesNearbyHint =>
      'Bis 200 m an einer, die du öffnen kannst';

  @override
  String get settingsPlacesThisPhoneOnly => 'Nur dieses Telefon';

  @override
  String get settingsPrivacy => 'Datenschutz';

  @override
  String get settingsPrivacyAchievements => 'Meine Erfolge zeigen';

  @override
  String get settingsPrivacyAchievementsHint =>
      'Freunde sehen sie in deinem Profil';

  @override
  String get settingsPrivacyApproximate => 'Ungefährer Standort';

  @override
  String get settingsPrivacyApproximateHint =>
      'Setzt neue Kapseln im Umkreis von etwa einem Kilometer statt an die genaue Stelle';

  @override
  String get settingsPrivacyDescription =>
      'Was andere sehen und wie neue Kapseln starten';

  @override
  String get settingsPrivacyFindByContacts => 'Über meine E-Mail auffindbar';

  @override
  String get settingsPrivacyFindByContactsHint =>
      'Wer deine E-Mail in den Kontakten hat, kann dich als Vorschlag sehen. Gespeichert wird nur ein Fingerabdruck einer bestätigten Adresse.';

  @override
  String get settingsPrivacyFindByName => 'Per Name auffindbar';

  @override
  String get settingsPrivacyFindByNameHint =>
      'Man kann nach deinem Namen suchen. Nach dem Benutzernamen immer.';

  @override
  String get settingsPrivacyNewCapsulesFooter =>
      'Beides kannst du beim Erstellen für jede Kapsel ändern.';

  @override
  String get settingsPrivacyReadReceipts => 'Lesebestätigungen';

  @override
  String get settingsPrivacyReadReceiptsHint =>
      'Ausgeschaltet sehen Freunde nicht, wann du ihre Nachrichten gelesen hast, und du siehst es bei ihnen auch nicht';

  @override
  String get settingsQuietFrom => 'Ruhe ab';

  @override
  String get settingsQuietHours => 'Ruhezeiten';

  @override
  String get settingsQuietHoursFooter =>
      'In dieser Zeit gibt es keine Pushes. Nachrichten kommen trotzdem in der App an.';

  @override
  String get settingsQuietHoursFrom => 'Von';

  @override
  String get settingsQuietHoursUntil => 'Bis';

  @override
  String get settingsQuietUntil => 'Ruhe bis';

  @override
  String get settingsSaveToGallery => 'Kapselfotos in der Galerie speichern';

  @override
  String get settingsSaveToGalleryHint =>
      'In Pictures/Later, sobald die Kapsel erstellt ist.';

  @override
  String get settingsSectionAccount => 'MEIN KONTO';

  @override
  String get settingsSectionCamera => 'KAMERA';

  @override
  String get settingsSectionContact => 'KONTAKT';

  @override
  String get settingsSectionDistances => 'ENTFERNUNGEN';

  @override
  String get settingsSectionHow => 'WIE';

  @override
  String get settingsSectionMap => 'KARTE';

  @override
  String get settingsSectionMoreActivity => 'AKTIVITÄT';

  @override
  String get settingsSectionNewCapsules => 'NEUE KAPSELN';

  @override
  String get settingsSectionNotificationsPrivacy =>
      'BENACHRICHTIGUNGEN & DATENSCHUTZ';

  @override
  String get settingsSectionNotifyAbout => 'BENACHRICHTIGEN BEI';

  @override
  String get settingsSectionPhotos => 'FOTOS';

  @override
  String get settingsSectionPlaces => 'ORTE';

  @override
  String get settingsSectionQuestions => 'FRAGEN';

  @override
  String get settingsSectionQuietHours => 'RUHEZEITEN';

  @override
  String get settingsSectionSize => 'GRÖSSE';

  @override
  String get settingsSectionSnowAmount => 'MENGE';

  @override
  String get settingsSectionSnowSpeed => 'TEMPO';

  @override
  String get settingsSectionStreak => 'SERIE';

  @override
  String get settingsSectionSupport => 'SUPPORT';

  @override
  String get settingsSectionTheme => 'DESIGN';

  @override
  String get settingsSectionThisPhone => 'DIESES HANDY';

  @override
  String get settingsSectionVisibility => 'WAS ANDERE SEHEN';

  @override
  String get settingsSignInEmail => 'E-Mail und Passwort';

  @override
  String get settingsSignInMethods => 'Anmeldemethoden';

  @override
  String get settingsSizeFooter =>
      'Macht alles auf dem Bildschirm kleiner oder größer, auch den Text.';

  @override
  String get settingsSizeLarge => 'Groß';

  @override
  String get settingsSizeSmall => 'Klein';

  @override
  String get settingsSizeStandard => 'Standard';

  @override
  String get settingsSnow => 'Schnee';

  @override
  String get settingsSnowAmountAuto => 'Automatisch';

  @override
  String get settingsSnowAmountAutoHint =>
      'So viel, wie dieses Handy flüssig zeigen kann';

  @override
  String get settingsSnowAmountHeavy => 'Viel';

  @override
  String get settingsSnowAmountLight => 'Wenig';

  @override
  String get settingsSnowAmountNormal => 'Normal';

  @override
  String get settingsSnowDescription =>
      'Fällt vom 1. Dezember bis Ende Februar';

  @override
  String get settingsSnowMotionReduced =>
      'Dein Handy reduziert Animationen, deshalb fällt kein Schnee.';

  @override
  String get settingsSnowMovement => 'Auf Handybewegungen reagieren';

  @override
  String get settingsSnowMovementHint =>
      'Kipp dein Handy, und der Schnee geht mit. Braucht etwas mehr Akku.';

  @override
  String get settingsSnowOff => 'Aus';

  @override
  String get settingsSnowOn => 'An';

  @override
  String get settingsSnowPilesUp => 'Schnee bleibt liegen';

  @override
  String get settingsSnowPilesUpHint =>
      'Auf dem Menü und dem Nachrichtenfeld. Wisch ihn mit dem Finger weg.';

  @override
  String get settingsSnowSpeedBrisk => 'Flott';

  @override
  String get settingsSnowSpeedCalm => 'Ruhig';

  @override
  String get settingsSnowSpeedNormal => 'Normal';

  @override
  String get settingsSoon => 'Bald';

  @override
  String get settingsStorageCache => 'Cache';

  @override
  String get settingsStorageClear => 'Leeren';

  @override
  String get settingsStorageClearCache => 'Cache leeren';

  @override
  String get settingsStorageClearConfirm =>
      'Cache leeren? Bilder werden wieder geladen, wenn du sie brauchst.';

  @override
  String get settingsStorageCleared => 'Cache geleert';

  @override
  String get settingsStorageClearing => 'Wird geleert...';

  @override
  String get settingsStorageDescription =>
      'Speicherplatz, den Later auf diesem Handy belegt';

  @override
  String get settingsStorageFooter =>
      'Fotos, die du für Kapseln aufgenommen oder ausgewählt hast, und Bilder aus dem Internet. Deine Kapseln, Chats und dein Konto bleiben erhalten.';

  @override
  String get settingsStreakFooter =>
      'Nur dieses Telefon: Die Erinnerung kommt von diesem Telefon, auch offline, nicht von deinen anderen Geräten.';

  @override
  String settingsStreakReminderHint(String time) {
    return 'Jeden Tag um $time, außer heute zählt schon eine Kapsel';
  }

  @override
  String get settingsStreakReminderTime => 'Uhrzeit';

  @override
  String settingsSupportInfoApp(String version) {
    return 'App: Later $version';
  }

  @override
  String settingsSupportInfoPhone(String system) {
    return 'Handy: $system';
  }

  @override
  String settingsSupportInfoUserId(String uid) {
    return 'Nutzer-ID: $uid';
  }

  @override
  String get settingsThemeDark => 'Dunkel';

  @override
  String get settingsThemeLight => 'Hell';

  @override
  String get settingsThemeSystem => 'Wie das Handy';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsUnblock => 'Blockierung aufheben';

  @override
  String get settingsUnblocking => 'Wird aufgehoben...';

  @override
  String get settingsUnitsKilometres => 'Kilometer';

  @override
  String get settingsUnitsMiles => 'Meilen';

  @override
  String get settingsUploadsWifiOnly => 'Nur über WLAN hochladen';

  @override
  String get settingsUploadsWifiOnlyHint =>
      'Kapseln ohne WLAN warten auf dem Telefon, bis WLAN da ist.';

  @override
  String get settingsUsername => 'Benutzername';

  @override
  String settingsUsernameAvailable(String username) {
    return '$username ist frei';
  }

  @override
  String get settingsUsernameDescription =>
      'Darüber finden dich deine Freunde auf Later und fügen dich hinzu';

  @override
  String get settingsUsernameHint => 'Neuer Benutzername';

  @override
  String settingsUsernameTaken(String username) {
    return '$username ist vergeben';
  }

  @override
  String get settingsUsernameUpdated => 'Benutzername geändert!';

  @override
  String get settingsVisibilityFriends => 'Freunde';

  @override
  String get settingsVisibilityFriendsHint => 'Nur deine Freunde';

  @override
  String get settingsVisibilityPrivate => 'Privat';

  @override
  String get settingsVisibilityPrivateHint => 'Nur du';

  @override
  String get settingsVisibilityPublic => 'Öffentlich';

  @override
  String get settingsVisibilityPublicHint => 'Alle auf der Karte';

  @override
  String get settingsYourPassword => 'Dein Passwort';

  @override
  String get stampChangePhoto => 'Foto ändern';

  @override
  String get stampColour => 'Farbe';

  @override
  String get stampColourAny => 'Beliebige Farbe';

  @override
  String get stampColourBlack => 'Schwarz';

  @override
  String get stampColourBlue => 'Blau';

  @override
  String get stampColourForest => 'Waldgrün';

  @override
  String get stampColourGreen => 'Grün';

  @override
  String get stampColourHex => 'Farbcode';

  @override
  String get stampColourOrange => 'Orange';

  @override
  String get stampColourPaper => 'Papier';

  @override
  String get stampColourRecent => 'Zuletzt';

  @override
  String get stampColourRed => 'Rot';

  @override
  String get stampColourWhite => 'Weiß';

  @override
  String get stampColourYellow => 'Gelb';

  @override
  String get stampDone => 'Fertig';

  @override
  String get stampPreview => 'Vorschau';

  @override
  String get stampSaveFailed =>
      'Deine Briefmarke konnte nicht gespeichert werden. Bitte versuche es erneut.';

  @override
  String get stampSeenWhere =>
      'Freunde sehen sie auf deiner Postkarte und in ihrer Freunde-Karte';

  @override
  String get stampShapeClassic => 'Klassisch';

  @override
  String get stampShapeLabel => 'Form';

  @override
  String get stampShapePolaroid => 'Polaroid';

  @override
  String get stampShapeRound => 'Rund';

  @override
  String get stampShapeRounded => 'Abgerundet';

  @override
  String get stampShapeSoft => 'Weich';

  @override
  String get stampShapeTicket => 'Ticket';

  @override
  String get stampTitle => 'Deine Briefmarke';

  @override
  String get stampsLater => 'Später';

  @override
  String get stampsNew => 'Neuer Stempel';

  @override
  String get stampsOpenPassport => 'Pass öffnen';

  @override
  String get stampsPageLabel => 'STEMPEL';

  @override
  String stampsTownNumber(String town, String ordinal) {
    return '$town, deine $ordinal Stadt';
  }

  @override
  String get streakAtRisk =>
      'Heute zählt noch nicht: Hinterlasse vor Mitternacht eine Kapsel, um deine Serie zu halten.';

  @override
  String get streakBest => 'Beste Serie';

  @override
  String streakDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String streakKeepHoursLeft(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Noch $hours Stunden.',
      one: 'Noch 1 Stunde.',
    );
    return 'Mach heute eine Kapsel, um sie zu halten. $_temp0';
  }

  @override
  String streakLongest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '1 Tag',
    );
    return 'Längste: $_temp0';
  }

  @override
  String get streakMakeCapsule => 'Kapsel erstellen';

  @override
  String get streakNoneTitle => 'Noch keine Serie';

  @override
  String get streakPageTitle => 'Serie';

  @override
  String streakRemindAt(String time) {
    return 'Erinnere mich um $time';
  }

  @override
  String get streakReminderDenied =>
      'Erlaube Later in den Telefoneinstellungen Benachrichtigungen, um die Erinnerung zu bekommen';

  @override
  String streakReminderKeepBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Deine Serie von $count Tagen endet um Mitternacht. Eine Kapsel heute hält sie.',
      one:
          'Deine Serie von 1 Tag endet um Mitternacht. Eine Kapsel heute hält sie.',
    );
    return '$_temp0';
  }

  @override
  String get streakReminderKeepTitle => 'Halte deine Serie';

  @override
  String get streakReminderPushOff =>
      'Benachrichtigungen sind in den Einstellungen aus';

  @override
  String get streakReminderStartTitle => 'Heute eine Kapsel?';

  @override
  String get streakReminderTimeTitle => 'Erinnere mich um';

  @override
  String get streakSafe => 'Heute zählt. Bis morgen!';

  @override
  String get streakStartToday => 'Mach heute eine Kapsel und starte eine Serie';

  @override
  String get streakThisWeek => 'Diese Woche';

  @override
  String get viewerChange => 'Ändern';

  @override
  String get viewerCoverPhoto => 'Titelbild';

  @override
  String get viewerStamp => 'Briefmarke';

  @override
  String get viewerSwipeDown => 'Zum Schließen nach unten wischen';

  @override
  String worldCapsules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kapseln',
      one: '1 Kapsel',
    );
    return '$_temp0';
  }

  @override
  String get worldTitle => 'Reisepass';
}
