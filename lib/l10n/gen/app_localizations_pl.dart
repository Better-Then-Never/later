// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get achievementAnimator => 'Animator';

  @override
  String achievementAnimatorGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zrób $count ruchomej kapsuły',
      many: 'Zrób $count ruchomych kapsuł',
      few: 'Zrób $count ruchome kapsuły',
      one: 'Zrób $count ruchomą kapsułę',
    );
    return '$_temp0';
  }

  @override
  String get achievementChatterbox => 'Gaduła';

  @override
  String achievementChatterboxGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Napisz $count komentarza',
      many: 'Napisz $count komentarzy',
      few: 'Napisz $count komentarze',
      one: 'Napisz $count komentarz',
    );
    return '$_temp0';
  }

  @override
  String get achievementCollector => 'Kolekcjoner';

  @override
  String achievementCollectorGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Utwórz $count kapsuły',
      many: 'Utwórz $count kapsuł',
      few: 'Utwórz $count kapsuły',
      one: 'Utwórz $count kapsułę',
    );
    return '$_temp0';
  }

  @override
  String get achievementCrowdPleaser => 'Ulubieniec publiczności';

  @override
  String achievementCrowdPleaserGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zdobądź $count reakcji',
      many: 'Zdobądź $count reakcji',
      few: 'Zdobądź $count reakcje',
      one: 'Zdobądź $count reakcję',
    );
    return '$_temp0';
  }

  @override
  String get achievementCurious => 'Ciekawski';

  @override
  String achievementCuriousGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Otwórz $count cudzej kapsuły',
      many: 'Otwórz $count cudzych kapsuł',
      few: 'Otwórz $count cudze kapsuły',
      one: 'Otwórz $count cudzą kapsułę',
    );
    return '$_temp0';
  }

  @override
  String get achievementEarlyBird => 'Ranny ptaszek';

  @override
  String achievementEarlyBirdGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Utwórz $count kapsuły między 5 a 8 rano',
      many: 'Utwórz $count kapsuł między 5 a 8 rano',
      few: 'Utwórz $count kapsuły między 5 a 8 rano',
      one: 'Utwórz $count kapsułę między 5 a 8 rano',
    );
    return '$_temp0';
  }

  @override
  String get achievementExplorer => 'Odkrywca';

  @override
  String achievementExplorerGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zostaw kapsuły w $count różnych miejscach',
      many: 'Zostaw kapsuły w $count różnych miejscach',
      few: 'Zostaw kapsuły w $count różnych miejscach',
      one: 'Zostaw kapsułę w $count miejscu',
    );
    return '$_temp0';
  }

  @override
  String get achievementFirstCapsule => 'Pierwsza kapsuła';

  @override
  String get achievementFirstCapsuleGoal => 'Utwórz pierwszą kapsułę';

  @override
  String get achievementFriendly => 'Towarzyski';

  @override
  String achievementFriendlyGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zdobądź $count znajomego',
      many: 'Zdobądź $count znajomych',
      few: 'Zdobądź $count znajomych',
      one: 'Zdobądź $count znajomego',
    );
    return '$_temp0';
  }

  @override
  String get achievementNightOwl => 'Nocny marek';

  @override
  String achievementNightOwlGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Utwórz $count kapsuły między północą a 5 rano',
      many: 'Utwórz $count kapsuł między północą a 5 rano',
      few: 'Utwórz $count kapsuły między północą a 5 rano',
      one: 'Utwórz $count kapsułę między północą a 5 rano',
    );
    return '$_temp0';
  }

  @override
  String get achievementOpenBook => 'Otwarta księga';

  @override
  String achievementOpenBookGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Udostępnij $count publicznej kapsuły',
      many: 'Udostępnij $count publicznych kapsuł',
      few: 'Udostępnij $count publiczne kapsuły',
      one: 'Udostępnij $count publiczną kapsułę',
    );
    return '$_temp0';
  }

  @override
  String get achievementStreak => 'W formie';

  @override
  String achievementStreakGoal(int count) {
    return 'Utrzymaj serię przez $count dni';
  }

  @override
  String get achievementTraveler => 'Podróżnik';

  @override
  String achievementTravelerGoal(String km) {
    return 'Pokonaj $km km między swoimi kapsułami';
  }

  @override
  String achievementsAllLevels(int count) {
    return 'Wszystkie poziomy zdobyte ($count)';
  }

  @override
  String achievementsCount(int done, int total) {
    return '$done z $total';
  }

  @override
  String get achievementsDescription =>
      'Zdobywasz je, korzystając z Later, nigdy za pieniądze';

  @override
  String get achievementsDone => 'Zdobyte';

  @override
  String get achievementsGroupCapsules => 'Kapsuły';

  @override
  String get achievementsGroupFriends => 'Znajomi';

  @override
  String get achievementsGroupHabits => 'Nawyki';

  @override
  String get achievementsGroupPlaces => 'Miejsca';

  @override
  String achievementsLevelPercent(int level, int percent) {
    return 'Poziom $level · $percent%';
  }

  @override
  String get achievementsNoneYet => 'Do pierwszego dzieli cię jedna kapsuła.';

  @override
  String get achievementsNotStarted => 'Nierozpoczęte';

  @override
  String achievementsPercent(int percent) {
    return '$percent%';
  }

  @override
  String achievementsProgressOf(String value, String goal, String left) {
    return '$value z $goal · zostało $left';
  }

  @override
  String get achievementsSeePassport => 'Zobacz swoje kraje w Paszporcie';

  @override
  String achievementsStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Seria: $count dnia',
      many: 'Seria: $count dni',
      few: 'Seria: $count dni',
      one: 'Seria: $count dzień',
    );
    return '$_temp0';
  }

  @override
  String get achievementsStreakKeep =>
      'Utwórz dziś kapsułę, żeby utrzymać serię';

  @override
  String get achievementsStreakTodayDone => 'Dzisiejszy dzień już się liczy';

  @override
  String achievementsTier(int tier, int tiers) {
    return 'Poziom $tier z $tiers';
  }

  @override
  String get achievementsTitle => 'Osiągnięcia';

  @override
  String get appName => 'Later';

  @override
  String get authBackToLogin => 'Wróć do logowania';

  @override
  String get authContinueWithGoogle => 'Kontynuuj z Google';

  @override
  String get authCreateAccount => 'Utwórz konto';

  @override
  String get authEmailHint => 'E-mail';

  @override
  String get authEnterEmail => 'Wpisz swój e-mail.';

  @override
  String get authEnterPassword => 'Wpisz hasło.';

  @override
  String get authEntering => 'Przygotowujemy twoją mapę…';

  @override
  String get authErrorEmailInUse => 'Ten e-mail ma już konto. Zaloguj się.';

  @override
  String get authErrorEmailTaken =>
      'Ten adres e-mail jest już używany przez inne konto.';

  @override
  String get authErrorInvalidCredential =>
      'E-mail lub hasło się nie zgadza. Spróbuj ponownie albo ustaw nowe hasło.';

  @override
  String get authErrorInvalidEmail => 'Adres e-mail jest nieprawidłowy.';

  @override
  String get authErrorMethodDisabled => 'Ta metoda logowania jest wyłączona.';

  @override
  String get authErrorPickGoogleAccount =>
      'Wybierz konto Google, przez które się logujesz.';

  @override
  String get authErrorRecentLogin => 'Potwierdź, że to ty, i spróbuj ponownie.';

  @override
  String get authErrorTooManyRequests =>
      'Zbyt wiele prób. Spróbuj ponownie później.';

  @override
  String get authErrorUserDisabled => 'To konto zostało wyłączone.';

  @override
  String get authErrorWeakPassword => 'Hasło jest za słabe.';

  @override
  String get authErrorWrongPassword => 'Nieprawidłowe hasło.';

  @override
  String get authForgotPassword => 'Nie pamiętasz hasła?';

  @override
  String get authGoToLogIn => 'Zaloguj się';

  @override
  String get authGoToSignUp => 'Utwórz konto';

  @override
  String get authGoogleFailed =>
      'Nie udało się zalogować przez Google. Spróbuj ponownie.';

  @override
  String get authHaveAccount => 'Masz już konto?';

  @override
  String get authHidePassword => 'Ukryj hasło';

  @override
  String get authIntroLeaveCaption => 'Kraków, 4 gru';

  @override
  String get authIntroLeaveText =>
      'Zrób zdjęcie, przypnij je do miejsca i wybierz, kto może je otworzyć.';

  @override
  String get authIntroLeaveTitle => 'Zostaw chwilę tam,\ngdzie się wydarzyła';

  @override
  String get authIntroOpenCaption => 'Czeka tu na ciebie';

  @override
  String get authIntroOpenFriend => 'Bob jest 350 m stąd';

  @override
  String get authIntroOpenText =>
      'Kapsuła może czekać w swoim miejscu, do daty albo jedno i drugie. Ty decydujesz.';

  @override
  String get authIntroOpenTitle => 'Znajomi otworzą,\ngdy tam dotrą';

  @override
  String get authIntroPassportText =>
      'Zostawiaj kapsuły w podróży i patrz, jak zapełnia się Paszport.';

  @override
  String get authIntroPassportTitle => 'Każde miasto to\nstempel w Paszporcie';

  @override
  String authLegalNotice(String terms, String privacy) {
    return 'Kontynuując, akceptujesz $terms i $privacy';
  }

  @override
  String get authLinkOpenFailed => 'Nie udało się otworzyć strony.';

  @override
  String get authLogInButton => 'Zaloguj się';

  @override
  String get authLoginSubtitle =>
      'Zaloguj się, by zobaczyć kapsuły swoje i znajomych.';

  @override
  String get authLoginTitle => 'Witaj ponownie';

  @override
  String get authMailOpenFailed => 'Nie udało się otworzyć aplikacji poczty.';

  @override
  String get authNoAccount => 'Pierwszy raz w Later?';

  @override
  String get authOpenMail => 'Otwórz pocztę';

  @override
  String get authOr => 'lub';

  @override
  String authPasswordHelp(int count) {
    return 'Co najmniej $count znaków. Dobrze sprawdza się kilka słów pod rząd.';
  }

  @override
  String get authPasswordHint => 'Hasło';

  @override
  String get authPasswordTooCommon =>
      'To hasło zbyt łatwo odgadnąć. Wybierz inne.';

  @override
  String authPasswordTooShort(int count) {
    return 'Użyj co najmniej $count znaków.';
  }

  @override
  String get authPermissionCameraAllow => 'Zezwól na aparat';

  @override
  String get authPermissionCameraText =>
      'Later używa aparatu do zdjęć i filmów, które zostawiasz.';

  @override
  String get authPermissionCameraTitle => 'Kapsuła zaczyna się\nod zdjęcia';

  @override
  String get authPermissionLocationAllow => 'Zezwól na lokalizację';

  @override
  String get authPermissionLocationText =>
      'Lokalizacja przypina kapsułę tam, gdzie jesteś, i znajduje te czekające w pobliżu. Tylko gdy używasz Later.';

  @override
  String get authPermissionLocationTitle => 'Kapsuła mieszka\nw swoim miejscu';

  @override
  String get authPermissionNotNow => 'Nie teraz';

  @override
  String get authPermissionNotificationsAllow => 'Zezwól na powiadomienia';

  @override
  String get authPermissionNotificationsText =>
      'Powiadomienie, gdy znajomy zostawi ci kapsułę, napisze albo cię zaobserwuje.';

  @override
  String get authPermissionNotificationsTitle =>
      'Wiedz, kiedy czeka\nna ciebie kapsuła';

  @override
  String get authPrivacyPolicy => 'Politykę prywatności';

  @override
  String get authProfileChangeLater => 'Jedno i drugie możesz później zmienić.';

  @override
  String get authProfileErrorText => 'Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get authProfileErrorTitle => 'Nie udało się wczytać profilu';

  @override
  String get authProfileSubtitle =>
      'Wybierz, jak znajomi będą cię widzieć i znajdować.';

  @override
  String get authProfileTitle => 'Prawie gotowe';

  @override
  String get authResetDescription =>
      'Wpisz e-mail, a wyślemy ci link do ustawienia nowego.';

  @override
  String get authResetNoEmail =>
      'Nie ma wiadomości? Sprawdź spam albo wyślij ponownie';

  @override
  String authResetNoEmailIn(String time) {
    return 'Nie ma wiadomości? Sprawdź spam albo wyślij ponownie za $time';
  }

  @override
  String get authResetSend => 'Wyślij link';

  @override
  String authResetSentText(String email) {
    return 'Jeśli $email ma konto w Later, link do nowego hasła jest już w drodze.';
  }

  @override
  String get authResetSentTitle => 'Sprawdź skrzynkę';

  @override
  String get authResetTitle => 'Nie pamiętasz hasła?';

  @override
  String get authSendAgain => 'Wyślij ponownie';

  @override
  String authSendAgainIn(String time) {
    return 'Wyślij ponownie za $time';
  }

  @override
  String get authShowPassword => 'Pokaż hasło';

  @override
  String get authSignInAgain => 'Zaloguj się ponownie.';

  @override
  String get authSignupSubtitle => 'To zajmie minutę.';

  @override
  String get authSignupTitle => 'Utwórz konto';

  @override
  String authStepOf(int step, int total) {
    return 'Krok $step z $total';
  }

  @override
  String get authStrengthCommon => 'Łatwe do odgadnięcia';

  @override
  String get authStrengthFair => 'Przeciętne hasło';

  @override
  String get authStrengthGood => 'Dobre hasło';

  @override
  String get authStrengthShort => 'Za krótkie';

  @override
  String get authStrengthStrong => 'Silne hasło';

  @override
  String get authTermsOfUse => 'Warunki korzystania';

  @override
  String get authVerifyDone => 'E-mail potwierdzony.';

  @override
  String get authVerifySent => 'Wysłano. Sprawdź skrzynkę.';

  @override
  String authVerifyText(String email) {
    return 'Wysłaliśmy link na $email. Otwórz go, by potwierdzić, że to ty.';
  }

  @override
  String get authVerifyTitle => 'Potwierdź e-mail';

  @override
  String get capsulesAdjust => 'Dopasuj';

  @override
  String get capsulesAdjustHint => 'Po dotknięciu otworzy się całe zdjęcie.';

  @override
  String get capsulesAdjustTitle =>
      'Przeciągnij, aby przesunąć, rozsuń palce, aby powiększyć';

  @override
  String get capsulesApproxOffForHere =>
      'Wyłączone: otwieranie tylko tutaj wymaga dokładnego miejsca';

  @override
  String get capsulesAuthorChip => 'Autor';

  @override
  String capsulesBlockAuthor(String name) {
    return 'Zablokuj: $name';
  }

  @override
  String capsulesBy(String name) {
    return 'Autor: $name';
  }

  @override
  String capsulesByWith(String name, String others) {
    return '$name i $others';
  }

  @override
  String get capsulesCalendarNext => 'Następny miesiąc';

  @override
  String get capsulesCalendarPrevious => 'Poprzedni miesiąc';

  @override
  String get capsulesCameraAccessDenied =>
      'Zezwól na dostęp do aparatu w ustawieniach, żeby zrobić zdjęcie';

  @override
  String get capsulesCameraExposure => 'Jasność';

  @override
  String get capsulesCameraFlashAuto => 'Lampa błyskowa: auto';

  @override
  String get capsulesCameraFlashAutoBadge => 'A';

  @override
  String get capsulesCameraFlashOff => 'Flesz wyłączony';

  @override
  String get capsulesCameraFlashOn => 'Flesz włączony';

  @override
  String get capsulesCameraFlashTorch => 'Latarka włączona';

  @override
  String get capsulesCameraFlashTorchBadge => 'L';

  @override
  String get capsulesCameraGrid => 'Siatka';

  @override
  String get capsulesCameraHoldForLoop => 'Przytrzymaj, by nagrać pętlę';

  @override
  String get capsulesCameraLoopRelease => 'Puść, aby zakończyć';

  @override
  String get capsulesCameraModeLoop => 'Pętla';

  @override
  String get capsulesCameraModePhoto => 'Zdjęcie';

  @override
  String get capsulesCameraStartFailed => 'Nie udało się uruchomić aparatu';

  @override
  String get capsulesCameraStartLoop => 'Zacznij pętlę';

  @override
  String get capsulesCameraStopLoop => 'Zatrzymaj pętlę';

  @override
  String get capsulesCameraSwitch => 'Przełącz aparat';

  @override
  String get capsulesCameraTakePhoto => 'Zrób zdjęcie';

  @override
  String get capsulesCameraTakePhotoOrLoop =>
      'Zrób zdjęcie. Przytrzymaj, by nagrać pętlę';

  @override
  String get capsulesCameraTapForLoop =>
      'Dotknij, by zacząć, i jeszcze raz, by skończyć';

  @override
  String capsulesCameraTimerHint(int seconds) {
    return 'Zdjęcie za $seconds s';
  }

  @override
  String get capsulesCameraTimerOff => 'Samowyzwalacz wyłączony';

  @override
  String capsulesCameraTimerOn(int seconds) {
    return 'Samowyzwalacz, $seconds s';
  }

  @override
  String capsulesCameraTimerSeconds(int seconds) {
    return '${seconds}s';
  }

  @override
  String get capsulesCameraUnavailable => 'Brak dostępnego aparatu';

  @override
  String capsulesCameraZoomTo(String zoom) {
    return 'Powiększenie $zoom×';
  }

  @override
  String get capsulesCoAuthorsDone => 'Gotowe';

  @override
  String get capsulesCoAuthorsPick => 'Z kim go zrobiłeś';

  @override
  String capsulesCoAuthorsTooMany(int count) {
    return 'Najwyżej $count współautorów';
  }

  @override
  String get capsulesColorBlue => 'Niebieski';

  @override
  String get capsulesColorGreen => 'Zielony';

  @override
  String get capsulesColorOrange => 'Pomarańczowy';

  @override
  String get capsulesColorPurple => 'Fioletowy';

  @override
  String get capsulesColorRed => 'Czerwony';

  @override
  String get capsulesColorYellow => 'Żółty';

  @override
  String get capsulesCommentDelete => 'Usuń komentarz';

  @override
  String get capsulesCommentDeleteConfirm => 'Usunąć ten komentarz?';

  @override
  String get capsulesCommentDeleteFailed => 'Nie udało się usunąć komentarza';

  @override
  String get capsulesCommentFailed => 'Nie udało się dodać komentarza';

  @override
  String get capsulesCommentHint => 'Dodaj komentarz...';

  @override
  String get capsulesCommentTooLong =>
      'Komentarz może mieć najwyżej 500 znaków';

  @override
  String get capsulesComments => 'Komentarze';

  @override
  String get capsulesCommentsEarlier => 'Pokaż wcześniejsze komentarze';

  @override
  String get capsulesCommentsEmpty => 'Nie ma jeszcze komentarzy';

  @override
  String get capsulesCommentsEmptyHint => 'Napisz coś jako pierwszy.';

  @override
  String capsulesCommentsEmptyHintFor(String name) {
    return '$name zobaczy, co tu napiszesz.';
  }

  @override
  String capsulesCommentsPill(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Komentarze · $count',
      zero: 'Skomentuj',
    );
    return '$_temp0';
  }

  @override
  String get capsulesComposerDone => 'Gotowe';

  @override
  String get capsulesComposerTitle => 'Opis';

  @override
  String get capsulesCopied => 'Skopiowano';

  @override
  String get capsulesCopyText => 'Kopiuj tekst';

  @override
  String get capsulesCreationAllowComments => 'Pozwól komentować';

  @override
  String get capsulesCreationAllowReactions => 'Pozwól reagować';

  @override
  String get capsulesCreationAnytime => 'Kiedy chcesz';

  @override
  String get capsulesCreationApproximate => 'Przybliżona lokalizacja';

  @override
  String get capsulesCreationApproximateHint =>
      'Około kilometra obok, nie w dokładnym miejscu';

  @override
  String get capsulesCreationCoAuthors => 'Razem z';

  @override
  String capsulesCreationCoAuthorsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count znajomych',
      many: '$count znajomych',
      few: '$count znajomych',
      one: '1 znajomy',
    );
    return '$_temp0';
  }

  @override
  String get capsulesCreationCoAuthorsNone => 'Tylko ja';

  @override
  String get capsulesCreationColor => 'Kolor';

  @override
  String get capsulesCreationDescriptionHint => 'Dodaj opis...';

  @override
  String get capsulesCreationLeftToday =>
      'Zostawiona dziś · otwórz, kiedy chcesz';

  @override
  String get capsulesCreationLeftTodayHere =>
      'Zostawiona dziś · otwiera się tutaj';

  @override
  String capsulesCreationLeftTodayOpens(String date) {
    return 'Zostawiona dziś · otworzy się $date';
  }

  @override
  String capsulesCreationLeftTodayOpensHere(String date) {
    return 'Zostawiona dziś · otwiera się $date, tutaj';
  }

  @override
  String get capsulesCreationOpenAt => 'Jak się otworzy';

  @override
  String get capsulesCreationOptions => 'Opcje';

  @override
  String get capsulesCreationPrivacy => 'Kto ją zobaczy';

  @override
  String get capsulesCreationRetake => 'Zrób ponownie';

  @override
  String get capsulesCreationSettings => 'Ustawienia';

  @override
  String get capsulesCreationShowAuthor => 'Pokazuj moje imię';

  @override
  String get capsulesCreationShowAuthorHint => 'Inni zobaczą, kto ją zostawił';

  @override
  String get capsulesCreationSpeed => 'Tempo';

  @override
  String get capsulesCreationSubmit => 'Utwórz kapsułę';

  @override
  String get capsulesCreationTitle => 'Nowa kapsuła';

  @override
  String get capsulesCreationTitleHint => 'Dodaj tytuł...';

  @override
  String capsulesDatesLeft(String date) {
    return 'Zostawiona $date';
  }

  @override
  String capsulesDatesLeftOpened(String left, String opened) {
    return 'Zostawiona $left · otwarta $opened';
  }

  @override
  String get capsulesDefaultTitle => 'Kapsuła';

  @override
  String get capsulesDeleteCapsule => 'Usuń kapsułę';

  @override
  String get capsulesDraftBadge => 'Niedokończona';

  @override
  String get capsulesDraftContinue => 'Kontynuuj';

  @override
  String get capsulesDraftDiscard => 'Odrzuć niedokończoną kapsułę';

  @override
  String capsulesDraftOpens(String date) {
    return 'otworzy się $date';
  }

  @override
  String get capsulesDraftTitle => 'Niedokończona kapsuła';

  @override
  String get capsulesErrorHereUnavailable =>
      'Otwieranie tylko tutaj nie jest jeszcze dostępne. Wybierz Wszędzie i spróbuj ponownie.';

  @override
  String get capsulesErrorNoLocation =>
      'Nie udało się ustalić twojej lokalizacji';

  @override
  String get capsulesErrorSaveFailed => 'Nie udało się zapisać kapsuły';

  @override
  String get capsulesErrorSavedNotSent =>
      'Kapsuła została zapisana, ale nie wysłana. Dotknij przycisku jeszcze raz, żeby spróbować ponownie.';

  @override
  String capsulesForFriendTitle(String name) {
    return 'Kapsuła dla: $name';
  }

  @override
  String capsulesFrameRemove(int number) {
    return 'Usuń klatkę $number';
  }

  @override
  String get capsulesFramesHint => 'przytrzymaj i przeciągnij';

  @override
  String get capsulesFramesTitle => 'Klatki';

  @override
  String get capsulesHideReplies => 'Ukryj';

  @override
  String get capsulesHowAnytimeHint => 'Otwórz, kiedy chcesz';

  @override
  String get capsulesHowAnywhere => 'Gdziekolwiek';

  @override
  String get capsulesHowAnywhereHint =>
      'Gdziekolwiek będziesz, gdy się otworzy';

  @override
  String get capsulesHowHere => 'Tylko gdy tu wrócę';

  @override
  String get capsulesHowHereHint => 'W promieniu 150 m od tego miejsca';

  @override
  String get capsulesHowPick => 'Wybierz datę';

  @override
  String get capsulesHowPickHint => 'Wybierz dzień w kalendarzu';

  @override
  String get capsulesHowSummaryAnytime =>
      'Otworzysz ją, kiedy chcesz. Zostaje na mapie tam, gdzie ją zostawisz.';

  @override
  String get capsulesHowSummaryAnytimeHere =>
      'Otwiera się w każdej chwili, ale tylko w promieniu 150 m od tego miejsca.';

  @override
  String capsulesHowSummaryDate(String date) {
    return 'Otworzy się $date. Zostaje na mapie tam, gdzie ją zostawisz.';
  }

  @override
  String capsulesHowSummaryDateHere(String date) {
    return 'Otwiera się $date, tylko w promieniu 150 m od tego miejsca.';
  }

  @override
  String get capsulesHowTitle => 'Jak się otworzy?';

  @override
  String get capsulesHowWhen => 'Kiedy';

  @override
  String get capsulesHowWhere => 'Gdzie';

  @override
  String get capsulesLeaveCoAuthors => 'Usuń mnie ze współautorów';

  @override
  String get capsulesLeftCoAuthors => 'Nie jesteś już współautorem';

  @override
  String get capsulesLinkNotShared => 'Ta kapsuła nie jest ci udostępniona';

  @override
  String capsulesLoopBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pętla · $count klatki',
      many: 'Pętla · $count klatek',
      few: 'Pętla · $count klatki',
      one: 'Pętla · $count klatka',
    );
    return '$_temp0';
  }

  @override
  String get capsulesLoopMark => 'Pętla';

  @override
  String get capsulesMore => 'Więcej';

  @override
  String get capsulesOpenInMonth => 'Za miesiąc';

  @override
  String get capsulesOpenInYear => 'Za rok';

  @override
  String get capsulesPinBack => 'Wróć do mnie';

  @override
  String get capsulesPinHint =>
      'Przesuń mapę, by postawić kapsułę dokładnie, do 1 km.';

  @override
  String get capsulesPinTitle => 'Przesuń pinezkę';

  @override
  String get capsulesPinTooFar => 'Kapsuła zostaje do 1 km od ciebie.';

  @override
  String get capsulesPinUse => 'Postaw tutaj';

  @override
  String get capsulesQueued =>
      'Zapisano w telefonie. Wyślemy, gdy wrócisz do sieci.';

  @override
  String get capsulesQuickReply => 'Odpowiedz autorowi';

  @override
  String get capsulesQuickReplyAttached => 'dołączona do wiadomości';

  @override
  String capsulesQuickReplyHint(String name) {
    return 'Napisz do $name…';
  }

  @override
  String capsulesQuickReplySent(String name) {
    return 'Wysłano: $name';
  }

  @override
  String capsulesReactWith(String emoji) {
    return 'Zareaguj: $emoji';
  }

  @override
  String get capsulesReactionFailed => 'Nie udało się zapisać reakcji';

  @override
  String get capsulesReply => 'Odpowiedz';

  @override
  String capsulesReplyTo(String name) {
    return 'Odpowiedz: $name';
  }

  @override
  String capsulesReplyingTo(String name) {
    return 'Odpowiedź do: $name';
  }

  @override
  String get capsulesReport => 'Zgłoś';

  @override
  String get capsulesReportAbuse => 'Nękanie lub nienawiść';

  @override
  String get capsulesReportCapsule => 'Zgłoś kapsułę';

  @override
  String get capsulesReportHint =>
      'Zespół Later to sprawdzi. Autor nie dowie się, kto to zgłosił.';

  @override
  String get capsulesReportNudity => 'Nagość';

  @override
  String get capsulesReportOther => 'Coś innego';

  @override
  String get capsulesReportPrivacy => 'Prywatne informacje';

  @override
  String get capsulesReportSent =>
      'Dzięki za zgłoszenie. Zespół Later się temu przyjrzy.';

  @override
  String get capsulesReportSpam => 'Spam';

  @override
  String get capsulesReportTitle => 'Co jest nie tak?';

  @override
  String get capsulesReportViolence => 'Przemoc';

  @override
  String capsulesSeeReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zobacz $count odpowiedzi',
      many: 'Zobacz $count odpowiedzi',
      few: 'Zobacz $count odpowiedzi',
      one: 'Zobacz $count odpowiedź',
    );
    return '$_temp0';
  }

  @override
  String get capsulesShare => 'Udostępnij';

  @override
  String capsulesShareMessage(String title, String link) {
    return 'Kapsuła czasu w Later: $title\n$link';
  }

  @override
  String get capsulesShowOnMap => 'Pokaż na mapie';

  @override
  String get capsulesSpeedFast => 'Szybko';

  @override
  String get capsulesSpeedNormal => 'Normalnie';

  @override
  String get capsulesSpeedSlow => 'Wolno';

  @override
  String get capsulesTo => 'Do';

  @override
  String get capsulesUnsealAlmost => 'Już prawie…';

  @override
  String get capsulesUnsealInside => 'Coś jest w środku';

  @override
  String get capsulesUnsealKeep => 'Kręć dalej…';

  @override
  String capsulesUnsealOpen(String date) {
    return 'OTWORZYĆ $date';
  }

  @override
  String get capsulesUnsealPlate => 'KAPSUŁA CZASU';

  @override
  String capsulesUnsealSealed(String date) {
    return 'ZAMKNIĘTA $date';
  }

  @override
  String get capsulesUnsealTouch => 'Dotknij nakrętki';

  @override
  String get capsulesUnsealTurn => 'Odkręć, żeby otworzyć';

  @override
  String get capsulesUnsealTurnHint => 'Rysuj kółka na nakrętce, w lewo';

  @override
  String get capsulesUnsealUnroll => 'Rozwiń';

  @override
  String get capsulesUnsealUnrollHint => 'Pociągnij zwój w dół';

  @override
  String get capsulesWhoEveryone => 'Wszyscy';

  @override
  String get capsulesWhoFriends => 'Znajomi';

  @override
  String get capsulesWhoOnlyMe => 'Tylko ja';

  @override
  String capsulesWith(String names) {
    return 'Razem z: $names';
  }

  @override
  String capsulesWrapFrom(String name) {
    return 'Od $name';
  }

  @override
  String get capsulesWrapFromYou => 'Od ciebie';

  @override
  String get capsulesWrapOpen => 'Otwórz kapsułę';

  @override
  String capsulesWrapWaited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Czekała $count dnia',
      many: 'Czekała $count dni',
      few: 'Czekała $count dni',
      one: 'Czekała $count dzień',
    );
    return '$_temp0';
  }

  @override
  String get capsulesYou => 'Ty';

  @override
  String get commonBack => 'Wstecz';

  @override
  String get commonCancel => 'Anuluj';

  @override
  String commonCharCounter(int count, int max) {
    return '$count / $max';
  }

  @override
  String get commonConfirm => 'Potwierdź';

  @override
  String get commonContinue => 'Dalej';

  @override
  String get commonDelete => 'Usuń';

  @override
  String get commonErrorGeneric => 'Coś poszło nie tak. Spróbuj ponownie.';

  @override
  String get commonLoading => 'Ładowanie...';

  @override
  String commonNewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nowego',
      many: '$count nowych',
      few: '$count nowe',
      one: '$count nowe',
    );
    return '$_temp0';
  }

  @override
  String get commonNoConnection => 'Brak połączenia. Spróbuj ponownie.';

  @override
  String get commonRetry => 'Spróbuj ponownie';

  @override
  String get commonSave => 'Zapisz';

  @override
  String get commonSearchHint => 'Szukaj...';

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
      'Wciąż się ładuje. Połączenie wydaje się wolne.';

  @override
  String get commonTapToRetry => 'Dotknij, aby ponowić';

  @override
  String get commonUndo => 'Cofnij';

  @override
  String get commonUnknownUser => 'Nieznany użytkownik';

  @override
  String get commonUnknownUsername => 'nieznany';

  @override
  String get commonUntitled => 'Bez tytułu';

  @override
  String get commonUsernameRequired => 'Wpisz nazwę użytkownika';

  @override
  String get commonUsernameRules =>
      'Użyj od 3 do 30 liter łacińskich, cyfr, kropek, myślników lub podkreśleń';

  @override
  String get commonUsernameTaken => 'Ta nazwa użytkownika jest już zajęta';

  @override
  String get editProfileAboutYou => 'O Tobie';

  @override
  String get editProfileAdd => 'Dodaj';

  @override
  String get editProfileChange => 'Zmień';

  @override
  String get editProfileCover => 'Zdjęcie w tle';

  @override
  String get editProfileHomeTown => 'Miasto';

  @override
  String get editProfileHomeTownFailed =>
      'Nie udało się zapisać miasta. Spróbuj ponownie.';

  @override
  String get editProfileHomeTownHint => 'Warszawa';

  @override
  String get editProfileHomeTownNote => 'Widoczne na pocztówce i w paszporcie.';

  @override
  String get editProfileHomeTownUpdated => 'Miasto zaktualizowane';

  @override
  String get editProfilePhoto => 'Twoje zdjęcie';

  @override
  String get editProfileStamp => 'Znaczek';

  @override
  String editProfileStampValue(String shape, String colour) {
    return '$shape · $colour';
  }

  @override
  String get editProfileTitle => 'Edytuj profil';

  @override
  String get editProfileYourPostcard => 'Twoja pocztówka';

  @override
  String get failureNotFound => 'Ten element już nie istnieje.';

  @override
  String get failurePermission => 'Nie masz uprawnień do tej czynności.';

  @override
  String get followersEmptyHint =>
      'Tu pojawią się osoby obserwujące twoje kapsuły.';

  @override
  String get followersEmptyHintOther =>
      'Tu pojawią się osoby obserwujące kapsuły tej osoby.';

  @override
  String get followersEmptyTitle => 'Brak obserwujących';

  @override
  String get followingEmptyHint => 'Tu pojawią się osoby, które obserwujesz.';

  @override
  String get followingEmptyHintOther =>
      'Tu pojawią się osoby, które obserwuje ta osoba.';

  @override
  String get followingEmptyTitle => 'Brak obserwowanych';

  @override
  String get friendsAccept => 'Przyjmij';

  @override
  String get friendsAcceptRequestLabel => 'Przyjmij zaproszenie do znajomych';

  @override
  String get friendsAdd => 'Dodaj do znajomych';

  @override
  String get friendsAddPlus => '+ Dodaj';

  @override
  String get friendsAddTitle => 'Dodaj znajomych';

  @override
  String get friendsAskedToBeFriend => 'Chcą być twoimi znajomymi';

  @override
  String get friendsBlock => 'Zablokuj';

  @override
  String friendsBlockConfirmBody(String name) {
    return '$name nie zobaczy Twojego profilu ani kapsuł i nie napisze do Ciebie. Odblokujesz w Ustawieniach, w sekcji Zablokowani użytkownicy.';
  }

  @override
  String friendsBlockConfirmTitle(String name) {
    return 'Zablokować $name?';
  }

  @override
  String friendsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count znajomego',
      many: '$count znajomych',
      few: '$count znajomych',
      one: '1 znajomy',
    );
    return '$_temp0';
  }

  @override
  String get friendsDone => 'Gotowe';

  @override
  String get friendsEdit => 'Edytuj';

  @override
  String get friendsEmpty => 'Nie masz jeszcze znajomych';

  @override
  String get friendsEmptyHint =>
      'Szukaj po @nazwie albo zeskanuj kod QR znajomego. Tu pojawią się osoby, które znają Twoi znajomi.';

  @override
  String get friendsErrorAcceptRequest => 'Nie udało się przyjąć zaproszenia';

  @override
  String get friendsErrorBlock => 'Nie udało się zablokować użytkownika';

  @override
  String get friendsErrorCancelRequest => 'Nie udało się anulować zaproszenia';

  @override
  String get friendsErrorFollow => 'Nie udało się zacząć obserwować';

  @override
  String get friendsErrorLoadUsers => 'Nie udało się wczytać użytkowników';

  @override
  String get friendsErrorRejectRequest => 'Nie udało się odrzucić zaproszenia';

  @override
  String get friendsErrorRemoveFriend => 'Nie udało się usunąć ze znajomych';

  @override
  String get friendsErrorSendRequest =>
      'Nie udało się wysłać zaproszenia do znajomych';

  @override
  String get friendsErrorUnblock => 'Nie udało się odblokować użytkownika';

  @override
  String get friendsErrorUnfollow => 'Nie udało się przestać obserwować';

  @override
  String get friendsFindByUsernameHint =>
      'Szukaj po @nicku albo zeskanuj kod QR znajomego. Tutaj pojawią się osoby, które znają twoi znajomi.';

  @override
  String get friendsFollow => 'Obserwuj';

  @override
  String friendsFollowRow(String name) {
    return 'Powiadomienia o kapsułach: $name';
  }

  @override
  String get friendsFollowed =>
      'Obserwujesz! Dostaniesz powiadomienia o nowych kapsułach';

  @override
  String get friendsFollowing => 'Obserwujesz';

  @override
  String get friendsFriendCapsulesEmpty =>
      'Tutaj pojawią się kapsuły znajomego';

  @override
  String get friendsFriendCapsulesTitle => 'Kapsuły znajomego';

  @override
  String get friendsFromContacts => 'Z twoich kontaktów';

  @override
  String get friendsFromContactsDenied =>
      'Do tego Later potrzebuje dostępu do kontaktów';

  @override
  String get friendsFromContactsExplain =>
      'Later odczyta adresy e-mail z kontaktów na tym telefonie i wyśle tylko ich zaszyfrowane odciski. Zobaczysz osoby, które pozwoliły się znaleźć; nic z kontaktów nie jest zapisywane. Raz na godzinę.';

  @override
  String get friendsFromContactsFailed =>
      'Nie udało się teraz wyszukać znajomych';

  @override
  String get friendsFromContactsGo => 'Szukaj znajomych';

  @override
  String get friendsFromContactsNone =>
      'Nikogo z twoich kontaktów nie można jeszcze znaleźć w Later';

  @override
  String get friendsFromContactsTooSoon =>
      'Szukano przed chwilą. Spróbuj za godzinę.';

  @override
  String get friendsHideSuggestionLabel => 'Ukryj propozycję';

  @override
  String friendsMoreFor(String name) {
    return 'Więcej: $name';
  }

  @override
  String friendsMutualCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wspólnego znajomego',
      many: '$count wspólnych znajomych',
      few: '$count wspólnych znajomych',
      one: '1 wspólny znajomy',
    );
    return '$_temp0';
  }

  @override
  String get friendsMyFriendsTitle => 'Moi znajomi';

  @override
  String get friendsMyProfile => 'Mój profil';

  @override
  String get friendsNoMatches => 'Żaden znajomy nie pasuje do wyszukiwania';

  @override
  String get friendsNoRequestsHint =>
      'Gdy ktoś zaprosi cię do znajomych, zobaczysz to tutaj';

  @override
  String get friendsNoSuggestions => 'Brak kolejnych propozycji';

  @override
  String get friendsNotNow => 'Nie teraz';

  @override
  String get friendsOpenChat => 'Otwórz czat';

  @override
  String get friendsPeopleYouMayKnow => 'Osoby, które możesz znać';

  @override
  String friendsPinSheetCount(int pinned, int max) {
    return 'Przypięto $pinned z $max';
  }

  @override
  String get friendsPinSheetSearch => 'Znajdź znajomego';

  @override
  String get friendsPinSheetTitle => 'Przypnij do profilu';

  @override
  String get friendsPinToProfile => 'Przypnij do mojego profilu';

  @override
  String get friendsPinnedOnProfile => 'Przypięci na twoim profilu';

  @override
  String get friendsQrHint => 'Nakieruj na kod Later';

  @override
  String get friendsQrInvalid =>
      'Nieprawidłowy kod QR. Zeskanuj kod QR profilu Later.';

  @override
  String get friendsQrTitle => 'Zeskanuj kod QR';

  @override
  String get friendsReject => 'Odrzuć';

  @override
  String get friendsRemoveAction => 'Usuń';

  @override
  String friendsRemoveConfirmBody(String name) {
    return 'Możesz ponownie dodać $name później.';
  }

  @override
  String friendsRemoveConfirmTitle(String name) {
    return 'Usunąć $name ze znajomych?';
  }

  @override
  String get friendsRemoveFriend => 'Usuń ze znajomych';

  @override
  String get friendsReport => 'Zgłoś';

  @override
  String get friendsRequestAccepted => 'Zaproszenie do znajomych przyjęte!';

  @override
  String get friendsRequestAlreadyExists =>
      'Zaproszenie do znajomych zostało już wysłane';

  @override
  String get friendsRequestCancelled => 'Zaproszenie do znajomych anulowane';

  @override
  String get friendsRequestRejected => 'Zaproszenie do znajomych odrzucone';

  @override
  String get friendsRequestSent => 'Zaproszenie do znajomych wysłane!';

  @override
  String get friendsRequested => 'Wysłano';

  @override
  String get friendsRequestsEmptySubtitle =>
      'Gdy ktoś zaprosi Cię do znajomych, zobaczysz to tutaj';

  @override
  String get friendsRequestsEmptyTitle => 'Na razie brak zaproszeń';

  @override
  String friendsRequestsReceivedTabCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Otrzymane ($count)',
      zero: 'Otrzymane',
    );
    return '$_temp0';
  }

  @override
  String friendsRequestsSentTabCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wysłane ($count)',
      zero: 'Wysłane',
    );
    return '$_temp0';
  }

  @override
  String friendsRequestsTab(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zaproszenia ($count)',
      zero: 'Zaproszenia',
    );
    return '$_temp0';
  }

  @override
  String get friendsRequestsTitle => 'Zaproszenia do znajomych';

  @override
  String get friendsScanTile => 'Zeskanuj kod znajomego';

  @override
  String get friendsSearchHint => 'Szukaj wśród znajomych';

  @override
  String get friendsSearchPeopleHint => 'Imię lub @nick';

  @override
  String get friendsSearchResults => 'Znalezieni';

  @override
  String get friendsSendCapsule => 'Wyślij kapsułę';

  @override
  String get friendsSendRequestLabel => 'Wyślij zaproszenie do znajomych';

  @override
  String get friendsSentByYou => 'Wysłane przez ciebie';

  @override
  String get friendsSentEmptySubtitle =>
      'Tutaj pojawią się zaproszenia,\nktóre wyślesz';

  @override
  String get friendsSentEmptyTitle => 'Brak wysłanych zaproszeń';

  @override
  String get friendsShareCardTile => 'Udostępnij swoją kartę Later';

  @override
  String get friendsShareProfile => 'Udostępnij profil';

  @override
  String friendsShareTheirCard(String name) {
    return 'Udostępnij kartę: $name';
  }

  @override
  String get friendsSuggestedTab => 'Propozycje';

  @override
  String get friendsSuggestionRemoved => 'Propozycja usunięta z listy!';

  @override
  String get friendsThisIsYou => 'To twoje konto';

  @override
  String get friendsUnfollowed => 'Już nie obserwujesz tej osoby';

  @override
  String get friendsViewProfile => 'Zobacz profil';

  @override
  String get historyAddToFavorites => 'Dodaj do ulubionych';

  @override
  String historyAgainHint(String distance) {
    return 'Jesteś $distance stąd. Podejdź tam, a aparat otworzy się ze starym zdjęciem jako lekką podpowiedzią, żeby nowe do niego pasowało.';
  }

  @override
  String get historyAgainHintHere =>
      'Jesteś na miejscu. Aparat otworzy się ze starym zdjęciem jako lekką podpowiedzią, żeby nowe do niego pasowało.';

  @override
  String historyAgainSubtitle(String place) {
    return '$place · jedno miejsce, rok po roku';
  }

  @override
  String get historyAllCapsulesHere => 'Wszystkie kapsuły stąd';

  @override
  String get historyByTime => 'Według czasu';

  @override
  String historyCapsulesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kapsuły',
      many: '$count kapsuł',
      few: '$count kapsuły',
      one: '$count kapsuła',
    );
    return '$_temp0';
  }

  @override
  String get historyChipAll => 'Wszystkie';

  @override
  String historyChipCount(String label, int count) {
    return '$label $count';
  }

  @override
  String get historyChipFavourites => 'Ulubione';

  @override
  String get historyChipNearMe => 'W pobliżu';

  @override
  String get historyChipOpened => 'Otwarte';

  @override
  String get historyChooseSeveral => 'Wybierz kilka';

  @override
  String get historyClear => 'Wyczyść';

  @override
  String get historyColorBlue => 'Niebieski';

  @override
  String get historyColorGreen => 'Zielony';

  @override
  String get historyColorOrange => 'Pomarańczowy';

  @override
  String get historyColorPurple => 'Fioletowy';

  @override
  String get historyColorRed => 'Czerwony';

  @override
  String get historyColorYellow => 'Żółty';

  @override
  String get historyCreateFirst => 'Utwórz kapsułę';

  @override
  String historyDayRange(String from, String to) {
    return '$from–$to';
  }

  @override
  String historyDeleteConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usunąć $count kapsuły?',
      many: 'Usunąć $count kapsuł?',
      few: 'Usunąć $count kapsuły?',
      one: 'Usunąć $count kapsułę?',
    );
    return '$_temp0';
  }

  @override
  String historyDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usunięto $count kapsuły',
      many: 'Usunięto $count kapsuł',
      few: 'Usunięto $count kapsuły',
      one: 'Usunięto $count kapsułę',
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
  String get historyEmpty => 'Nie masz jeszcze kapsuł';

  @override
  String get historyEmptySubtitle =>
      'Zrób zdjęcie, zostaw je w miejscu i wybierz, kiedy się otworzy.';

  @override
  String get historyErrorDelete => 'Nie udało się usunąć kapsuł';

  @override
  String get historyErrorFavorites => 'Nie udało się zaktualizować ulubionych';

  @override
  String get historyFartherAway => 'Dalej';

  @override
  String historyFavoriteAdded(String title) {
    return 'Kapsuła „$title” dodana do ulubionych';
  }

  @override
  String historyFavoriteRemoved(String title) {
    return 'Kapsuła „$title” usunięta z ulubionych';
  }

  @override
  String get historyFavouritesOnly => 'Tylko ulubione';

  @override
  String get historyFilterAny => 'Dowolne';

  @override
  String get historyFilterButton => 'Sortowanie i filtry';

  @override
  String get historyFilterBy => 'Filtruj';

  @override
  String get historyFilterFavorite => 'Ulubione';

  @override
  String get historyFilterMade => 'Zrobiona';

  @override
  String get historyFilterOpens => 'Otwiera się';

  @override
  String get historyFilterPinColour => 'Kolor pinezki';

  @override
  String get historyFilterState => 'Stan';

  @override
  String get historyFilterWho => 'Kto widzi';

  @override
  String historyFirstOneIn(String month) {
    return 'pierwsza: $month';
  }

  @override
  String get historyGetLater => 'Pobierz Later';

  @override
  String historyInTowns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'w $count miastach',
      many: 'w $count miastach',
      few: 'w $count miastach',
      one: 'w $count mieście',
    );
    return '$_temp0';
  }

  @override
  String historyLastOne(String date) {
    return 'Ostatnia: $date';
  }

  @override
  String get historyLeaveCapsule => 'Opuść kapsułę';

  @override
  String get historyLeaveHere => 'Zostaw kapsułę';

  @override
  String get historyLeaveToday => 'Zostaw dziś';

  @override
  String get historyLeftToday => 'Zostawiona dziś';

  @override
  String get historyLoadError => 'Nie udało się wczytać twoich kapsuł';

  @override
  String get historyLocationOff => 'Lokalizacja jest wyłączona';

  @override
  String get historyLocationOffHint =>
      'Włącz ją, aby zobaczyć, co jest w pobliżu';

  @override
  String get historyMadeAlone => 'Tylko przeze mnie';

  @override
  String get historyMadeWithFriends => 'Ze znajomymi';

  @override
  String historyMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Znaleziono $count kapsuły',
      many: 'Znaleziono $count kapsuł',
      few: 'Znaleziono $count kapsuły',
      one: 'Znaleziono $count kapsułę',
    );
    return '$_temp0';
  }

  @override
  String historyMatchesFor(int count, String query) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kapsuły dla „$query”',
      many: '$count kapsuł dla „$query”',
      few: '$count kapsuły dla „$query”',
      one: '$count kapsuła dla „$query”',
    );
    return '$_temp0';
  }

  @override
  String historyMonthRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String historyMonthsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count miesiące',
      many: '$count miesięcy',
      few: '$count miesiące',
      one: '$count miesiąc',
    );
    return '$_temp0';
  }

  @override
  String get historyMostFirst => 'Najpierw najwięcej kapsuł';

  @override
  String historyNearFromYou(String distance) {
    return '$distance od Ciebie';
  }

  @override
  String get historyNearestFirst => 'od najbliższych';

  @override
  String historyNextToOpen(String date) {
    return 'Następna · $date';
  }

  @override
  String historyNoCapsulesIn(String months) {
    return 'Bez kapsuł: $months';
  }

  @override
  String get historyNoMatches => 'Żadna kapsuła nie pasuje do wyszukiwania';

  @override
  String get historyNoMatchesSubtitle =>
      'Spróbuj innego słowa albo zresetuj filtry.';

  @override
  String get historyNothingNear => 'Nic tu nie ma';

  @override
  String get historyNothingToday => 'Dziś jeszcze nic';

  @override
  String get historyOldPhoto => 'Stare zdjęcie';

  @override
  String get historyOnThisDay => 'Tego dnia';

  @override
  String historyOnThisDayWhere(String ago, String town) {
    return '$ago, $town';
  }

  @override
  String get historyOpenCamera => 'Otwórz aparat';

  @override
  String historyOpenYear(String year) {
    return 'Otwórz $year';
  }

  @override
  String get historyOpenedToday => 'Otwarta dziś';

  @override
  String get historyOpensAtOnce => 'Od razu';

  @override
  String get historyOpensAtPlace => 'W miejscu';

  @override
  String get historyOpensBoth => 'Oba';

  @override
  String get historyOpensOnDay => 'W dniu';

  @override
  String historyOtherMonths(String year) {
    return 'Inne miesiące $year';
  }

  @override
  String historyOtherPlaces(int count) {
    return 'Inne miejsca $count';
  }

  @override
  String get historyOtherTowns => 'Inne miasta';

  @override
  String get historyOtherYears => 'Inne lata';

  @override
  String get historyPhotosLeftAtPlaces => 'zdjęcia zostawione w miejscach';

  @override
  String get historyPickMonth => 'Wybierz miesiąc';

  @override
  String historyPlacesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count miejsca',
      many: '$count miejsc',
      few: '$count miejsca',
      one: '$count miejsce',
    );
    return '$_temp0';
  }

  @override
  String get historyPlacesTitle => 'Moje miejsca';

  @override
  String get historyPrivacyFriends => 'Dla znajomych';

  @override
  String get historyPrivacyPrivate => 'Prywatna';

  @override
  String get historyPrivacyPublic => 'Publiczna';

  @override
  String historyRemoveFilter(String filter) {
    return 'Usuń: $filter';
  }

  @override
  String get historyRemoveFromFavorites => 'Usuń z ulubionych';

  @override
  String get historyReset => 'Wyczyść';

  @override
  String historyRowLeft(String date) {
    return 'zostawiona $date';
  }

  @override
  String historyRowOpened(String date) {
    return 'otwarta $date';
  }

  @override
  String historyRowToday(String time) {
    return 'dziś, $time';
  }

  @override
  String historyRowWith(String names) {
    return 'razem z: $names';
  }

  @override
  String get historySearchHint => 'Szukaj kapsuł...';

  @override
  String historySeeAllWaiting(int count) {
    return 'Wszystkie czekające: $count';
  }

  @override
  String get historySeeWaiting => 'Wszystkie czekające';

  @override
  String historySeeWholeYear(String year) {
    return 'Zobacz cały rok $year';
  }

  @override
  String historySelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wybrano: $count',
      many: 'Wybrano: $count',
      few: 'Wybrano: $count',
      one: 'Wybrano: $count',
    );
    return '$_temp0';
  }

  @override
  String get historyShareIt => 'Udostępnij';

  @override
  String historyShareYear(String year) {
    return 'Udostępnij $year w kwadratach';
  }

  @override
  String historyShowAllFrom(int count, String month) {
    return 'Pokaż wszystkie $count · $month';
  }

  @override
  String historyShowAllIn(int count, String town) {
    return 'Pokaż wszystkie $count · $town';
  }

  @override
  String historyShowAllTowns(int count) {
    return 'Pokaż wszystkie miasta: $count';
  }

  @override
  String historyShowCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pokaż $count kapsuły',
      many: 'Pokaż $count kapsuł',
      few: 'Pokaż $count kapsuły',
      one: 'Pokaż $count kapsułę',
    );
    return '$_temp0';
  }

  @override
  String get historyShowTheWay => 'Pokaż drogę';

  @override
  String get historySortBy => 'Sortuj';

  @override
  String get historySortClosest => 'Od najbliższych';

  @override
  String get historySortFarthest => 'Od najdalszych';

  @override
  String get historySortNewest => 'Od najnowszych';

  @override
  String get historySortOldest => 'Od najstarszych';

  @override
  String get historySortShortFarthest => 'Najdalsze';

  @override
  String get historySortShortNearest => 'Najbliższe';

  @override
  String get historySortShortNewest => 'Najnowsze';

  @override
  String get historySortShortOldest => 'Najstarsze';

  @override
  String get historySortTitle => 'Sortowanie i filtry';

  @override
  String get historyStateOpen => 'Otwarta';

  @override
  String historyStateOpensInOn(String time, String date) {
    return 'Za $time · $date';
  }

  @override
  String historyStillWaiting(int count) {
    return '$count jeszcze czeka';
  }

  @override
  String historyStoodHere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zdjęcie stąd sprzed $count lat',
      one: 'Zdjęcie stąd sprzed roku',
    );
    return '$_temp0';
  }

  @override
  String historyStreakEnds(int hours) {
    return 'Koniec za $hours godz.';
  }

  @override
  String get historyStreakKeep => 'Utrzymaj serię';

  @override
  String historyStreakSafe(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Seria trwa · $count dnia',
      many: 'Seria trwa · $count dni',
      few: 'Seria trwa · $count dni',
      one: 'Seria trwa · 1 dzień',
    );
    return '$_temp0';
  }

  @override
  String get historyTakeAgain => 'Zrób je znowu';

  @override
  String get historyTakeYearPhoto => 'Zdjęcie z tego roku';

  @override
  String get historyTapMonth => 'Dotknij miesiąca, aby go otworzyć';

  @override
  String get historyTitle => 'Moje kapsuły';

  @override
  String get historyTodayLabel => 'Dziś';

  @override
  String get historyTodayOnMap => 'Otwórz na mapie';

  @override
  String get historyTodayOpenIt => 'Otwórz';

  @override
  String historyTodayOpens(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Czekała $count dnia',
      many: 'Czekała $count dni',
      few: 'Czekała $count dni',
      one: 'Czekała $count dzień',
      zero: 'Otwiera się dziś',
    );
    return '$_temp0';
  }

  @override
  String historyTodayYours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Czekała $count dnia',
      many: 'Czekała $count dni',
      few: 'Czekała $count dni',
      one: 'Czekała $count dzień',
      zero: 'Możesz otworzyć',
    );
    return '$_temp0';
  }

  @override
  String historyTownsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count miasta',
      many: '$count miast',
      few: '$count miasta',
      one: '$count miasto',
    );
    return '$_temp0';
  }

  @override
  String get historyTurnOn => 'Włącz';

  @override
  String get historyUploadingLabel => 'Jeszcze niewysłane';

  @override
  String get historyVisibilityFriends => 'Dla znajomych';

  @override
  String get historyVisibilityPrivate => 'Prywatna';

  @override
  String get historyVisibilityPublic => 'Publiczna';

  @override
  String historyWaitingCount(int count) {
    return '$count czeka';
  }

  @override
  String historyWaitingLabel(int count) {
    return 'Czekają · $count';
  }

  @override
  String get historyWaitingLater => 'Później';

  @override
  String get historyWaitingThisMonth => 'W tym miesiącu';

  @override
  String get historyWaitingThisWeek => 'W tym tygodniu';

  @override
  String get historyWaitingTitle => 'Czekają';

  @override
  String get historyWaitingUpload => 'Czeka na sieć';

  @override
  String get historyWaitingWhenThere => 'Gdy będziesz na miejscu';

  @override
  String get historyWaitingWifi => 'Czeka na Wi-Fi';

  @override
  String historyWholeYear(String year) {
    return 'Cały rok $year';
  }

  @override
  String historyWholeYearHint(String count) {
    return 'Wszystkie kapsuły roku na jednej stronie · $count';
  }

  @override
  String historyYearInSquares(String year) {
    return '$year w kwadratach';
  }

  @override
  String historyYearShareText(String year) {
    return 'Mój $year w Later';
  }

  @override
  String get historyYearToKeep => 'Twój rok, do zachowania lub wysłania';

  @override
  String historyYearsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count roku temu',
      many: '$count lat temu',
      few: '$count lata temu',
      one: 'Rok temu',
    );
    return '$_temp0';
  }

  @override
  String historyYearsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lata',
      many: '$count lat',
      few: '$count lata',
      one: '$count rok',
    );
    return '$_temp0';
  }

  @override
  String get historyYouAreHere => 'Jesteś tutaj';

  @override
  String get laterCardBack =>
      'Tył Twojej karty: Twoje słowa, Twój znaczek i Twój kod';

  @override
  String get laterCardPost => 'LATER POST';

  @override
  String get laterCardScanFriend => 'Zeskanuj kod znajomego';

  @override
  String get laterCardScanMe => 'Zeskanuj, aby dodać mnie w Later';

  @override
  String laterCardSide(int number) {
    return 'Strona $number z 2';
  }

  @override
  String get laterCardTitle => 'Twoja karta Later';

  @override
  String get laterCardTurn => 'Dotknij karty, aby ją odwrócić';

  @override
  String get laterCardTurnBack => 'Dotknij, aby odwrócić z powrotem';

  @override
  String mapCapsuleAwayKm(String km) {
    return '$km km stąd';
  }

  @override
  String mapCapsuleAwayMetres(int metres) {
    return '$metres m stąd';
  }

  @override
  String get mapCapsuleBeThere => 'Bądź tam, by otworzyć';

  @override
  String get mapCapsuleGoThere => 'Prowadź';

  @override
  String mapCapsuleLeftBy(String name, String date) {
    return 'Od $name · $date';
  }

  @override
  String mapCapsuleLeftOn(String date) {
    return 'Zostawiona $date';
  }

  @override
  String get mapCapsuleLocked => 'Zamknięta';

  @override
  String get mapCapsuleOpen => 'Otwórz';

  @override
  String get mapCapsuleOpenAnytime => 'Otwórz, kiedy chcesz';

  @override
  String get mapCapsuleOpenedOnLabel => 'Otwarta';

  @override
  String get mapCapsuleOpenedToday => 'Otwarta dzisiaj';

  @override
  String get mapCapsuleOpenedYesterday => 'Otwarta wczoraj';

  @override
  String mapCapsuleOpensIn(String time) {
    return 'Za $time';
  }

  @override
  String mapCapsuleOpensOn(String date) {
    return 'Otwarcie $date';
  }

  @override
  String mapCapsuleOpensOnHere(String date) {
    return 'Otwiera się $date, tutaj';
  }

  @override
  String get mapCapsuleUnavailable => 'Ta kapsuła nie jest już dostępna';

  @override
  String get mapCapsuleUnlockFailed =>
      'Nie udało się otworzyć. Spróbuj ponownie.';

  @override
  String get mapCapsuleUnlockNoLocation =>
      'Potrzebna jest Twoja lokalizacja, by ją tu otworzyć.';

  @override
  String get mapCapsuleUnlockNotYet => 'Jeszcze nie można jej otworzyć.';

  @override
  String mapCapsuleUnlockTooFar(int metres) {
    return 'Jesteś $metres m stąd. Podejdź na 150 m, by ją otworzyć.';
  }

  @override
  String get mapCapsuleWhereUnknown =>
      'Włącz lokalizację, by zobaczyć odległość';

  @override
  String get mapCapsuleYouAreHere => 'Jesteś tutaj';

  @override
  String get mapCapsuleYoursToOpen => 'Czeka na ciebie';

  @override
  String get mapCompass => 'Obróć mapę na północ';

  @override
  String get mapCreditsButton => 'Dane mapy i autorzy';

  @override
  String get mapCreditsDescription =>
      'Mapa powstaje z tych źródeł. Dotknij, aby je otworzyć.';

  @override
  String get mapCreditsImprove => 'Popraw tę mapę';

  @override
  String get mapCreditsRenderer => 'Mapa wyświetlana przez MapLibre';

  @override
  String get mapCreditsTitle => 'Dane mapy';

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
  String get mapFilter => 'Filtruj mapę';

  @override
  String mapFilterActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filtruj mapę, $count wyboru',
      many: 'Filtruj mapę, $count wyborów',
      few: 'Filtruj mapę, $count wybory',
      one: 'Filtruj mapę, 1 wybór',
    );
    return '$_temp0';
  }

  @override
  String get mapFilterColors => 'Kolor pinezki';

  @override
  String get mapFilterFriends => 'Znajomych';

  @override
  String get mapFilterLocked => 'Otworzą się później';

  @override
  String get mapFilterMine => 'Moje';

  @override
  String get mapFilterOpen => 'Otwarte';

  @override
  String get mapFilterOthers => 'Pozostałych';

  @override
  String get mapFilterReset => 'Pokaż wszystko';

  @override
  String get mapFilterState => 'Otwarte czy nie';

  @override
  String get mapFilterTitle => 'Na mapie';

  @override
  String get mapFilterWhose => 'Czyje';

  @override
  String get mapFirstCapsuleBody =>
      'Zrób tu zdjęcie i wybierz, kiedy się otworzy.';

  @override
  String get mapFirstCapsuleTitle => 'Zostaw pierwszą kapsułę';

  @override
  String get mapLocationDenied =>
      'Zezwól na dostęp do lokalizacji, żeby widzieć kapsuły w pobliżu';

  @override
  String get mapLocationServiceOff =>
      'Włącz lokalizację, żeby widzieć kapsuły w pobliżu';

  @override
  String get mapLocationUnknown => 'Nie udało się ustalić twojej lokalizacji';

  @override
  String get mapMyLocation => 'Moja lokalizacja';

  @override
  String get mapZoomIn => 'Przybliż';

  @override
  String get mapZoomOut => 'Oddal';

  @override
  String get messagesBlockedByYou => 'Ten użytkownik jest zablokowany';

  @override
  String get messagesCantSend =>
      'Nie możesz wysyłać wiadomości temu użytkownikowi';

  @override
  String get messagesCapsuleLabel => 'Kapsuła';

  @override
  String get messagesCapsuleUnavailable => 'Ta kapsuła nie jest już dostępna';

  @override
  String get messagesChatFallbackTitle => 'Czat';

  @override
  String get messagesChatOptions => 'Opcje czatu';

  @override
  String get messagesChatsLoadError => 'Nie udało się wczytać czatów';

  @override
  String get messagesCheckConnection => 'Sprawdź połączenie i spróbuj ponownie';

  @override
  String get messagesChoosePhoto => 'Wybierz z galerii';

  @override
  String get messagesClearConfirm => 'Wyczyść';

  @override
  String get messagesClearConfirmTitle =>
      'Na pewno chcesz wyczyścić historię czatu?';

  @override
  String get messagesClearFailed => 'Nie udało się wyczyścić historii';

  @override
  String get messagesCopied => 'Skopiowano';

  @override
  String get messagesCopy => 'Kopiuj';

  @override
  String get messagesDeleteConfirmTitle => 'Usunąć tę wiadomość u was obojga?';

  @override
  String get messagesDeleteFailed => 'Nie udało się usunąć wiadomości';

  @override
  String get messagesDeleteForEveryone => 'Usuń u wszystkich';

  @override
  String get messagesDeleteForMe => 'Usuń u mnie';

  @override
  String messagesEmptySubtitle(String name) {
    return '$name czeka na twoje „cześć”!';
  }

  @override
  String get messagesEmptyTitle => 'Nie ma jeszcze wiadomości';

  @override
  String get messagesFindChatsHint => 'Szukaj czatów';

  @override
  String messagesFindPeople(String query) {
    return 'Znajdź osoby: „$query”';
  }

  @override
  String get messagesForward => 'Przekaż dalej';

  @override
  String get messagesForwardTo => 'Przekaż do';

  @override
  String get messagesForwarded => 'Przekazana dalej';

  @override
  String messagesForwardedTo(String name) {
    return 'Przekazano: $name';
  }

  @override
  String get messagesGroupAddPeople => 'Dodaj osoby';

  @override
  String get messagesGroupCreate => 'Utwórz';

  @override
  String get messagesGroupFailed =>
      'Coś poszło nie tak z grupą. Spróbuj ponownie.';

  @override
  String get messagesGroupHello => 'Przywitaj się ze wszystkimi';

  @override
  String get messagesGroupInvited => 'Zaproszono. Znajomi dołączą za chwilę.';

  @override
  String get messagesGroupLeave => 'Opuść grupę';

  @override
  String messagesGroupLeaveConfirm(String name) {
    return 'Opuścić „$name”? Jej wiadomości nie będą tu już widoczne.';
  }

  @override
  String get messagesGroupLeft => 'Nie jesteś już w tej grupie';

  @override
  String messagesGroupMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count osoby',
      many: '$count osób',
      few: '$count osoby',
      one: '$count osoba',
    );
    return '$_temp0';
  }

  @override
  String get messagesGroupMembersTitle => 'Członkowie';

  @override
  String get messagesGroupName => 'Nazwa grupy';

  @override
  String get messagesGroupNameTooLong =>
      'Nazwa grupy może mieć najwyżej 60 znaków';

  @override
  String get messagesGroupNeedsName => 'Nadaj grupie nazwę';

  @override
  String get messagesGroupNeedsPeople =>
      'Wybierz co najmniej jednego znajomego';

  @override
  String get messagesGroupRename => 'Zmień nazwę grupy';

  @override
  String get messagesGroupSave => 'Zapisz';

  @override
  String get messagesGroupTooMany => 'Grupa może mieć najwyżej 20 osób';

  @override
  String get messagesGroupWho => 'Kto jest w grupie?';

  @override
  String get messagesInputHint => 'Napisz wiadomość...';

  @override
  String get messagesLoadError => 'Nie udało się wczytać wiadomości';

  @override
  String get messagesMenuBlock => 'Zablokuj użytkownika';

  @override
  String get messagesMenuClearHistory => 'Wyczyść historię';

  @override
  String get messagesMenuMute => 'Wycisz powiadomienia';

  @override
  String get messagesMenuSearch => 'Szukaj';

  @override
  String get messagesMenuUnblock => 'Odblokuj użytkownika';

  @override
  String get messagesMenuUnmute => 'Wyłącz wyciszenie';

  @override
  String get messagesMicPermission =>
      'Zezwól na mikrofon, aby wysyłać wiadomości głosowe';

  @override
  String get messagesMutedToast => 'Czat wyciszony';

  @override
  String get messagesNewChatFindFriends => 'Znajdź znajomych';

  @override
  String get messagesNewChatNoFriends => 'Nie masz jeszcze znajomych';

  @override
  String get messagesNewChatNoFriendsSubtitle =>
      'Dodaj znajomych, żeby zacząć rozmawiać!';

  @override
  String get messagesNewChatNoMatch => 'Nie znaleziono znajomych';

  @override
  String get messagesNewChatSearchHint => 'Szukaj znajomych';

  @override
  String get messagesNewChatTitle => 'Nowy czat';

  @override
  String get messagesNewGroup => 'Nowa grupa';

  @override
  String get messagesNoChatsFound => 'Nie znaleziono czatów';

  @override
  String get messagesNoChatsSubtitle =>
      'Dotknij przycisku nowej wiadomości i zacznij pisać ze znajomymi!';

  @override
  String get messagesNoChatsTitle => 'Nie masz jeszcze rozmów';

  @override
  String get messagesNoMatchTitle => 'Nie znaleziono wiadomości';

  @override
  String messagesNothingMatches(String query) {
    return 'Brak wyników dla „$query”';
  }

  @override
  String get messagesNotificationsMuted => 'Czat wyciszony';

  @override
  String messagesOpenCapsule(String title) {
    return 'Otwórz kapsułę „$title”';
  }

  @override
  String messagesOpenGroup(String name) {
    return 'Otwórz grupę $name';
  }

  @override
  String get messagesOpenPhoto => 'Otwórz zdjęcie';

  @override
  String get messagesPauseVoice => 'Pauza';

  @override
  String get messagesPhoto => 'Zdjęcie';

  @override
  String get messagesPhotoCaption => 'Dodaj podpis…';

  @override
  String get messagesPhotoUnreadable => 'Nie można wysłać tego obrazu';

  @override
  String get messagesPin => 'Przypnij';

  @override
  String messagesPinLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Możesz przypiąć do $count czatu',
      many: 'Możesz przypiąć do $count czatów',
      few: 'Możesz przypiąć do $count czatów',
      one: 'Możesz przypiąć $count czat',
    );
    return '$_temp0';
  }

  @override
  String get messagesPinned => 'Przypięty';

  @override
  String get messagesPlayVoice => 'Odtwórz wiadomość głosową';

  @override
  String get messagesQuoteGone => 'Tej wiadomości nie ma już w czacie';

  @override
  String get messagesReactFailed => 'Nie udało się zapisać reakcji';

  @override
  String get messagesReceiptFailed => 'Nie wysłano · Dotknij, aby ponowić';

  @override
  String get messagesReceiptRead => 'Przeczytano';

  @override
  String get messagesReceiptSending => 'Wysyłanie…';

  @override
  String get messagesReceiptSent => 'Wysłano';

  @override
  String get messagesRecordVoice => 'Nagraj wiadomość głosową';

  @override
  String get messagesReport => 'Zgłoś';

  @override
  String get messagesReportFailed =>
      'Nie udało się wysłać zgłoszenia. Spróbuj ponownie.';

  @override
  String get messagesScrollToLatest => 'Przewiń do najnowszej wiadomości';

  @override
  String get messagesSearchHint => 'Szukaj wiadomości';

  @override
  String get messagesSend => 'Wyślij';

  @override
  String get messagesSendCapsule => 'Wyślij kapsułę';

  @override
  String get messagesSendFailed => 'Nie udało się wysłać wiadomości';

  @override
  String get messagesSendPhoto => 'Wyślij zdjęcie';

  @override
  String get messagesSignedOut => 'Wylogowano z konta';

  @override
  String messagesStartChatWith(String name) {
    return 'Rozpocznij czat: $name';
  }

  @override
  String get messagesStickers => 'Naklejki';

  @override
  String get messagesStickersFaces => 'Twarze';

  @override
  String get messagesStickersHands => 'Gesty';

  @override
  String get messagesStickersHearts => 'Serca i święta';

  @override
  String get messagesStickersNature => 'Natura';

  @override
  String get messagesStickersPlaces => 'Miejsca i rzeczy';

  @override
  String get messagesStickersRecent => 'Ostatnio używane';

  @override
  String get messagesTakePhoto => 'Zrób zdjęcie';

  @override
  String get messagesTitle => 'Moje Laters';

  @override
  String get messagesToday => 'Dzisiaj';

  @override
  String get messagesTooLong => 'Ta wiadomość jest za długa';

  @override
  String get messagesTyping => 'pisze';

  @override
  String messagesTypingMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pisze $count osoby',
      many: 'Pisze $count osób',
      few: 'Piszą $count osoby',
      one: 'Pisze $count osoba',
    );
    return '$_temp0';
  }

  @override
  String messagesTypingName(String name) {
    return '$name pisze';
  }

  @override
  String get messagesUnmutedToast => 'Wyciszenie czatu wyłączone';

  @override
  String get messagesUnpin => 'Odepnij';

  @override
  String get messagesUnreadDivider => 'Nieprzeczytane wiadomości';

  @override
  String get messagesViewProfile => 'Zobacz profil';

  @override
  String get messagesVoice => 'Wiadomość głosowa';

  @override
  String get messagesVoiceCancel => 'Anuluj nagrywanie';

  @override
  String get messagesVoiceFailed =>
      'Nie można odtworzyć tej wiadomości głosowej';

  @override
  String get messagesVoiceRecording => 'Nagrywanie';

  @override
  String get messagesVoiceSend => 'Wyślij wiadomość głosową';

  @override
  String get messagesVoiceTooShort => 'Za krótka, by wysłać';

  @override
  String get messagesYesterday => 'Wczoraj';

  @override
  String messagesYouPrefix(String message) {
    return 'Ty: $message';
  }

  @override
  String get momentsAchievementLabel => 'Nowe osiągnięcie';

  @override
  String momentsAchievementMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'i jeszcze $count',
      many: 'i jeszcze $count',
      few: 'i jeszcze $count',
      one: 'i jeszcze $count',
    );
    return '$_temp0';
  }

  @override
  String get momentsStreakBody => 'Kapsuła każdego dnia. Do jutra!';

  @override
  String get momentsStreakLabel => 'Seria rośnie';

  @override
  String get navMap => 'Mapa';

  @override
  String get navMessages => 'Wiadomości';

  @override
  String get navMyCapsules => 'Moje kapsuły';

  @override
  String get navNewCapsule => 'Nowa kapsuła';

  @override
  String get navProfile => 'Profil';

  @override
  String notificationsAchievementBody(String name) {
    return '$name: masz nowe osiągnięcie';
  }

  @override
  String notificationsCapsuleBody(String name) {
    return '$name dzieli się nową kapsułą';
  }

  @override
  String notificationsCapsuleOpenBody(String title, String name) {
    return 'Kapsuła „$title” od $name jest otwarta';
  }

  @override
  String notificationsCapsuleReadyBody(
    String title,
    String name,
    String place,
  ) {
    return 'Kapsuła „$title” od $name jest gotowa. Czeka: $place';
  }

  @override
  String notificationsCapsuleReadyHereBody(String title, String name) {
    return 'Kapsuła „$title” od $name jest gotowa. Czeka tam, gdzie ją zostawiono';
  }

  @override
  String get notificationsChannelActivity => 'Aktywność';

  @override
  String get notificationsChannelActivityDescription =>
      'Obserwujący, zaproszenia, reakcje, komentarze i nowe kapsuły';

  @override
  String get notificationsChannelActivityNoVibration =>
      'Aktywność (bez wibracji)';

  @override
  String get notificationsChannelActivitySilent => 'Aktywność (bez dźwięku)';

  @override
  String get notificationsChannelActivitySilentDescription =>
      'Aktywność bez dźwięku i wibracji';

  @override
  String get notificationsChannelMessages => 'Wiadomości';

  @override
  String get notificationsChannelMessagesDescription =>
      'Nowe wiadomości od znajomych';

  @override
  String get notificationsChannelMessagesNoVibration =>
      'Wiadomości (bez wibracji)';

  @override
  String get notificationsChannelMessagesSilent => 'Wiadomości (bez dźwięku)';

  @override
  String get notificationsChannelMessagesSilentDescription =>
      'Nowe wiadomości bez dźwięku i wibracji';

  @override
  String get notificationsChannelOther => 'Inne powiadomienia';

  @override
  String get notificationsChannelOtherDescription =>
      'Inne powiadomienia od Later';

  @override
  String get notificationsCoAuthorAccepted => 'Jesteś teraz współautorem';

  @override
  String get notificationsCoAuthorAnswerFailed =>
      'Nie udało się zapisać odpowiedzi. Spróbuj ponownie.';

  @override
  String notificationsCoAuthorBody(String name) {
    return '$name tworzy kapsułę razem z tobą';
  }

  @override
  String get notificationsCoAuthorDeclined => 'Odrzucono';

  @override
  String notificationsCoAuthorInviteBody(String name) {
    return '$name chce dodać cię jako współautora';
  }

  @override
  String notificationsCommentBody(String name) {
    return '$name komentuje twoją kapsułę';
  }

  @override
  String notificationsCommentBodyWithText(String name, String text) {
    return '$name komentuje: $text';
  }

  @override
  String notificationsDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dnia temu',
      many: '$count dni temu',
      few: '$count dni temu',
      one: '$count dzień temu',
    );
    return '$_temp0';
  }

  @override
  String notificationsDeleteConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usunąć $count powiadomienia?',
      many: 'Usunąć $count powiadomień?',
      few: 'Usunąć $count powiadomienia?',
      one: 'Usunąć $count powiadomienie?',
    );
    return '$_temp0';
  }

  @override
  String notificationsDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usunięto $count powiadomienia',
      many: 'Usunięto $count powiadomień',
      few: 'Usunięto $count powiadomienia',
      one: 'Usunięto $count powiadomienie',
    );
    return '$_temp0';
  }

  @override
  String get notificationsEarlier => 'Wcześniej';

  @override
  String get notificationsEmptyAll =>
      'Tu pojawią się twoje powiadomienia i aktywność';

  @override
  String get notificationsEmptyCapsules =>
      'Tutaj pojawią się reakcje, komentarze i otwarte kapsuły';

  @override
  String get notificationsEmptyFriends =>
      'Tutaj pojawią się nowi obserwujący i znajomi';

  @override
  String get notificationsEmptyPlaces =>
      'Tutaj pojawią się kapsuły, które czekają na ciebie w swoich miejscach';

  @override
  String get notificationsEmptyTitle => 'Na razie nic nowego';

  @override
  String get notificationsFilterCapsules => 'Kapsuły';

  @override
  String get notificationsFilterFriends => 'Znajomi';

  @override
  String get notificationsFilterPlaces => 'Miejsca';

  @override
  String get notificationsFollowBack => 'Obserwuj też';

  @override
  String notificationsFollowBody(String name) {
    return '$name zaczyna cię obserwować';
  }

  @override
  String notificationsFriendAcceptedBody(String name) {
    return '$name akceptuje twoje zaproszenie';
  }

  @override
  String notificationsFriendRequestBody(String name) {
    return '$name chce dodać cię do znajomych';
  }

  @override
  String notificationsFriendRequests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zaproszenia do znajomych',
      many: '$count zaproszeń do znajomych',
      few: '$count zaproszenia do znajomych',
      one: '$count zaproszenie do znajomych',
    );
    return '$_temp0';
  }

  @override
  String get notificationsFromLater => 'Od zespołu Later';

  @override
  String notificationsHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count godziny temu',
      many: '$count godzin temu',
      few: '$count godziny temu',
      one: '$count godzinę temu',
    );
    return '$_temp0';
  }

  @override
  String get notificationsJustNow => 'Przed chwilą';

  @override
  String get notificationsMarkAsRead => 'Oznacz jako przeczytane';

  @override
  String notificationsMarkedRead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Oznaczono $count powiadomienia jako przeczytane',
      many: 'Oznaczono $count powiadomień jako przeczytane',
      few: 'Oznaczono $count powiadomienia jako przeczytane',
      one: 'Oznaczono $count powiadomienie jako przeczytane',
    );
    return '$_temp0';
  }

  @override
  String notificationsMessageBody(String name) {
    return '$name pisze do ciebie';
  }

  @override
  String notificationsMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minuty temu',
      many: '$count minut temu',
      few: '$count minuty temu',
      one: '$count minutę temu',
    );
    return '$_temp0';
  }

  @override
  String get notificationsNowFriends => 'Jesteście teraz znajomymi';

  @override
  String notificationsReactionBody(String name) {
    return '$name zareagował(a) na Twoją kapsułę';
  }

  @override
  String notificationsReactionBodyWithTitle(String name, String title) {
    return '$name zareagował(a) na Twoją kapsułę „$title”';
  }

  @override
  String notificationsReplyBody(String name) {
    return '$name odpowiada ci';
  }

  @override
  String notificationsReplyBodyWithText(String name, String text) {
    return '$name odpowiada: $text';
  }

  @override
  String notificationsRequestNamesMore(String first, String second, int count) {
    return '$first, $second i jeszcze $count';
  }

  @override
  String notificationsRequestNamesTwo(String first, String second) {
    return '$first i $second';
  }

  @override
  String notificationsSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wybranego',
      many: '$count wybranych',
      few: '$count wybrane',
      one: '$count wybrane',
    );
    return '$_temp0';
  }

  @override
  String get notificationsTabAll => 'Wszystkie';

  @override
  String get notificationsTitle => 'Powiadomienia';

  @override
  String get notificationsToday => 'Dzisiaj';

  @override
  String get notificationsTypeAchievement => 'Osiągnięcie';

  @override
  String get notificationsTypeCapsule => 'Nowa kapsuła';

  @override
  String get notificationsTypeCapsuleNearby => 'Kapsuła w pobliżu';

  @override
  String get notificationsTypeCapsuleOpen => 'Kapsuła otwarta';

  @override
  String get notificationsTypeCapsuleReady => 'Kapsuła gotowa';

  @override
  String get notificationsTypeCoAuthor => 'Razem';

  @override
  String get notificationsTypeCoAuthorInvite => 'Prośba o współautorstwo';

  @override
  String get notificationsTypeComment => 'Nowy komentarz';

  @override
  String get notificationsTypeFollow => 'Nowy obserwujący';

  @override
  String get notificationsTypeFriendAccepted => 'Nowy znajomy';

  @override
  String get notificationsTypeFriendRequest => 'Zaproszenie do znajomych';

  @override
  String get notificationsTypeMessage => 'Nowa wiadomość';

  @override
  String get notificationsTypeNewCountry => 'Nowy kraj';

  @override
  String get notificationsTypeOther => 'Powiadomienie';

  @override
  String get notificationsTypeReaction => 'Nowa reakcja';

  @override
  String get notificationsTypeReply => 'Nowa odpowiedź';

  @override
  String notificationsUnreadBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nieprzeczytanego powiadomienia',
      many: '$count nieprzeczytanych powiadomień',
      few: '$count nieprzeczytane powiadomienia',
      one: '$count nieprzeczytane powiadomienie',
    );
    return '$_temp0';
  }

  @override
  String get passportBothNote => 'oboje:';

  @override
  String get passportCapsShort => 'KAPS.';

  @override
  String get passportCapsulesLabel => 'KAPSUŁY';

  @override
  String passportCapsulesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'zostawione $count kapsuły',
      many: 'zostawionych $count kapsuł',
      few: 'zostawione $count kapsuły',
      one: 'zostawiona 1 kapsuła',
    );
    return '$_temp0';
  }

  @override
  String passportCapsulesThereNow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Teraz jest tam $count kapsuły',
      many: 'Teraz jest tam $count kapsuł',
      few: 'Teraz są tam $count kapsuły',
      one: 'Teraz jest tam 1 kapsuła',
      zero: 'Teraz nie ma tam kapsuł',
    );
    return '$_temp0';
  }

  @override
  String passportCountriesInCommon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wspólnego kraju',
      many: '$count wspólnych krajów',
      few: '$count wspólne kraje',
      one: '1 wspólny kraj',
      zero: 'Nie ma jeszcze wspólnych krajów',
    );
    return '$_temp0';
  }

  @override
  String get passportCountriesLabel => 'KRAJE';

  @override
  String get passportCountryLabel => 'KRAJ';

  @override
  String get passportCoverBrand => 'LATER';

  @override
  String get passportCoverTitle => 'PASZPORT';

  @override
  String get passportEmptyBody =>
      'Zostaw kapsułę w mieście, a jego pieczątka trafi właśnie tutaj.';

  @override
  String passportEmptyFriend(String name) {
    return '$name nie ma jeszcze pieczęci.';
  }

  @override
  String get passportEmptyHint => 'Paszport rośnie strona po stronie';

  @override
  String get passportEmptySub =>
      'Każde miasto ma swoją pieczątkę. Każdy kraj ma wizę.';

  @override
  String get passportEmptyTitle => 'Twoja pierwsza pieczęć';

  @override
  String get passportFirstEntry => 'PIERWSZY WJAZD';

  @override
  String get passportFirstStamp => 'PIERWSZA PIECZĄTKA';

  @override
  String get passportFirstVisitLabel => 'PIERWSZA WIZYTA';

  @override
  String passportFirstVisitOn(String date) {
    return 'pierwsza wizyta $date';
  }

  @override
  String passportFriendHint(String name) {
    return 'Przesuń do stron, które ma $name';
  }

  @override
  String get passportGivenNames => 'IMIONA';

  @override
  String get passportHomeTown => 'MIASTO RODZINNE';

  @override
  String get passportLastVisit => 'OSTATNIA WIZYTA';

  @override
  String get passportMakeCapsule => 'Zostaw kapsułę';

  @override
  String get passportMostInOneTown => 'NAJWIĘCEJ KAPSUŁ W JEDNYM MIEŚCIE';

  @override
  String get passportName => 'IMIĘ';

  @override
  String get passportNewLabel => 'NOWE';

  @override
  String get passportNewStamp => 'nowa!';

  @override
  String get passportNothingShared => 'Jeszcze brak wspólnych miast';

  @override
  String get passportOpenCapsules => 'Otwórz kapsuły';

  @override
  String get passportPhotoLabel => 'PASSPORT · PASZPORT';

  @override
  String get passportSeeOnMap => 'Na mapie';

  @override
  String get passportShare => 'Udostępnij tę stronę';

  @override
  String get passportShareText => 'Strona z paszportu Later';

  @override
  String get passportSignature => 'PODPIS POSIADACZA';

  @override
  String passportStampFirstIn(String country, String date) {
    return 'Pierwsza kapsuła w kraju $country: $date';
  }

  @override
  String get passportStampsHint =>
      'Dotknij pieczątki · przesuń, aby przewrócić';

  @override
  String get passportSurname => 'NAZWISKO';

  @override
  String get passportSwipeHint => 'Przesuń, aby przewrócić stronę';

  @override
  String get passportTapToOpen => 'Dotknij lub przesuń, aby otworzyć';

  @override
  String get passportTiltHint =>
      'Przechyl: laminat lśni · przesuń, aby przewrócić';

  @override
  String passportTogetherLabel(String name) {
    return 'TY I $name';
  }

  @override
  String get passportTownsLabel => 'MIASTA';

  @override
  String get passportUsername => 'NAZWA UŻYTKOWNIKA';

  @override
  String get passportVisa => 'WIZA';

  @override
  String get passportVisasHint => 'Dotknij wizy, aby zobaczyć jej miasta';

  @override
  String get passportVisasLabel => 'WIZY';

  @override
  String get passportYearInLater => 'ROK W LATER';

  @override
  String get passportYearLabel => 'TWÓJ ROK';

  @override
  String get passportYou => 'TY';

  @override
  String get placeNoLocation => 'Brak lokalizacji';

  @override
  String get placeUnknown => 'Nieznane miejsce';

  @override
  String get placesLeaveCapsule => 'Zostaw kapsułę';

  @override
  String placesNearbyBody(int metres) {
    return 'Jest $metres m stąd. Przytrzymaj, by ją tam otworzyć.';
  }

  @override
  String placesNearbyTitle(String title) {
    return 'Jesteś w pobliżu: $title';
  }

  @override
  String get placesWelcomeBody =>
      'Jesteś tu od 2 godzin. Zostawisz wspomnienie?';

  @override
  String placesWelcomeTitle(String country) {
    return 'Witaj! $country';
  }

  @override
  String get profileAboutPrompt => 'Dodaj kilka słów o sobie';

  @override
  String get profileAddCover => 'Dodaj zdjęcie w tle';

  @override
  String get profileAddFriends => 'Dodaj znajomych';

  @override
  String get profileAllAchievements => 'Wszystkie osiągnięcia';

  @override
  String get profileBackgroundDelete => 'Usuń zdjęcie w tle';

  @override
  String get profileBackgroundTitle => 'Zdjęcie w tle';

  @override
  String get profileBackgroundUpdated => 'Zdjęcie w tle zaktualizowane!';

  @override
  String profileCapsulesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kapsuły',
      many: '$count kapsuł',
      few: '$count kapsuły',
      one: '$count kapsuła',
    );
    return '$_temp0';
  }

  @override
  String profileCapsulesLine(int places, int together) {
    String _temp0 = intl.Intl.pluralLogic(
      places,
      locale: localeName,
      other: 'w $places miejscach',
      many: 'w $places miejscach',
      few: 'w $places miejscach',
      one: 'w 1 miejscu',
    );
    return '$_temp0 · $together ze znajomymi';
  }

  @override
  String get profileChoosePinned => 'Przypnij znajomych';

  @override
  String get profileCopyLink => 'Kopiuj link';

  @override
  String profileCountries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kraju',
      many: '$count krajów',
      few: '$count kraje',
      one: '$count kraj',
    );
    return '$_temp0';
  }

  @override
  String profileCountriesTowns(String countries, String towns) {
    return '$countries · $towns';
  }

  @override
  String get profileCoverSeenBy => 'Widzi je każdy, kto otworzy Twój profil';

  @override
  String get profileErrorCopyLink => 'Nie udało się skopiować linku';

  @override
  String get profileErrorDeleteBackground =>
      'Nie udało się usunąć zdjęcia w tle';

  @override
  String get profileErrorDeletePicture =>
      'Nie udało się usunąć zdjęcia profilowego';

  @override
  String get profileErrorShare => 'Nie udało się udostępnić profilu';

  @override
  String get profileErrorUploadBackground =>
      'Nie udało się przesłać zdjęcia w tle';

  @override
  String get profileErrorUploadPicture =>
      'Nie udało się przesłać zdjęcia profilowego';

  @override
  String profileFollowers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count obserwującego',
      many: '$count obserwujących',
      few: '$count obserwujących',
      one: '$count obserwujący',
    );
    return '$_temp0';
  }

  @override
  String profileFollowing(int count) {
    return '$count obserwowanych';
  }

  @override
  String profileFriendCapsules(String name) {
    return 'Kapsuły: $name';
  }

  @override
  String profileFriendPassport(String name) {
    return 'Paszport: $name';
  }

  @override
  String get profileFriendsSection => 'Znajomi';

  @override
  String get profileImageFromGallery => 'Wybierz z galerii';

  @override
  String get profileImageTakePhoto => 'Zrób zdjęcie';

  @override
  String get profileLinkCopied => 'Link skopiowany!';

  @override
  String profileMutualFriendsNames(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wspólnego znajomego: $names',
      many: '$count wspólnych znajomych: $names',
      few: '$count wspólnych znajomych: $names',
      one: '1 wspólny znajomy: $names',
    );
    return '$_temp0';
  }

  @override
  String get profileMyCapsules => 'Moje kapsuły';

  @override
  String get profileMyFriends => 'Moi znajomi';

  @override
  String get profileNewCapsule => 'Nowa kapsuła';

  @override
  String get profileNoCapsules => 'Jeszcze brak kapsuł';

  @override
  String get profileNoCapsulesHint => 'Twoja pierwsza pojawi się tutaj';

  @override
  String get profileNoFriends => 'Nie masz jeszcze znajomych';

  @override
  String get profileNoFriendsAction => 'Znajdź osoby, które znasz';

  @override
  String get profileOpenMap => 'Otwórz mapę';

  @override
  String get profilePictureDelete => 'Usuń zdjęcie profilowe';

  @override
  String get profilePictureTitle => 'Zdjęcie profilowe';

  @override
  String get profilePictureUpdated => 'Zdjęcie profilowe zaktualizowane!';

  @override
  String get profilePin => 'Przypnij';

  @override
  String profilePinLimit(int count) {
    return 'Najwyżej $count przypiętych znajomych';
  }

  @override
  String profilePinned(String name) {
    return 'Przypięto: $name';
  }

  @override
  String get profilePinnedUpdated => 'Przypięci znajomi zaktualizowani!';

  @override
  String get profilePlacesSection => 'Miejsca';

  @override
  String get profilePostcardOpen =>
      'Pociągnij w dół, aby zobaczyć całe zdjęcie';

  @override
  String get profileQuickCapsule => 'Wyślij kapsułę';

  @override
  String get profileQuickMessage => 'Napisz';

  @override
  String get profileShare => 'Udostępnij';

  @override
  String profileShareMessage(String name, String link) {
    return '$name jest w Later. Zajrzyj!\n$link';
  }

  @override
  String profileShareSubject(String name) {
    return '$name czeka na ciebie w Later';
  }

  @override
  String profileStampLabel(String name) {
    return 'Znaczek: $name';
  }

  @override
  String get profileStampsHint => 'Pieczątki przychodzą z kapsułami';

  @override
  String profileTowns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count miasta',
      many: '$count miast',
      few: '$count miasta',
      one: '$count miasto',
    );
    return '$_temp0';
  }

  @override
  String profileUnpinned(String name) {
    return 'Odpięto: $name';
  }

  @override
  String get profileUpdating => 'Aktualizacja...';

  @override
  String get profileVerified => 'Zweryfikowane konto';

  @override
  String get profileViewFull => 'Pokaż w całości';

  @override
  String get profileViewPhoto => 'Pokaż zdjęcie';

  @override
  String get profileViewProfile => 'Zobacz profil';

  @override
  String get settingsAbout => 'O mnie';

  @override
  String get settingsAboutDescription =>
      'Kilka słów pod twoim imieniem dla każdego, kto otworzy twój profil.';

  @override
  String get settingsAboutHint => 'Zbieram zachody słońca od 2019';

  @override
  String get settingsAboutLater => 'O Later';

  @override
  String get settingsAboutLicenses => 'Licencje open source';

  @override
  String get settingsAboutOpenFailed => 'Nie udało się otworzyć strony.';

  @override
  String get settingsAboutPrivacy => 'Polityka prywatności';

  @override
  String get settingsAboutTerms => 'Warunki korzystania';

  @override
  String settingsAboutTooLong(int count) {
    return 'Najwyżej $count znaków';
  }

  @override
  String get settingsAboutUpdated => 'Zaktualizowano opis';

  @override
  String get settingsAboutVersion => 'Wersja';

  @override
  String get settingsAboutVersionUnknown => 'nieznana';

  @override
  String get settingsAppPermissions => 'Uprawnienia aplikacji';

  @override
  String get settingsAppearance => 'Wygląd';

  @override
  String get settingsAppearanceDescription =>
      'Jak Later wygląda na tym telefonie';

  @override
  String settingsBlockedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count osoby',
      many: '$count osób',
      few: '$count osoby',
      one: '$count osoba',
    );
    return '$_temp0';
  }

  @override
  String get settingsBlockedDescription =>
      'Nie mogą do ciebie pisać ani wysyłać ci zaproszeń do znajomych';

  @override
  String get settingsBlockedEmpty => 'Nikogo nie blokujesz';

  @override
  String get settingsBlockedEmptyHint =>
      'Zablokujesz kogoś na jego profilu\nlub w czacie';

  @override
  String get settingsBlockedNobody => 'Nikt';

  @override
  String get settingsBlockedUsers => 'Zablokowani użytkownicy';

  @override
  String get settingsCameraBack => 'Tylny aparat';

  @override
  String get settingsCameraFooter =>
      'Aparat, który otwiera się, gdy tworzysz kapsułę.';

  @override
  String get settingsCameraFront => 'Przedni aparat';

  @override
  String get settingsDataAndStorage => 'Dane i pamięć';

  @override
  String get settingsDeleteAccount => 'Usuń konto';

  @override
  String get settingsDeleteButton => 'Usuń moje konto';

  @override
  String get settingsDeleteConfirm => 'Usunąć konto? Tego nie da się cofnąć.';

  @override
  String get settingsDeleteDescription =>
      'Usuwa twoje konto i wszystko, co się w nim znajduje';

  @override
  String get settingsDeleteNote =>
      'Usunięcie konta usuwa twój profil, zdjęcia, kapsuły, czaty, znajomych i obserwujących. Znajomi nie zobaczą już ani ciebie, ani twoich wiadomości. Tego nie da się cofnąć.';

  @override
  String get settingsDeletedAccount => 'Usunięte konto';

  @override
  String get settingsDeviceDescription =>
      'Jak Later wygląda i działa na tym telefonie';

  @override
  String get settingsDownloadData => 'Pobierz moje dane';

  @override
  String get settingsDownloadDataFailed => 'Nie udało się przygotować danych';

  @override
  String get settingsDownloadDataHint =>
      'Profil, ustawienia, kapsuły, znajomi i czaty w jednym pliku (zdjęcia jako linki).';

  @override
  String get settingsEmail => 'E-mail';

  @override
  String settingsEmailDescription(String email) {
    return 'Logujesz się do Later adresem $email';
  }

  @override
  String settingsEmailGoogleDescription(String email) {
    return 'Logujesz się przez Google jako $email';
  }

  @override
  String get settingsEmailGoogleNote =>
      'Twój e-mail pochodzi z konta Google. Jeśli chcesz używać innego, zmień go na koncie Google.';

  @override
  String settingsEmailLinkSent(String newEmail, String currentEmail) {
    return 'Wysłaliśmy link na $newEmail. Otwórz go, żeby potwierdzić – wtedy e-mail się zmieni. Do tego czasu loguj się adresem $currentEmail.';
  }

  @override
  String get settingsEmailNewHint => 'Nowy e-mail';

  @override
  String get settingsEmailSendLink => 'Wyślij link';

  @override
  String get settingsErrorChatUpdateFailed =>
      'Nie udało się zaktualizować czatu.';

  @override
  String get settingsErrorCouldNotSave =>
      'Nie udało się zapisać. Spróbuj ponownie.';

  @override
  String get settingsErrorCurrentPassword => 'Wpisz obecne hasło.';

  @override
  String get settingsErrorEnterName => 'Wpisz swoje imię.';

  @override
  String get settingsErrorEnterNewName => 'Wpisz nowe imię!';

  @override
  String get settingsErrorEnterNewUsername => 'Wpisz nową nazwę użytkownika!';

  @override
  String get settingsErrorEnterPassword => 'Wpisz hasło.';

  @override
  String get settingsErrorInvalidEmail => 'Wpisz poprawny adres e-mail.';

  @override
  String get settingsErrorNameFailed => 'Nie udało się zmienić imienia!';

  @override
  String get settingsErrorPasswordSame =>
      'Nowe hasło jest takie samo jak obecne.';

  @override
  String settingsErrorPasswordTooShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nowe hasło musi mieć co najmniej $count znaku.',
      many: 'Nowe hasło musi mieć co najmniej $count znaków.',
      few: 'Nowe hasło musi mieć co najmniej $count znaki.',
      one: 'Nowe hasło musi mieć co najmniej $count znak.',
    );
    return '$_temp0';
  }

  @override
  String get settingsErrorPasswordsMismatch => 'Nowe hasła się różnią.';

  @override
  String get settingsErrorSameEmail => 'To już jest twój e-mail.';

  @override
  String get settingsErrorSaveFailed => 'Nie udało się zapisać ustawień.';

  @override
  String get settingsErrorSignInAgain => 'Zaloguj się ponownie.';

  @override
  String get settingsErrorUsernameFailed =>
      'Nie udało się zmienić nazwy użytkownika!';

  @override
  String get settingsFaqBlockAnswer =>
      'Zablokuj tę osobę na jej profilu lub w menu czatu. Odblokujesz ją w Ustawienia > Zablokowani użytkownicy.';

  @override
  String get settingsFaqBlockQuestion =>
      'Jak sprawić, żeby ktoś przestał się ze mną kontaktować?';

  @override
  String get settingsFaqCapsuleAnswer =>
      'To zdjęcie z tytułem i notatką, przypięte na mapie w miejscu, gdzie powstało. Możesz ustawić datę: do tego dnia kapsuła pozostanie zamknięta.';

  @override
  String get settingsFaqCapsuleQuestion => 'Czym jest kapsuła?';

  @override
  String get settingsFaqDeleteAnswer =>
      'Ustawienia > Usuń konto. Wszystkie twoje treści zostaną usunięte i nie da się ich przywrócić.';

  @override
  String get settingsFaqDeleteQuestion => 'Jak usunąć konto?';

  @override
  String get settingsFaqFriendsAnswer =>
      'Wyszukaj kogoś po nazwie użytkownika w Znajomych, zeskanuj jego kod QR albo udostępnij link do swojego profilu.';

  @override
  String get settingsFaqFriendsQuestion => 'Jak dodać znajomych?';

  @override
  String get settingsFaqNotificationsAnswer =>
      'Sprawdź Ustawienia > Powiadomienia: telefon musi pozwalać Later na powiadomienia, a powiadomienia push muszą być włączone. Godziny ciszy i wyciszone czaty też wstrzymują powiadomienia push.';

  @override
  String get settingsFaqNotificationsQuestion => 'Nie dostaję powiadomień';

  @override
  String get settingsFaqVisibilityAnswer =>
      'Wybierasz to przy tworzeniu: tylko ty (Prywatna), twoi znajomi (Dla znajomych) albo wszyscy (Publiczna).';

  @override
  String get settingsFaqVisibilityQuestion => 'Kto widzi moje kapsuły?';

  @override
  String get settingsGoogleConfirmsNote =>
      'Google potwierdzi, że to ty: gdy pojawi się prośba, wybierz swoje konto.';

  @override
  String get settingsHelp => 'Pomoc';

  @override
  String settingsHelpContactFooter(String email) {
    return 'E-maile wysłane z aplikacji zawierają wersję aplikacji i informacje o telefonie. Możesz też napisać na $email.';
  }

  @override
  String get settingsHelpContactSupport => 'Napisz do nas';

  @override
  String get settingsHelpCopied => 'Skopiowano. Wklej to do wiadomości do nas.';

  @override
  String get settingsHelpCopyInfo => 'Kopiuj informacje o aplikacji';

  @override
  String get settingsHelpDescription => 'Odpowiedzi i kontakt z nami';

  @override
  String settingsHelpNoEmailApp(String email) {
    return 'Brak aplikacji pocztowej. Napisz na $email';
  }

  @override
  String get settingsHelpReportProblem => 'Zgłoś problem';

  @override
  String get settingsHelpSubjectProblem => 'Later: zgłoszenie problemu';

  @override
  String get settingsHelpSubjectQuestion => 'Later: pytanie';

  @override
  String get settingsLanguage => 'Język';

  @override
  String get settingsLanguageDescription =>
      'Język aplikacji i twoich powiadomień';

  @override
  String get settingsLanguageFooter =>
      'Powiadomienia od Later też przyjdą w tym języku.';

  @override
  String get settingsLanguageSystem => 'Język telefonu';

  @override
  String settingsLanguageSystemHint(String language) {
    return 'Teraz: $language';
  }

  @override
  String get settingsLogOut => 'Wyloguj się';

  @override
  String get settingsLogOutConfirm => 'Na pewno chcesz się wylogować?';

  @override
  String get settingsMapAndCamera => 'Mapa i aparat';

  @override
  String get settingsMapData => 'Dane mapy i licencje';

  @override
  String get settingsMapLookHybrid => 'Satelitarna z nazwami';

  @override
  String get settingsMapLookSatellite => 'Satelitarna';

  @override
  String get settingsMapLookStandard => 'Standardowa';

  @override
  String get settingsName => 'Imię';

  @override
  String get settingsNameDescription =>
      'Tak zobaczą cię inni w Later. Wybierz imię, po którym rozpoznają cię znajomi';

  @override
  String get settingsNameHint => 'Nowe imię';

  @override
  String get settingsNameUpdated => 'Imię zaktualizowane!';

  @override
  String get settingsNotifications => 'Powiadomienia';

  @override
  String get settingsNotificationsAchievements => 'Osiągnięcia';

  @override
  String get settingsNotificationsAllow => 'Zezwól na powiadomienia';

  @override
  String get settingsNotificationsBlockedFooter =>
      'Twój telefon nie pozwala Later pokazywać powiadomień, więc nie dotrze żadne, niezależnie od ustawień poniżej.';

  @override
  String get settingsNotificationsCapsules => 'Nowe kapsuły';

  @override
  String get settingsNotificationsCapsulesHint =>
      'Od obserwowanych osób z włączonymi powiadomieniami';

  @override
  String get settingsNotificationsComments => 'Komentarze';

  @override
  String get settingsNotificationsCommentsHint =>
      'Pod twoimi kapsułami i odpowiedzi do ciebie';

  @override
  String get settingsNotificationsDescription =>
      'Wybierz, o czym Later ma ci mówić';

  @override
  String get settingsNotificationsFollowers => 'Nowi obserwujący';

  @override
  String get settingsNotificationsFriendRequests => 'Zaproszenia do znajomych';

  @override
  String get settingsNotificationsFriendRequestsHint =>
      'Otrzymane i zaakceptowane';

  @override
  String get settingsNotificationsMessages => 'Wiadomości';

  @override
  String get settingsNotificationsMuteHint =>
      'Pojedynczy czat wyciszysz w jego menu w Wiadomościach.';

  @override
  String get settingsNotificationsNews => 'Wiadomości od Later';

  @override
  String get settingsNotificationsNewsHint => 'Rzadkie ogłoszenia od zespołu';

  @override
  String get settingsNotificationsOff => 'Wyłączone';

  @override
  String get settingsNotificationsOffInPhone =>
      'Wyłączone w ustawieniach telefonu';

  @override
  String get settingsNotificationsOn => 'Włączone';

  @override
  String get settingsNotificationsPreview => 'Pokazuj treść wiadomości';

  @override
  String get settingsNotificationsPreviewOff =>
      'Powiadomienia pokazują tylko „Nowa wiadomość”';

  @override
  String get settingsNotificationsPush => 'Powiadomienia push';

  @override
  String get settingsNotificationsPushOff =>
      'Nie dostajesz powiadomień push z Later';

  @override
  String get settingsNotificationsReactions => 'Reakcje';

  @override
  String get settingsNotificationsSound => 'Dźwięk i wibracje';

  @override
  String get settingsNotificationsStreak => 'Przypomnienie o serii';

  @override
  String get settingsNotificationsVibrate => 'Wibracje';

  @override
  String get settingsNotificationsVibrateNeedsSound =>
      'Działa razem z dźwiękiem';

  @override
  String get settingsPassword => 'Hasło';

  @override
  String get settingsPasswordChanged => 'Hasło zmienione';

  @override
  String get settingsPasswordConfirmsNote => 'Hasło potwierdza, że to ty.';

  @override
  String get settingsPasswordCurrent => 'Obecne hasło';

  @override
  String get settingsPasswordDescription =>
      'Wybierz hasło, którego nie używasz nigdzie indziej';

  @override
  String get settingsPasswordForgot => 'Nie pamiętasz hasła?';

  @override
  String get settingsPasswordGoogleDescription => 'Logujesz się przez Google';

  @override
  String get settingsPasswordGoogleNote =>
      'Twoje konto nie ma hasła do Later: to Google potwierdza, że to ty. Hasło zmienisz na koncie Google.';

  @override
  String settingsPasswordNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nowe hasło (min. $count znaku)',
      many: 'Nowe hasło (min. $count znaków)',
      few: 'Nowe hasło (min. $count znaki)',
      one: 'Nowe hasło (min. $count znak)',
    );
    return '$_temp0';
  }

  @override
  String get settingsPasswordRepeat => 'Powtórz nowe hasło';

  @override
  String get settingsPasswordResetFailed =>
      'Nie udało się wysłać linku. Spróbuj ponownie.';

  @override
  String settingsPasswordResetSent(String email) {
    return 'Wysłaliśmy link do resetu hasła na $email';
  }

  @override
  String get settingsPermissionCamera => 'Aparat';

  @override
  String get settingsPermissionCameraDescription =>
      'Dostęp do aparatu, by tworzyć kapsuły czasu';

  @override
  String get settingsPermissionDenied => 'Odrzucone';

  @override
  String get settingsPermissionGranted => 'Przyznane';

  @override
  String get settingsPermissionLimited => 'Częściowe';

  @override
  String get settingsPermissionLocation => 'Lokalizacja';

  @override
  String get settingsPermissionLocationDescription =>
      'Kapsuły w pobliżu i funkcje oparte na lokalizacji';

  @override
  String get settingsPermissionNotificationsDescription =>
      'Informacje o obserwujących i kapsułach';

  @override
  String get settingsPermissionOpenSettings => 'Otwórz ustawienia';

  @override
  String get settingsPermissionPermanentlyDenied => 'Trwale odrzucone';

  @override
  String get settingsPermissionProvisional => 'Tymczasowe';

  @override
  String get settingsPermissionRequiredBody =>
      'To uprawnienie zostało trwale odrzucone. Włącz je w ustawieniach urządzenia.';

  @override
  String get settingsPermissionRequiredTitle => 'Potrzebne uprawnienie';

  @override
  String get settingsPermissionRestricted => 'Ograniczone';

  @override
  String get settingsPermissionRevokeBody =>
      'Aby cofnąć to uprawnienie, przejdź do ustawień urządzenia. Powiązane funkcje aplikacji przestaną działać.';

  @override
  String get settingsPermissionRevokeTitle => 'Cofnij uprawnienie';

  @override
  String get settingsPermissionsDescription =>
      'Z czego Later może korzystać na tym telefonie';

  @override
  String get settingsPhotoQualityHigh => 'Wysoka (ostrzejsza, większa)';

  @override
  String get settingsPhotoQualityStandard => 'Standardowa (szybsze wysyłanie)';

  @override
  String get settingsPlacesAlwaysContinue => 'Dalej';

  @override
  String get settingsPlacesAlwaysDenied =>
      'Aby to włączyć, zezwól w Ustawieniach na lokalizację „Zawsze”.';

  @override
  String get settingsPlacesAlwaysMessage =>
      'Aby Later mógł informować o kapsułach i krajach, gdy jest zamknięty, Android musi zawsze zezwalać na lokalizację. Wybierz dalej „Zezwalaj zawsze”.';

  @override
  String get settingsPlacesAlwaysTitle => 'Lokalizacja zawsze';

  @override
  String get settingsPlacesCountry => 'Powitanie w nowym kraju';

  @override
  String get settingsPlacesCountryHint =>
      'Po dwóch godzinach w odwiedzanym kraju';

  @override
  String get settingsPlacesFooter =>
      'Telefon sprawdza swoje położenie mniej więcej co pół godziny, także gdy Later jest zamknięty. Later nie zapisuje ani nie udostępnia Twojej lokalizacji.';

  @override
  String get settingsPlacesNearby => 'Kapsuły w pobliżu';

  @override
  String get settingsPlacesNearbyHint =>
      'W promieniu 200 m od takiej, którą możesz otworzyć';

  @override
  String get settingsPlacesThisPhoneOnly => 'Tylko ten telefon';

  @override
  String get settingsPrivacy => 'Prywatność';

  @override
  String get settingsPrivacyAchievements => 'Pokazuj moje osiągnięcia';

  @override
  String get settingsPrivacyAchievementsHint =>
      'Znajomi widzą je w twoim profilu';

  @override
  String get settingsPrivacyApproximate => 'Przybliżona lokalizacja';

  @override
  String get settingsPrivacyApproximateHint =>
      'Nowe kapsuły trafiają w promieniu około kilometra, a nie w dokładne miejsce';

  @override
  String get settingsPrivacyDescription =>
      'Co widzą inni i jakie będą nowe kapsuły';

  @override
  String get settingsPrivacyFindByContacts => 'Znajdują mnie po moim e-mailu';

  @override
  String get settingsPrivacyFindByContactsHint =>
      'Osoby z twoim e-mailem w kontaktach mogą zobaczyć cię w podpowiedziach. Zapisywany jest tylko odcisk potwierdzonego adresu.';

  @override
  String get settingsPrivacyFindByName => 'Znajdź mnie po imieniu';

  @override
  String get settingsPrivacyFindByNameHint =>
      'Można cię wyszukać po imieniu. Po nazwie użytkownika zawsze.';

  @override
  String get settingsPrivacyNewCapsulesFooter =>
      'Oba ustawienia możesz zmienić dla każdej kapsuły przy tworzeniu.';

  @override
  String get settingsPrivacyReadReceipts => 'Potwierdzenia przeczytania';

  @override
  String get settingsPrivacyReadReceiptsHint =>
      'Po wyłączeniu znajomi nie zobaczą, kiedy przeczytasz ich wiadomości, a ty nie zobaczysz tego u nich';

  @override
  String get settingsQuietFrom => 'Cisza od';

  @override
  String get settingsQuietHours => 'Godziny ciszy';

  @override
  String get settingsQuietHoursFooter =>
      'W tych godzinach nie ma powiadomień push. Wiadomości i tak trafią do aplikacji.';

  @override
  String get settingsQuietHoursFrom => 'Od';

  @override
  String get settingsQuietHoursUntil => 'Do';

  @override
  String get settingsQuietUntil => 'Cisza do';

  @override
  String get settingsSaveToGallery => 'Zapisuj zdjęcia kapsuł w galerii';

  @override
  String get settingsSaveToGalleryHint =>
      'W folderze Pictures/Later, gdy kapsuła powstanie.';

  @override
  String get settingsSectionAccount => 'MOJE KONTO';

  @override
  String get settingsSectionCamera => 'APARAT';

  @override
  String get settingsSectionContact => 'KONTAKT';

  @override
  String get settingsSectionDistances => 'ODLEGŁOŚCI';

  @override
  String get settingsSectionHow => 'JAK';

  @override
  String get settingsSectionMap => 'MAPA';

  @override
  String get settingsSectionMoreActivity => 'AKTYWNOŚĆ';

  @override
  String get settingsSectionNewCapsules => 'NOWE KAPSUŁY';

  @override
  String get settingsSectionNotificationsPrivacy =>
      'POWIADOMIENIA I PRYWATNOŚĆ';

  @override
  String get settingsSectionNotifyAbout => 'O CZYM POWIADAMIAĆ';

  @override
  String get settingsSectionPhotos => 'ZDJĘCIA';

  @override
  String get settingsSectionPlaces => 'MIEJSCA';

  @override
  String get settingsSectionQuestions => 'PYTANIA';

  @override
  String get settingsSectionQuietHours => 'GODZINY CISZY';

  @override
  String get settingsSectionSize => 'ROZMIAR';

  @override
  String get settingsSectionSnowAmount => 'ILE ŚNIEGU';

  @override
  String get settingsSectionSnowSpeed => 'TEMPO';

  @override
  String get settingsSectionStreak => 'SERIA';

  @override
  String get settingsSectionSupport => 'WSPARCIE';

  @override
  String get settingsSectionTheme => 'MOTYW';

  @override
  String get settingsSectionThisPhone => 'TEN TELEFON';

  @override
  String get settingsSectionVisibility => 'CO WIDZĄ INNI';

  @override
  String get settingsSignInEmail => 'E-mail i hasło';

  @override
  String get settingsSignInMethods => 'Metody logowania';

  @override
  String get settingsSizeFooter =>
      'Zmniejsza lub powiększa wszystko na ekranie, także tekst.';

  @override
  String get settingsSizeLarge => 'Duży';

  @override
  String get settingsSizeSmall => 'Mały';

  @override
  String get settingsSizeStandard => 'Standardowy';

  @override
  String get settingsSnow => 'Śnieg';

  @override
  String get settingsSnowAmountAuto => 'Automatycznie';

  @override
  String get settingsSnowAmountAutoHint =>
      'Tyle, ile ten telefon pokaże płynnie';

  @override
  String get settingsSnowAmountHeavy => 'Dużo';

  @override
  String get settingsSnowAmountLight => 'Mało';

  @override
  String get settingsSnowAmountNormal => 'Normalnie';

  @override
  String get settingsSnowDescription => 'Pada od 1 grudnia do końca lutego';

  @override
  String get settingsSnowMotionReduced =>
      'Twój telefon ogranicza animacje, więc śnieg nie pada.';

  @override
  String get settingsSnowMovement => 'Reaguj na ruch telefonu';

  @override
  String get settingsSnowMovementHint =>
      'Przechyl telefon, a śnieg podąży za nim. Zużywa trochę więcej baterii.';

  @override
  String get settingsSnowOff => 'Wyłączony';

  @override
  String get settingsSnowOn => 'Włączony';

  @override
  String get settingsSnowPilesUp => 'Leżący śnieg';

  @override
  String get settingsSnowPilesUpHint =>
      'Zbiera się na menu i na polu wiadomości. Zgarnij go palcem.';

  @override
  String get settingsSnowSpeedBrisk => 'Szybkie';

  @override
  String get settingsSnowSpeedCalm => 'Spokojne';

  @override
  String get settingsSnowSpeedNormal => 'Normalne';

  @override
  String get settingsSoon => 'Wkrótce';

  @override
  String get settingsStorageCache => 'Pamięć podręczna';

  @override
  String get settingsStorageClear => 'Wyczyść';

  @override
  String get settingsStorageClearCache => 'Wyczyść pamięć podręczną';

  @override
  String get settingsStorageClearConfirm =>
      'Wyczyścić pamięć podręczną? Obrazy wczytają się ponownie, gdy będą potrzebne.';

  @override
  String get settingsStorageCleared => 'Pamięć podręczna wyczyszczona';

  @override
  String get settingsStorageClearing => 'Czyszczenie...';

  @override
  String get settingsStorageDescription =>
      'Miejsce, które Later zajmuje na tym telefonie';

  @override
  String get settingsStorageFooter =>
      'Zdjęcia zrobione lub wybrane do kapsuł i obrazy pobrane z internetu. Twoje kapsuły, czaty i konto zostaną.';

  @override
  String get settingsStreakFooter =>
      'Tylko ten telefon: przypomnienie przychodzi z tego telefonu, także offline, a nie z innych urządzeń.';

  @override
  String settingsStreakReminderHint(String time) {
    return 'Codziennie o $time, chyba że dziś kapsuła już się liczy';
  }

  @override
  String get settingsStreakReminderTime => 'Godzina';

  @override
  String settingsSupportInfoApp(String version) {
    return 'Aplikacja: Later $version';
  }

  @override
  String settingsSupportInfoPhone(String system) {
    return 'Telefon: $system';
  }

  @override
  String settingsSupportInfoUserId(String uid) {
    return 'ID użytkownika: $uid';
  }

  @override
  String get settingsThemeDark => 'Ciemny';

  @override
  String get settingsThemeLight => 'Jasny';

  @override
  String get settingsThemeSystem => 'Jak w telefonie';

  @override
  String get settingsTitle => 'Ustawienia';

  @override
  String get settingsUnblock => 'Odblokuj';

  @override
  String get settingsUnblocking => 'Odblokowywanie...';

  @override
  String get settingsUnitsKilometres => 'Kilometry';

  @override
  String get settingsUnitsMiles => 'Mile';

  @override
  String get settingsUploadsWifiOnly => 'Wysyłaj tylko przez Wi-Fi';

  @override
  String get settingsUploadsWifiOnlyHint =>
      'Kapsuły zrobione bez Wi-Fi czekają na telefonie na Wi-Fi.';

  @override
  String get settingsUsername => 'Nazwa użytkownika';

  @override
  String settingsUsernameAvailable(String username) {
    return '$username jest wolna';
  }

  @override
  String get settingsUsernameDescription =>
      'Po niej znajomi znajdą cię i dodadzą w Later';

  @override
  String get settingsUsernameHint => 'Nowa nazwa użytkownika';

  @override
  String settingsUsernameTaken(String username) {
    return '$username jest zajęta';
  }

  @override
  String get settingsUsernameUpdated => 'Nazwa użytkownika zaktualizowana!';

  @override
  String get settingsVisibilityFriends => 'Dla znajomych';

  @override
  String get settingsVisibilityFriendsHint => 'Tylko twoi znajomi';

  @override
  String get settingsVisibilityPrivate => 'Prywatna';

  @override
  String get settingsVisibilityPrivateHint => 'Tylko ty';

  @override
  String get settingsVisibilityPublic => 'Publiczna';

  @override
  String get settingsVisibilityPublicHint => 'Wszyscy na mapie';

  @override
  String get settingsYourPassword => 'Twoje hasło';

  @override
  String get stampChangePhoto => 'Zmień zdjęcie';

  @override
  String get stampColour => 'Kolor';

  @override
  String get stampColourAny => 'Dowolny kolor';

  @override
  String get stampColourBlack => 'Czarny';

  @override
  String get stampColourBlue => 'Niebieski';

  @override
  String get stampColourForest => 'Leśny';

  @override
  String get stampColourGreen => 'Zielony';

  @override
  String get stampColourHex => 'Kod koloru';

  @override
  String get stampColourOrange => 'Pomarańczowy';

  @override
  String get stampColourPaper => 'Papier';

  @override
  String get stampColourRecent => 'Ostatnie';

  @override
  String get stampColourRed => 'Czerwony';

  @override
  String get stampColourWhite => 'Biały';

  @override
  String get stampColourYellow => 'Żółty';

  @override
  String get stampDone => 'Gotowe';

  @override
  String get stampPreview => 'Podgląd';

  @override
  String get stampSaveFailed =>
      'Nie udało się zapisać znaczka. Spróbuj ponownie.';

  @override
  String get stampSeenWhere =>
      'Znajomi widzą go na Twojej pocztówce i w swojej karcie znajomych';

  @override
  String get stampShapeClassic => 'Klasyczny';

  @override
  String get stampShapeLabel => 'Kształt';

  @override
  String get stampShapePolaroid => 'Polaroid';

  @override
  String get stampShapeRound => 'Okrągły';

  @override
  String get stampShapeRounded => 'Zaokrąglony';

  @override
  String get stampShapeSoft => 'Miękki';

  @override
  String get stampShapeTicket => 'Bilet';

  @override
  String get stampTitle => 'Twój znaczek';

  @override
  String get stampsLater => 'Później';

  @override
  String get stampsNew => 'Nowa pieczątka';

  @override
  String get stampsOpenPassport => 'Otwórz paszport';

  @override
  String get stampsPageLabel => 'PIECZĄTKI';

  @override
  String stampsTownNumber(String town, String ordinal) {
    return '$town, Twoje $ordinal miasto';
  }

  @override
  String get streakAtRisk =>
      'Dzisiaj jeszcze się nie liczy: zostaw kapsułę przed północą, aby utrzymać serię.';

  @override
  String get streakBest => 'Najlepsza seria';

  @override
  String streakDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dnia',
      many: '$count dni',
      few: '$count dni',
      one: '$count dzień',
    );
    return '$_temp0';
  }

  @override
  String streakKeepHoursLeft(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Zostało $hours godziny.',
      many: 'Zostało $hours godzin.',
      few: 'Zostały $hours godziny.',
      one: 'Została $hours godzina.',
    );
    return 'Zrób dziś kapsułę, aby ją utrzymać. $_temp0';
  }

  @override
  String streakLongest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dnia',
      many: '$count dni',
      few: '$count dni',
      one: '$count dzień',
    );
    return 'Najdłuższa: $_temp0';
  }

  @override
  String get streakMakeCapsule => 'Utwórz kapsułę';

  @override
  String get streakNoneTitle => 'Jeszcze bez serii';

  @override
  String get streakPageTitle => 'Seria';

  @override
  String streakRemindAt(String time) {
    return 'Przypomnij o $time';
  }

  @override
  String get streakReminderDenied =>
      'Zezwól Later na powiadomienia w ustawieniach telefonu, aby dostać przypomnienie';

  @override
  String streakReminderKeepBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Twoja seria ($count dnia) kończy się o północy. Kapsuła dziś ją utrzyma.',
      many:
          'Twoja seria ($count dni) kończy się o północy. Kapsuła dziś ją utrzyma.',
      few:
          'Twoja seria ($count dni) kończy się o północy. Kapsuła dziś ją utrzyma.',
      one:
          'Twoja seria ($count dzień) kończy się o północy. Kapsuła dziś ją utrzyma.',
    );
    return '$_temp0';
  }

  @override
  String get streakReminderKeepTitle => 'Utrzymaj serię';

  @override
  String get streakReminderPushOff =>
      'Powiadomienia są wyłączone w Ustawieniach';

  @override
  String get streakReminderStartTitle => 'Kapsuła na dziś?';

  @override
  String get streakReminderTimeTitle => 'Przypomnij o';

  @override
  String get streakSafe => 'Dzisiaj się liczy. Do jutra!';

  @override
  String get streakStartToday => 'Zrób dziś kapsułę, aby zacząć serię';

  @override
  String get streakThisWeek => 'Ten tydzień';

  @override
  String get viewerChange => 'Zmień';

  @override
  String get viewerCoverPhoto => 'Zdjęcie w tle';

  @override
  String get viewerStamp => 'Znaczek';

  @override
  String get viewerSwipeDown => 'Przesuń w dół, aby zamknąć';

  @override
  String worldCapsules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kapsuły',
      many: '$count kapsuł',
      few: '$count kapsuły',
      one: '$count kapsuła',
    );
    return '$_temp0';
  }

  @override
  String get worldTitle => 'Paszport';
}
