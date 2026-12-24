// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get achievementAnimator => 'Аниматор';

  @override
  String achievementAnimatorGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сделайте $count живые капсулы',
      many: 'Сделайте $count живых капсул',
      few: 'Сделайте $count живые капсулы',
      one: 'Сделайте $count живую капсулу',
    );
    return '$_temp0';
  }

  @override
  String get achievementChatterbox => 'Душа компании';

  @override
  String achievementChatterboxGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Напишите $count комментария',
      many: 'Напишите $count комментариев',
      few: 'Напишите $count комментария',
      one: 'Напишите $count комментарий',
    );
    return '$_temp0';
  }

  @override
  String get achievementCollector => 'Коллекционер';

  @override
  String achievementCollectorGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Создайте $count капсулы',
      many: 'Создайте $count капсул',
      few: 'Создайте $count капсулы',
      one: 'Создайте $count капсулу',
    );
    return '$_temp0';
  }

  @override
  String get achievementCrowdPleaser => 'Любимец публики';

  @override
  String achievementCrowdPleaserGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Получите $count реакции',
      many: 'Получите $count реакций',
      few: 'Получите $count реакции',
      one: 'Получите $count реакцию',
    );
    return '$_temp0';
  }

  @override
  String get achievementCurious => 'Любопытный';

  @override
  String achievementCuriousGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Откройте $count чужой капсулы',
      many: 'Откройте $count чужих капсул',
      few: 'Откройте $count чужие капсулы',
      one: 'Откройте $count чужую капсулу',
    );
    return '$_temp0';
  }

  @override
  String get achievementEarlyBird => 'Жаворонок';

  @override
  String achievementEarlyBirdGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Создайте $count капсулы с 5 до 8 утра',
      many: 'Создайте $count капсул с 5 до 8 утра',
      few: 'Создайте $count капсулы с 5 до 8 утра',
      one: 'Создайте $count капсулу с 5 до 8 утра',
    );
    return '$_temp0';
  }

  @override
  String get achievementExplorer => 'Исследователь';

  @override
  String achievementExplorerGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Оставьте капсулы в $count разных местах',
      many: 'Оставьте капсулы в $count разных местах',
      few: 'Оставьте капсулы в $count разных местах',
      one: 'Оставьте капсулы в $count месте',
    );
    return '$_temp0';
  }

  @override
  String get achievementFirstCapsule => 'Первая капсула';

  @override
  String get achievementFirstCapsuleGoal => 'Создайте первую капсулу';

  @override
  String get achievementFriendly => 'Дружелюбный';

  @override
  String achievementFriendlyGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Заведите $count друга',
      many: 'Заведите $count друзей',
      few: 'Заведите $count друзей',
      one: 'Заведите $count друга',
    );
    return '$_temp0';
  }

  @override
  String get achievementNightOwl => 'Сова';

  @override
  String achievementNightOwlGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Создайте $count капсулы с полуночи до 5 утра',
      many: 'Создайте $count капсул с полуночи до 5 утра',
      few: 'Создайте $count капсулы с полуночи до 5 утра',
      one: 'Создайте $count капсулу с полуночи до 5 утра',
    );
    return '$_temp0';
  }

  @override
  String get achievementOpenBook => 'Открытая книга';

  @override
  String achievementOpenBookGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Поделитесь $count публичными капсулами',
      many: 'Поделитесь $count публичными капсулами',
      few: 'Поделитесь $count публичными капсулами',
      one: 'Поделитесь $count публичной капсулой',
    );
    return '$_temp0';
  }

  @override
  String get achievementStreak => 'В ударе';

  @override
  String achievementStreakGoal(int count) {
    return 'Держите серию $count дн.';
  }

  @override
  String get achievementTraveler => 'Путешественник';

  @override
  String achievementTravelerGoal(String km) {
    return 'Преодолейте $km км между своими капсулами';
  }

  @override
  String achievementsAllLevels(int count) {
    return 'Все уровни получены ($count)';
  }

  @override
  String achievementsCount(int done, int total) {
    return '$done из $total';
  }

  @override
  String get achievementsDescription =>
      'Открываются, когда вы пользуетесь Later, а не за деньги';

  @override
  String get achievementsDone => 'Получено';

  @override
  String get achievementsGroupCapsules => 'Капсулы';

  @override
  String get achievementsGroupFriends => 'Друзья';

  @override
  String get achievementsGroupHabits => 'Привычки';

  @override
  String get achievementsGroupPlaces => 'Места';

  @override
  String achievementsLevelPercent(int level, int percent) {
    return 'Ур. $level · $percent %';
  }

  @override
  String get achievementsNoneYet => 'До первого — всего одна капсула.';

  @override
  String get achievementsNotStarted => 'Не начато';

  @override
  String achievementsPercent(int percent) {
    return '$percent %';
  }

  @override
  String achievementsProgressOf(String value, String goal, String left) {
    return '$value из $goal · осталось $left';
  }

  @override
  String get achievementsSeePassport => 'Посмотреть свои страны в Паспорте';

  @override
  String achievementsStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Серия: $count дня',
      many: 'Серия: $count дней',
      few: 'Серия: $count дня',
      one: 'Серия: $count день',
    );
    return '$_temp0';
  }

  @override
  String get achievementsStreakKeep =>
      'Создайте капсулу сегодня, чтобы не прервать серию';

  @override
  String get achievementsStreakTodayDone => 'Сегодня уже засчитано';

  @override
  String achievementsTier(int tier, int tiers) {
    return 'Уровень $tier из $tiers';
  }

  @override
  String get achievementsTitle => 'Достижения';

  @override
  String get appName => 'Later';

  @override
  String get authBackToLogin => 'Назад ко входу';

  @override
  String get authContinueWithGoogle => 'Продолжить с Google';

  @override
  String get authCreateAccount => 'Создать аккаунт';

  @override
  String get authEmailHint => 'Электронная почта';

  @override
  String get authEnterEmail => 'Введите почту.';

  @override
  String get authEnterPassword => 'Введите пароль.';

  @override
  String get authEntering => 'Готовим вашу карту…';

  @override
  String get authErrorEmailInUse =>
      'С этой почтой уже есть аккаунт. Просто войдите.';

  @override
  String get authErrorEmailTaken =>
      'Этот адрес уже используется другим аккаунтом.';

  @override
  String get authErrorInvalidCredential =>
      'Почта или пароль не подходят. Попробуйте ещё раз или задайте новый пароль.';

  @override
  String get authErrorInvalidEmail => 'Некорректный адрес электронной почты.';

  @override
  String get authErrorMethodDisabled => 'Этот способ входа недоступен.';

  @override
  String get authErrorPickGoogleAccount =>
      'Выберите аккаунт Google, через который вы входите.';

  @override
  String get authErrorRecentLogin =>
      'Подтвердите, что это вы, и попробуйте ещё раз.';

  @override
  String get authErrorTooManyRequests =>
      'Слишком много попыток. Попробуйте позже.';

  @override
  String get authErrorUserDisabled => 'Этот аккаунт отключён.';

  @override
  String get authErrorWeakPassword => 'Слишком простой пароль.';

  @override
  String get authErrorWrongPassword => 'Неверный пароль.';

  @override
  String get authForgotPassword => 'Забыли пароль?';

  @override
  String get authGoToLogIn => 'Войти';

  @override
  String get authGoToSignUp => 'Создать аккаунт';

  @override
  String get authGoogleFailed =>
      'Не удалось войти через Google. Попробуйте ещё раз.';

  @override
  String get authHaveAccount => 'Уже есть аккаунт?';

  @override
  String get authHidePassword => 'Скрыть пароль';

  @override
  String get authIntroLeaveCaption => 'Краков, 4 дек.';

  @override
  String get authIntroLeaveText =>
      'Сделайте фото, прикрепите к месту и выберите, кто сможет его открыть.';

  @override
  String get authIntroLeaveTitle => 'Оставьте момент там,\nгде он случился';

  @override
  String get authIntroOpenCaption => 'Ждёт вас здесь';

  @override
  String get authIntroOpenFriend => 'Bob в 350 м отсюда';

  @override
  String get authIntroOpenText =>
      'Капсула может ждать в своём месте, до даты или и так, и так. Решаете вы.';

  @override
  String get authIntroOpenTitle => 'Друзья откроют,\nкогда придут туда';

  @override
  String get authIntroPassportText =>
      'Оставляйте капсулы в поездках и смотрите, как заполняется Паспорт.';

  @override
  String get authIntroPassportTitle => 'Каждый город —\nштамп в Паспорте';

  @override
  String authLegalNotice(String terms, String privacy) {
    return 'Продолжая, вы принимаете $terms и $privacy';
  }

  @override
  String get authLinkOpenFailed => 'Не удалось открыть страницу.';

  @override
  String get authLogInButton => 'Войти';

  @override
  String get authLoginSubtitle =>
      'Войдите, чтобы увидеть свои капсулы и капсулы друзей.';

  @override
  String get authLoginTitle => 'С возвращением';

  @override
  String get authMailOpenFailed => 'Не удалось открыть почтовое приложение.';

  @override
  String get authNoAccount => 'Впервые в Later?';

  @override
  String get authOpenMail => 'Открыть почту';

  @override
  String get authOr => 'или';

  @override
  String authPasswordHelp(int count) {
    return 'Не меньше $count символов. Хорошо подходят несколько слов подряд.';
  }

  @override
  String get authPasswordHint => 'Пароль';

  @override
  String get authPasswordTooCommon =>
      'Этот пароль слишком легко угадать. Выберите другой.';

  @override
  String authPasswordTooShort(int count) {
    return 'Нужно не меньше $count символов.';
  }

  @override
  String get authPermissionCameraAllow => 'Разрешить камеру';

  @override
  String get authPermissionCameraText =>
      'Later использует камеру для фото и видео, которые вы оставляете.';

  @override
  String get authPermissionCameraTitle => 'Капсула начинается\nс фото';

  @override
  String get authPermissionLocationAllow => 'Разрешить геопозицию';

  @override
  String get authPermissionLocationText =>
      'По геопозиции капсула прикрепляется там, где вы, и находятся те, что ждут рядом. Только пока вы в Later.';

  @override
  String get authPermissionLocationTitle => 'Капсула живёт\nв своём месте';

  @override
  String get authPermissionNotNow => 'Не сейчас';

  @override
  String get authPermissionNotificationsAllow => 'Разрешить уведомления';

  @override
  String get authPermissionNotificationsText =>
      'Уведомление, когда друг оставит вам капсулу, напишет или подпишется.';

  @override
  String get authPermissionNotificationsTitle =>
      'Узнавайте, когда\nвас ждёт капсула';

  @override
  String get authPrivacyPolicy => 'Политику конфиденциальности';

  @override
  String get authProfileChangeLater => 'И то, и другое можно изменить позже.';

  @override
  String get authProfileErrorText =>
      'Проверьте соединение и попробуйте ещё раз.';

  @override
  String get authProfileErrorTitle => 'Не удалось загрузить профиль';

  @override
  String get authProfileSubtitle =>
      'Выберите, как друзья будут вас видеть и находить.';

  @override
  String get authProfileTitle => 'Почти готово';

  @override
  String get authResetDescription =>
      'Введите почту, и мы пришлём ссылку, чтобы задать новый.';

  @override
  String get authResetNoEmail =>
      'Нет письма? Проверьте спам или отправьте ещё раз';

  @override
  String authResetNoEmailIn(String time) {
    return 'Нет письма? Проверьте спам или отправьте ещё раз через $time';
  }

  @override
  String get authResetSend => 'Отправить ссылку';

  @override
  String authResetSentText(String email) {
    return 'Если для $email есть аккаунт Later, ссылка для нового пароля уже в пути.';
  }

  @override
  String get authResetSentTitle => 'Проверьте почту';

  @override
  String get authResetTitle => 'Забыли пароль?';

  @override
  String get authSendAgain => 'Отправить ещё раз';

  @override
  String authSendAgainIn(String time) {
    return 'Отправить ещё раз через $time';
  }

  @override
  String get authShowPassword => 'Показать пароль';

  @override
  String get authSignInAgain => 'Войдите в аккаунт ещё раз.';

  @override
  String get authSignupSubtitle => 'Это займёт минуту.';

  @override
  String get authSignupTitle => 'Создайте аккаунт';

  @override
  String authStepOf(int step, int total) {
    return 'Шаг $step из $total';
  }

  @override
  String get authStrengthCommon => 'Легко угадать';

  @override
  String get authStrengthFair => 'Неплохой пароль';

  @override
  String get authStrengthGood => 'Хороший пароль';

  @override
  String get authStrengthShort => 'Слишком короткий';

  @override
  String get authStrengthStrong => 'Надёжный пароль';

  @override
  String get authTermsOfUse => 'Условия использования';

  @override
  String get authVerifyDone => 'Почта подтверждена.';

  @override
  String get authVerifySent => 'Отправили. Проверьте входящие.';

  @override
  String authVerifyText(String email) {
    return 'Мы отправили ссылку на $email. Откройте её, чтобы подтвердить, что это вы.';
  }

  @override
  String get authVerifyTitle => 'Подтвердите почту';

  @override
  String get capsulesAdjust => 'Кадр';

  @override
  String get capsulesAdjustHint => 'По нажатию откроется всё фото.';

  @override
  String get capsulesAdjustTitle =>
      'Перетащите или разведите пальцы, чтобы приблизить';

  @override
  String get capsulesApproxOffForHere =>
      'Выключено: чтобы открыть только здесь, нужно точное место';

  @override
  String get capsulesAuthorChip => 'Автор';

  @override
  String capsulesBlockAuthor(String name) {
    return 'Заблокировать: $name';
  }

  @override
  String capsulesBy(String name) {
    return 'Автор: $name';
  }

  @override
  String capsulesByWith(String name, String others) {
    return '$name и $others';
  }

  @override
  String get capsulesCalendarNext => 'Следующий месяц';

  @override
  String get capsulesCalendarPrevious => 'Предыдущий месяц';

  @override
  String get capsulesCameraAccessDenied =>
      'Разрешите доступ к камере в настройках, чтобы сделать фото';

  @override
  String get capsulesCameraExposure => 'Яркость';

  @override
  String get capsulesCameraFlashAuto => 'Вспышка: авто';

  @override
  String get capsulesCameraFlashAutoBadge => 'A';

  @override
  String get capsulesCameraFlashOff => 'Вспышка выключена';

  @override
  String get capsulesCameraFlashOn => 'Вспышка включена';

  @override
  String get capsulesCameraFlashTorch => 'Фонарик включён';

  @override
  String get capsulesCameraFlashTorchBadge => 'Ф';

  @override
  String get capsulesCameraGrid => 'Сетка';

  @override
  String get capsulesCameraHoldForLoop => 'Удерживайте для лупа';

  @override
  String get capsulesCameraLoopRelease => 'Отпустите, чтобы закончить';

  @override
  String get capsulesCameraModeLoop => 'Луп';

  @override
  String get capsulesCameraModePhoto => 'Фото';

  @override
  String get capsulesCameraStartFailed => 'Не удалось запустить камеру';

  @override
  String get capsulesCameraStartLoop => 'Начать луп';

  @override
  String get capsulesCameraStopLoop => 'Остановить луп';

  @override
  String get capsulesCameraSwitch => 'Сменить камеру';

  @override
  String get capsulesCameraTakePhoto => 'Сделать фото';

  @override
  String get capsulesCameraTakePhotoOrLoop =>
      'Сделать фото. Удерживайте, чтобы снять луп';

  @override
  String get capsulesCameraTapForLoop =>
      'Нажмите, чтобы начать, и ещё раз — чтобы остановить';

  @override
  String capsulesCameraTimerHint(int seconds) {
    return 'Фото через $seconds с';
  }

  @override
  String get capsulesCameraTimerOff => 'Таймер выключен';

  @override
  String capsulesCameraTimerOn(int seconds) {
    return 'Таймер, $seconds с';
  }

  @override
  String capsulesCameraTimerSeconds(int seconds) {
    return '$secondsс';
  }

  @override
  String get capsulesCameraUnavailable => 'Камера недоступна';

  @override
  String capsulesCameraZoomTo(String zoom) {
    return 'Увеличение $zoom×';
  }

  @override
  String get capsulesCoAuthorsDone => 'Готово';

  @override
  String get capsulesCoAuthorsPick => 'С кем вы его сделали';

  @override
  String capsulesCoAuthorsTooMany(int count) {
    return 'Не больше $count соавторов';
  }

  @override
  String get capsulesColorBlue => 'Синий';

  @override
  String get capsulesColorGreen => 'Зелёный';

  @override
  String get capsulesColorOrange => 'Оранжевый';

  @override
  String get capsulesColorPurple => 'Фиолетовый';

  @override
  String get capsulesColorRed => 'Красный';

  @override
  String get capsulesColorYellow => 'Жёлтый';

  @override
  String get capsulesCommentDelete => 'Удалить комментарий';

  @override
  String get capsulesCommentDeleteConfirm => 'Удалить этот комментарий?';

  @override
  String get capsulesCommentDeleteFailed => 'Не удалось удалить комментарий';

  @override
  String get capsulesCommentFailed => 'Не удалось отправить комментарий';

  @override
  String get capsulesCommentHint => 'Напишите комментарий...';

  @override
  String get capsulesCommentTooLong =>
      'Комментарий может быть не длиннее 500 символов';

  @override
  String get capsulesComments => 'Комментарии';

  @override
  String get capsulesCommentsEarlier => 'Показать более ранние';

  @override
  String get capsulesCommentsEmpty => 'Комментариев пока нет';

  @override
  String get capsulesCommentsEmptyHint => 'Напишите первым.';

  @override
  String capsulesCommentsEmptyHintFor(String name) {
    return '$name увидит то, что вы здесь напишете.';
  }

  @override
  String capsulesCommentsPill(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Комментарии · $count',
      zero: 'Комментировать',
    );
    return '$_temp0';
  }

  @override
  String get capsulesComposerDone => 'Готово';

  @override
  String get capsulesComposerTitle => 'Описание';

  @override
  String get capsulesCopied => 'Скопировано';

  @override
  String get capsulesCopyText => 'Копировать текст';

  @override
  String get capsulesCreationAllowComments => 'Разрешить комментарии';

  @override
  String get capsulesCreationAllowReactions => 'Разрешить реакции';

  @override
  String get capsulesCreationAnytime => 'В любое время';

  @override
  String get capsulesCreationApproximate => 'Примерное место';

  @override
  String get capsulesCreationApproximateHint =>
      'Примерно в километре, а не точно';

  @override
  String get capsulesCreationCoAuthors => 'Вместе с';

  @override
  String capsulesCreationCoAuthorsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count друга',
      many: '$count друзей',
      few: '$count друга',
      one: '$count друг',
    );
    return '$_temp0';
  }

  @override
  String get capsulesCreationCoAuthorsNone => 'Только я';

  @override
  String get capsulesCreationColor => 'Цвет';

  @override
  String get capsulesCreationDescriptionHint => 'Добавьте описание...';

  @override
  String get capsulesCreationLeftToday =>
      'Оставлена сегодня · открыть можно в любое время';

  @override
  String get capsulesCreationLeftTodayHere =>
      'Оставлена сегодня · откроется здесь';

  @override
  String capsulesCreationLeftTodayOpens(String date) {
    return 'Оставлена сегодня · откроется $date';
  }

  @override
  String capsulesCreationLeftTodayOpensHere(String date) {
    return 'Оставлена сегодня · откроется $date, здесь';
  }

  @override
  String get capsulesCreationOpenAt => 'Как откроется';

  @override
  String get capsulesCreationOptions => 'Параметры';

  @override
  String get capsulesCreationPrivacy => 'Кто увидит';

  @override
  String get capsulesCreationRetake => 'Переснять';

  @override
  String get capsulesCreationSettings => 'Настройки';

  @override
  String get capsulesCreationShowAuthor => 'Показывать моё имя';

  @override
  String get capsulesCreationShowAuthorHint => 'Другие увидят, кто её оставил';

  @override
  String get capsulesCreationSpeed => 'Скорость';

  @override
  String get capsulesCreationSubmit => 'Создать капсулу';

  @override
  String get capsulesCreationTitle => 'Новая капсула';

  @override
  String get capsulesCreationTitleHint => 'Название...';

  @override
  String capsulesDatesLeft(String date) {
    return 'Оставлена $date';
  }

  @override
  String capsulesDatesLeftOpened(String left, String opened) {
    return 'Оставлена $left · открыта $opened';
  }

  @override
  String get capsulesDefaultTitle => 'Капсула';

  @override
  String get capsulesDeleteCapsule => 'Удалить капсулу';

  @override
  String get capsulesDraftBadge => 'Не закончена';

  @override
  String get capsulesDraftContinue => 'Продолжить';

  @override
  String get capsulesDraftDiscard => 'Удалить незаконченную капсулу';

  @override
  String capsulesDraftOpens(String date) {
    return 'откроется $date';
  }

  @override
  String get capsulesDraftTitle => 'Незаконченная капсула';

  @override
  String get capsulesErrorHereUnavailable =>
      'Открытие только здесь пока недоступно. Выберите «Где угодно» и попробуйте снова.';

  @override
  String get capsulesErrorNoLocation => 'Не удалось определить вашу геопозицию';

  @override
  String get capsulesErrorSaveFailed => 'Не удалось сохранить капсулу';

  @override
  String get capsulesErrorSavedNotSent =>
      'Капсула сохранена, но не отправлена. Нажмите кнопку ещё раз, чтобы повторить.';

  @override
  String capsulesForFriendTitle(String name) {
    return 'Капсула для: $name';
  }

  @override
  String capsulesFrameRemove(int number) {
    return 'Убрать кадр $number';
  }

  @override
  String get capsulesFramesHint => 'удерживайте и тяните';

  @override
  String get capsulesFramesTitle => 'Кадры';

  @override
  String get capsulesHideReplies => 'Скрыть';

  @override
  String get capsulesHowAnytimeHint => 'Откройте, когда захотите';

  @override
  String get capsulesHowAnywhere => 'Где угодно';

  @override
  String get capsulesHowAnywhereHint =>
      'Где бы вы ни были, когда она откроется';

  @override
  String get capsulesHowHere => 'Только когда вернусь сюда';

  @override
  String get capsulesHowHereHint => 'В пределах 150 м от этого места';

  @override
  String get capsulesHowPick => 'Выбрать дату';

  @override
  String get capsulesHowPickHint => 'Выберите день в календаре';

  @override
  String get capsulesHowSummaryAnytime =>
      'Открывается в любое время. Остаётся на карте там, где вы её оставили.';

  @override
  String get capsulesHowSummaryAnytimeHere =>
      'Открывается в любой момент, но только в пределах 150 м от этого места.';

  @override
  String capsulesHowSummaryDate(String date) {
    return 'Откроется $date. Остаётся на карте там, где вы её оставили.';
  }

  @override
  String capsulesHowSummaryDateHere(String date) {
    return 'Откроется $date, только в пределах 150 м от этого места.';
  }

  @override
  String get capsulesHowTitle => 'Как откроется?';

  @override
  String get capsulesHowWhen => 'Когда';

  @override
  String get capsulesHowWhere => 'Где';

  @override
  String get capsulesLeaveCoAuthors => 'Убрать меня из соавторов';

  @override
  String get capsulesLeftCoAuthors => 'Вы больше не соавтор';

  @override
  String get capsulesLinkNotShared => 'Эта капсула вам не открыта';

  @override
  String capsulesLoopBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Луп · $count кадра',
      many: 'Луп · $count кадров',
      few: 'Луп · $count кадра',
      one: 'Луп · $count кадр',
    );
    return '$_temp0';
  }

  @override
  String get capsulesLoopMark => 'Луп';

  @override
  String get capsulesMore => 'Ещё';

  @override
  String get capsulesOpenInMonth => 'Через месяц';

  @override
  String get capsulesOpenInYear => 'Через год';

  @override
  String get capsulesPinBack => 'Вернуться ко мне';

  @override
  String get capsulesPinHint =>
      'Двигайте карту, чтобы поставить капсулу точно, в пределах 1 км.';

  @override
  String get capsulesPinTitle => 'Передвинуть метку';

  @override
  String get capsulesPinTooFar => 'Капсула остаётся в пределах 1 км от вас.';

  @override
  String get capsulesPinUse => 'Поставить здесь';

  @override
  String get capsulesQueued =>
      'Сохранено на телефоне. Загрузится, когда появится интернет.';

  @override
  String get capsulesQuickReply => 'Ответить автору';

  @override
  String get capsulesQuickReplyAttached => 'прикреплена к сообщению';

  @override
  String capsulesQuickReplyHint(String name) {
    return 'Напишите $name…';
  }

  @override
  String capsulesQuickReplySent(String name) {
    return 'Отправлено: $name';
  }

  @override
  String capsulesReactWith(String emoji) {
    return 'Реакция $emoji';
  }

  @override
  String get capsulesReactionFailed => 'Не удалось сохранить реакцию';

  @override
  String get capsulesReply => 'Ответить';

  @override
  String capsulesReplyTo(String name) {
    return 'Ответить: $name';
  }

  @override
  String capsulesReplyingTo(String name) {
    return 'Ответ для: $name';
  }

  @override
  String get capsulesReport => 'Пожаловаться';

  @override
  String get capsulesReportAbuse => 'Оскорбления или ненависть';

  @override
  String get capsulesReportCapsule => 'Пожаловаться на капсулу';

  @override
  String get capsulesReportHint =>
      'Команда Later посмотрит. Автор не узнает, кто пожаловался.';

  @override
  String get capsulesReportNudity => 'Обнажённость';

  @override
  String get capsulesReportOther => 'Другое';

  @override
  String get capsulesReportPrivacy => 'Личная информация';

  @override
  String get capsulesReportSent =>
      'Спасибо, что сообщили. Команда Later посмотрит.';

  @override
  String get capsulesReportSpam => 'Спам';

  @override
  String get capsulesReportTitle => 'Что не так?';

  @override
  String get capsulesReportViolence => 'Насилие';

  @override
  String capsulesSeeReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Показать $count ответа',
      many: 'Показать $count ответов',
      few: 'Показать $count ответа',
      one: 'Показать $count ответ',
    );
    return '$_temp0';
  }

  @override
  String get capsulesShare => 'Поделиться';

  @override
  String capsulesShareMessage(String title, String link) {
    return 'Капсула времени в Later: $title\n$link';
  }

  @override
  String get capsulesShowOnMap => 'Показать на карте';

  @override
  String get capsulesSpeedFast => 'Быстро';

  @override
  String get capsulesSpeedNormal => 'Обычно';

  @override
  String get capsulesSpeedSlow => 'Медленно';

  @override
  String get capsulesTo => 'Кому';

  @override
  String get capsulesUnsealAlmost => 'Почти…';

  @override
  String get capsulesUnsealInside => 'Внутри что-то есть';

  @override
  String get capsulesUnsealKeep => 'Крутите дальше…';

  @override
  String capsulesUnsealOpen(String date) {
    return 'ОТКРЫТЬ $date';
  }

  @override
  String get capsulesUnsealPlate => 'КАПСУЛА ВРЕМЕНИ';

  @override
  String capsulesUnsealSealed(String date) {
    return 'ЗАПЕЧАТАНА $date';
  }

  @override
  String get capsulesUnsealTouch => 'Коснитесь крышки';

  @override
  String get capsulesUnsealTurn => 'Открутите, чтобы открыть';

  @override
  String get capsulesUnsealTurnHint =>
      'Рисуйте круги на крышке против часовой стрелки';

  @override
  String get capsulesUnsealUnroll => 'Разверните';

  @override
  String get capsulesUnsealUnrollHint => 'Потяните свиток вниз';

  @override
  String get capsulesWhoEveryone => 'Все';

  @override
  String get capsulesWhoFriends => 'Друзья';

  @override
  String get capsulesWhoOnlyMe => 'Только я';

  @override
  String capsulesWith(String names) {
    return 'Вместе с: $names';
  }

  @override
  String capsulesWrapFrom(String name) {
    return 'От $name';
  }

  @override
  String get capsulesWrapFromYou => 'От вас';

  @override
  String get capsulesWrapOpen => 'Открыть капсулу';

  @override
  String capsulesWrapWaited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ждала $count дня',
      many: 'Ждала $count дней',
      few: 'Ждала $count дня',
      one: 'Ждала $count день',
    );
    return '$_temp0';
  }

  @override
  String get capsulesYou => 'Вы';

  @override
  String get commonBack => 'Назад';

  @override
  String get commonCancel => 'Отмена';

  @override
  String commonCharCounter(int count, int max) {
    return '$count / $max';
  }

  @override
  String get commonConfirm => 'Подтвердить';

  @override
  String get commonContinue => 'Продолжить';

  @override
  String get commonDelete => 'Удалить';

  @override
  String get commonErrorGeneric => 'Что-то пошло не так. Попробуйте ещё раз.';

  @override
  String get commonLoading => 'Загрузка...';

  @override
  String commonNewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count нового',
      many: '$count новых',
      few: '$count новых',
      one: '$count новое',
    );
    return '$_temp0';
  }

  @override
  String get commonNoConnection => 'Нет соединения. Попробуйте ещё раз.';

  @override
  String get commonRetry => 'Повторить';

  @override
  String get commonSave => 'Сохранить';

  @override
  String get commonSearchHint => 'Поиск...';

  @override
  String commonSizeBytes(String size) {
    return '$size Б';
  }

  @override
  String commonSizeGigabytes(String size) {
    return '$size ГБ';
  }

  @override
  String commonSizeKilobytes(String size) {
    return '$size КБ';
  }

  @override
  String commonSizeMegabytes(String size) {
    return '$size МБ';
  }

  @override
  String get commonSlowLoading =>
      'Всё ещё загружается. Похоже, соединение медленное.';

  @override
  String get commonTapToRetry => 'Нажмите, чтобы повторить';

  @override
  String get commonUndo => 'Отменить';

  @override
  String get commonUnknownUser => 'Неизвестный пользователь';

  @override
  String get commonUnknownUsername => 'неизвестно';

  @override
  String get commonUntitled => 'Без названия';

  @override
  String get commonUsernameRequired => 'Введите имя пользователя';

  @override
  String get commonUsernameRules =>
      'Используйте от 3 до 30 латинских букв, цифр, точек, дефисов или подчёркиваний';

  @override
  String get commonUsernameTaken => 'Это имя пользователя уже занято';

  @override
  String get editProfileAboutYou => 'О тебе';

  @override
  String get editProfileAdd => 'Добавить';

  @override
  String get editProfileChange => 'Изменить';

  @override
  String get editProfileCover => 'Обложка';

  @override
  String get editProfileHomeTown => 'Родной город';

  @override
  String get editProfileHomeTownFailed =>
      'Не удалось сохранить город. Попробуй ещё раз.';

  @override
  String get editProfileHomeTownHint => 'Варшава';

  @override
  String get editProfileHomeTownNote => 'Видно на открытке и в паспорте.';

  @override
  String get editProfileHomeTownUpdated => 'Родной город обновлён';

  @override
  String get editProfilePhoto => 'Твоё фото';

  @override
  String get editProfileStamp => 'Марка';

  @override
  String editProfileStampValue(String shape, String colour) {
    return '$shape · $colour';
  }

  @override
  String get editProfileTitle => 'Редактировать профиль';

  @override
  String get editProfileYourPostcard => 'Твоя открытка';

  @override
  String get failureNotFound => 'Этот объект больше не существует.';

  @override
  String get failurePermission => 'У вас нет прав на это действие.';

  @override
  String get followersEmptyHint =>
      'Здесь появятся те, кто подписан на ваши капсулы.';

  @override
  String get followersEmptyHintOther =>
      'Здесь появятся те, кто подписан на капсулы этого человека.';

  @override
  String get followersEmptyTitle => 'Подписчиков пока нет';

  @override
  String get followingEmptyHint =>
      'Здесь появятся люди, на которых вы подписаны.';

  @override
  String get followingEmptyHintOther =>
      'Здесь появятся люди, на которых подписан этот человек.';

  @override
  String get followingEmptyTitle => 'Подписок пока нет';

  @override
  String get friendsAccept => 'Принять';

  @override
  String get friendsAcceptRequestLabel => 'Принять заявку в друзья';

  @override
  String get friendsAdd => 'Добавить в друзья';

  @override
  String get friendsAddPlus => '+ Добавить';

  @override
  String get friendsAddTitle => 'Добавить друзей';

  @override
  String get friendsAskedToBeFriend => 'Хотят дружить';

  @override
  String get friendsBlock => 'Заблокировать';

  @override
  String friendsBlockConfirmBody(String name) {
    return '$name не увидит ваш профиль и капсулы и не сможет вам писать. Разблокировать можно в Настройках, в разделе «Заблокированные».';
  }

  @override
  String friendsBlockConfirmTitle(String name) {
    return 'Заблокировать $name?';
  }

  @override
  String friendsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count друга',
      many: '$count друзей',
      few: '$count друга',
      one: '$count друг',
    );
    return '$_temp0';
  }

  @override
  String get friendsDone => 'Готово';

  @override
  String get friendsEdit => 'Изменить';

  @override
  String get friendsEmpty => 'Вы пока не добавили друзей';

  @override
  String get friendsEmptyHint =>
      'Ищите по @имени или отсканируйте QR-код друга. Здесь появятся знакомые ваших друзей.';

  @override
  String get friendsErrorAcceptRequest => 'Не удалось принять заявку';

  @override
  String get friendsErrorBlock => 'Не удалось заблокировать пользователя';

  @override
  String get friendsErrorCancelRequest => 'Не удалось отменить заявку';

  @override
  String get friendsErrorFollow => 'Не удалось подписаться';

  @override
  String get friendsErrorLoadUsers => 'Не удалось загрузить пользователей';

  @override
  String get friendsErrorRejectRequest => 'Не удалось отклонить заявку';

  @override
  String get friendsErrorRemoveFriend => 'Не удалось удалить из друзей';

  @override
  String get friendsErrorSendRequest => 'Не удалось отправить заявку в друзья';

  @override
  String get friendsErrorUnblock => 'Не удалось разблокировать пользователя';

  @override
  String get friendsErrorUnfollow => 'Не удалось отписаться';

  @override
  String get friendsFindByUsernameHint =>
      'Найдите человека по @нику или отсканируйте QR-код друга. Здесь появятся знакомые ваших друзей.';

  @override
  String get friendsFollow => 'Подписаться';

  @override
  String friendsFollowRow(String name) {
    return 'Уведомления о капсулах: $name';
  }

  @override
  String get friendsFollowed =>
      'Вы подписались! Будем сообщать о новых капсулах';

  @override
  String get friendsFollowing => 'Вы подписаны';

  @override
  String get friendsFriendCapsulesEmpty => 'Здесь появятся капсулы друга';

  @override
  String get friendsFriendCapsulesTitle => 'Капсулы друга';

  @override
  String get friendsFromContacts => 'Из ваших контактов';

  @override
  String get friendsFromContactsDenied =>
      'Для этого Later нужен доступ к контактам';

  @override
  String get friendsFromContactsExplain =>
      'Later прочитает адреса почты в контактах на этом телефоне и отправит только их зашифрованные отпечатки. Вы увидите тех, кто разрешил себя находить; из контактов ничего не сохраняется. Раз в час.';

  @override
  String get friendsFromContactsFailed => 'Сейчас не удалось найти друзей';

  @override
  String get friendsFromContactsGo => 'Искать друзей';

  @override
  String get friendsFromContactsNone =>
      'Никого из ваших контактов пока нельзя найти в Later';

  @override
  String get friendsFromContactsTooSoon =>
      'Вы только что искали. Попробуйте через час.';

  @override
  String get friendsHideSuggestionLabel => 'Скрыть рекомендацию';

  @override
  String friendsMoreFor(String name) {
    return 'Ещё: $name';
  }

  @override
  String friendsMutualCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count общих друга',
      many: '$count общих друзей',
      few: '$count общих друга',
      one: '$count общий друг',
    );
    return '$_temp0';
  }

  @override
  String get friendsMyFriendsTitle => 'Мои друзья';

  @override
  String get friendsMyProfile => 'Мой профиль';

  @override
  String get friendsNoMatches => 'Среди друзей никого не нашлось';

  @override
  String get friendsNoRequestsHint =>
      'Когда кто-то захочет с вами дружить, заявка появится здесь';

  @override
  String get friendsNoSuggestions => 'Больше рекомендаций нет';

  @override
  String get friendsNotNow => 'Не сейчас';

  @override
  String get friendsOpenChat => 'Открыть чат';

  @override
  String get friendsPeopleYouMayKnow => 'Возможно, вы знакомы';

  @override
  String friendsPinSheetCount(int pinned, int max) {
    return 'Закреплено $pinned из $max';
  }

  @override
  String get friendsPinSheetSearch => 'Найти друга';

  @override
  String get friendsPinSheetTitle => 'Закрепить в профиле';

  @override
  String get friendsPinToProfile => 'Закрепить в профиле';

  @override
  String get friendsPinnedOnProfile => 'Закреплены в профиле';

  @override
  String get friendsQrHint => 'Наведите на код Later';

  @override
  String get friendsQrInvalid =>
      'Неверный QR-код. Отсканируйте QR-код профиля Later.';

  @override
  String get friendsQrTitle => 'Сканировать QR-код';

  @override
  String get friendsReject => 'Отклонить';

  @override
  String get friendsRemoveAction => 'Удалить';

  @override
  String friendsRemoveConfirmBody(String name) {
    return 'Вы сможете снова добавить $name позже.';
  }

  @override
  String friendsRemoveConfirmTitle(String name) {
    return 'Удалить $name из друзей?';
  }

  @override
  String get friendsRemoveFriend => 'Удалить из друзей';

  @override
  String get friendsReport => 'Пожаловаться';

  @override
  String get friendsRequestAccepted => 'Заявка в друзья принята!';

  @override
  String get friendsRequestAlreadyExists => 'Заявка в друзья уже отправлена';

  @override
  String get friendsRequestCancelled => 'Заявка в друзья отменена';

  @override
  String get friendsRequestRejected => 'Заявка в друзья отклонена';

  @override
  String get friendsRequestSent => 'Заявка в друзья отправлена!';

  @override
  String get friendsRequested => 'Заявка отправлена';

  @override
  String get friendsRequestsEmptySubtitle =>
      'Когда кто-то захочет добавить вас в друзья, заявка появится здесь';

  @override
  String get friendsRequestsEmptyTitle => 'Заявок пока нет';

  @override
  String friendsRequestsReceivedTabCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Полученные ($count)',
      zero: 'Полученные',
    );
    return '$_temp0';
  }

  @override
  String friendsRequestsSentTabCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Отправленные ($count)',
      zero: 'Отправленные',
    );
    return '$_temp0';
  }

  @override
  String friendsRequestsTab(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Заявки ($count)',
      zero: 'Заявки',
    );
    return '$_temp0';
  }

  @override
  String get friendsRequestsTitle => 'Заявки в друзья';

  @override
  String get friendsScanTile => 'Сканировать код друга';

  @override
  String get friendsSearchHint => 'Поиск среди друзей';

  @override
  String get friendsSearchPeopleHint => 'Имя или @ник';

  @override
  String get friendsSearchResults => 'Найдены';

  @override
  String get friendsSendCapsule => 'Отправить капсулу';

  @override
  String get friendsSendRequestLabel => 'Отправить заявку в друзья';

  @override
  String get friendsSentByYou => 'Отправленные вами';

  @override
  String get friendsSentEmptySubtitle =>
      'Здесь появятся заявки в друзья,\nкоторые вы отправите';

  @override
  String get friendsSentEmptyTitle => 'Нет отправленных заявок';

  @override
  String get friendsShareCardTile => 'Поделиться карточкой Later';

  @override
  String get friendsShareProfile => 'Поделиться профилем';

  @override
  String friendsShareTheirCard(String name) {
    return 'Поделиться карточкой: $name';
  }

  @override
  String get friendsSuggestedTab => 'Рекомендации';

  @override
  String get friendsSuggestionRemoved => 'Рекомендация убрана из списка!';

  @override
  String get friendsThisIsYou => 'Это ваш аккаунт';

  @override
  String get friendsUnfollowed => 'Вы отписались';

  @override
  String get friendsViewProfile => 'Открыть профиль';

  @override
  String get historyAddToFavorites => 'Добавить в избранное';

  @override
  String historyAgainHint(String distance) {
    return 'До места $distance. Дойдите туда: камера откроется со старым фото поверх кадра, чтобы новое совпало с ним.';
  }

  @override
  String get historyAgainHintHere =>
      'Вы на месте. Камера откроется со старым фото поверх кадра, чтобы новое совпало с ним.';

  @override
  String historyAgainSubtitle(String place) {
    return '$place · одно место, год за годом';
  }

  @override
  String get historyAllCapsulesHere => 'Все капсулы отсюда';

  @override
  String get historyByTime => 'По времени';

  @override
  String historyCapsulesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count капсулы',
      many: '$count капсул',
      few: '$count капсулы',
      one: '$count капсула',
    );
    return '$_temp0';
  }

  @override
  String get historyChipAll => 'Все';

  @override
  String historyChipCount(String label, int count) {
    return '$label $count';
  }

  @override
  String get historyChipFavourites => 'Избранное';

  @override
  String get historyChipNearMe => 'Рядом';

  @override
  String get historyChipOpened => 'Открытые';

  @override
  String get historyChooseSeveral => 'Выбрать несколько';

  @override
  String get historyClear => 'Сбросить';

  @override
  String get historyColorBlue => 'Синий';

  @override
  String get historyColorGreen => 'Зелёный';

  @override
  String get historyColorOrange => 'Оранжевый';

  @override
  String get historyColorPurple => 'Фиолетовый';

  @override
  String get historyColorRed => 'Красный';

  @override
  String get historyColorYellow => 'Жёлтый';

  @override
  String get historyCreateFirst => 'Создать капсулу';

  @override
  String historyDayRange(String from, String to) {
    return '$from–$to';
  }

  @override
  String historyDeleteConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалить $count капсулы?',
      many: 'Удалить $count капсул?',
      few: 'Удалить $count капсулы?',
      one: 'Удалить $count капсулу?',
    );
    return '$_temp0';
  }

  @override
  String historyDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count капсулы удалено',
      many: '$count капсул удалено',
      few: '$count капсулы удалены',
      one: '$count капсула удалена',
    );
    return '$_temp0';
  }

  @override
  String historyDistanceKm(String km) {
    return '$km км';
  }

  @override
  String historyDistanceMetres(int metres) {
    return '$metres м';
  }

  @override
  String get historyEmpty => 'Пока нет капсул';

  @override
  String get historyEmptySubtitle =>
      'Сделайте фото, оставьте его в месте и выберите, когда оно откроется.';

  @override
  String get historyErrorDelete => 'Не удалось удалить капсулы';

  @override
  String get historyErrorFavorites => 'Не удалось обновить избранное';

  @override
  String get historyFartherAway => 'Дальше';

  @override
  String historyFavoriteAdded(String title) {
    return 'Капсула «$title» добавлена в избранное';
  }

  @override
  String historyFavoriteRemoved(String title) {
    return 'Капсула «$title» убрана из избранного';
  }

  @override
  String get historyFavouritesOnly => 'Только избранные';

  @override
  String get historyFilterAny => 'Любые';

  @override
  String get historyFilterButton => 'Сортировка и фильтры';

  @override
  String get historyFilterBy => 'Фильтр';

  @override
  String get historyFilterFavorite => 'Избранные';

  @override
  String get historyFilterMade => 'Сделана';

  @override
  String get historyFilterOpens => 'Открывается';

  @override
  String get historyFilterPinColour => 'Цвет метки';

  @override
  String get historyFilterState => 'Состояние';

  @override
  String get historyFilterWho => 'Кто видит';

  @override
  String historyFirstOneIn(String month) {
    return 'первая была в месяце: $month';
  }

  @override
  String get historyGetLater => 'Скачать Later';

  @override
  String historyInTowns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'в $count городах',
      many: 'в $count городах',
      few: 'в $count городах',
      one: 'в $count городе',
    );
    return '$_temp0';
  }

  @override
  String historyLastOne(String date) {
    return 'Последняя: $date';
  }

  @override
  String get historyLeaveCapsule => 'Покинуть капсулу';

  @override
  String get historyLeaveHere => 'Оставьте капсулу';

  @override
  String get historyLeaveToday => 'Оставить сегодня';

  @override
  String get historyLeftToday => 'Оставлена сегодня';

  @override
  String get historyLoadError => 'Не удалось загрузить ваши капсулы';

  @override
  String get historyLocationOff => 'Геолокация выключена';

  @override
  String get historyLocationOffHint => 'Включите её, чтобы увидеть, что рядом';

  @override
  String get historyMadeAlone => 'Только мной';

  @override
  String get historyMadeWithFriends => 'С друзьями';

  @override
  String historyMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Найдено $count капсулы',
      many: 'Найдено $count капсул',
      few: 'Найдено $count капсулы',
      one: 'Найдена $count капсула',
    );
    return '$_temp0';
  }

  @override
  String historyMatchesFor(int count, String query) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count капсулы по «$query»',
      many: '$count капсул по «$query»',
      few: '$count капсулы по «$query»',
      one: '$count капсула по «$query»',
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
      other: '$count месяца',
      many: '$count месяцев',
      few: '$count месяца',
      one: '$count месяц',
    );
    return '$_temp0';
  }

  @override
  String get historyMostFirst => 'Сначала где больше капсул';

  @override
  String historyNearFromYou(String distance) {
    return '$distance от вас';
  }

  @override
  String get historyNearestFirst => 'сначала ближние';

  @override
  String historyNextToOpen(String date) {
    return 'Следующая · $date';
  }

  @override
  String historyNoCapsulesIn(String months) {
    return 'Без капсул: $months';
  }

  @override
  String get historyNoMatches => 'По вашему запросу капсул нет';

  @override
  String get historyNoMatchesSubtitle =>
      'Попробуйте другое слово или сбросьте фильтры.';

  @override
  String get historyNothingNear => 'Здесь ничего нет';

  @override
  String get historyNothingToday => 'Сегодня пока ничего';

  @override
  String get historyOldPhoto => 'Старое фото';

  @override
  String get historyOnThisDay => 'В этот день';

  @override
  String historyOnThisDayWhere(String ago, String town) {
    return '$ago, $town';
  }

  @override
  String get historyOpenCamera => 'Открыть камеру';

  @override
  String historyOpenYear(String year) {
    return 'Открыть $year';
  }

  @override
  String get historyOpenedToday => 'Открыта сегодня';

  @override
  String get historyOpensAtOnce => 'Сразу';

  @override
  String get historyOpensAtPlace => 'На месте';

  @override
  String get historyOpensBoth => 'И то и то';

  @override
  String get historyOpensOnDay => 'В день';

  @override
  String historyOtherMonths(String year) {
    return 'Другие месяцы $year года';
  }

  @override
  String historyOtherPlaces(int count) {
    return 'Другие места $count';
  }

  @override
  String get historyOtherTowns => 'Другие города';

  @override
  String get historyOtherYears => 'Другие годы';

  @override
  String get historyPhotosLeftAtPlaces => 'фото, оставленные в местах';

  @override
  String get historyPickMonth => 'Выберите месяц';

  @override
  String historyPlacesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count места',
      many: '$count мест',
      few: '$count места',
      one: '$count место',
    );
    return '$_temp0';
  }

  @override
  String get historyPlacesTitle => 'Мои места';

  @override
  String get historyPrivacyFriends => 'Для друзей';

  @override
  String get historyPrivacyPrivate => 'Личная';

  @override
  String get historyPrivacyPublic => 'Публичная';

  @override
  String historyRemoveFilter(String filter) {
    return 'Убрать: $filter';
  }

  @override
  String get historyRemoveFromFavorites => 'Убрать из избранного';

  @override
  String get historyReset => 'Сбросить';

  @override
  String historyRowLeft(String date) {
    return 'оставлена $date';
  }

  @override
  String historyRowOpened(String date) {
    return 'открыта $date';
  }

  @override
  String historyRowToday(String time) {
    return 'сегодня, $time';
  }

  @override
  String historyRowWith(String names) {
    return 'вместе с: $names';
  }

  @override
  String get historySearchHint => 'Найти капсулы...';

  @override
  String historySeeAllWaiting(int count) {
    return 'Все ожидающие: $count';
  }

  @override
  String get historySeeWaiting => 'Все ожидающие';

  @override
  String historySeeWholeYear(String year) {
    return 'Посмотреть весь $year год';
  }

  @override
  String historySelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выбрано: $count',
      many: 'Выбрано: $count',
      few: 'Выбрано: $count',
      one: 'Выбрано: $count',
    );
    return '$_temp0';
  }

  @override
  String get historyShareIt => 'Поделиться';

  @override
  String historyShareYear(String year) {
    return 'Поделиться: $year в квадратах';
  }

  @override
  String historyShowAllFrom(int count, String month) {
    return 'Показать все $count за $month';
  }

  @override
  String historyShowAllIn(int count, String town) {
    return 'Показать все $count · $town';
  }

  @override
  String historyShowAllTowns(int count) {
    return 'Показать все города: $count';
  }

  @override
  String historyShowCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Показать $count капсулы',
      many: 'Показать $count капсул',
      few: 'Показать $count капсулы',
      one: 'Показать $count капсулу',
    );
    return '$_temp0';
  }

  @override
  String get historyShowTheWay => 'На карте';

  @override
  String get historySortBy => 'Порядок';

  @override
  String get historySortClosest => 'Сначала ближние';

  @override
  String get historySortFarthest => 'Сначала дальние';

  @override
  String get historySortNewest => 'Сначала новые';

  @override
  String get historySortOldest => 'Сначала старые';

  @override
  String get historySortShortFarthest => 'Дальние';

  @override
  String get historySortShortNearest => 'Ближние';

  @override
  String get historySortShortNewest => 'Новые';

  @override
  String get historySortShortOldest => 'Старые';

  @override
  String get historySortTitle => 'Порядок и фильтры';

  @override
  String get historyStateOpen => 'Открыта';

  @override
  String historyStateOpensInOn(String time, String date) {
    return 'Через $time · $date';
  }

  @override
  String historyStillWaiting(int count) {
    return '$count ещё ждут';
  }

  @override
  String historyStoodHere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Здесь $count года назад',
      many: 'Здесь $count лет назад',
      few: 'Здесь $count года назад',
      one: 'Здесь $count год назад',
    );
    return '$_temp0';
  }

  @override
  String historyStreakEnds(int hours) {
    return 'Закончится через $hours ч';
  }

  @override
  String get historyStreakKeep => 'Сохраните серию';

  @override
  String historyStreakSafe(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Серия идёт · $count дня',
      many: 'Серия идёт · $count дней',
      few: 'Серия идёт · $count дня',
      one: 'Серия идёт · 1 день',
    );
    return '$_temp0';
  }

  @override
  String get historyTakeAgain => 'Снять снова';

  @override
  String get historyTakeYearPhoto => 'Фото этого года';

  @override
  String get historyTapMonth => 'Нажмите на месяц, чтобы открыть';

  @override
  String get historyTitle => 'Мои капсулы';

  @override
  String get historyTodayLabel => 'Сегодня';

  @override
  String get historyTodayOnMap => 'Открыть на карте';

  @override
  String get historyTodayOpenIt => 'Открыть';

  @override
  String historyTodayOpens(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ждала $count дня',
      many: 'Ждала $count дней',
      few: 'Ждала $count дня',
      one: 'Ждала $count день',
      zero: 'Открывается сегодня',
    );
    return '$_temp0';
  }

  @override
  String historyTodayYours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ждала $count дня',
      many: 'Ждала $count дней',
      few: 'Ждала $count дня',
      one: 'Ждала $count день',
      zero: 'Можно открыть',
    );
    return '$_temp0';
  }

  @override
  String historyTownsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count города',
      many: '$count городов',
      few: '$count города',
      one: '$count город',
    );
    return '$_temp0';
  }

  @override
  String get historyTurnOn => 'Включить';

  @override
  String get historyUploadingLabel => 'Ещё не отправлены';

  @override
  String get historyVisibilityFriends => 'Для друзей';

  @override
  String get historyVisibilityPrivate => 'Личная';

  @override
  String get historyVisibilityPublic => 'Публичная';

  @override
  String historyWaitingCount(int count) {
    return '$count ждут';
  }

  @override
  String historyWaitingLabel(int count) {
    return 'Ждут · $count';
  }

  @override
  String get historyWaitingLater => 'Позже';

  @override
  String get historyWaitingThisMonth => 'В этом месяце';

  @override
  String get historyWaitingThisWeek => 'На этой неделе';

  @override
  String get historyWaitingTitle => 'Ждут';

  @override
  String get historyWaitingUpload => 'Ждёт интернета';

  @override
  String get historyWaitingWhenThere => 'Когда вы будете на месте';

  @override
  String get historyWaitingWifi => 'Ждёт Wi-Fi';

  @override
  String historyWholeYear(String year) {
    return 'Весь $year год';
  }

  @override
  String historyWholeYearHint(String count) {
    return 'Все капсулы года на одной странице · $count';
  }

  @override
  String historyYearInSquares(String year) {
    return '$year в квадратах';
  }

  @override
  String historyYearShareText(String year) {
    return 'Мой $year в Later';
  }

  @override
  String get historyYearToKeep => 'Ваш год: сохранить или поделиться';

  @override
  String historyYearsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count года назад',
      many: '$count лет назад',
      few: '$count года назад',
      one: '$count год назад',
    );
    return '$_temp0';
  }

  @override
  String historyYearsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count года',
      many: '$count лет',
      few: '$count года',
      one: '$count год',
    );
    return '$_temp0';
  }

  @override
  String get historyYouAreHere => 'Вы здесь';

  @override
  String get laterCardBack =>
      'Обратная сторона карточки: твои слова, марка и код';

  @override
  String get laterCardPost => 'LATER POST';

  @override
  String get laterCardScanFriend => 'Отсканировать код друга';

  @override
  String get laterCardScanMe => 'Отсканируй, чтобы добавить меня в Later';

  @override
  String laterCardSide(int number) {
    return 'Сторона $number из 2';
  }

  @override
  String get laterCardTitle => 'Твоя карточка Later';

  @override
  String get laterCardTurn => 'Нажми на карточку, чтобы перевернуть';

  @override
  String get laterCardTurnBack => 'Нажми, чтобы перевернуть обратно';

  @override
  String mapCapsuleAwayKm(String km) {
    return 'В $km км';
  }

  @override
  String mapCapsuleAwayMetres(int metres) {
    return 'В $metres м';
  }

  @override
  String get mapCapsuleBeThere => 'Откроется на месте';

  @override
  String get mapCapsuleGoThere => 'Маршрут';

  @override
  String mapCapsuleLeftBy(String name, String date) {
    return 'От $name · $date';
  }

  @override
  String mapCapsuleLeftOn(String date) {
    return 'Оставлена $date';
  }

  @override
  String get mapCapsuleLocked => 'Закрыта';

  @override
  String get mapCapsuleOpen => 'Открыть';

  @override
  String get mapCapsuleOpenAnytime => 'В любое время';

  @override
  String get mapCapsuleOpenedOnLabel => 'Открыта';

  @override
  String get mapCapsuleOpenedToday => 'Открыта сегодня';

  @override
  String get mapCapsuleOpenedYesterday => 'Открыта вчера';

  @override
  String mapCapsuleOpensIn(String time) {
    return 'Через $time';
  }

  @override
  String mapCapsuleOpensOn(String date) {
    return 'Откроется $date';
  }

  @override
  String mapCapsuleOpensOnHere(String date) {
    return 'Откроется $date, здесь';
  }

  @override
  String get mapCapsuleUnavailable => 'Эта капсула больше недоступна';

  @override
  String get mapCapsuleUnlockFailed => 'Не удалось открыть. Попробуйте снова.';

  @override
  String get mapCapsuleUnlockNoLocation =>
      'Чтобы открыть её здесь, нужна ваша геолокация.';

  @override
  String get mapCapsuleUnlockNotYet => 'Её пока нельзя открыть.';

  @override
  String mapCapsuleUnlockTooFar(int metres) {
    return 'Вы в $metres м. Подойдите ближе 150 м, чтобы открыть.';
  }

  @override
  String get mapCapsuleWhereUnknown =>
      'Включите геолокацию, чтобы увидеть расстояние';

  @override
  String get mapCapsuleYouAreHere => 'Вы на месте';

  @override
  String get mapCapsuleYoursToOpen => 'Ждёт вас';

  @override
  String get mapCompass => 'Повернуть карту на север';

  @override
  String get mapCreditsButton => 'Данные карты и авторы';

  @override
  String get mapCreditsDescription =>
      'Карта построена на этих данных. Нажмите на источник, чтобы открыть его.';

  @override
  String get mapCreditsImprove => 'Улучшить карту';

  @override
  String get mapCreditsRenderer => 'Карта отрисована с помощью MapLibre';

  @override
  String get mapCreditsTitle => 'Данные карты';

  @override
  String mapDurationDays(int count) {
    return '$countд';
  }

  @override
  String mapDurationHours(int count) {
    return '$countч';
  }

  @override
  String mapDurationMinutes(int count) {
    return '$countмин';
  }

  @override
  String mapDurationSeconds(int count) {
    return '$countс';
  }

  @override
  String get mapFilter => 'Фильтр карты';

  @override
  String mapFilterActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Фильтр карты, включено $count',
      many: 'Фильтр карты, включено $count',
      few: 'Фильтр карты, включено $count',
      one: 'Фильтр карты, включён $count',
    );
    return '$_temp0';
  }

  @override
  String get mapFilterColors => 'Цвет метки';

  @override
  String get mapFilterFriends => 'Друзей';

  @override
  String get mapFilterLocked => 'Откроются позже';

  @override
  String get mapFilterMine => 'Мои';

  @override
  String get mapFilterOpen => 'Открытые';

  @override
  String get mapFilterOthers => 'Остальных';

  @override
  String get mapFilterReset => 'Показать всё';

  @override
  String get mapFilterState => 'Открыты ли';

  @override
  String get mapFilterTitle => 'На карте';

  @override
  String get mapFilterWhose => 'Чьи';

  @override
  String get mapFirstCapsuleBody =>
      'Сделайте фото здесь и выберите, когда оно откроется.';

  @override
  String get mapFirstCapsuleTitle => 'Оставьте первую капсулу';

  @override
  String get mapLocationDenied =>
      'Разрешите доступ к геопозиции, чтобы видеть капсулы рядом с вами';

  @override
  String get mapLocationServiceOff =>
      'Включите геолокацию, чтобы видеть капсулы рядом с вами';

  @override
  String get mapLocationUnknown => 'Не удалось определить вашу геопозицию';

  @override
  String get mapMyLocation => 'Моё местоположение';

  @override
  String get mapZoomIn => 'Приблизить';

  @override
  String get mapZoomOut => 'Отдалить';

  @override
  String get messagesBlockedByYou => 'Вы заблокировали этого пользователя';

  @override
  String get messagesCantSend => 'Вы не можете писать этому пользователю';

  @override
  String get messagesCapsuleLabel => 'Капсула';

  @override
  String get messagesCapsuleUnavailable => 'Эта капсула больше недоступна';

  @override
  String get messagesChatFallbackTitle => 'Чат';

  @override
  String get messagesChatOptions => 'Меню чата';

  @override
  String get messagesChatsLoadError => 'Не удалось загрузить чаты';

  @override
  String get messagesCheckConnection =>
      'Проверьте подключение и попробуйте ещё раз';

  @override
  String get messagesChoosePhoto => 'Выбрать из галереи';

  @override
  String get messagesClearConfirm => 'Очистить';

  @override
  String get messagesClearConfirmTitle =>
      'Вы уверены, что хотите очистить историю чата?';

  @override
  String get messagesClearFailed => 'Не удалось очистить историю';

  @override
  String get messagesCopied => 'Скопировано';

  @override
  String get messagesCopy => 'Копировать';

  @override
  String get messagesDeleteConfirmTitle => 'Удалить это сообщение у вас обоих?';

  @override
  String get messagesDeleteFailed => 'Не удалось удалить сообщение';

  @override
  String get messagesDeleteForEveryone => 'Удалить у всех';

  @override
  String get messagesDeleteForMe => 'Удалить у меня';

  @override
  String messagesEmptySubtitle(String name) {
    return '$name ждёт вашего привета!';
  }

  @override
  String get messagesEmptyTitle => 'Пока нет сообщений';

  @override
  String get messagesFindChatsHint => 'Поиск чатов';

  @override
  String messagesFindPeople(String query) {
    return 'Найти людей: «$query»';
  }

  @override
  String get messagesForward => 'Переслать';

  @override
  String get messagesForwardTo => 'Переслать';

  @override
  String get messagesForwarded => 'Пересланное';

  @override
  String messagesForwardedTo(String name) {
    return 'Переслано: $name';
  }

  @override
  String get messagesGroupAddPeople => 'Добавить людей';

  @override
  String get messagesGroupCreate => 'Создать';

  @override
  String get messagesGroupFailed =>
      'С группой что-то пошло не так. Попробуйте ещё раз.';

  @override
  String get messagesGroupHello => 'Поздоровайтесь со всеми';

  @override
  String get messagesGroupInvited =>
      'Приглашения отправлены. Друзья появятся через мгновение.';

  @override
  String get messagesGroupLeave => 'Выйти из группы';

  @override
  String messagesGroupLeaveConfirm(String name) {
    return 'Выйти из «$name»? Её сообщения больше не будут здесь видны.';
  }

  @override
  String get messagesGroupLeft => 'Вы больше не в этой группе';

  @override
  String messagesGroupMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count участника',
      many: '$count участников',
      few: '$count участника',
      one: '$count участник',
    );
    return '$_temp0';
  }

  @override
  String get messagesGroupMembersTitle => 'Участники';

  @override
  String get messagesGroupName => 'Название группы';

  @override
  String get messagesGroupNameTooLong =>
      'В названии группы не больше 60 символов';

  @override
  String get messagesGroupNeedsName => 'Дайте группе название';

  @override
  String get messagesGroupNeedsPeople => 'Выберите хотя бы одного друга';

  @override
  String get messagesGroupRename => 'Переименовать группу';

  @override
  String get messagesGroupSave => 'Сохранить';

  @override
  String get messagesGroupTooMany => 'В группе не больше 20 человек';

  @override
  String get messagesGroupWho => 'Кто в группе?';

  @override
  String get messagesInputHint => 'Напишите сообщение...';

  @override
  String get messagesLoadError => 'Не удалось загрузить сообщения';

  @override
  String get messagesMenuBlock => 'Заблокировать';

  @override
  String get messagesMenuClearHistory => 'Очистить историю';

  @override
  String get messagesMenuMute => 'Отключить уведомления';

  @override
  String get messagesMenuSearch => 'Поиск';

  @override
  String get messagesMenuUnblock => 'Разблокировать';

  @override
  String get messagesMenuUnmute => 'Включить уведомления';

  @override
  String get messagesMicPermission =>
      'Разрешите доступ к микрофону, чтобы отправлять голосовые';

  @override
  String get messagesMutedToast => 'Уведомления чата отключены';

  @override
  String get messagesNewChatFindFriends => 'Найти друзей';

  @override
  String get messagesNewChatNoFriends => 'Пока нет друзей';

  @override
  String get messagesNewChatNoFriendsSubtitle =>
      'Добавьте друзей, чтобы начать общаться!';

  @override
  String get messagesNewChatNoMatch => 'Друзья не найдены';

  @override
  String get messagesNewChatSearchHint => 'Поиск друзей';

  @override
  String get messagesNewChatTitle => 'Новый чат';

  @override
  String get messagesNewGroup => 'Новая группа';

  @override
  String get messagesNoChatsFound => 'Чаты не найдены';

  @override
  String get messagesNoChatsSubtitle =>
      'Нажмите кнопку нового сообщения и начните общаться с друзьями!';

  @override
  String get messagesNoChatsTitle => 'Пока нет переписок';

  @override
  String get messagesNoMatchTitle => 'Сообщения не найдены';

  @override
  String messagesNothingMatches(String query) {
    return 'По запросу «$query» ничего не найдено';
  }

  @override
  String get messagesNotificationsMuted => 'Уведомления отключены';

  @override
  String messagesOpenCapsule(String title) {
    return 'Открыть капсулу «$title»';
  }

  @override
  String messagesOpenGroup(String name) {
    return 'Открыть группу $name';
  }

  @override
  String get messagesOpenPhoto => 'Открыть фото';

  @override
  String get messagesPauseVoice => 'Пауза';

  @override
  String get messagesPhoto => 'Фото';

  @override
  String get messagesPhotoCaption => 'Добавьте подпись…';

  @override
  String get messagesPhotoUnreadable => 'Эту картинку нельзя отправить';

  @override
  String get messagesPin => 'Закрепить';

  @override
  String messagesPinLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Можно закрепить до $count чата',
      many: 'Можно закрепить до $count чатов',
      few: 'Можно закрепить до $count чатов',
      one: 'Можно закрепить $count чат',
    );
    return '$_temp0';
  }

  @override
  String get messagesPinned => 'Закреплён';

  @override
  String get messagesPlayVoice => 'Воспроизвести голосовое';

  @override
  String get messagesQuoteGone => 'Этого сообщения больше нет в чате';

  @override
  String get messagesReactFailed => 'Не удалось сохранить реакцию';

  @override
  String get messagesReceiptFailed =>
      'Не отправлено · Нажмите, чтобы повторить';

  @override
  String get messagesReceiptRead => 'Прочитано';

  @override
  String get messagesReceiptSending => 'Отправка…';

  @override
  String get messagesReceiptSent => 'Отправлено';

  @override
  String get messagesRecordVoice => 'Записать голосовое';

  @override
  String get messagesReport => 'Пожаловаться';

  @override
  String get messagesReportFailed =>
      'Жалобу не удалось отправить. Попробуйте ещё раз.';

  @override
  String get messagesScrollToLatest => 'К последнему сообщению';

  @override
  String get messagesSearchHint => 'Поиск сообщений';

  @override
  String get messagesSend => 'Отправить';

  @override
  String get messagesSendCapsule => 'Отправить капсулу';

  @override
  String get messagesSendFailed => 'Не удалось отправить сообщение';

  @override
  String get messagesSendPhoto => 'Отправить фото';

  @override
  String get messagesSignedOut => 'Вы вышли из аккаунта';

  @override
  String messagesStartChatWith(String name) {
    return 'Начать чат: $name';
  }

  @override
  String get messagesStickers => 'Стикеры';

  @override
  String get messagesStickersFaces => 'Лица';

  @override
  String get messagesStickersHands => 'Жесты';

  @override
  String get messagesStickersHearts => 'Сердца и праздники';

  @override
  String get messagesStickersNature => 'Природа';

  @override
  String get messagesStickersPlaces => 'Места и вещи';

  @override
  String get messagesStickersRecent => 'Недавние';

  @override
  String get messagesTakePhoto => 'Сделать фото';

  @override
  String get messagesTitle => 'Мои Laters';

  @override
  String get messagesToday => 'Сегодня';

  @override
  String get messagesTooLong => 'Сообщение слишком длинное';

  @override
  String get messagesTyping => 'печатает';

  @override
  String messagesTypingMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Печатают $count человека',
      many: 'Печатают $count человек',
      few: 'Печатают $count человека',
      one: 'Печатает $count человек',
    );
    return '$_temp0';
  }

  @override
  String messagesTypingName(String name) {
    return '$name печатает';
  }

  @override
  String get messagesUnmutedToast => 'Уведомления чата включены';

  @override
  String get messagesUnpin => 'Открепить';

  @override
  String get messagesUnreadDivider => 'Непрочитанные сообщения';

  @override
  String get messagesViewProfile => 'Открыть профиль';

  @override
  String get messagesVoice => 'Голосовое сообщение';

  @override
  String get messagesVoiceCancel => 'Отменить запись';

  @override
  String get messagesVoiceFailed => 'Это голосовое не получается воспроизвести';

  @override
  String get messagesVoiceRecording => 'Запись';

  @override
  String get messagesVoiceSend => 'Отправить голосовое';

  @override
  String get messagesVoiceTooShort => 'Слишком коротко, чтобы отправить';

  @override
  String get messagesYesterday => 'Вчера';

  @override
  String messagesYouPrefix(String message) {
    return 'Вы: $message';
  }

  @override
  String get momentsAchievementLabel => 'Новое достижение';

  @override
  String momentsAchievementMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'и ещё $count',
      many: 'и ещё $count',
      few: 'и ещё $count',
      one: 'и ещё $count',
    );
    return '$_temp0';
  }

  @override
  String get momentsStreakBody => 'Капсула каждый день. До завтра!';

  @override
  String get momentsStreakLabel => 'Серия растёт';

  @override
  String get navMap => 'Карта';

  @override
  String get navMessages => 'Сообщения';

  @override
  String get navMyCapsules => 'Мои капсулы';

  @override
  String get navNewCapsule => 'Новая капсула';

  @override
  String get navProfile => 'Профиль';

  @override
  String notificationsAchievementBody(String name) {
    return '$name: у вас новое достижение';
  }

  @override
  String notificationsCapsuleBody(String name) {
    return '$name делится новой капсулой';
  }

  @override
  String notificationsCapsuleOpenBody(String title, String name) {
    return 'Капсула «$title» от $name открыта';
  }

  @override
  String notificationsCapsuleReadyBody(
    String title,
    String name,
    String place,
  ) {
    return 'Капсула «$title» от $name готова. Она ждёт вас: $place';
  }

  @override
  String notificationsCapsuleReadyHereBody(String title, String name) {
    return 'Капсула «$title» от $name готова. Она ждёт там, где её оставили';
  }

  @override
  String get notificationsChannelActivity => 'Активность';

  @override
  String get notificationsChannelActivityDescription =>
      'Подписчики, заявки в друзья, реакции, комментарии и новые капсулы';

  @override
  String get notificationsChannelActivityNoVibration =>
      'Активность (без вибрации)';

  @override
  String get notificationsChannelActivitySilent => 'Активность (без звука)';

  @override
  String get notificationsChannelActivitySilentDescription =>
      'Активность без звука и вибрации';

  @override
  String get notificationsChannelMessages => 'Сообщения';

  @override
  String get notificationsChannelMessagesDescription =>
      'Новые сообщения от друзей';

  @override
  String get notificationsChannelMessagesNoVibration =>
      'Сообщения (без вибрации)';

  @override
  String get notificationsChannelMessagesSilent => 'Сообщения (без звука)';

  @override
  String get notificationsChannelMessagesSilentDescription =>
      'Новые сообщения без звука и вибрации';

  @override
  String get notificationsChannelOther => 'Другие уведомления';

  @override
  String get notificationsChannelOtherDescription =>
      'Другие уведомления от Later';

  @override
  String get notificationsCoAuthorAccepted => 'Теперь вы соавтор';

  @override
  String get notificationsCoAuthorAnswerFailed =>
      'Не удалось сохранить ответ. Попробуйте ещё раз.';

  @override
  String notificationsCoAuthorBody(String name) {
    return 'Совместная капсула от $name';
  }

  @override
  String get notificationsCoAuthorDeclined => 'Отклонено';

  @override
  String notificationsCoAuthorInviteBody(String name) {
    return '$name хочет добавить вас в соавторы';
  }

  @override
  String notificationsCommentBody(String name) {
    return '$name комментирует вашу капсулу';
  }

  @override
  String notificationsCommentBodyWithText(String name, String text) {
    return '$name комментирует: $text';
  }

  @override
  String notificationsDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня назад',
      many: '$count дней назад',
      few: '$count дня назад',
      one: '$count день назад',
    );
    return '$_temp0';
  }

  @override
  String notificationsDeleteConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалить $count уведомления?',
      many: 'Удалить $count уведомлений?',
      few: 'Удалить $count уведомления?',
      one: 'Удалить $count уведомление?',
    );
    return '$_temp0';
  }

  @override
  String notificationsDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count уведомления удалено',
      many: '$count уведомлений удалено',
      few: '$count уведомления удалены',
      one: '$count уведомление удалено',
    );
    return '$_temp0';
  }

  @override
  String get notificationsEarlier => 'Ранее';

  @override
  String get notificationsEmptyAll =>
      'Здесь появятся ваши уведомления и активность';

  @override
  String get notificationsEmptyCapsules =>
      'Здесь появятся реакции, комментарии и открытые капсулы';

  @override
  String get notificationsEmptyFriends =>
      'Здесь появятся новые подписчики и друзья';

  @override
  String get notificationsEmptyPlaces =>
      'Здесь появятся капсулы, которые ждут вас в своих местах';

  @override
  String get notificationsEmptyTitle => 'Пока ничего нового';

  @override
  String get notificationsFilterCapsules => 'Капсулы';

  @override
  String get notificationsFilterFriends => 'Друзья';

  @override
  String get notificationsFilterPlaces => 'Места';

  @override
  String get notificationsFollowBack => 'Подписаться';

  @override
  String notificationsFollowBody(String name) {
    return '$name — ваш новый подписчик';
  }

  @override
  String notificationsFriendAcceptedBody(String name) {
    return '$name принимает вашу заявку в друзья';
  }

  @override
  String notificationsFriendRequestBody(String name) {
    return '$name хочет добавить вас в друзья';
  }

  @override
  String notificationsFriendRequests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count заявки в друзья',
      many: '$count заявок в друзья',
      few: '$count заявки в друзья',
      one: '$count заявка в друзья',
    );
    return '$_temp0';
  }

  @override
  String get notificationsFromLater => 'От команды Later';

  @override
  String notificationsHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count часа назад',
      many: '$count часов назад',
      few: '$count часа назад',
      one: '$count час назад',
    );
    return '$_temp0';
  }

  @override
  String get notificationsJustNow => 'Только что';

  @override
  String get notificationsMarkAsRead => 'Отметить как прочитанные';

  @override
  String notificationsMarkedRead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count уведомления прочитано',
      many: '$count уведомлений прочитано',
      few: '$count уведомления прочитаны',
      one: '$count уведомление прочитано',
    );
    return '$_temp0';
  }

  @override
  String notificationsMessageBody(String name) {
    return '$name пишет вам';
  }

  @override
  String notificationsMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count минуты назад',
      many: '$count минут назад',
      few: '$count минуты назад',
      one: '$count минуту назад',
    );
    return '$_temp0';
  }

  @override
  String get notificationsNowFriends => 'Теперь вы друзья';

  @override
  String notificationsReactionBody(String name) {
    return '$name отреагировал(а) на вашу капсулу';
  }

  @override
  String notificationsReactionBodyWithTitle(String name, String title) {
    return '$name отреагировал(а) на вашу капсулу «$title»';
  }

  @override
  String notificationsReplyBody(String name) {
    return '$name отвечает вам';
  }

  @override
  String notificationsReplyBodyWithText(String name, String text) {
    return '$name отвечает: $text';
  }

  @override
  String notificationsRequestNamesMore(String first, String second, int count) {
    return '$first, $second и ещё $count';
  }

  @override
  String notificationsRequestNamesTwo(String first, String second) {
    return '$first и $second';
  }

  @override
  String notificationsSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count выбрано',
      many: '$count выбрано',
      few: '$count выбрано',
      one: '$count выбрано',
    );
    return '$_temp0';
  }

  @override
  String get notificationsTabAll => 'Все';

  @override
  String get notificationsTitle => 'Уведомления';

  @override
  String get notificationsToday => 'Сегодня';

  @override
  String get notificationsTypeAchievement => 'Достижение';

  @override
  String get notificationsTypeCapsule => 'Новая капсула';

  @override
  String get notificationsTypeCapsuleNearby => 'Капсула рядом';

  @override
  String get notificationsTypeCapsuleOpen => 'Капсула открыта';

  @override
  String get notificationsTypeCapsuleReady => 'Капсула готова';

  @override
  String get notificationsTypeCoAuthor => 'Вместе';

  @override
  String get notificationsTypeCoAuthorInvite => 'Запрос на соавторство';

  @override
  String get notificationsTypeComment => 'Новый комментарий';

  @override
  String get notificationsTypeFollow => 'Новый подписчик';

  @override
  String get notificationsTypeFriendAccepted => 'Новый друг';

  @override
  String get notificationsTypeFriendRequest => 'Заявка в друзья';

  @override
  String get notificationsTypeMessage => 'Новое сообщение';

  @override
  String get notificationsTypeNewCountry => 'Новая страна';

  @override
  String get notificationsTypeOther => 'Уведомление';

  @override
  String get notificationsTypeReaction => 'Новая реакция';

  @override
  String get notificationsTypeReply => 'Новый ответ';

  @override
  String notificationsUnreadBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count непрочитанного уведомления',
      many: '$count непрочитанных уведомлений',
      few: '$count непрочитанных уведомления',
      one: '$count непрочитанное уведомление',
    );
    return '$_temp0';
  }

  @override
  String get passportBothNote => 'оба:';

  @override
  String get passportCapsShort => 'КАПС.';

  @override
  String get passportCapsulesLabel => 'КАПСУЛЫ';

  @override
  String passportCapsulesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'оставлено $count капсулы',
      many: 'оставлено $count капсул',
      few: 'оставлено $count капсулы',
      one: 'оставлена $count капсула',
    );
    return '$_temp0';
  }

  @override
  String passportCapsulesThereNow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сейчас там $count капсулы',
      many: 'Сейчас там $count капсул',
      few: 'Сейчас там $count капсулы',
      one: 'Сейчас там $count капсула',
      zero: 'Сейчас там нет капсул',
    );
    return '$_temp0';
  }

  @override
  String passportCountriesInCommon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count общие страны',
      many: '$count общих стран',
      few: '$count общие страны',
      one: '$count общая страна',
      zero: 'Пока нет общих стран',
    );
    return '$_temp0';
  }

  @override
  String get passportCountriesLabel => 'СТРАНЫ';

  @override
  String get passportCountryLabel => 'СТРАНА';

  @override
  String get passportCoverBrand => 'LATER';

  @override
  String get passportCoverTitle => 'ПАСПОРТ';

  @override
  String get passportEmptyBody =>
      'Оставьте капсулу в городе — и его штамп появится прямо здесь.';

  @override
  String passportEmptyFriend(String name) {
    return '$name: пока нет штампов.';
  }

  @override
  String get passportEmptyHint => 'Паспорт растёт страница за страницей';

  @override
  String get passportEmptySub =>
      'У каждого города свой штамп. У каждой страны — виза.';

  @override
  String get passportEmptyTitle => 'Твой первый штамп';

  @override
  String get passportFirstEntry => 'ПЕРВЫЙ ВЪЕЗД';

  @override
  String get passportFirstStamp => 'ПЕРВЫЙ ШТАМП';

  @override
  String get passportFirstVisitLabel => 'ПЕРВЫЙ ВИЗИТ';

  @override
  String passportFirstVisitOn(String date) {
    return 'впервые $date';
  }

  @override
  String passportFriendHint(String name) {
    return 'Листай к страницам, где только $name';
  }

  @override
  String get passportGivenNames => 'ИМЯ';

  @override
  String get passportHomeTown => 'РОДНОЙ ГОРОД';

  @override
  String get passportLastVisit => 'ПОСЛЕДНИЙ ВИЗИТ';

  @override
  String get passportMakeCapsule => 'Оставить капсулу';

  @override
  String get passportMostInOneTown => 'БОЛЬШЕ ВСЕГО КАПСУЛ В ОДНОМ ГОРОДЕ';

  @override
  String get passportName => 'ИМЯ';

  @override
  String get passportNewLabel => 'НОВЫЕ';

  @override
  String get passportNewStamp => 'новый!';

  @override
  String get passportNothingShared => 'Пока нет общих городов';

  @override
  String get passportOpenCapsules => 'Открыть капсулы';

  @override
  String get passportPhotoLabel => 'PASSPORT · ПАСПОРТ';

  @override
  String get passportSeeOnMap => 'На карте';

  @override
  String get passportShare => 'Поделиться страницей';

  @override
  String get passportShareText => 'Страница из паспорта Later';

  @override
  String get passportSignature => 'ПОДПИСЬ ВЛАДЕЛЬЦА';

  @override
  String passportStampFirstIn(String country, String date) {
    return 'Первая капсула в стране $country: $date';
  }

  @override
  String get passportStampsHint => 'Нажмите на штамп · смахните, чтобы листать';

  @override
  String get passportSurname => 'ФАМИЛИЯ';

  @override
  String get passportSwipeHint => 'Листай, чтобы перевернуть страницу';

  @override
  String get passportTapToOpen => 'Нажмите или смахните, чтобы открыть';

  @override
  String get passportTiltHint =>
      'Наклоните: ламинат блестит · смахните, чтобы листать';

  @override
  String passportTogetherLabel(String name) {
    return 'ВЫ И $name';
  }

  @override
  String get passportTownsLabel => 'ГОРОДА';

  @override
  String get passportUsername => 'ИМЯ ПОЛЬЗОВАТЕЛЯ';

  @override
  String get passportVisa => 'ВИЗА';

  @override
  String get passportVisasHint => 'Нажми на визу, чтобы увидеть её города';

  @override
  String get passportVisasLabel => 'ВИЗЫ';

  @override
  String get passportYearInLater => 'ГОД В LATER';

  @override
  String get passportYearLabel => 'ТВОЙ ГОД';

  @override
  String get passportYou => 'ВЫ';

  @override
  String get placeNoLocation => 'Нет геопозиции';

  @override
  String get placeUnknown => 'Неизвестное место';

  @override
  String get placesLeaveCapsule => 'Оставить капсулу';

  @override
  String placesNearbyBody(int metres) {
    return 'До неё $metres м. Удерживайте, чтобы открыть её там.';
  }

  @override
  String placesNearbyTitle(String title) {
    return 'Рядом: $title';
  }

  @override
  String get placesWelcomeBody => 'Вы здесь уже 2 часа. Оставите воспоминание?';

  @override
  String placesWelcomeTitle(String country) {
    return 'Добро пожаловать! $country';
  }

  @override
  String get profileAboutPrompt => 'Расскажите немного о себе';

  @override
  String get profileAddCover => 'Добавить обложку';

  @override
  String get profileAddFriends => 'Добавить друзей';

  @override
  String get profileAllAchievements => 'Все достижения';

  @override
  String get profileBackgroundDelete => 'Удалить фон';

  @override
  String get profileBackgroundTitle => 'Фон профиля';

  @override
  String get profileBackgroundUpdated => 'Фон профиля обновлён!';

  @override
  String profileCapsulesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count капсулы',
      many: '$count капсул',
      few: '$count капсулы',
      one: '$count капсула',
    );
    return '$_temp0';
  }

  @override
  String profileCapsulesLine(int places, int together) {
    String _temp0 = intl.Intl.pluralLogic(
      places,
      locale: localeName,
      other: 'в $places местах',
      many: 'в $places местах',
      few: 'в $places местах',
      one: 'в $places месте',
    );
    return '$_temp0 · $together с друзьями';
  }

  @override
  String get profileChoosePinned => 'Закрепить друзей';

  @override
  String get profileCopyLink => 'Копировать';

  @override
  String profileCountries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count страны',
      many: '$count стран',
      few: '$count страны',
      one: '$count страна',
    );
    return '$_temp0';
  }

  @override
  String profileCountriesTowns(String countries, String towns) {
    return '$countries · $towns';
  }

  @override
  String get profileCoverSeenBy => 'Его видят все, кто открывает ваш профиль';

  @override
  String get profileErrorCopyLink => 'Не удалось скопировать ссылку';

  @override
  String get profileErrorDeleteBackground => 'Не удалось удалить фон профиля';

  @override
  String get profileErrorDeletePicture => 'Не удалось удалить фото профиля';

  @override
  String get profileErrorShare => 'Не удалось поделиться профилем';

  @override
  String get profileErrorUploadBackground => 'Не удалось загрузить фон профиля';

  @override
  String get profileErrorUploadPicture => 'Не удалось загрузить фото профиля';

  @override
  String profileFollowers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count подписчика',
      many: '$count подписчиков',
      few: '$count подписчика',
      one: '$count подписчик',
    );
    return '$_temp0';
  }

  @override
  String profileFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count подписки',
      many: '$count подписок',
      few: '$count подписки',
      one: '$count подписка',
    );
    return '$_temp0';
  }

  @override
  String profileFriendCapsules(String name) {
    return 'Капсулы: $name';
  }

  @override
  String profileFriendPassport(String name) {
    return 'Паспорт: $name';
  }

  @override
  String get profileFriendsSection => 'Друзья';

  @override
  String get profileImageFromGallery => 'Выбрать из галереи';

  @override
  String get profileImageTakePhoto => 'Сделать фото';

  @override
  String get profileLinkCopied => 'Ссылка скопирована!';

  @override
  String profileMutualFriendsNames(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count общих друга: $names',
      many: '$count общих друзей: $names',
      few: '$count общих друга: $names',
      one: '$count общий друг: $names',
    );
    return '$_temp0';
  }

  @override
  String get profileMyCapsules => 'Мои капсулы';

  @override
  String get profileMyFriends => 'Мои друзья';

  @override
  String get profileNewCapsule => 'Новая капсула';

  @override
  String get profileNoCapsules => 'Пока нет капсул';

  @override
  String get profileNoCapsulesHint => 'Первая появится здесь';

  @override
  String get profileNoFriends => 'У вас пока нет друзей';

  @override
  String get profileNoFriendsAction => 'Найдите знакомых';

  @override
  String get profileOpenMap => 'Открыть карту';

  @override
  String get profilePictureDelete => 'Удалить фото профиля';

  @override
  String get profilePictureTitle => 'Фото профиля';

  @override
  String get profilePictureUpdated => 'Фото профиля обновлено!';

  @override
  String get profilePin => 'Закрепить';

  @override
  String profilePinLimit(int count) {
    return 'Не больше $count закреплённых друзей';
  }

  @override
  String profilePinned(String name) {
    return '$name: закреплено';
  }

  @override
  String get profilePinnedUpdated => 'Закреплённые друзья обновлены!';

  @override
  String get profilePlacesSection => 'Места';

  @override
  String get profilePostcardOpen => 'Потяните вниз, чтобы увидеть всё фото';

  @override
  String get profileQuickCapsule => 'Отправить капсулу';

  @override
  String get profileQuickMessage => 'Написать';

  @override
  String get profileShare => 'Поделиться';

  @override
  String profileShareMessage(String name, String link) {
    return '$name в Later — загляните!\n$link';
  }

  @override
  String profileShareSubject(String name) {
    return '$name ждёт вас в Later';
  }

  @override
  String profileStampLabel(String name) {
    return 'Марка: $name';
  }

  @override
  String get profileStampsHint => 'Штампы появляются с капсулами';

  @override
  String profileTowns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count города',
      many: '$count городов',
      few: '$count города',
      one: '$count город',
    );
    return '$_temp0';
  }

  @override
  String profileUnpinned(String name) {
    return '$name: откреплено';
  }

  @override
  String get profileUpdating => 'Секунду...';

  @override
  String get profileVerified => 'Подтверждённый аккаунт';

  @override
  String get profileViewFull => 'Открыть целиком';

  @override
  String get profileViewPhoto => 'Открыть фото';

  @override
  String get profileViewProfile => 'Открыть профиль';

  @override
  String get settingsAbout => 'О себе';

  @override
  String get settingsAboutDescription =>
      'Пара слов под вашим именем для всех, кто откроет профиль.';

  @override
  String get settingsAboutHint => 'Собираю закаты с 2019 года';

  @override
  String get settingsAboutLater => 'О Later';

  @override
  String get settingsAboutLicenses => 'Лицензии открытого ПО';

  @override
  String get settingsAboutOpenFailed => 'Не удалось открыть страницу.';

  @override
  String get settingsAboutPrivacy => 'Политика конфиденциальности';

  @override
  String get settingsAboutTerms => 'Условия использования';

  @override
  String settingsAboutTooLong(int count) {
    return 'Не больше $count символов';
  }

  @override
  String get settingsAboutUpdated => 'Раздел «О себе» обновлён';

  @override
  String get settingsAboutVersion => 'Версия';

  @override
  String get settingsAboutVersionUnknown => 'неизвестна';

  @override
  String get settingsAppPermissions => 'Разрешения приложения';

  @override
  String get settingsAppearance => 'Оформление';

  @override
  String get settingsAppearanceDescription =>
      'Как Later выглядит на этом телефоне';

  @override
  String settingsBlockedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пользователя',
      many: '$count пользователей',
      few: '$count пользователя',
      one: '$count пользователь',
    );
    return '$_temp0';
  }

  @override
  String get settingsBlockedDescription =>
      'Они не смогут писать вам и отправлять заявки в друзья';

  @override
  String get settingsBlockedEmpty => 'Вы никого не заблокировали';

  @override
  String get settingsBlockedEmptyHint =>
      'Заблокировать человека можно\nв его профиле или в чате';

  @override
  String get settingsBlockedNobody => 'Никого';

  @override
  String get settingsBlockedUsers => 'Заблокированные';

  @override
  String get settingsCameraBack => 'Основная камера';

  @override
  String get settingsCameraFooter =>
      'Камера, которая открывается, когда вы создаёте капсулу.';

  @override
  String get settingsCameraFront => 'Фронтальная камера';

  @override
  String get settingsDataAndStorage => 'Данные и память';

  @override
  String get settingsDeleteAccount => 'Удалить аккаунт';

  @override
  String get settingsDeleteButton => 'Удалить мой аккаунт';

  @override
  String get settingsDeleteConfirm =>
      'Удалить аккаунт? Это действие нельзя отменить.';

  @override
  String get settingsDeleteDescription =>
      'Аккаунт удалится вместе со всем, что в нём есть';

  @override
  String get settingsDeleteNote =>
      'Вместе с аккаунтом удалятся ваш профиль, фото, капсулы, чаты, друзья и подписчики. Друзья больше не увидят ни вас, ни ваших сообщений. Это действие нельзя отменить.';

  @override
  String get settingsDeletedAccount => 'Удалённый аккаунт';

  @override
  String get settingsDeviceDescription =>
      'Как Later выглядит и работает на этом телефоне';

  @override
  String get settingsDownloadData => 'Скачать мои данные';

  @override
  String get settingsDownloadDataFailed => 'Не удалось собрать данные';

  @override
  String get settingsDownloadDataHint =>
      'Профиль, настройки, капсулы, друзья и чаты в одном файле (фото — ссылками).';

  @override
  String get settingsEmail => 'Электронная почта';

  @override
  String settingsEmailDescription(String email) {
    return 'Вы входите в Later с адресом $email';
  }

  @override
  String settingsEmailGoogleDescription(String email) {
    return 'Вы входите через Google как $email';
  }

  @override
  String get settingsEmailGoogleNote =>
      'Адрес почты берётся из вашего аккаунта Google. Чтобы использовать другой, измените его в аккаунте Google.';

  @override
  String settingsEmailLinkSent(String newEmail, String currentEmail) {
    return 'Мы отправили ссылку на $newEmail. Откройте её, чтобы подтвердить смену адреса. А пока входите с $currentEmail.';
  }

  @override
  String get settingsEmailNewHint => 'Новый адрес почты';

  @override
  String get settingsEmailSendLink => 'Отправить ссылку';

  @override
  String get settingsErrorChatUpdateFailed => 'Не удалось обновить чат.';

  @override
  String get settingsErrorCouldNotSave =>
      'Не удалось сохранить. Попробуйте ещё раз.';

  @override
  String get settingsErrorCurrentPassword => 'Введите текущий пароль.';

  @override
  String get settingsErrorEnterName => 'Введите своё имя.';

  @override
  String get settingsErrorEnterNewName => 'Введите новое имя!';

  @override
  String get settingsErrorEnterNewUsername => 'Введите новое имя пользователя!';

  @override
  String get settingsErrorEnterPassword => 'Введите пароль.';

  @override
  String get settingsErrorInvalidEmail => 'Введите корректный адрес почты.';

  @override
  String get settingsErrorNameFailed => 'Не удалось обновить имя!';

  @override
  String get settingsErrorPasswordSame => 'Новый пароль совпадает с текущим.';

  @override
  String settingsErrorPasswordTooShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Новый пароль должен быть не короче $count символа.',
      many: 'Новый пароль должен быть не короче $count символов.',
      few: 'Новый пароль должен быть не короче $count символов.',
      one: 'Новый пароль должен быть не короче $count символа.',
    );
    return '$_temp0';
  }

  @override
  String get settingsErrorPasswordsMismatch => 'Новые пароли не совпадают.';

  @override
  String get settingsErrorSameEmail => 'Это уже ваш адрес.';

  @override
  String get settingsErrorSaveFailed => 'Не удалось сохранить настройки.';

  @override
  String get settingsErrorSignInAgain => 'Войдите в аккаунт ещё раз.';

  @override
  String get settingsErrorUsernameFailed =>
      'Не удалось обновить имя пользователя!';

  @override
  String get settingsFaqBlockAnswer =>
      'Заблокируйте человека в его профиле или через меню чата. Разблокировать его можно в «Настройки > Заблокированные».';

  @override
  String get settingsFaqBlockQuestion => 'Как запретить кому-то писать мне?';

  @override
  String get settingsFaqCapsuleAnswer =>
      'Это фото с заголовком и заметкой, закреплённое на карте там, где вы его сделали. Можно выбрать дату: до неё капсула останется закрытой.';

  @override
  String get settingsFaqCapsuleQuestion => 'Что такое капсула?';

  @override
  String get settingsFaqDeleteAnswer =>
      '«Настройки > Удалить аккаунт». Всё, что вы создали, удалится, и восстановить это будет нельзя.';

  @override
  String get settingsFaqDeleteQuestion => 'Как удалить аккаунт?';

  @override
  String get settingsFaqFriendsAnswer =>
      'Найдите человека по имени пользователя в разделе «Друзья», отсканируйте его QR-код или поделитесь ссылкой на свой профиль.';

  @override
  String get settingsFaqFriendsQuestion => 'Как добавить друзей?';

  @override
  String get settingsFaqNotificationsAnswer =>
      'Загляните в «Настройки > Уведомления»: телефон должен разрешать Later присылать уведомления, а пуш-уведомления должны быть включены. Ещё пуши не приходят в тихие часы и из чатов с отключёнными уведомлениями.';

  @override
  String get settingsFaqNotificationsQuestion => 'Мне не приходят уведомления';

  @override
  String get settingsFaqVisibilityAnswer =>
      'Вы выбираете это при создании: только вы («Личная»), ваши друзья («Для друзей») или все («Публичная»).';

  @override
  String get settingsFaqVisibilityQuestion => 'Кто видит мои капсулы?';

  @override
  String get settingsGoogleConfirmsNote =>
      'Google подтвердит, что это вы: просто выберите свой аккаунт, когда он попросит.';

  @override
  String get settingsHelp => 'Помощь';

  @override
  String settingsHelpContactFooter(String email) {
    return 'К письмам из приложения добавляются версия приложения и данные телефона. Можно и просто написать на $email.';
  }

  @override
  String get settingsHelpContactSupport => 'Написать в поддержку';

  @override
  String get settingsHelpCopied =>
      'Скопировано. Вставьте это в письмо для нас.';

  @override
  String get settingsHelpCopyInfo => 'Скопировать данные о приложении';

  @override
  String get settingsHelpDescription => 'Ответы на вопросы и связь с нами';

  @override
  String settingsHelpNoEmailApp(String email) {
    return 'Не нашли почтовое приложение. Напишите на $email';
  }

  @override
  String get settingsHelpReportProblem => 'Сообщить о проблеме';

  @override
  String get settingsHelpSubjectProblem => 'Later: сообщение о проблеме';

  @override
  String get settingsHelpSubjectQuestion => 'Later: вопрос';

  @override
  String get settingsLanguage => 'Язык';

  @override
  String get settingsLanguageDescription =>
      'Язык приложения и ваших уведомлений';

  @override
  String get settingsLanguageFooter =>
      'Уведомления от Later тоже будут приходить на этом языке.';

  @override
  String get settingsLanguageSystem => 'Язык телефона';

  @override
  String settingsLanguageSystemHint(String language) {
    return 'Сейчас: $language';
  }

  @override
  String get settingsLogOut => 'Выйти';

  @override
  String get settingsLogOutConfirm => 'Точно хотите выйти?';

  @override
  String get settingsMapAndCamera => 'Карта и камера';

  @override
  String get settingsMapData => 'Данные карты и лицензии';

  @override
  String get settingsMapLookHybrid => 'Спутник с подписями';

  @override
  String get settingsMapLookSatellite => 'Спутник';

  @override
  String get settingsMapLookStandard => 'Обычная';

  @override
  String get settingsName => 'Имя';

  @override
  String get settingsNameDescription =>
      'Так вас будут видеть в Later. Выберите имя, по которому вас узнают друзья';

  @override
  String get settingsNameHint => 'Новое имя';

  @override
  String get settingsNameUpdated => 'Имя обновлено!';

  @override
  String get settingsNotifications => 'Уведомления';

  @override
  String get settingsNotificationsAchievements => 'Достижения';

  @override
  String get settingsNotificationsAllow => 'Разрешить уведомления';

  @override
  String get settingsNotificationsBlockedFooter =>
      'Телефон не разрешает Later показывать уведомления, поэтому они не придут, что бы вы ни выбрали ниже.';

  @override
  String get settingsNotificationsCapsules => 'Новые капсулы';

  @override
  String get settingsNotificationsCapsulesHint =>
      'От подписок, для которых включены уведомления';

  @override
  String get settingsNotificationsComments => 'Комментарии';

  @override
  String get settingsNotificationsCommentsHint =>
      'К вашим капсулам и ответы вам';

  @override
  String get settingsNotificationsDescription =>
      'Выберите, о чём Later будет вам сообщать';

  @override
  String get settingsNotificationsFollowers => 'Новые подписчики';

  @override
  String get settingsNotificationsFriendRequests => 'Заявки в друзья';

  @override
  String get settingsNotificationsFriendRequestsHint => 'Новые и принятые';

  @override
  String get settingsNotificationsMessages => 'Сообщения';

  @override
  String get settingsNotificationsMuteHint =>
      'Отключить уведомления отдельного чата можно в его меню в разделе «Сообщения».';

  @override
  String get settingsNotificationsNews => 'Новости Later';

  @override
  String get settingsNotificationsNewsHint => 'Редкие объявления от команды';

  @override
  String get settingsNotificationsOff => 'Выключены';

  @override
  String get settingsNotificationsOffInPhone =>
      'Выключены в настройках телефона';

  @override
  String get settingsNotificationsOn => 'Включены';

  @override
  String get settingsNotificationsPreview => 'Показывать текст сообщений';

  @override
  String get settingsNotificationsPreviewOff =>
      'В пушах будет только «Новое сообщение»';

  @override
  String get settingsNotificationsPush => 'Пуш-уведомления';

  @override
  String get settingsNotificationsPushOff =>
      'Later не будет присылать вам пуши';

  @override
  String get settingsNotificationsReactions => 'Реакции';

  @override
  String get settingsNotificationsSound => 'Звук и вибрация';

  @override
  String get settingsNotificationsStreak => 'Напоминание о серии';

  @override
  String get settingsNotificationsVibrate => 'Вибрация';

  @override
  String get settingsNotificationsVibrateNeedsSound =>
      'Работает вместе со звуком';

  @override
  String get settingsPassword => 'Пароль';

  @override
  String get settingsPasswordChanged => 'Пароль изменён';

  @override
  String get settingsPasswordConfirmsNote => 'Пароль подтверждает, что это вы.';

  @override
  String get settingsPasswordCurrent => 'Текущий пароль';

  @override
  String get settingsPasswordDescription =>
      'Выберите пароль, который вы больше нигде не используете';

  @override
  String get settingsPasswordForgot => 'Забыли пароль?';

  @override
  String get settingsPasswordGoogleDescription => 'Вы входите через Google';

  @override
  String get settingsPasswordGoogleNote =>
      'У вашего аккаунта нет пароля Later: вход подтверждает Google. Сменить пароль можно в аккаунте Google.';

  @override
  String settingsPasswordNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Новый пароль (от $count символа)',
      many: 'Новый пароль (от $count символов)',
      few: 'Новый пароль (от $count символов)',
      one: 'Новый пароль (от $count символа)',
    );
    return '$_temp0';
  }

  @override
  String get settingsPasswordRepeat => 'Повторите новый пароль';

  @override
  String get settingsPasswordResetFailed =>
      'Не удалось отправить ссылку. Попробуйте ещё раз.';

  @override
  String settingsPasswordResetSent(String email) {
    return 'Мы отправили ссылку для сброса пароля на $email';
  }

  @override
  String get settingsPermissionCamera => 'Камера';

  @override
  String get settingsPermissionCameraDescription =>
      'Чтобы снимать капсулы времени';

  @override
  String get settingsPermissionDenied => 'Запрещено';

  @override
  String get settingsPermissionGranted => 'Разрешено';

  @override
  String get settingsPermissionLimited => 'Частично';

  @override
  String get settingsPermissionLocation => 'Геопозиция';

  @override
  String get settingsPermissionLocationDescription =>
      'Капсулы поблизости и функции, связанные с местом';

  @override
  String get settingsPermissionNotificationsDescription =>
      'Новости о подписчиках и капсулах';

  @override
  String get settingsPermissionOpenSettings => 'Открыть настройки';

  @override
  String get settingsPermissionPermanentlyDenied => 'Запрещено навсегда';

  @override
  String get settingsPermissionProvisional => 'Временно';

  @override
  String get settingsPermissionRequiredBody =>
      'Это разрешение запрещено навсегда. Включите его в настройках устройства.';

  @override
  String get settingsPermissionRequiredTitle => 'Нужно разрешение';

  @override
  String get settingsPermissionRestricted => 'Ограничено';

  @override
  String get settingsPermissionRevokeBody =>
      'Чтобы отозвать это разрешение, откройте настройки устройства. Связанные с ним функции приложения перестанут работать.';

  @override
  String get settingsPermissionRevokeTitle => 'Отозвать разрешение';

  @override
  String get settingsPermissionsDescription =>
      'К чему у Later есть доступ на этом телефоне';

  @override
  String get settingsPhotoQualityHigh => 'Высокое (чётче, тяжелее)';

  @override
  String get settingsPhotoQualityStandard => 'Обычное (отправка быстрее)';

  @override
  String get settingsPlacesAlwaysContinue => 'Продолжить';

  @override
  String get settingsPlacesAlwaysDenied =>
      'Чтобы включить, разрешите геолокацию «Всегда» в настройках.';

  @override
  String get settingsPlacesAlwaysMessage =>
      'Чтобы Later сообщал о капсулах и странах, даже когда закрыт, Android должен всегда разрешать ему геолокацию. Дальше выберите «Разрешить всегда».';

  @override
  String get settingsPlacesAlwaysTitle => 'Геолокация всегда';

  @override
  String get settingsPlacesCountry => 'Приветствие в новой стране';

  @override
  String get settingsPlacesCountryHint =>
      'Через два часа в стране, куда вы приехали';

  @override
  String get settingsPlacesFooter =>
      'Телефон проверяет, где он, примерно раз в полчаса, даже когда Later закрыт. Later не сохраняет и не передаёт ваше местоположение.';

  @override
  String get settingsPlacesNearby => 'Капсулы рядом';

  @override
  String get settingsPlacesNearbyHint =>
      'В 200 м от той, которую можно открыть';

  @override
  String get settingsPlacesThisPhoneOnly => 'Только этот телефон';

  @override
  String get settingsPrivacy => 'Приватность';

  @override
  String get settingsPrivacyAchievements => 'Показывать мои достижения';

  @override
  String get settingsPrivacyAchievementsHint =>
      'Друзья видят их в вашем профиле';

  @override
  String get settingsPrivacyApproximate => 'Примерное местоположение';

  @override
  String get settingsPrivacyApproximateHint =>
      'Новые капсулы ставятся в радиусе около километра, а не в точном месте';

  @override
  String get settingsPrivacyDescription =>
      'Что видят другие и какими будут новые капсулы';

  @override
  String get settingsPrivacyFindByContacts => 'Меня находят по моей почте';

  @override
  String get settingsPrivacyFindByContactsHint =>
      'Те, у кого ваша почта есть в контактах, могут увидеть вас в подсказках. Хранится только отпечаток подтверждённого адреса.';

  @override
  String get settingsPrivacyFindByName => 'Искать меня по имени';

  @override
  String get settingsPrivacyFindByNameHint =>
      'Вас можно найти поиском по имени. По имени пользователя — всегда.';

  @override
  String get settingsPrivacyNewCapsulesFooter =>
      'Оба параметра можно изменить для каждой капсулы при создании.';

  @override
  String get settingsPrivacyReadReceipts => 'Отчёты о прочтении';

  @override
  String get settingsPrivacyReadReceiptsHint =>
      'Если выключить, друзья не увидят, что вы прочитали их сообщения, а вы не увидите этого у них';

  @override
  String get settingsQuietFrom => 'Тишина с';

  @override
  String get settingsQuietHours => 'Тихие часы';

  @override
  String get settingsQuietHoursFooter =>
      'В эти часы пушей не будет. Сообщения всё равно придут в приложение.';

  @override
  String get settingsQuietHoursFrom => 'С';

  @override
  String get settingsQuietHoursUntil => 'До';

  @override
  String get settingsQuietUntil => 'Тишина до';

  @override
  String get settingsSaveToGallery => 'Сохранять фото капсул в галерею';

  @override
  String get settingsSaveToGalleryHint =>
      'В папку Pictures/Later, когда капсула создана.';

  @override
  String get settingsSectionAccount => 'МОЙ АККАУНТ';

  @override
  String get settingsSectionCamera => 'КАМЕРА';

  @override
  String get settingsSectionContact => 'СВЯЗЬ С НАМИ';

  @override
  String get settingsSectionDistances => 'РАССТОЯНИЯ';

  @override
  String get settingsSectionHow => 'КАК';

  @override
  String get settingsSectionMap => 'КАРТА';

  @override
  String get settingsSectionMoreActivity => 'АКТИВНОСТЬ';

  @override
  String get settingsSectionNewCapsules => 'НОВЫЕ КАПСУЛЫ';

  @override
  String get settingsSectionNotificationsPrivacy => 'УВЕДОМЛЕНИЯ И ПРИВАТНОСТЬ';

  @override
  String get settingsSectionNotifyAbout => 'О ЧЁМ УВЕДОМЛЯТЬ';

  @override
  String get settingsSectionPhotos => 'ФОТО';

  @override
  String get settingsSectionPlaces => 'МЕСТА';

  @override
  String get settingsSectionQuestions => 'ВОПРОСЫ';

  @override
  String get settingsSectionQuietHours => 'ТИХИЕ ЧАСЫ';

  @override
  String get settingsSectionSize => 'РАЗМЕР';

  @override
  String get settingsSectionSnowAmount => 'СНЕГОПАД';

  @override
  String get settingsSectionSnowSpeed => 'СКОРОСТЬ';

  @override
  String get settingsSectionStreak => 'СЕРИЯ';

  @override
  String get settingsSectionSupport => 'ПОДДЕРЖКА';

  @override
  String get settingsSectionTheme => 'ТЕМА';

  @override
  String get settingsSectionThisPhone => 'ЭТОТ ТЕЛЕФОН';

  @override
  String get settingsSectionVisibility => 'ЧТО ВИДЯТ ДРУГИЕ';

  @override
  String get settingsSignInEmail => 'Почта и пароль';

  @override
  String get settingsSignInMethods => 'Способы входа';

  @override
  String get settingsSizeFooter =>
      'Делает всё на экране мельче или крупнее, включая текст.';

  @override
  String get settingsSizeLarge => 'Крупный';

  @override
  String get settingsSizeSmall => 'Мелкий';

  @override
  String get settingsSizeStandard => 'Обычный';

  @override
  String get settingsSnow => 'Снег';

  @override
  String get settingsSnowAmountAuto => 'Авто';

  @override
  String get settingsSnowAmountAutoHint =>
      'Столько, сколько телефон покажет плавно';

  @override
  String get settingsSnowAmountHeavy => 'Сильный';

  @override
  String get settingsSnowAmountLight => 'Слабый';

  @override
  String get settingsSnowAmountNormal => 'Обычный';

  @override
  String get settingsSnowDescription => 'Идёт с 1 декабря до конца февраля';

  @override
  String get settingsSnowMotionReduced =>
      'На телефоне включено уменьшение анимации, поэтому снег не идёт.';

  @override
  String get settingsSnowMovement => 'Реагировать на движение';

  @override
  String get settingsSnowMovementHint =>
      'Наклоните телефон, и снег потянется следом. Батарея расходуется чуть быстрее.';

  @override
  String get settingsSnowOff => 'Выключен';

  @override
  String get settingsSnowOn => 'Включён';

  @override
  String get settingsSnowPilesUp => 'Сугробы';

  @override
  String get settingsSnowPilesUpHint =>
      'Снег ложится на меню и на поле сообщения. Смахните его пальцем.';

  @override
  String get settingsSnowSpeedBrisk => 'Быстрая';

  @override
  String get settingsSnowSpeedCalm => 'Спокойная';

  @override
  String get settingsSnowSpeedNormal => 'Обычная';

  @override
  String get settingsSoon => 'Скоро';

  @override
  String get settingsStorageCache => 'Кэш';

  @override
  String get settingsStorageClear => 'Очистить';

  @override
  String get settingsStorageClearCache => 'Очистить кэш';

  @override
  String get settingsStorageClearConfirm =>
      'Очистить кэш? Картинки загрузятся снова, когда понадобятся.';

  @override
  String get settingsStorageCleared => 'Кэш очищен';

  @override
  String get settingsStorageClearing => 'Очищаем...';

  @override
  String get settingsStorageDescription =>
      'Сколько места Later занимает на этом телефоне';

  @override
  String get settingsStorageFooter =>
      'Фото, снятые или выбранные для капсул, и картинки, загруженные из интернета. Ваши капсулы, чаты и аккаунт останутся.';

  @override
  String get settingsStreakFooter =>
      'Только этот телефон: напоминание приходит с этого телефона, даже без интернета, а не с других устройств.';

  @override
  String settingsStreakReminderHint(String time) {
    return 'Каждый день в $time, если сегодня ещё нет капсулы';
  }

  @override
  String get settingsStreakReminderTime => 'Время';

  @override
  String settingsSupportInfoApp(String version) {
    return 'Приложение: Later $version';
  }

  @override
  String settingsSupportInfoPhone(String system) {
    return 'Телефон: $system';
  }

  @override
  String settingsSupportInfoUserId(String uid) {
    return 'ID пользователя: $uid';
  }

  @override
  String get settingsThemeDark => 'Тёмная';

  @override
  String get settingsThemeLight => 'Светлая';

  @override
  String get settingsThemeSystem => 'Как на телефоне';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsUnblock => 'Разблокировать';

  @override
  String get settingsUnblocking => 'Разблокируем...';

  @override
  String get settingsUnitsKilometres => 'Километры';

  @override
  String get settingsUnitsMiles => 'Мили';

  @override
  String get settingsUploadsWifiOnly => 'Загружать только по Wi-Fi';

  @override
  String get settingsUploadsWifiOnlyHint =>
      'Капсулы, созданные без Wi-Fi, ждут на телефоне, пока он не появится.';

  @override
  String get settingsUsername => 'Имя пользователя';

  @override
  String settingsUsernameAvailable(String username) {
    return '$username свободен';
  }

  @override
  String get settingsUsernameDescription =>
      'По нему друзья найдут и добавят вас в Later';

  @override
  String get settingsUsernameHint => 'Новое имя пользователя';

  @override
  String settingsUsernameTaken(String username) {
    return '$username занят';
  }

  @override
  String get settingsUsernameUpdated => 'Имя пользователя обновлено!';

  @override
  String get settingsVisibilityFriends => 'Для друзей';

  @override
  String get settingsVisibilityFriendsHint => 'Только ваши друзья';

  @override
  String get settingsVisibilityPrivate => 'Личная';

  @override
  String get settingsVisibilityPrivateHint => 'Только вы';

  @override
  String get settingsVisibilityPublic => 'Публичная';

  @override
  String get settingsVisibilityPublicHint => 'Все на карте';

  @override
  String get settingsYourPassword => 'Ваш пароль';

  @override
  String get stampChangePhoto => 'Сменить фото';

  @override
  String get stampColour => 'Цвет';

  @override
  String get stampColourAny => 'Любой цвет';

  @override
  String get stampColourBlack => 'Чёрный';

  @override
  String get stampColourBlue => 'Синий';

  @override
  String get stampColourForest => 'Лесной';

  @override
  String get stampColourGreen => 'Зелёный';

  @override
  String get stampColourHex => 'Код цвета';

  @override
  String get stampColourOrange => 'Оранжевый';

  @override
  String get stampColourPaper => 'Бумага';

  @override
  String get stampColourRecent => 'Недавние';

  @override
  String get stampColourRed => 'Красный';

  @override
  String get stampColourWhite => 'Белый';

  @override
  String get stampColourYellow => 'Жёлтый';

  @override
  String get stampDone => 'Готово';

  @override
  String get stampPreview => 'Превью';

  @override
  String get stampSaveFailed => 'Не удалось сохранить марку. Попробуй ещё раз.';

  @override
  String get stampSeenWhere =>
      'Друзья видят её на вашей открытке и в карточке друзей';

  @override
  String get stampShapeClassic => 'Классика';

  @override
  String get stampShapeLabel => 'Форма';

  @override
  String get stampShapePolaroid => 'Полароид';

  @override
  String get stampShapeRound => 'Круглая';

  @override
  String get stampShapeRounded => 'Скруглённая';

  @override
  String get stampShapeSoft => 'Мягкая';

  @override
  String get stampShapeTicket => 'Билет';

  @override
  String get stampTitle => 'Твоя марка';

  @override
  String get stampsLater => 'Позже';

  @override
  String get stampsNew => 'Новый штамп';

  @override
  String get stampsOpenPassport => 'Открыть паспорт';

  @override
  String get stampsPageLabel => 'ШТАМПЫ';

  @override
  String stampsTownNumber(String town, String ordinal) {
    return '$town — ваш $ordinal город';
  }

  @override
  String get streakAtRisk =>
      'Сегодня ещё не засчитано: оставьте капсулу до полуночи, чтобы сохранить серию.';

  @override
  String get streakBest => 'Лучшая серия';

  @override
  String streakDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String streakKeepHoursLeft(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Осталось $hours часа.',
      many: 'Осталось $hours часов.',
      few: 'Осталось $hours часа.',
      one: 'Остался $hours час.',
    );
    return 'Создайте капсулу сегодня, чтобы её сохранить. $_temp0';
  }

  @override
  String streakLongest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return 'Рекорд: $_temp0';
  }

  @override
  String get streakMakeCapsule => 'Создать капсулу';

  @override
  String get streakNoneTitle => 'Серии пока нет';

  @override
  String get streakPageTitle => 'Серия';

  @override
  String streakRemindAt(String time) {
    return 'Напомнить в $time';
  }

  @override
  String get streakReminderDenied =>
      'Разрешите Later уведомления в настройках телефона, чтобы получать напоминание';

  @override
  String streakReminderKeepBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Ваша серия ($count дня) закончится в полночь. Капсула сегодня её сохранит.',
      many:
          'Ваша серия ($count дней) закончится в полночь. Капсула сегодня её сохранит.',
      few:
          'Ваша серия ($count дня) закончится в полночь. Капсула сегодня её сохранит.',
      one:
          'Ваша серия ($count день) закончится в полночь. Капсула сегодня её сохранит.',
    );
    return '$_temp0';
  }

  @override
  String get streakReminderKeepTitle => 'Сохраните серию';

  @override
  String get streakReminderPushOff => 'Уведомления выключены в настройках';

  @override
  String get streakReminderStartTitle => 'Капсула сегодня?';

  @override
  String get streakReminderTimeTitle => 'Напомнить в';

  @override
  String get streakSafe => 'Сегодня засчитано. До завтра!';

  @override
  String get streakStartToday => 'Создайте капсулу сегодня, чтобы начать серию';

  @override
  String get streakThisWeek => 'Эта неделя';

  @override
  String get viewerChange => 'Изменить';

  @override
  String get viewerCoverPhoto => 'Обложка';

  @override
  String get viewerStamp => 'Марка';

  @override
  String get viewerSwipeDown => 'Смахните вниз, чтобы закрыть';

  @override
  String worldCapsules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count капсулы',
      many: '$count капсул',
      few: '$count капсулы',
      one: '$count капсула',
    );
    return '$_temp0';
  }

  @override
  String get worldTitle => 'Паспорт';
}
