// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get achievementAnimator => 'Animator';

  @override
  String achievementAnimatorGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Make $count loop capsules',
      one: 'Make 1 loop capsule',
    );
    return '$_temp0';
  }

  @override
  String get achievementChatterbox => 'Chatterbox';

  @override
  String achievementChatterboxGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Write $count comments',
      one: 'Write 1 comment',
    );
    return '$_temp0';
  }

  @override
  String get achievementCollector => 'Collector';

  @override
  String achievementCollectorGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Create $count capsules',
      one: 'Create 1 capsule',
    );
    return '$_temp0';
  }

  @override
  String get achievementCrowdPleaser => 'Crowd pleaser';

  @override
  String achievementCrowdPleaserGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Receive $count reactions',
      one: 'Receive 1 reaction',
    );
    return '$_temp0';
  }

  @override
  String get achievementCurious => 'Curious';

  @override
  String achievementCuriousGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Open $count capsules left by others',
      one: 'Open 1 capsule left by someone else',
    );
    return '$_temp0';
  }

  @override
  String get achievementEarlyBird => 'Early bird';

  @override
  String achievementEarlyBirdGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Create $count capsules between 5 and 8 am',
      one: 'Create a capsule between 5 and 8 am',
    );
    return '$_temp0';
  }

  @override
  String get achievementExplorer => 'Explorer';

  @override
  String achievementExplorerGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Leave capsules in $count different places',
      one: 'Leave a capsule in 1 place',
    );
    return '$_temp0';
  }

  @override
  String get achievementFirstCapsule => 'First capsule';

  @override
  String get achievementFirstCapsuleGoal => 'Create your first capsule';

  @override
  String get achievementFriendly => 'Friendly';

  @override
  String achievementFriendlyGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Make $count friends',
      one: 'Make 1 friend',
    );
    return '$_temp0';
  }

  @override
  String get achievementNightOwl => 'Night owl';

  @override
  String achievementNightOwlGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Create $count capsules between midnight and 5 am',
      one: 'Create a capsule between midnight and 5 am',
    );
    return '$_temp0';
  }

  @override
  String get achievementOpenBook => 'Open book';

  @override
  String achievementOpenBookGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Share $count public capsules',
      one: 'Share 1 public capsule',
    );
    return '$_temp0';
  }

  @override
  String get achievementStreak => 'On fire';

  @override
  String achievementStreakGoal(int count) {
    return 'Keep a $count-day streak';
  }

  @override
  String get achievementTraveler => 'Traveler';

  @override
  String achievementTravelerGoal(String km) {
    return 'Travel $km km between your capsules';
  }

  @override
  String achievementsAllLevels(int count) {
    return 'All $count levels done';
  }

  @override
  String achievementsCount(int done, int total) {
    return '$done of $total';
  }

  @override
  String get achievementsDescription =>
      'Unlocked by using Later, never by paying';

  @override
  String get achievementsDone => 'Done';

  @override
  String get achievementsGroupCapsules => 'Capsules';

  @override
  String get achievementsGroupFriends => 'Friends';

  @override
  String get achievementsGroupHabits => 'Habits';

  @override
  String get achievementsGroupPlaces => 'Places';

  @override
  String achievementsLevelPercent(int level, int percent) {
    return 'Level $level · $percent %';
  }

  @override
  String get achievementsNoneYet => 'Your first one is a capsule away.';

  @override
  String get achievementsNotStarted => 'Not started';

  @override
  String achievementsPercent(int percent) {
    return '$percent %';
  }

  @override
  String achievementsProgressOf(String value, String goal, String left) {
    return '$value of $goal · $left to go';
  }

  @override
  String get achievementsSeePassport => 'See your countries in the Passport';

  @override
  String achievementsStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-day streak',
      one: '1-day streak',
    );
    return '$_temp0';
  }

  @override
  String get achievementsStreakKeep => 'Make a capsule today to keep it';

  @override
  String get achievementsStreakTodayDone => 'Today counts already';

  @override
  String achievementsTier(int tier, int tiers) {
    return 'Level $tier of $tiers';
  }

  @override
  String get achievementsTitle => 'Achievements';

  @override
  String get appName => 'Later';

  @override
  String get authBackToLogin => 'Back to log in';

  @override
  String get authContinueWithGoogle => 'Continue with Google';

  @override
  String get authCreateAccount => 'Create an account';

  @override
  String get authEmailHint => 'Email';

  @override
  String get authEnterEmail => 'Type your email.';

  @override
  String get authEnterPassword => 'Type your password.';

  @override
  String get authEntering => 'Getting your map ready…';

  @override
  String get authErrorEmailInUse =>
      'This email already has an account. Log in instead.';

  @override
  String get authErrorEmailTaken => 'Another account already uses this email.';

  @override
  String get authErrorInvalidCredential =>
      'The email or the password is not right. Try again, or choose a new password.';

  @override
  String get authErrorInvalidEmail => 'The email address is not valid.';

  @override
  String get authErrorMethodDisabled => 'This sign-in method is not enabled.';

  @override
  String get authErrorPickGoogleAccount =>
      'Please pick the Google account you sign in with.';

  @override
  String get authErrorRecentLogin => 'Please confirm it is you and try again.';

  @override
  String get authErrorTooManyRequests =>
      'Too many attempts. Please try again later.';

  @override
  String get authErrorUserDisabled => 'This account has been disabled.';

  @override
  String get authErrorWeakPassword => 'The password provided is too weak.';

  @override
  String get authErrorWrongPassword => 'Wrong password.';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authGoToLogIn => 'Log in';

  @override
  String get authGoToSignUp => 'Create an account';

  @override
  String get authGoogleFailed => 'Google sign-in failed. Please try again.';

  @override
  String get authHaveAccount => 'Already have an account?';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authIntroLeaveCaption => 'Kraków, 4 Dec';

  @override
  String get authIntroLeaveText =>
      'Take a photo, pin it to the place and choose who can open it.';

  @override
  String get authIntroLeaveTitle => 'Leave a moment\nwhere it happened';

  @override
  String get authIntroOpenCaption => 'Waiting for you here';

  @override
  String get authIntroOpenFriend => 'Bob is 350 m away';

  @override
  String get authIntroOpenText =>
      'A capsule can wait at its place, until a date, or both. You decide.';

  @override
  String get authIntroOpenTitle => 'Friends open it\nwhen they get there';

  @override
  String get authIntroPassportText =>
      'Leave capsules as you travel and watch your Passport fill up.';

  @override
  String get authIntroPassportTitle =>
      'Every town is a stamp\nin your Passport';

  @override
  String authLegalNotice(String terms, String privacy) {
    return 'By continuing you agree to the $terms and the $privacy';
  }

  @override
  String get authLinkOpenFailed => 'Could not open the page.';

  @override
  String get authLogInButton => 'Log in';

  @override
  String get authLoginSubtitle =>
      'Log in to see your capsules and your friends’.';

  @override
  String get authLoginTitle => 'Welcome back';

  @override
  String get authMailOpenFailed => 'Could not open your email app.';

  @override
  String get authNoAccount => 'New to Later?';

  @override
  String get authOpenMail => 'Open my email';

  @override
  String get authOr => 'or';

  @override
  String authPasswordHelp(int count) {
    return '$count or more characters. A few words in a row work well.';
  }

  @override
  String get authPasswordHint => 'Password';

  @override
  String get authPasswordTooCommon =>
      'This password is too easy to guess. Choose another.';

  @override
  String authPasswordTooShort(int count) {
    return 'Use $count or more characters.';
  }

  @override
  String get authPermissionCameraAllow => 'Allow camera';

  @override
  String get authPermissionCameraText =>
      'Later uses the camera for the photos and videos you leave.';

  @override
  String get authPermissionCameraTitle => 'Capsules start\nwith a photo';

  @override
  String get authPermissionLocationAllow => 'Allow location';

  @override
  String get authPermissionLocationText =>
      'Your location pins a capsule where you are and finds the ones waiting nearby. Only while you use Later.';

  @override
  String get authPermissionLocationTitle => 'A capsule lives\nat a place';

  @override
  String get authPermissionNotNow => 'Not now';

  @override
  String get authPermissionNotificationsAllow => 'Allow notifications';

  @override
  String get authPermissionNotificationsText =>
      'A note when a friend leaves you a capsule, writes to you or follows you.';

  @override
  String get authPermissionNotificationsTitle =>
      'Know when a capsule\nis waiting for you';

  @override
  String get authPrivacyPolicy => 'Privacy Policy';

  @override
  String get authProfileChangeLater => 'You can change both later.';

  @override
  String get authProfileErrorText => 'Check your connection and try again.';

  @override
  String get authProfileErrorTitle => 'Can’t load your profile';

  @override
  String get authProfileSubtitle =>
      'Choose how your friends will see and find you.';

  @override
  String get authProfileTitle => 'Almost there';

  @override
  String get authResetDescription =>
      'Type your email and we will send you a link to choose a new one.';

  @override
  String get authResetNoEmail => 'No email? Look in spam, or send it again';

  @override
  String authResetNoEmailIn(String time) {
    return 'No email? Look in spam, or send it again in $time';
  }

  @override
  String get authResetSend => 'Send the link';

  @override
  String authResetSentText(String email) {
    return 'If there is a Later account for $email, a link to choose a new password is on its way.';
  }

  @override
  String get authResetSentTitle => 'Check your inbox';

  @override
  String get authResetTitle => 'Forgot your password?';

  @override
  String get authSendAgain => 'Send again';

  @override
  String authSendAgainIn(String time) {
    return 'Send again in $time';
  }

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authSignInAgain => 'Please sign in again.';

  @override
  String get authSignupSubtitle => 'It takes a minute.';

  @override
  String get authSignupTitle => 'Create your account';

  @override
  String authStepOf(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get authStrengthCommon => 'Easy to guess';

  @override
  String get authStrengthFair => 'Fair password';

  @override
  String get authStrengthGood => 'Good password';

  @override
  String get authStrengthShort => 'Too short';

  @override
  String get authStrengthStrong => 'Strong password';

  @override
  String get authTermsOfUse => 'Terms of Use';

  @override
  String get authVerifyDone => 'Your email is confirmed.';

  @override
  String get authVerifySent => 'Sent. Look in your inbox.';

  @override
  String authVerifyText(String email) {
    return 'We sent a link to $email. Open it to confirm this is you.';
  }

  @override
  String get authVerifyTitle => 'Confirm your email';

  @override
  String get capsulesAdjust => 'Adjust';

  @override
  String get capsulesAdjustHint =>
      'The whole photo opens when someone taps it.';

  @override
  String get capsulesAdjustTitle => 'Drag to move, pinch to zoom';

  @override
  String get capsulesApproxOffForHere =>
      'Off: opening only here needs the exact spot';

  @override
  String get capsulesAuthorChip => 'Author';

  @override
  String capsulesBlockAuthor(String name) {
    return 'Block $name';
  }

  @override
  String capsulesBy(String name) {
    return 'By $name';
  }

  @override
  String capsulesByWith(String name, String others) {
    return '$name with $others';
  }

  @override
  String get capsulesCalendarNext => 'Next month';

  @override
  String get capsulesCalendarPrevious => 'Previous month';

  @override
  String get capsulesCameraAccessDenied =>
      'Allow camera access in Settings to take a photo';

  @override
  String get capsulesCameraExposure => 'Brightness';

  @override
  String get capsulesCameraFlashAuto => 'Flash auto';

  @override
  String get capsulesCameraFlashAutoBadge => 'A';

  @override
  String get capsulesCameraFlashOff => 'Flash off';

  @override
  String get capsulesCameraFlashOn => 'Flash on';

  @override
  String get capsulesCameraFlashTorch => 'Light on';

  @override
  String get capsulesCameraFlashTorchBadge => 'L';

  @override
  String get capsulesCameraGrid => 'Grid';

  @override
  String get capsulesCameraHoldForLoop => 'Hold for a loop';

  @override
  String get capsulesCameraLoopRelease => 'Release to finish';

  @override
  String get capsulesCameraModeLoop => 'Loop';

  @override
  String get capsulesCameraModePhoto => 'Photo';

  @override
  String get capsulesCameraStartFailed => 'The camera could not be started';

  @override
  String get capsulesCameraStartLoop => 'Start the loop';

  @override
  String get capsulesCameraStopLoop => 'Stop the loop';

  @override
  String get capsulesCameraSwitch => 'Switch camera';

  @override
  String get capsulesCameraTakePhoto => 'Take photo';

  @override
  String get capsulesCameraTakePhotoOrLoop =>
      'Take photo. Hold to record a loop';

  @override
  String get capsulesCameraTapForLoop => 'Tap to start, tap again to stop';

  @override
  String capsulesCameraTimerHint(int seconds) {
    return 'Photo in $seconds s';
  }

  @override
  String get capsulesCameraTimerOff => 'Timer off';

  @override
  String capsulesCameraTimerOn(int seconds) {
    return 'Timer, $seconds seconds';
  }

  @override
  String capsulesCameraTimerSeconds(int seconds) {
    return '${seconds}s';
  }

  @override
  String get capsulesCameraUnavailable => 'No camera available';

  @override
  String capsulesCameraZoomTo(String zoom) {
    return 'Zoom $zoom×';
  }

  @override
  String get capsulesCoAuthorsDone => 'Done';

  @override
  String get capsulesCoAuthorsPick => 'Who made it with you';

  @override
  String capsulesCoAuthorsTooMany(int count) {
    return 'Up to $count co-authors';
  }

  @override
  String get capsulesColorBlue => 'Blue';

  @override
  String get capsulesColorGreen => 'Green';

  @override
  String get capsulesColorOrange => 'Orange';

  @override
  String get capsulesColorPurple => 'Purple';

  @override
  String get capsulesColorRed => 'Red';

  @override
  String get capsulesColorYellow => 'Yellow';

  @override
  String get capsulesCommentDelete => 'Delete comment';

  @override
  String get capsulesCommentDeleteConfirm => 'Delete this comment?';

  @override
  String get capsulesCommentDeleteFailed => 'Could not delete the comment';

  @override
  String get capsulesCommentFailed => 'Could not post your comment';

  @override
  String get capsulesCommentHint => 'Add a comment...';

  @override
  String get capsulesCommentTooLong => 'Comments can be up to 500 characters';

  @override
  String get capsulesComments => 'Comments';

  @override
  String get capsulesCommentsEarlier => 'Show earlier comments';

  @override
  String get capsulesCommentsEmpty => 'No comments yet';

  @override
  String get capsulesCommentsEmptyHint => 'Be the first to say something.';

  @override
  String capsulesCommentsEmptyHintFor(String name) {
    return '$name will see what you write here.';
  }

  @override
  String capsulesCommentsPill(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Comments · $count',
      zero: 'Comment',
    );
    return '$_temp0';
  }

  @override
  String get capsulesComposerDone => 'Done';

  @override
  String get capsulesComposerTitle => 'Description';

  @override
  String get capsulesCopied => 'Copied';

  @override
  String get capsulesCopyText => 'Copy text';

  @override
  String get capsulesCreationAllowComments => 'Allow comments';

  @override
  String get capsulesCreationAllowReactions => 'Allow reactions';

  @override
  String get capsulesCreationAnytime => 'Anytime';

  @override
  String get capsulesCreationApproximate => 'Approximate location';

  @override
  String get capsulesCreationApproximateHint =>
      'About a kilometre off, not the exact spot';

  @override
  String get capsulesCreationCoAuthors => 'Made with';

  @override
  String capsulesCreationCoAuthorsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count friends',
      one: '1 friend',
    );
    return '$_temp0';
  }

  @override
  String get capsulesCreationCoAuthorsNone => 'Only me';

  @override
  String get capsulesCreationColor => 'Colour';

  @override
  String get capsulesCreationDescriptionHint => 'Add description...';

  @override
  String get capsulesCreationLeftToday => 'Left today · opens anytime';

  @override
  String get capsulesCreationLeftTodayHere => 'Left today · opens here';

  @override
  String capsulesCreationLeftTodayOpens(String date) {
    return 'Left today · opens $date';
  }

  @override
  String capsulesCreationLeftTodayOpensHere(String date) {
    return 'Left today · opens $date, here';
  }

  @override
  String get capsulesCreationOpenAt => 'How it opens';

  @override
  String get capsulesCreationOptions => 'Options';

  @override
  String get capsulesCreationPrivacy => 'Who sees it';

  @override
  String get capsulesCreationRetake => 'Retake';

  @override
  String get capsulesCreationSettings => 'Settings';

  @override
  String get capsulesCreationShowAuthor => 'Show my name';

  @override
  String get capsulesCreationShowAuthorHint => 'Others see who left it';

  @override
  String get capsulesCreationSpeed => 'Speed';

  @override
  String get capsulesCreationSubmit => 'Create capsule';

  @override
  String get capsulesCreationTitle => 'New capsule';

  @override
  String get capsulesCreationTitleHint => 'Add Title...';

  @override
  String capsulesDatesLeft(String date) {
    return 'Left $date';
  }

  @override
  String capsulesDatesLeftOpened(String left, String opened) {
    return 'Left $left · opened $opened';
  }

  @override
  String get capsulesDefaultTitle => 'Capsule';

  @override
  String get capsulesDeleteCapsule => 'Delete capsule';

  @override
  String get capsulesDraftBadge => 'Unfinished';

  @override
  String get capsulesDraftContinue => 'Continue';

  @override
  String get capsulesDraftDiscard => 'Throw the unfinished capsule away';

  @override
  String capsulesDraftOpens(String date) {
    return 'opens $date';
  }

  @override
  String get capsulesDraftTitle => 'Unfinished capsule';

  @override
  String get capsulesErrorHereUnavailable =>
      'Opening only here isn\'t available yet. Choose Anywhere and try again.';

  @override
  String get capsulesErrorNoLocation => 'We could not detect your location';

  @override
  String get capsulesErrorSaveFailed => 'Failed to save capsule';

  @override
  String get capsulesErrorSavedNotSent =>
      'The capsule was saved but not sent. Tap save to try again.';

  @override
  String capsulesForFriendTitle(String name) {
    return 'A capsule for $name';
  }

  @override
  String capsulesFrameRemove(int number) {
    return 'Remove frame $number';
  }

  @override
  String get capsulesFramesHint => 'hold and drag to move';

  @override
  String get capsulesFramesTitle => 'Frames';

  @override
  String get capsulesHideReplies => 'Hide';

  @override
  String get capsulesHowAnytimeHint => 'Open it whenever you like';

  @override
  String get capsulesHowAnywhere => 'Anywhere';

  @override
  String get capsulesHowAnywhereHint => 'Wherever you are when it opens';

  @override
  String get capsulesHowHere => 'Only when I\'m back here';

  @override
  String get capsulesHowHereHint => 'Within 150 m of this spot';

  @override
  String get capsulesHowPick => 'Pick a date';

  @override
  String get capsulesHowPickHint => 'Choose a day on the calendar';

  @override
  String get capsulesHowSummaryAnytime =>
      'Opens anytime. It stays on the map where you left it.';

  @override
  String get capsulesHowSummaryAnytimeHere =>
      'Opens anytime, only within 150 m of this spot.';

  @override
  String capsulesHowSummaryDate(String date) {
    return 'Opens on $date. It stays on the map where you left it.';
  }

  @override
  String capsulesHowSummaryDateHere(String date) {
    return 'Opens on $date, only within 150 m of this spot.';
  }

  @override
  String get capsulesHowTitle => 'How does it open?';

  @override
  String get capsulesHowWhen => 'When';

  @override
  String get capsulesHowWhere => 'Where';

  @override
  String get capsulesLeaveCoAuthors => 'Remove me as co-author';

  @override
  String get capsulesLeftCoAuthors => 'You are no longer a co-author';

  @override
  String get capsulesLinkNotShared => 'This capsule is not shared with you';

  @override
  String capsulesLoopBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Loop · $count frames',
      one: 'Loop · 1 frame',
    );
    return '$_temp0';
  }

  @override
  String get capsulesLoopMark => 'Loop';

  @override
  String get capsulesMore => 'More';

  @override
  String get capsulesOpenInMonth => 'In a month';

  @override
  String get capsulesOpenInYear => 'In a year';

  @override
  String get capsulesPinBack => 'Back to where I am';

  @override
  String get capsulesPinHint =>
      'Drag the map to put the capsule on the exact spot, within 1 km.';

  @override
  String get capsulesPinTitle => 'Move the pin';

  @override
  String get capsulesPinTooFar =>
      'A capsule stays within 1 km of where you are.';

  @override
  String get capsulesPinUse => 'Put it here';

  @override
  String get capsulesQueued =>
      'Saved on your phone. It will be uploaded when you are online again.';

  @override
  String get capsulesQuickReply => 'Reply to the author';

  @override
  String get capsulesQuickReplyAttached => 'goes with your message';

  @override
  String capsulesQuickReplyHint(String name) {
    return 'Write to $name…';
  }

  @override
  String capsulesQuickReplySent(String name) {
    return 'Sent to $name';
  }

  @override
  String capsulesReactWith(String emoji) {
    return 'React with $emoji';
  }

  @override
  String get capsulesReactionFailed => 'Could not save your reaction';

  @override
  String get capsulesReply => 'Reply';

  @override
  String capsulesReplyTo(String name) {
    return 'Reply to $name';
  }

  @override
  String capsulesReplyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get capsulesReport => 'Report';

  @override
  String get capsulesReportAbuse => 'Harassment or hate';

  @override
  String get capsulesReportCapsule => 'Report capsule';

  @override
  String get capsulesReportHint =>
      'The Later team will look at it. The author is not told who reported it.';

  @override
  String get capsulesReportNudity => 'Nudity';

  @override
  String get capsulesReportOther => 'Something else';

  @override
  String get capsulesReportPrivacy => 'Private information';

  @override
  String get capsulesReportSent =>
      'Thanks for telling us. The Later team will look at it.';

  @override
  String get capsulesReportSpam => 'Spam';

  @override
  String get capsulesReportTitle => 'What is wrong with it?';

  @override
  String get capsulesReportViolence => 'Violence';

  @override
  String capsulesSeeReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'See $count replies',
      one: 'See $count reply',
    );
    return '$_temp0';
  }

  @override
  String get capsulesShare => 'Share';

  @override
  String capsulesShareMessage(String title, String link) {
    return 'A time capsule on Later: $title\n$link';
  }

  @override
  String get capsulesShowOnMap => 'Show on the map';

  @override
  String get capsulesSpeedFast => 'Fast';

  @override
  String get capsulesSpeedNormal => 'Normal';

  @override
  String get capsulesSpeedSlow => 'Slow';

  @override
  String get capsulesTo => 'To';

  @override
  String get capsulesUnsealAlmost => 'Almost…';

  @override
  String get capsulesUnsealInside => 'Something is inside';

  @override
  String get capsulesUnsealKeep => 'Keep turning…';

  @override
  String capsulesUnsealOpen(String date) {
    return 'OPEN $date';
  }

  @override
  String get capsulesUnsealPlate => 'TIME CAPSULE';

  @override
  String capsulesUnsealSealed(String date) {
    return 'SEALED $date';
  }

  @override
  String get capsulesUnsealTouch => 'Touch the cap';

  @override
  String get capsulesUnsealTurn => 'Turn it to open';

  @override
  String get capsulesUnsealTurnHint => 'Draw circles on the cap, anticlockwise';

  @override
  String get capsulesUnsealUnroll => 'Unroll it';

  @override
  String get capsulesUnsealUnrollHint => 'Pull the scroll down';

  @override
  String get capsulesWhoEveryone => 'Everyone';

  @override
  String get capsulesWhoFriends => 'Friends';

  @override
  String get capsulesWhoOnlyMe => 'Only me';

  @override
  String capsulesWith(String names) {
    return 'With $names';
  }

  @override
  String capsulesWrapFrom(String name) {
    return 'From $name';
  }

  @override
  String get capsulesWrapFromYou => 'From you';

  @override
  String get capsulesWrapOpen => 'Open the capsule';

  @override
  String capsulesWrapWaited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Waited $count days',
      one: 'Waited 1 day',
    );
    return '$_temp0';
  }

  @override
  String get capsulesYou => 'You';

  @override
  String get commonBack => 'Back';

  @override
  String get commonCancel => 'Cancel';

  @override
  String commonCharCounter(int count, int max) {
    return '$count / $max';
  }

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonErrorGeneric => 'Something went wrong. Please try again.';

  @override
  String get commonLoading => 'Loading...';

  @override
  String commonNewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new',
      one: '$count new',
    );
    return '$_temp0';
  }

  @override
  String get commonNoConnection => 'No connection. Please try again.';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonSave => 'Save';

  @override
  String get commonSearchHint => 'Search...';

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
  String get commonSlowLoading => 'Still loading. The connection looks slow.';

  @override
  String get commonTapToRetry => 'Tap to retry';

  @override
  String get commonUndo => 'Undo';

  @override
  String get commonUnknownUser => 'Unknown user';

  @override
  String get commonUnknownUsername => 'unknown';

  @override
  String get commonUntitled => 'Untitled';

  @override
  String get commonUsernameRequired => 'Please enter a username';

  @override
  String get commonUsernameRules =>
      'Use 3-30 letters, numbers, dots, dashes or underscores';

  @override
  String get commonUsernameTaken => 'Username already taken';

  @override
  String get editProfileAboutYou => 'About you';

  @override
  String get editProfileAdd => 'Add';

  @override
  String get editProfileChange => 'Change';

  @override
  String get editProfileCover => 'Cover photo';

  @override
  String get editProfileHomeTown => 'Home town';

  @override
  String get editProfileHomeTownFailed =>
      'Your home town could not be saved. Please try again.';

  @override
  String get editProfileHomeTownHint => 'Warsaw';

  @override
  String get editProfileHomeTownNote =>
      'Shown on your postcard and in your Passport.';

  @override
  String get editProfileHomeTownUpdated => 'Home town updated';

  @override
  String get editProfilePhoto => 'Your photo';

  @override
  String get editProfileStamp => 'Stamp';

  @override
  String editProfileStampValue(String shape, String colour) {
    return '$shape · $colour';
  }

  @override
  String get editProfileTitle => 'Edit profile';

  @override
  String get editProfileYourPostcard => 'Your postcard';

  @override
  String get failureNotFound => 'This item no longer exists.';

  @override
  String get failurePermission => 'You are not allowed to do that.';

  @override
  String get followersEmptyHint =>
      'People who follow your capsules show up here.';

  @override
  String get followersEmptyHintOther =>
      'People who follow their capsules show up here.';

  @override
  String get followersEmptyTitle => 'No followers yet';

  @override
  String get followingEmptyHint => 'People you follow show up here.';

  @override
  String get followingEmptyHintOther => 'People they follow show up here.';

  @override
  String get followingEmptyTitle => 'Not following anyone yet';

  @override
  String get friendsAccept => 'Accept';

  @override
  String get friendsAcceptRequestLabel => 'Accept friend request';

  @override
  String get friendsAdd => 'Add friend';

  @override
  String get friendsAddPlus => '+ Add';

  @override
  String get friendsAddTitle => 'Add friends';

  @override
  String get friendsAskedToBeFriend => 'Asked to be your friend';

  @override
  String get friendsBlock => 'Block';

  @override
  String friendsBlockConfirmBody(String name) {
    return '$name will not see your profile or capsules and cannot message you. Unblock in Settings, Blocked users.';
  }

  @override
  String friendsBlockConfirmTitle(String name) {
    return 'Block $name?';
  }

  @override
  String friendsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count friends',
      one: '1 friend',
    );
    return '$_temp0';
  }

  @override
  String get friendsDone => 'Done';

  @override
  String get friendsEdit => 'Edit';

  @override
  String get friendsEmpty => 'No friends added yet';

  @override
  String get friendsEmptyHint =>
      'Search by @username or scan a friend\'s QR code. People your friends know show up here.';

  @override
  String get friendsErrorAcceptRequest => 'Failed to accept request';

  @override
  String get friendsErrorBlock => 'Failed to block user';

  @override
  String get friendsErrorCancelRequest => 'Failed to cancel request';

  @override
  String get friendsErrorFollow => 'Failed to follow user';

  @override
  String get friendsErrorLoadUsers => 'Could not load users';

  @override
  String get friendsErrorRejectRequest => 'Failed to reject request';

  @override
  String get friendsErrorRemoveFriend => 'Failed to remove friend';

  @override
  String get friendsErrorSendRequest => 'Failed to send friend request';

  @override
  String get friendsErrorUnblock => 'Failed to unblock user';

  @override
  String get friendsErrorUnfollow => 'Failed to unfollow user';

  @override
  String get friendsFindByUsernameHint =>
      'Search by @username or scan a friend\'s QR code. People your friends know show up here.';

  @override
  String get friendsFollow => 'Follow';

  @override
  String friendsFollowRow(String name) {
    return 'Notifications about $name\'s capsules';
  }

  @override
  String get friendsFollowed =>
      'Following! You\'ll get notifications about their capsules';

  @override
  String get friendsFollowing => 'Following';

  @override
  String get friendsFriendCapsulesEmpty =>
      'Friend\'s capsules will appear here';

  @override
  String get friendsFriendCapsulesTitle => 'Friend\'s capsules';

  @override
  String get friendsFromContacts => 'From your contacts';

  @override
  String get friendsFromContactsDenied =>
      'Later needs access to your contacts for this';

  @override
  String get friendsFromContactsExplain =>
      'Later reads the email addresses in your contacts on this phone and sends only scrambled fingerprints of them. You see the people who chose to be found; nothing from your contacts is kept. Once an hour.';

  @override
  String get friendsFromContactsFailed => 'Could not look for friends now';

  @override
  String get friendsFromContactsGo => 'Look for friends';

  @override
  String get friendsFromContactsNone =>
      'None of your contacts can be found on Later yet';

  @override
  String get friendsFromContactsTooSoon =>
      'You looked a moment ago. Try again in an hour.';

  @override
  String get friendsHideSuggestionLabel => 'Hide suggestion';

  @override
  String friendsMoreFor(String name) {
    return 'More for $name';
  }

  @override
  String friendsMutualCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mutual friends',
      one: '1 mutual friend',
    );
    return '$_temp0';
  }

  @override
  String get friendsMyFriendsTitle => 'My friends';

  @override
  String get friendsMyProfile => 'My Profile';

  @override
  String get friendsNoMatches => 'No friends match your search';

  @override
  String get friendsNoRequestsHint =>
      'When someone asks to be your friend, it shows up here';

  @override
  String get friendsNoSuggestions => 'No more suggested friends';

  @override
  String get friendsNotNow => 'Not now';

  @override
  String get friendsOpenChat => 'Open chat';

  @override
  String get friendsPeopleYouMayKnow => 'People you may know';

  @override
  String friendsPinSheetCount(int pinned, int max) {
    return '$pinned of $max pinned';
  }

  @override
  String get friendsPinSheetSearch => 'Find a friend';

  @override
  String get friendsPinSheetTitle => 'Pin to your profile';

  @override
  String get friendsPinToProfile => 'Pin to my profile';

  @override
  String get friendsPinnedOnProfile => 'Pinned on your profile';

  @override
  String get friendsQrHint => 'Point at a Later code';

  @override
  String get friendsQrInvalid =>
      'Invalid QR code. Please scan a Later profile QR code.';

  @override
  String get friendsQrTitle => 'Scan QR Code';

  @override
  String get friendsReject => 'Reject';

  @override
  String get friendsRemoveAction => 'Remove';

  @override
  String friendsRemoveConfirmBody(String name) {
    return 'You can add $name again later.';
  }

  @override
  String friendsRemoveConfirmTitle(String name) {
    return 'Remove $name from friends?';
  }

  @override
  String get friendsRemoveFriend => 'Remove friend';

  @override
  String get friendsReport => 'Report';

  @override
  String get friendsRequestAccepted => 'Friend request accepted!';

  @override
  String get friendsRequestAlreadyExists => 'Friend request already exists';

  @override
  String get friendsRequestCancelled => 'Friend request cancelled';

  @override
  String get friendsRequestRejected => 'Friend request rejected';

  @override
  String get friendsRequestSent => 'Friend request sent!';

  @override
  String get friendsRequested => 'Requested';

  @override
  String get friendsRequestsEmptySubtitle =>
      'When someone asks to be your friend, it shows up here';

  @override
  String get friendsRequestsEmptyTitle => 'No requests yet';

  @override
  String friendsRequestsReceivedTabCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Received ($count)',
      zero: 'Received',
    );
    return '$_temp0';
  }

  @override
  String friendsRequestsSentTabCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sent ($count)',
      zero: 'Sent',
    );
    return '$_temp0';
  }

  @override
  String friendsRequestsTab(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Requests ($count)',
      zero: 'Requests',
    );
    return '$_temp0';
  }

  @override
  String get friendsRequestsTitle => 'Friend Requests';

  @override
  String get friendsScanTile => 'Scan a friend\'s code';

  @override
  String get friendsSearchHint => 'Find my friends';

  @override
  String get friendsSearchPeopleHint => 'Name or @username';

  @override
  String get friendsSearchResults => 'Found';

  @override
  String get friendsSendCapsule => 'Send Capsule';

  @override
  String get friendsSendRequestLabel => 'Send friend request';

  @override
  String get friendsSentByYou => 'Sent by you';

  @override
  String get friendsSentEmptySubtitle =>
      'Friend requests you send\nwill appear here';

  @override
  String get friendsSentEmptyTitle => 'No sent requests';

  @override
  String get friendsShareCardTile => 'Share your Later card';

  @override
  String get friendsShareProfile => 'Share Profile';

  @override
  String friendsShareTheirCard(String name) {
    return 'Share $name\'s card';
  }

  @override
  String get friendsSuggestedTab => 'Suggested';

  @override
  String get friendsSuggestionRemoved =>
      'Suggested friend removed from the list!';

  @override
  String get friendsThisIsYou => 'This is your account';

  @override
  String get friendsUnfollowed => 'Unfollowed successfully';

  @override
  String get friendsViewProfile => 'View Profile';

  @override
  String get historyAddToFavorites => 'Add to favorites';

  @override
  String historyAgainHint(String distance) {
    return 'You are $distance away. Walk there and the camera opens with the old photo as a faint guide, so the new one lines up with it.';
  }

  @override
  String get historyAgainHintHere =>
      'You are right here. The camera opens with the old photo as a faint guide, so the new one lines up with it.';

  @override
  String historyAgainSubtitle(String place) {
    return '$place · one place, year after year';
  }

  @override
  String get historyAllCapsulesHere => 'All capsules here';

  @override
  String get historyByTime => 'By time';

  @override
  String historyCapsulesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capsules',
      one: '1 capsule',
    );
    return '$_temp0';
  }

  @override
  String get historyChipAll => 'All';

  @override
  String historyChipCount(String label, int count) {
    return '$label $count';
  }

  @override
  String get historyChipFavourites => 'Favourites';

  @override
  String get historyChipNearMe => 'Near me';

  @override
  String get historyChipOpened => 'Opened';

  @override
  String get historyChooseSeveral => 'Choose several';

  @override
  String get historyClear => 'Clear';

  @override
  String get historyColorBlue => 'Blue';

  @override
  String get historyColorGreen => 'Green';

  @override
  String get historyColorOrange => 'Orange';

  @override
  String get historyColorPurple => 'Purple';

  @override
  String get historyColorRed => 'Red';

  @override
  String get historyColorYellow => 'Yellow';

  @override
  String get historyCreateFirst => 'Create a capsule';

  @override
  String historyDayRange(String from, String to) {
    return '$from to $to';
  }

  @override
  String historyDeleteConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count capsules?',
      one: 'Delete $count capsule?',
    );
    return '$_temp0';
  }

  @override
  String historyDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capsules deleted',
      one: '$count capsule deleted',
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
  String get historyEmpty => 'No capsules yet';

  @override
  String get historyEmptySubtitle =>
      'Take a photo, leave it at a place and choose when it opens.';

  @override
  String get historyErrorDelete => 'Could not delete capsules';

  @override
  String get historyErrorFavorites => 'Could not update favorites';

  @override
  String get historyFartherAway => 'Farther away';

  @override
  String historyFavoriteAdded(String title) {
    return '$title added to favorites';
  }

  @override
  String historyFavoriteRemoved(String title) {
    return '$title removed from favorites';
  }

  @override
  String get historyFavouritesOnly => 'Favourites only';

  @override
  String get historyFilterAny => 'Any';

  @override
  String get historyFilterButton => 'Sort and filter';

  @override
  String get historyFilterBy => 'Filter By';

  @override
  String get historyFilterFavorite => 'Favorite';

  @override
  String get historyFilterMade => 'Made';

  @override
  String get historyFilterOpens => 'It opens';

  @override
  String get historyFilterPinColour => 'Pin colour';

  @override
  String get historyFilterState => 'State';

  @override
  String get historyFilterWho => 'Who can see it';

  @override
  String historyFirstOneIn(String month) {
    return 'your first one was in $month';
  }

  @override
  String get historyGetLater => 'Get Later';

  @override
  String historyInTowns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count towns',
      one: 'in 1 town',
    );
    return '$_temp0';
  }

  @override
  String historyLastOne(String date) {
    return 'Last one $date';
  }

  @override
  String get historyLeaveCapsule => 'Leave this capsule';

  @override
  String get historyLeaveHere => 'Leave a capsule';

  @override
  String get historyLeaveToday => 'Leave one today';

  @override
  String get historyLeftToday => 'Left today';

  @override
  String get historyLoadError => 'Your capsules could not be loaded';

  @override
  String get historyLocationOff => 'Location is off';

  @override
  String get historyLocationOffHint => 'Turn it on to see what is near you';

  @override
  String get historyMadeAlone => 'By me alone';

  @override
  String get historyMadeWithFriends => 'With friends';

  @override
  String historyMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capsules found',
      one: '1 capsule found',
    );
    return '$_temp0';
  }

  @override
  String historyMatchesFor(int count, String query) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capsules for “$query”',
      one: '1 capsule for “$query”',
    );
    return '$_temp0';
  }

  @override
  String historyMonthRange(String from, String to) {
    return '$from to $to';
  }

  @override
  String historyMonthsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String get historyMostFirst => 'Most capsules first';

  @override
  String historyNearFromYou(String distance) {
    return '$distance from you';
  }

  @override
  String get historyNearestFirst => 'nearest first';

  @override
  String historyNextToOpen(String date) {
    return 'Opens next · $date';
  }

  @override
  String historyNoCapsulesIn(String months) {
    return 'No capsules: $months';
  }

  @override
  String get historyNoMatches => 'No capsules match your search';

  @override
  String get historyNoMatchesSubtitle =>
      'Try another word, or reset the filters.';

  @override
  String get historyNothingNear => 'Nothing here';

  @override
  String get historyNothingToday => 'Nothing left today yet';

  @override
  String get historyOldPhoto => 'Old photo';

  @override
  String get historyOnThisDay => 'On this day';

  @override
  String historyOnThisDayWhere(String ago, String town) {
    return '$ago, $town';
  }

  @override
  String get historyOpenCamera => 'Open the camera';

  @override
  String historyOpenYear(String year) {
    return 'Open $year';
  }

  @override
  String get historyOpenedToday => 'Opened today';

  @override
  String get historyOpensAtOnce => 'At once';

  @override
  String get historyOpensAtPlace => 'At a place';

  @override
  String get historyOpensBoth => 'Both';

  @override
  String get historyOpensOnDay => 'On a day';

  @override
  String historyOtherMonths(String year) {
    return 'Other months of $year';
  }

  @override
  String historyOtherPlaces(int count) {
    return 'Other places $count';
  }

  @override
  String get historyOtherTowns => 'Other towns';

  @override
  String get historyOtherYears => 'Other years';

  @override
  String get historyPhotosLeftAtPlaces => 'photos left at places';

  @override
  String get historyPickMonth => 'Pick a month';

  @override
  String historyPlacesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places',
      one: '1 place',
    );
    return '$_temp0';
  }

  @override
  String get historyPlacesTitle => 'My places';

  @override
  String get historyPrivacyFriends => 'Friends';

  @override
  String get historyPrivacyPrivate => 'Private';

  @override
  String get historyPrivacyPublic => 'Public';

  @override
  String historyRemoveFilter(String filter) {
    return 'Remove $filter';
  }

  @override
  String get historyRemoveFromFavorites => 'Remove from favorites';

  @override
  String get historyReset => 'Reset';

  @override
  String historyRowLeft(String date) {
    return 'left $date';
  }

  @override
  String historyRowOpened(String date) {
    return 'opened $date';
  }

  @override
  String historyRowToday(String time) {
    return 'today, $time';
  }

  @override
  String historyRowWith(String names) {
    return 'with $names';
  }

  @override
  String get historySearchHint => 'Find Capsules...';

  @override
  String historySeeAllWaiting(int count) {
    return 'See all $count waiting';
  }

  @override
  String get historySeeWaiting => 'See all waiting';

  @override
  String historySeeWholeYear(String year) {
    return 'See the whole of $year';
  }

  @override
  String historySelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      one: '$count selected',
    );
    return '$_temp0';
  }

  @override
  String get historyShareIt => 'Share it';

  @override
  String historyShareYear(String year) {
    return 'Share $year in squares';
  }

  @override
  String historyShowAllFrom(int count, String month) {
    return 'Show all $count from $month';
  }

  @override
  String historyShowAllIn(int count, String town) {
    return 'Show all $count from $town';
  }

  @override
  String historyShowAllTowns(int count) {
    return 'Show all $count towns';
  }

  @override
  String historyShowCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count capsules',
      one: 'Show 1 capsule',
    );
    return '$_temp0';
  }

  @override
  String get historyShowTheWay => 'Show the way';

  @override
  String get historySortBy => 'Sort By';

  @override
  String get historySortClosest => 'Nearest first';

  @override
  String get historySortFarthest => 'Farthest first';

  @override
  String get historySortNewest => 'Newest first';

  @override
  String get historySortOldest => 'Oldest first';

  @override
  String get historySortShortFarthest => 'Farthest';

  @override
  String get historySortShortNearest => 'Nearest';

  @override
  String get historySortShortNewest => 'Newest';

  @override
  String get historySortShortOldest => 'Oldest';

  @override
  String get historySortTitle => 'Sort and filter';

  @override
  String get historyStateOpen => 'Open';

  @override
  String historyStateOpensInOn(String time, String date) {
    return 'Opens in $time · on $date';
  }

  @override
  String historyStillWaiting(int count) {
    return '$count still waiting';
  }

  @override
  String historyStoodHere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You stood here $count years ago',
      one: 'You stood here 1 year ago',
    );
    return '$_temp0';
  }

  @override
  String historyStreakEnds(int hours) {
    return 'Ends in $hours h';
  }

  @override
  String get historyStreakKeep => 'Keep your streak';

  @override
  String historyStreakSafe(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Streak safe · $count days',
      one: 'Streak safe · 1 day',
    );
    return '$_temp0';
  }

  @override
  String get historyTakeAgain => 'Take it again';

  @override
  String get historyTakeYearPhoto => 'Take this year\'s photo';

  @override
  String get historyTapMonth => 'Tap a month to open it';

  @override
  String get historyTitle => 'My capsules';

  @override
  String get historyTodayLabel => 'Today';

  @override
  String get historyTodayOnMap => 'Open on the map';

  @override
  String get historyTodayOpenIt => 'Open it';

  @override
  String historyTodayOpens(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Waited $count days',
      one: 'Waited 1 day',
      zero: 'Opens today',
    );
    return '$_temp0';
  }

  @override
  String historyTodayYours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Waited $count days',
      one: 'Waited 1 day',
      zero: 'Yours to open',
    );
    return '$_temp0';
  }

  @override
  String historyTownsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count towns',
      one: '1 town',
    );
    return '$_temp0';
  }

  @override
  String get historyTurnOn => 'Turn on';

  @override
  String get historyUploadingLabel => 'Not sent yet';

  @override
  String get historyVisibilityFriends => 'Friends visibility';

  @override
  String get historyVisibilityPrivate => 'Private visibility';

  @override
  String get historyVisibilityPublic => 'Public visibility';

  @override
  String historyWaitingCount(int count) {
    return '$count waiting';
  }

  @override
  String historyWaitingLabel(int count) {
    return 'Waiting · $count';
  }

  @override
  String get historyWaitingLater => 'Later';

  @override
  String get historyWaitingThisMonth => 'This month';

  @override
  String get historyWaitingThisWeek => 'This week';

  @override
  String get historyWaitingTitle => 'Waiting';

  @override
  String get historyWaitingUpload => 'Waiting for connection';

  @override
  String get historyWaitingWhenThere => 'When you are there';

  @override
  String get historyWaitingWifi => 'Waiting for Wi-Fi';

  @override
  String historyWholeYear(String year) {
    return 'The whole of $year';
  }

  @override
  String historyWholeYearHint(String count) {
    return 'Every capsule of the year on one page · $count';
  }

  @override
  String historyYearInSquares(String year) {
    return '$year in squares';
  }

  @override
  String historyYearShareText(String year) {
    return 'My $year in Later';
  }

  @override
  String get historyYearToKeep => 'Your year, to keep or to share';

  @override
  String historyYearsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years ago',
      one: '1 year ago',
    );
    return '$_temp0';
  }

  @override
  String historyYearsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String get historyYouAreHere => 'You are here';

  @override
  String get laterCardBack =>
      'The back of your card: your words, your stamp and your code';

  @override
  String get laterCardPost => 'LATER POST';

  @override
  String get laterCardScanFriend => 'Scan a friend\'s code';

  @override
  String get laterCardScanMe => 'Scan to add me on Later';

  @override
  String laterCardSide(int number) {
    return 'Side $number of 2';
  }

  @override
  String get laterCardTitle => 'Your Later card';

  @override
  String get laterCardTurn => 'Tap the card to turn it over';

  @override
  String get laterCardTurnBack => 'Tap to turn it back';

  @override
  String mapCapsuleAwayKm(String km) {
    return '$km km away';
  }

  @override
  String mapCapsuleAwayMetres(int metres) {
    return '$metres m away';
  }

  @override
  String get mapCapsuleBeThere => 'Be there to open';

  @override
  String get mapCapsuleGoThere => 'Go there';

  @override
  String mapCapsuleLeftBy(String name, String date) {
    return 'Left by $name · $date';
  }

  @override
  String mapCapsuleLeftOn(String date) {
    return 'Left $date';
  }

  @override
  String get mapCapsuleLocked => 'Locked';

  @override
  String get mapCapsuleOpen => 'Open';

  @override
  String get mapCapsuleOpenAnytime => 'Open anytime';

  @override
  String get mapCapsuleOpenedOnLabel => 'Opened on';

  @override
  String get mapCapsuleOpenedToday => 'Opened today';

  @override
  String get mapCapsuleOpenedYesterday => 'Opened yesterday';

  @override
  String mapCapsuleOpensIn(String time) {
    return 'Opens in $time';
  }

  @override
  String mapCapsuleOpensOn(String date) {
    return 'Opens on $date';
  }

  @override
  String mapCapsuleOpensOnHere(String date) {
    return 'Opens on $date, here';
  }

  @override
  String get mapCapsuleUnavailable => 'This capsule is no longer available';

  @override
  String get mapCapsuleUnlockFailed => 'Couldn\'t open it. Try again.';

  @override
  String get mapCapsuleUnlockNoLocation =>
      'Your location is needed to open it here.';

  @override
  String get mapCapsuleUnlockNotYet => 'It isn\'t ready to open yet.';

  @override
  String mapCapsuleUnlockTooFar(int metres) {
    return 'You\'re $metres m away. Come within 150 m to open it.';
  }

  @override
  String get mapCapsuleWhereUnknown => 'Turn on location to see how far';

  @override
  String get mapCapsuleYouAreHere => 'You\'re here';

  @override
  String get mapCapsuleYoursToOpen => 'Yours to open';

  @override
  String get mapCompass => 'Turn the map to north';

  @override
  String get mapCreditsButton => 'Map data and credits';

  @override
  String get mapCreditsDescription =>
      'The map is made from these sources. Tap one to open it.';

  @override
  String get mapCreditsImprove => 'Improve this map';

  @override
  String get mapCreditsRenderer => 'Map rendered with MapLibre';

  @override
  String get mapCreditsTitle => 'Map data';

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
    return '${count}m';
  }

  @override
  String mapDurationSeconds(int count) {
    return '${count}s';
  }

  @override
  String get mapFilter => 'Filter the map';

  @override
  String mapFilterActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filter the map, $count choices on',
      one: 'Filter the map, 1 choice on',
    );
    return '$_temp0';
  }

  @override
  String get mapFilterColors => 'Pin colour';

  @override
  String get mapFilterFriends => 'Friends\'';

  @override
  String get mapFilterLocked => 'Opening later';

  @override
  String get mapFilterMine => 'Mine';

  @override
  String get mapFilterOpen => 'Open';

  @override
  String get mapFilterOthers => 'Everyone else\'s';

  @override
  String get mapFilterReset => 'Show everything';

  @override
  String get mapFilterState => 'Open or not';

  @override
  String get mapFilterTitle => 'On the map';

  @override
  String get mapFilterWhose => 'Whose';

  @override
  String get mapFirstCapsuleBody =>
      'Take a photo here and choose when it opens.';

  @override
  String get mapFirstCapsuleTitle => 'Leave your first capsule';

  @override
  String get mapLocationDenied =>
      'Allow location access to see capsules near you';

  @override
  String get mapLocationServiceOff =>
      'Turn on location to see capsules near you';

  @override
  String get mapLocationUnknown => 'We could not detect your location';

  @override
  String get mapMyLocation => 'My location';

  @override
  String get mapZoomIn => 'Zoom in';

  @override
  String get mapZoomOut => 'Zoom out';

  @override
  String get messagesBlockedByYou => 'You blocked this user';

  @override
  String get messagesCantSend => 'You can\'t send messages to this user';

  @override
  String get messagesCapsuleLabel => 'Capsule';

  @override
  String get messagesCapsuleUnavailable =>
      'This capsule is no longer available';

  @override
  String get messagesChatFallbackTitle => 'Chat';

  @override
  String get messagesChatOptions => 'Chat options';

  @override
  String get messagesChatsLoadError => 'Couldn\'t load your chats';

  @override
  String get messagesCheckConnection => 'Check your connection and try again';

  @override
  String get messagesChoosePhoto => 'Choose from gallery';

  @override
  String get messagesClearConfirm => 'Clear';

  @override
  String get messagesClearConfirmTitle =>
      'Are you sure you want to clear chat history?';

  @override
  String get messagesClearFailed => 'Failed to clear history';

  @override
  String get messagesCopied => 'Copied';

  @override
  String get messagesCopy => 'Copy';

  @override
  String get messagesDeleteConfirmTitle =>
      'Delete this message for both of you?';

  @override
  String get messagesDeleteFailed => 'Could not delete the message';

  @override
  String get messagesDeleteForEveryone => 'Delete for everyone';

  @override
  String get messagesDeleteForMe => 'Delete for me';

  @override
  String messagesEmptySubtitle(String name) {
    return 'Say hello to $name!';
  }

  @override
  String get messagesEmptyTitle => 'No messages yet';

  @override
  String get messagesFindChatsHint => 'Find chats';

  @override
  String messagesFindPeople(String query) {
    return 'Find people: “$query”';
  }

  @override
  String get messagesForward => 'Forward';

  @override
  String get messagesForwardTo => 'Forward to';

  @override
  String get messagesForwarded => 'Forwarded';

  @override
  String messagesForwardedTo(String name) {
    return 'Forwarded to $name';
  }

  @override
  String get messagesGroupAddPeople => 'Add people';

  @override
  String get messagesGroupCreate => 'Create';

  @override
  String get messagesGroupFailed =>
      'Something went wrong with the group. Try again.';

  @override
  String get messagesGroupHello => 'Say hello to everyone';

  @override
  String get messagesGroupInvited => 'Invited. Your friends join in a moment.';

  @override
  String get messagesGroupLeave => 'Leave group';

  @override
  String messagesGroupLeaveConfirm(String name) {
    return 'Leave “$name”? Its messages will no longer show here.';
  }

  @override
  String get messagesGroupLeft => 'You are no longer in this group';

  @override
  String messagesGroupMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String get messagesGroupMembersTitle => 'Members';

  @override
  String get messagesGroupName => 'Group name';

  @override
  String get messagesGroupNameTooLong =>
      'A group name can have at most 60 characters';

  @override
  String get messagesGroupNeedsName => 'Give the group a name';

  @override
  String get messagesGroupNeedsPeople => 'Choose at least one friend';

  @override
  String get messagesGroupRename => 'Rename group';

  @override
  String get messagesGroupSave => 'Save';

  @override
  String get messagesGroupTooMany => 'A group has at most 20 people';

  @override
  String get messagesGroupWho => 'Who is in it?';

  @override
  String get messagesInputHint => 'Write a message...';

  @override
  String get messagesLoadError => 'Couldn\'t load the messages';

  @override
  String get messagesMenuBlock => 'Block user';

  @override
  String get messagesMenuClearHistory => 'Clear history';

  @override
  String get messagesMenuMute => 'Mute notifications';

  @override
  String get messagesMenuSearch => 'Search';

  @override
  String get messagesMenuUnblock => 'Unblock user';

  @override
  String get messagesMenuUnmute => 'Unmute notifications';

  @override
  String get messagesMicPermission =>
      'Allow the microphone to send voice messages';

  @override
  String get messagesMutedToast => 'Chat muted';

  @override
  String get messagesNewChatFindFriends => 'Find friends';

  @override
  String get messagesNewChatNoFriends => 'No friends yet';

  @override
  String get messagesNewChatNoFriendsSubtitle =>
      'Add some friends to start chatting!';

  @override
  String get messagesNewChatNoMatch => 'No friends found';

  @override
  String get messagesNewChatSearchHint => 'Search friends';

  @override
  String get messagesNewChatTitle => 'New Chat';

  @override
  String get messagesNewGroup => 'New group';

  @override
  String get messagesNoChatsFound => 'No chats found';

  @override
  String get messagesNoChatsSubtitle =>
      'Tap the new message button to start chatting with friends!';

  @override
  String get messagesNoChatsTitle => 'No conversations yet';

  @override
  String get messagesNoMatchTitle => 'No messages found';

  @override
  String messagesNothingMatches(String query) {
    return 'Nothing matches \"$query\"';
  }

  @override
  String get messagesNotificationsMuted => 'Notifications muted';

  @override
  String messagesOpenCapsule(String title) {
    return 'Open capsule $title';
  }

  @override
  String messagesOpenGroup(String name) {
    return 'Open group $name';
  }

  @override
  String get messagesOpenPhoto => 'Open photo';

  @override
  String get messagesPauseVoice => 'Pause';

  @override
  String get messagesPhoto => 'Photo';

  @override
  String get messagesPhotoCaption => 'Add a caption…';

  @override
  String get messagesPhotoUnreadable => 'This picture can\'t be sent';

  @override
  String get messagesPin => 'Pin to top';

  @override
  String messagesPinLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You can pin up to $count chats',
      one: 'You can pin 1 chat',
    );
    return '$_temp0';
  }

  @override
  String get messagesPinned => 'Pinned';

  @override
  String get messagesPlayVoice => 'Play voice message';

  @override
  String get messagesQuoteGone => 'That message is no longer in this chat';

  @override
  String get messagesReactFailed => 'Could not save your reaction';

  @override
  String get messagesReceiptFailed => 'Not sent · Tap to retry';

  @override
  String get messagesReceiptRead => 'Read';

  @override
  String get messagesReceiptSending => 'Sending…';

  @override
  String get messagesReceiptSent => 'Sent';

  @override
  String get messagesRecordVoice => 'Record a voice message';

  @override
  String get messagesReport => 'Report';

  @override
  String get messagesReportFailed => 'The report could not be sent. Try again.';

  @override
  String get messagesScrollToLatest => 'Scroll to the latest message';

  @override
  String get messagesSearchHint => 'Search messages';

  @override
  String get messagesSend => 'Send';

  @override
  String get messagesSendCapsule => 'Send a capsule';

  @override
  String get messagesSendFailed => 'Failed to send message';

  @override
  String get messagesSendPhoto => 'Send a photo';

  @override
  String get messagesSignedOut => 'You are signed out';

  @override
  String messagesStartChatWith(String name) {
    return 'Start chat with $name';
  }

  @override
  String get messagesStickers => 'Stickers';

  @override
  String get messagesStickersFaces => 'Faces';

  @override
  String get messagesStickersHands => 'Hands';

  @override
  String get messagesStickersHearts => 'Hearts and parties';

  @override
  String get messagesStickersNature => 'Nature';

  @override
  String get messagesStickersPlaces => 'Places and things';

  @override
  String get messagesStickersRecent => 'Recently used';

  @override
  String get messagesTakePhoto => 'Take a photo';

  @override
  String get messagesTitle => 'My Laters';

  @override
  String get messagesToday => 'Today';

  @override
  String get messagesTooLong => 'This message is too long';

  @override
  String get messagesTyping => 'typing';

  @override
  String messagesTypingMany(int count) {
    return '$count people are typing';
  }

  @override
  String messagesTypingName(String name) {
    return '$name is typing';
  }

  @override
  String get messagesUnmutedToast => 'Chat unmuted';

  @override
  String get messagesUnpin => 'Unpin';

  @override
  String get messagesUnreadDivider => 'Unread messages';

  @override
  String get messagesViewProfile => 'View profile';

  @override
  String get messagesVoice => 'Voice message';

  @override
  String get messagesVoiceCancel => 'Cancel recording';

  @override
  String get messagesVoiceFailed => 'This voice message cannot be played';

  @override
  String get messagesVoiceRecording => 'Recording';

  @override
  String get messagesVoiceSend => 'Send voice message';

  @override
  String get messagesVoiceTooShort => 'Too short to send';

  @override
  String get messagesYesterday => 'Yesterday';

  @override
  String messagesYouPrefix(String message) {
    return 'You: $message';
  }

  @override
  String get momentsAchievementLabel => 'Achievement unlocked';

  @override
  String momentsAchievementMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'and $count more',
      one: 'and 1 more',
    );
    return '$_temp0';
  }

  @override
  String get momentsStreakBody => 'A capsule every day. See you tomorrow!';

  @override
  String get momentsStreakLabel => 'Your streak grows';

  @override
  String get navMap => 'Map';

  @override
  String get navMessages => 'Messages';

  @override
  String get navMyCapsules => 'My capsules';

  @override
  String get navNewCapsule => 'New capsule';

  @override
  String get navProfile => 'Profile';

  @override
  String notificationsAchievementBody(String name) {
    return '$name: you unlocked a new achievement';
  }

  @override
  String notificationsCapsuleBody(String name) {
    return '$name created a new capsule';
  }

  @override
  String notificationsCapsuleOpenBody(String title, String name) {
    return 'The capsule “$title” from $name is open';
  }

  @override
  String notificationsCapsuleReadyBody(
    String title,
    String name,
    String place,
  ) {
    return 'The capsule “$title” from $name is ready. It\'s waiting in $place';
  }

  @override
  String notificationsCapsuleReadyHereBody(String title, String name) {
    return 'The capsule “$title” from $name is ready. It\'s waiting where it was left';
  }

  @override
  String get notificationsChannelActivity => 'Activity';

  @override
  String get notificationsChannelActivityDescription =>
      'Followers, friend requests, reactions, comments and new capsules';

  @override
  String get notificationsChannelActivityNoVibration =>
      'Activity (no vibration)';

  @override
  String get notificationsChannelActivitySilent => 'Activity (silent)';

  @override
  String get notificationsChannelActivitySilentDescription =>
      'Activity, without sound or vibration';

  @override
  String get notificationsChannelMessages => 'Messages';

  @override
  String get notificationsChannelMessagesDescription =>
      'New messages from your friends';

  @override
  String get notificationsChannelMessagesNoVibration =>
      'Messages (no vibration)';

  @override
  String get notificationsChannelMessagesSilent => 'Messages (silent)';

  @override
  String get notificationsChannelMessagesSilentDescription =>
      'New messages, without sound or vibration';

  @override
  String get notificationsChannelOther => 'Other notifications';

  @override
  String get notificationsChannelOtherDescription =>
      'Other notifications from Later';

  @override
  String get notificationsCoAuthorAccepted => 'You are a co-author now';

  @override
  String get notificationsCoAuthorAnswerFailed =>
      'Could not save your answer. Try again.';

  @override
  String notificationsCoAuthorBody(String name) {
    return '$name made a capsule with you';
  }

  @override
  String get notificationsCoAuthorDeclined => 'Declined';

  @override
  String notificationsCoAuthorInviteBody(String name) {
    return '$name wants to add you as a co-author';
  }

  @override
  String notificationsCommentBody(String name) {
    return '$name commented on your capsule';
  }

  @override
  String notificationsCommentBodyWithText(String name, String text) {
    return '$name commented: $text';
  }

  @override
  String notificationsDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '${count}d ago',
      one: '${count}d ago',
    );
    return '$_temp0';
  }

  @override
  String notificationsDeleteConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count notifications?',
      one: 'Delete $count notification?',
    );
    return '$_temp0';
  }

  @override
  String notificationsDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notifications deleted',
      one: '$count notification deleted',
    );
    return '$_temp0';
  }

  @override
  String get notificationsEarlier => 'Earlier';

  @override
  String get notificationsEmptyAll =>
      'Your notifications and activity will appear here';

  @override
  String get notificationsEmptyCapsules =>
      'Reactions, comments and opened capsules will appear here';

  @override
  String get notificationsEmptyFriends =>
      'New followers and friends will appear here';

  @override
  String get notificationsEmptyPlaces =>
      'Capsules waiting for you at their places will appear here';

  @override
  String get notificationsEmptyTitle => 'Nothing new yet';

  @override
  String get notificationsFilterCapsules => 'Capsules';

  @override
  String get notificationsFilterFriends => 'Friends';

  @override
  String get notificationsFilterPlaces => 'Places';

  @override
  String get notificationsFollowBack => 'Follow back';

  @override
  String notificationsFollowBody(String name) {
    return '$name started following you';
  }

  @override
  String notificationsFriendAcceptedBody(String name) {
    return '$name accepted your friend request';
  }

  @override
  String notificationsFriendRequestBody(String name) {
    return '$name wants to be your friend';
  }

  @override
  String notificationsFriendRequests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count friend requests',
      one: '$count friend request',
    );
    return '$_temp0';
  }

  @override
  String get notificationsFromLater => 'From the Later team';

  @override
  String notificationsHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '${count}h ago',
      one: '${count}h ago',
    );
    return '$_temp0';
  }

  @override
  String get notificationsJustNow => 'Just now';

  @override
  String get notificationsMarkAsRead => 'Mark as read';

  @override
  String notificationsMarkedRead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notifications marked as read',
      one: '$count notification marked as read',
    );
    return '$_temp0';
  }

  @override
  String notificationsMessageBody(String name) {
    return '$name sent you a message';
  }

  @override
  String notificationsMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '${count}m ago',
      one: '${count}m ago',
    );
    return '$_temp0';
  }

  @override
  String get notificationsNowFriends => 'You are friends now';

  @override
  String notificationsReactionBody(String name) {
    return '$name reacted to your capsule';
  }

  @override
  String notificationsReactionBodyWithTitle(String name, String title) {
    return '$name reacted to your capsule “$title”';
  }

  @override
  String notificationsReplyBody(String name) {
    return '$name replied to you';
  }

  @override
  String notificationsReplyBodyWithText(String name, String text) {
    return '$name replied: $text';
  }

  @override
  String notificationsRequestNamesMore(String first, String second, int count) {
    return '$first, $second and $count more';
  }

  @override
  String notificationsRequestNamesTwo(String first, String second) {
    return '$first and $second';
  }

  @override
  String notificationsSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      one: '$count selected',
    );
    return '$_temp0';
  }

  @override
  String get notificationsTabAll => 'All';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsToday => 'Today';

  @override
  String get notificationsTypeAchievement => 'Achievement';

  @override
  String get notificationsTypeCapsule => 'New Capsule';

  @override
  String get notificationsTypeCapsuleNearby => 'Capsule Nearby';

  @override
  String get notificationsTypeCapsuleOpen => 'Capsule Open';

  @override
  String get notificationsTypeCapsuleReady => 'Capsule Ready';

  @override
  String get notificationsTypeCoAuthor => 'Made Together';

  @override
  String get notificationsTypeCoAuthorInvite => 'Co-author Request';

  @override
  String get notificationsTypeComment => 'New Comment';

  @override
  String get notificationsTypeFollow => 'New Follower';

  @override
  String get notificationsTypeFriendAccepted => 'New Friend';

  @override
  String get notificationsTypeFriendRequest => 'Friend Request';

  @override
  String get notificationsTypeMessage => 'New Message';

  @override
  String get notificationsTypeNewCountry => 'New Country';

  @override
  String get notificationsTypeOther => 'Notification';

  @override
  String get notificationsTypeReaction => 'New Reaction';

  @override
  String get notificationsTypeReply => 'New Reply';

  @override
  String notificationsUnreadBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread notifications',
      one: '$count unread notification',
    );
    return '$_temp0';
  }

  @override
  String get passportBothNote => 'both:';

  @override
  String get passportCapsShort => 'CAPS';

  @override
  String get passportCapsulesLabel => 'CAPSULES';

  @override
  String passportCapsulesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capsules left',
      one: '1 capsule left',
    );
    return '$_temp0';
  }

  @override
  String passportCapsulesThereNow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capsules there now',
      one: '1 capsule there now',
      zero: 'No capsules there now',
    );
    return '$_temp0';
  }

  @override
  String passportCountriesInCommon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count countries in common',
      one: '1 country in common',
      zero: 'No countries in common yet',
    );
    return '$_temp0';
  }

  @override
  String get passportCountriesLabel => 'COUNTRIES';

  @override
  String get passportCountryLabel => 'COUNTRY';

  @override
  String get passportCoverBrand => 'LATER';

  @override
  String get passportCoverTitle => 'PASSPORT';

  @override
  String get passportEmptyBody =>
      'Leave a capsule in a town and its stamp is pressed right here.';

  @override
  String passportEmptyFriend(String name) {
    return '$name has no stamps yet.';
  }

  @override
  String get passportEmptyHint => 'Your passport grows a page at a time';

  @override
  String get passportEmptySub =>
      'Every town gets its own stamp. Every country gets a visa.';

  @override
  String get passportEmptyTitle => 'Your first stamp';

  @override
  String get passportFirstEntry => 'FIRST ENTRY';

  @override
  String get passportFirstStamp => 'FIRST STAMP';

  @override
  String get passportFirstVisitLabel => 'FIRST VISIT';

  @override
  String passportFirstVisitOn(String date) {
    return 'first visit $date';
  }

  @override
  String passportFriendHint(String name) {
    return 'Swipe for $name\'s own pages';
  }

  @override
  String get passportGivenNames => 'GIVEN NAMES';

  @override
  String get passportHomeTown => 'HOME TOWN';

  @override
  String get passportLastVisit => 'LAST VISIT';

  @override
  String get passportMakeCapsule => 'Leave a capsule';

  @override
  String get passportMostInOneTown => 'MOST CAPSULES IN ONE TOWN';

  @override
  String get passportName => 'NAME';

  @override
  String get passportNewLabel => 'NEW';

  @override
  String get passportNewStamp => 'new!';

  @override
  String get passportNothingShared => 'No towns in common yet';

  @override
  String get passportOpenCapsules => 'Open capsules';

  @override
  String get passportPhotoLabel => 'PASSPORT · PASZPORT';

  @override
  String get passportSeeOnMap => 'See on map';

  @override
  String get passportShare => 'Share this page';

  @override
  String get passportShareText => 'A page from a Later passport';

  @override
  String get passportSignature => 'HOLDER\'S SIGNATURE';

  @override
  String passportStampFirstIn(String country, String date) {
    return 'First capsule in $country on $date';
  }

  @override
  String get passportStampsHint => 'Tap a stamp · swipe to turn';

  @override
  String get passportSurname => 'SURNAME';

  @override
  String get passportSwipeHint => 'Swipe to turn the page';

  @override
  String get passportTapToOpen => 'Tap or swipe to open';

  @override
  String get passportTiltHint => 'Tilt: the laminate shines · swipe to turn';

  @override
  String passportTogetherLabel(String name) {
    return 'YOU & $name';
  }

  @override
  String get passportTownsLabel => 'TOWNS';

  @override
  String get passportUsername => 'USERNAME';

  @override
  String get passportVisa => 'VISA';

  @override
  String get passportVisasHint => 'Tap a visa to see its towns';

  @override
  String get passportVisasLabel => 'VISAS';

  @override
  String get passportYearInLater => 'A YEAR IN LATER';

  @override
  String get passportYearLabel => 'YOUR YEAR';

  @override
  String get passportYou => 'YOU';

  @override
  String get placeNoLocation => 'No location';

  @override
  String get placeUnknown => 'Unknown location';

  @override
  String get placesLeaveCapsule => 'Leave a capsule';

  @override
  String placesNearbyBody(int metres) {
    return 'It\'s $metres m away. Hold to open it there.';
  }

  @override
  String placesNearbyTitle(String title) {
    return 'You\'re near $title';
  }

  @override
  String get placesWelcomeBody =>
      'You\'ve been here for 2 hours. Leave a memory?';

  @override
  String placesWelcomeTitle(String country) {
    return 'Welcome to $country';
  }

  @override
  String get profileAboutPrompt => 'Add a few words about you';

  @override
  String get profileAddCover => 'Add a cover photo';

  @override
  String get profileAddFriends => 'Add friends';

  @override
  String get profileAllAchievements => 'All achievements';

  @override
  String get profileBackgroundDelete => 'Delete background picture';

  @override
  String get profileBackgroundTitle => 'Background picture';

  @override
  String get profileBackgroundUpdated =>
      'Background picture updated successfully!';

  @override
  String profileCapsulesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capsules',
      one: '1 capsule',
    );
    return '$_temp0';
  }

  @override
  String profileCapsulesLine(int places, int together) {
    String _temp0 = intl.Intl.pluralLogic(
      places,
      locale: localeName,
      other: 'in $places places',
      one: 'in 1 place',
    );
    return '$_temp0 · $together made with friends';
  }

  @override
  String get profileChoosePinned => 'Choose pinned friends';

  @override
  String get profileCopyLink => 'Copy Link';

  @override
  String profileCountries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count countries',
      one: '1 country',
    );
    return '$_temp0';
  }

  @override
  String profileCountriesTowns(String countries, String towns) {
    return '$countries · $towns';
  }

  @override
  String get profileCoverSeenBy => 'Everyone who opens your profile sees it';

  @override
  String get profileErrorCopyLink => 'Failed to copy link';

  @override
  String get profileErrorDeleteBackground =>
      'Failed to delete background picture';

  @override
  String get profileErrorDeletePicture => 'Failed to delete profile picture';

  @override
  String get profileErrorShare => 'Failed to share profile';

  @override
  String get profileErrorUploadBackground =>
      'Failed to upload background picture';

  @override
  String get profileErrorUploadPicture => 'Failed to upload profile picture';

  @override
  String profileFollowers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count followers',
      one: '1 follower',
    );
    return '$_temp0';
  }

  @override
  String profileFollowing(int count) {
    return '$count following';
  }

  @override
  String profileFriendCapsules(String name) {
    return '$name\'s capsules';
  }

  @override
  String profileFriendPassport(String name) {
    return '$name\'s Passport';
  }

  @override
  String get profileFriendsSection => 'Friends';

  @override
  String get profileImageFromGallery => 'Choose from gallery';

  @override
  String get profileImageTakePhoto => 'Take a photo';

  @override
  String get profileLinkCopied => 'Link copied to clipboard!';

  @override
  String profileMutualFriendsNames(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count friends in common: $names',
      one: '1 friend in common: $names',
    );
    return '$_temp0';
  }

  @override
  String get profileMyCapsules => 'My capsules';

  @override
  String get profileMyFriends => 'My friends';

  @override
  String get profileNewCapsule => 'New capsule';

  @override
  String get profileNoCapsules => 'No capsules yet';

  @override
  String get profileNoCapsulesHint => 'Your first one will show up here';

  @override
  String get profileNoFriends => 'You have no friends yet';

  @override
  String get profileNoFriendsAction => 'Find people you know';

  @override
  String get profileOpenMap => 'Open the map';

  @override
  String get profilePictureDelete => 'Delete profile icon';

  @override
  String get profilePictureTitle => 'Profile picture';

  @override
  String get profilePictureUpdated => 'Profile picture updated successfully!';

  @override
  String get profilePin => 'Pin';

  @override
  String profilePinLimit(int count) {
    return 'Up to $count pinned friends';
  }

  @override
  String profilePinned(String name) {
    return '$name pinned';
  }

  @override
  String get profilePinnedUpdated => 'Pinned friends updated successfully!';

  @override
  String get profilePlacesSection => 'Places';

  @override
  String get profilePostcardOpen => 'Pull down to see the whole photo';

  @override
  String get profileQuickCapsule => 'Send a capsule';

  @override
  String get profileQuickMessage => 'Message';

  @override
  String get profileShare => 'Share';

  @override
  String profileShareMessage(String name, String link) {
    return 'Check out $name on Later!\n$link';
  }

  @override
  String profileShareSubject(String name) {
    return 'Connect with $name on Later';
  }

  @override
  String profileStampLabel(String name) {
    return '$name\'s stamp';
  }

  @override
  String get profileStampsHint => 'Stamps come with your capsules';

  @override
  String profileTowns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count towns',
      one: '1 town',
    );
    return '$_temp0';
  }

  @override
  String profileUnpinned(String name) {
    return '$name unpinned';
  }

  @override
  String get profileUpdating => 'Updating...';

  @override
  String get profileVerified => 'Verified account';

  @override
  String get profileViewFull => 'View full';

  @override
  String get profileViewPhoto => 'View photo';

  @override
  String get profileViewProfile => 'View profile page';

  @override
  String get settingsAbout => 'About me';

  @override
  String get settingsAboutDescription =>
      'A few words under your name, for everyone who opens your profile.';

  @override
  String get settingsAboutHint => 'Collecting sunsets since 2019';

  @override
  String get settingsAboutLater => 'About Later';

  @override
  String get settingsAboutLicenses => 'Open-source licenses';

  @override
  String get settingsAboutOpenFailed => 'Could not open the page.';

  @override
  String get settingsAboutPrivacy => 'Privacy policy';

  @override
  String get settingsAboutTerms => 'Terms of use';

  @override
  String settingsAboutTooLong(int count) {
    return 'At most $count characters';
  }

  @override
  String get settingsAboutUpdated => 'About me updated';

  @override
  String get settingsAboutVersion => 'Version';

  @override
  String get settingsAboutVersionUnknown => 'unknown';

  @override
  String get settingsAppPermissions => 'App permissions';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsAppearanceDescription => 'How Later looks on this phone';

  @override
  String settingsBlockedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count blocked',
      one: '$count blocked',
    );
    return '$_temp0';
  }

  @override
  String get settingsBlockedDescription =>
      'They cannot message you or send you friend requests';

  @override
  String get settingsBlockedEmpty => 'Nobody is blocked';

  @override
  String get settingsBlockedEmptyHint =>
      'Block someone from their profile\nor from a chat';

  @override
  String get settingsBlockedNobody => 'Nobody';

  @override
  String get settingsBlockedUsers => 'Blocked users';

  @override
  String get settingsCameraBack => 'Back camera';

  @override
  String get settingsCameraFooter =>
      'The camera that opens when you create a capsule.';

  @override
  String get settingsCameraFront => 'Front camera';

  @override
  String get settingsDataAndStorage => 'Data and storage';

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String get settingsDeleteButton => 'Delete my account';

  @override
  String get settingsDeleteConfirm =>
      'Delete your account? This cannot be undone.';

  @override
  String get settingsDeleteDescription =>
      'This removes your account and everything in it';

  @override
  String get settingsDeleteNote =>
      'Deleting your account removes your profile, pictures, capsules, chats, friends and followers. Your friends will no longer see you or your messages. This cannot be undone.';

  @override
  String get settingsDeletedAccount => 'Deleted account';

  @override
  String get settingsDeviceDescription =>
      'How Later looks and works on this phone';

  @override
  String get settingsDownloadData => 'Download my data';

  @override
  String get settingsDownloadDataFailed => 'Could not prepare your data';

  @override
  String get settingsDownloadDataHint =>
      'Your profile, settings, capsules, friends and chats as one file (photos as links).';

  @override
  String get settingsEmail => 'Email';

  @override
  String settingsEmailDescription(String email) {
    return 'You sign in to Later with $email';
  }

  @override
  String settingsEmailGoogleDescription(String email) {
    return 'You sign in with Google as $email';
  }

  @override
  String get settingsEmailGoogleNote =>
      'Your email comes from your Google account. To use another one, change it in your Google account.';

  @override
  String settingsEmailLinkSent(String newEmail, String currentEmail) {
    return 'We sent a link to $newEmail. Open it to confirm: your email changes then. Until you do, keep signing in with $currentEmail.';
  }

  @override
  String get settingsEmailNewHint => 'New email';

  @override
  String get settingsEmailSendLink => 'Send confirmation link';

  @override
  String get settingsErrorChatUpdateFailed => 'Could not update the chat.';

  @override
  String get settingsErrorCouldNotSave => 'Could not save. Please try again.';

  @override
  String get settingsErrorCurrentPassword =>
      'Please enter your current password.';

  @override
  String get settingsErrorEnterName => 'Please enter your name.';

  @override
  String get settingsErrorEnterNewName => 'Please enter a new name!';

  @override
  String get settingsErrorEnterNewUsername => 'Please enter a new username!';

  @override
  String get settingsErrorEnterPassword => 'Please enter your password.';

  @override
  String get settingsErrorInvalidEmail => 'Please enter a valid email address.';

  @override
  String get settingsErrorNameFailed => 'Failed to update name!';

  @override
  String get settingsErrorPasswordSame =>
      'The new password is the same as the current one.';

  @override
  String settingsErrorPasswordTooShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The new password needs at least $count characters.',
      one: 'The new password needs at least $count character.',
    );
    return '$_temp0';
  }

  @override
  String get settingsErrorPasswordsMismatch =>
      'The new passwords do not match.';

  @override
  String get settingsErrorSameEmail => 'This is already your email.';

  @override
  String get settingsErrorSaveFailed => 'Could not save settings.';

  @override
  String get settingsErrorSignInAgain => 'Please sign in again.';

  @override
  String get settingsErrorUsernameFailed => 'Failed to update username!';

  @override
  String get settingsFaqBlockAnswer =>
      'Block them from their profile or from the chat menu. You can unblock them in Settings > Blocked users.';

  @override
  String get settingsFaqBlockQuestion => 'How do I stop someone contacting me?';

  @override
  String get settingsFaqCapsuleAnswer =>
      'A photo with a title and a note, pinned on the map where you made it. You can set a date: until then the capsule stays locked.';

  @override
  String get settingsFaqCapsuleQuestion => 'What is a capsule?';

  @override
  String get settingsFaqDeleteAnswer =>
      'Settings > Delete account. Everything you made is removed and cannot be brought back.';

  @override
  String get settingsFaqDeleteQuestion => 'How do I delete my account?';

  @override
  String get settingsFaqFriendsAnswer =>
      'Search by username in Friends, scan their QR code, or share your profile link from your profile.';

  @override
  String get settingsFaqFriendsQuestion => 'How do I add friends?';

  @override
  String get settingsFaqNotificationsAnswer =>
      'Check Settings > Notifications: the phone must allow Later to notify you, and push notifications must be on. Quiet hours and muted chats also keep pushes silent.';

  @override
  String get settingsFaqNotificationsQuestion => 'I do not get notifications';

  @override
  String get settingsFaqVisibilityAnswer =>
      'You choose when you create one: only you (Private), your friends (Friends) or everyone (Public).';

  @override
  String get settingsFaqVisibilityQuestion => 'Who can see my capsules?';

  @override
  String get settingsGoogleConfirmsNote =>
      'Google confirms it is you: pick your account when asked.';

  @override
  String get settingsHelp => 'Help';

  @override
  String settingsHelpContactFooter(String email) {
    return 'Emails from the app include your app version and phone. You can also write to $email.';
  }

  @override
  String get settingsHelpContactSupport => 'Contact support';

  @override
  String get settingsHelpCopied => 'Copied. Paste it into your message to us.';

  @override
  String get settingsHelpCopyInfo => 'Copy app information';

  @override
  String get settingsHelpDescription => 'Answers and ways to reach us';

  @override
  String settingsHelpNoEmailApp(String email) {
    return 'No email app found. Write to $email';
  }

  @override
  String get settingsHelpReportProblem => 'Report a problem';

  @override
  String get settingsHelpSubjectProblem => 'Later: problem report';

  @override
  String get settingsHelpSubjectQuestion => 'Later: question';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageDescription =>
      'The language of the app and of your notifications';

  @override
  String get settingsLanguageFooter =>
      'Notifications from Later arrive in this language too.';

  @override
  String get settingsLanguageSystem => 'Phone\'s language';

  @override
  String settingsLanguageSystemHint(String language) {
    return 'Now: $language';
  }

  @override
  String get settingsLogOut => 'Log out';

  @override
  String get settingsLogOutConfirm => 'Are you sure you want to log out?';

  @override
  String get settingsMapAndCamera => 'Map and camera';

  @override
  String get settingsMapData => 'Map data and licenses';

  @override
  String get settingsMapLookHybrid => 'Satellite with labels';

  @override
  String get settingsMapLookSatellite => 'Satellite';

  @override
  String get settingsMapLookStandard => 'Standard';

  @override
  String get settingsName => 'Name';

  @override
  String get settingsNameDescription =>
      'This is how you will be shown on Later, pick a name wisely, so your friends know you by';

  @override
  String get settingsNameHint => 'Enter new name';

  @override
  String get settingsNameUpdated => 'Name updated successfully!';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsNotificationsAchievements => 'Achievements';

  @override
  String get settingsNotificationsAllow => 'Allow notifications';

  @override
  String get settingsNotificationsBlockedFooter =>
      'Your phone does not let Later show notifications, so none arrive whatever you choose below.';

  @override
  String get settingsNotificationsCapsules => 'New capsules';

  @override
  String get settingsNotificationsCapsulesHint =>
      'From people you follow with notifications on';

  @override
  String get settingsNotificationsComments => 'Comments';

  @override
  String get settingsNotificationsCommentsHint =>
      'On your capsules and replies to you';

  @override
  String get settingsNotificationsDescription =>
      'Choose what Later tells you about';

  @override
  String get settingsNotificationsFollowers => 'New followers';

  @override
  String get settingsNotificationsFriendRequests => 'Friend requests';

  @override
  String get settingsNotificationsFriendRequestsHint => 'Received and accepted';

  @override
  String get settingsNotificationsMessages => 'Messages';

  @override
  String get settingsNotificationsMuteHint =>
      'Mute a single chat from its menu in Messages.';

  @override
  String get settingsNotificationsNews => 'News from Later';

  @override
  String get settingsNotificationsNewsHint =>
      'Rare announcements from the team';

  @override
  String get settingsNotificationsOff => 'Off';

  @override
  String get settingsNotificationsOffInPhone => 'Off in your phone settings';

  @override
  String get settingsNotificationsOn => 'On';

  @override
  String get settingsNotificationsPreview => 'Show message text';

  @override
  String get settingsNotificationsPreviewOff =>
      'Pushes say \"New message\" only';

  @override
  String get settingsNotificationsPush => 'Push notifications';

  @override
  String get settingsNotificationsPushOff => 'You get no pushes from Later';

  @override
  String get settingsNotificationsReactions => 'Reactions';

  @override
  String get settingsNotificationsSound => 'Sound and vibration';

  @override
  String get settingsNotificationsStreak => 'Streak reminder';

  @override
  String get settingsNotificationsVibrate => 'Vibration';

  @override
  String get settingsNotificationsVibrateNeedsSound => 'Comes with the sound';

  @override
  String get settingsPassword => 'Password';

  @override
  String get settingsPasswordChanged => 'Password changed';

  @override
  String get settingsPasswordConfirmsNote =>
      'Your password confirms it is you.';

  @override
  String get settingsPasswordCurrent => 'Current password';

  @override
  String get settingsPasswordDescription =>
      'Choose a password you do not use anywhere else';

  @override
  String get settingsPasswordForgot => 'Forgot your password?';

  @override
  String get settingsPasswordGoogleDescription => 'You sign in with Google';

  @override
  String get settingsPasswordGoogleNote =>
      'Your account has no Later password: Google confirms it is you. Change your password in your Google account.';

  @override
  String settingsPasswordNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'New password ($count+ characters)',
      one: 'New password ($count+ character)',
    );
    return '$_temp0';
  }

  @override
  String get settingsPasswordRepeat => 'Repeat new password';

  @override
  String get settingsPasswordResetFailed =>
      'Could not send the link. Please try again.';

  @override
  String settingsPasswordResetSent(String email) {
    return 'We sent a reset link to $email';
  }

  @override
  String get settingsPermissionCamera => 'Camera';

  @override
  String get settingsPermissionCameraDescription =>
      'Access camera to create time capsules';

  @override
  String get settingsPermissionDenied => 'Denied';

  @override
  String get settingsPermissionGranted => 'Granted';

  @override
  String get settingsPermissionLimited => 'Limited';

  @override
  String get settingsPermissionLocation => 'Location';

  @override
  String get settingsPermissionLocationDescription =>
      'Find capsules nearby and location-based features';

  @override
  String get settingsPermissionNotificationsDescription =>
      'Receive updates about followers and capsules';

  @override
  String get settingsPermissionOpenSettings => 'Open Settings';

  @override
  String get settingsPermissionPermanentlyDenied => 'Permanently Denied';

  @override
  String get settingsPermissionProvisional => 'Provisional';

  @override
  String get settingsPermissionRequiredBody =>
      'This permission has been permanently denied. Please enable it in your device settings.';

  @override
  String get settingsPermissionRequiredTitle => 'Permission Required';

  @override
  String get settingsPermissionRestricted => 'Restricted';

  @override
  String get settingsPermissionRevokeBody =>
      'To revoke this permission, you need to go to your device settings. This will disable the related features in the app.';

  @override
  String get settingsPermissionRevokeTitle => 'Revoke Permission';

  @override
  String get settingsPermissionsDescription =>
      'What Later may use on this phone';

  @override
  String get settingsPhotoQualityHigh => 'High (sharper, larger)';

  @override
  String get settingsPhotoQualityStandard => 'Standard (sent faster)';

  @override
  String get settingsPlacesAlwaysContinue => 'Continue';

  @override
  String get settingsPlacesAlwaysDenied =>
      'Allow location “All the time” in Settings to turn this on.';

  @override
  String get settingsPlacesAlwaysMessage =>
      'To tell you about capsules and countries while Later is closed, Android must let it use your location all the time. Choose “Allow all the time” next.';

  @override
  String get settingsPlacesAlwaysTitle => 'Location all the time';

  @override
  String get settingsPlacesCountry => 'Welcome to a new country';

  @override
  String get settingsPlacesCountryHint =>
      'After two hours in a country you\'re visiting';

  @override
  String get settingsPlacesFooter =>
      'Your phone checks where it is about every half hour, even when Later is closed. Later doesn\'t save or share your location.';

  @override
  String get settingsPlacesNearby => 'Capsules near you';

  @override
  String get settingsPlacesNearbyHint => 'Within 200 m of one you can open';

  @override
  String get settingsPlacesThisPhoneOnly => 'This phone only';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsPrivacyAchievements => 'Show my achievements';

  @override
  String get settingsPrivacyAchievementsHint =>
      'Friends see them on your profile';

  @override
  String get settingsPrivacyApproximate => 'Approximate location';

  @override
  String get settingsPrivacyApproximateHint =>
      'Places new capsules within about a kilometre, not at the exact spot';

  @override
  String get settingsPrivacyDescription =>
      'What others see and what new capsules start with';

  @override
  String get settingsPrivacyFindByContacts => 'Found by people with my email';

  @override
  String get settingsPrivacyFindByContactsHint =>
      'People with your email in their contacts may see you as a suggestion. Only a fingerprint of a confirmed address is stored.';

  @override
  String get settingsPrivacyFindByName => 'Find me by name';

  @override
  String get settingsPrivacyFindByNameHint =>
      'People can search for your name. By username they always can.';

  @override
  String get settingsPrivacyNewCapsulesFooter =>
      'You can change both for each capsule when you create it.';

  @override
  String get settingsPrivacyReadReceipts => 'Read receipts';

  @override
  String get settingsPrivacyReadReceiptsHint =>
      'Turned off, friends do not see when you have read their messages, and you do not see theirs';

  @override
  String get settingsQuietFrom => 'Quiet from';

  @override
  String get settingsQuietHours => 'Quiet hours';

  @override
  String get settingsQuietHoursFooter =>
      'No pushes during these hours. Messages still arrive in the app.';

  @override
  String get settingsQuietHoursFrom => 'From';

  @override
  String get settingsQuietHoursUntil => 'Until';

  @override
  String get settingsQuietUntil => 'Quiet until';

  @override
  String get settingsSaveToGallery => 'Save capsule photos to the gallery';

  @override
  String get settingsSaveToGalleryHint =>
      'In Pictures/Later, once the capsule is made.';

  @override
  String get settingsSectionAccount => 'MY ACCOUNT';

  @override
  String get settingsSectionCamera => 'CAMERA';

  @override
  String get settingsSectionContact => 'CONTACT';

  @override
  String get settingsSectionDistances => 'DISTANCES';

  @override
  String get settingsSectionHow => 'HOW';

  @override
  String get settingsSectionMap => 'MAP';

  @override
  String get settingsSectionMoreActivity => 'ACTIVITY';

  @override
  String get settingsSectionNewCapsules => 'NEW CAPSULES';

  @override
  String get settingsSectionNotificationsPrivacy => 'NOTIFICATIONS AND PRIVACY';

  @override
  String get settingsSectionNotifyAbout => 'NOTIFY ME ABOUT';

  @override
  String get settingsSectionPhotos => 'PHOTOS';

  @override
  String get settingsSectionPlaces => 'PLACES';

  @override
  String get settingsSectionQuestions => 'QUESTIONS';

  @override
  String get settingsSectionQuietHours => 'QUIET HOURS';

  @override
  String get settingsSectionSize => 'SIZE';

  @override
  String get settingsSectionSnowAmount => 'AMOUNT';

  @override
  String get settingsSectionSnowSpeed => 'SPEED';

  @override
  String get settingsSectionStreak => 'STREAK';

  @override
  String get settingsSectionSupport => 'SUPPORT';

  @override
  String get settingsSectionTheme => 'THEME';

  @override
  String get settingsSectionThisPhone => 'THIS PHONE';

  @override
  String get settingsSectionVisibility => 'WHAT OTHERS SEE';

  @override
  String get settingsSignInEmail => 'Email and password';

  @override
  String get settingsSignInMethods => 'Sign-in methods';

  @override
  String get settingsSizeFooter =>
      'Makes everything on screen smaller or larger, text included.';

  @override
  String get settingsSizeLarge => 'Large';

  @override
  String get settingsSizeSmall => 'Small';

  @override
  String get settingsSizeStandard => 'Standard';

  @override
  String get settingsSnow => 'Snow';

  @override
  String get settingsSnowAmountAuto => 'Auto';

  @override
  String get settingsSnowAmountAutoHint =>
      'As much as this phone can show smoothly';

  @override
  String get settingsSnowAmountHeavy => 'Heavy';

  @override
  String get settingsSnowAmountLight => 'Light';

  @override
  String get settingsSnowAmountNormal => 'Normal';

  @override
  String get settingsSnowDescription =>
      'Falls from 1 December to the end of February';

  @override
  String get settingsSnowMotionReduced =>
      'Your phone is set to reduce animations, so no snow falls.';

  @override
  String get settingsSnowMovement => 'React to phone movement';

  @override
  String get settingsSnowMovementHint =>
      'Tilt your phone and the snow goes with it. Uses a little more battery.';

  @override
  String get settingsSnowOff => 'Off';

  @override
  String get settingsSnowOn => 'On';

  @override
  String get settingsSnowPilesUp => 'Snow piles up';

  @override
  String get settingsSnowPilesUpHint =>
      'On the menu and the message field. Sweep it off with your finger.';

  @override
  String get settingsSnowSpeedBrisk => 'Brisk';

  @override
  String get settingsSnowSpeedCalm => 'Calm';

  @override
  String get settingsSnowSpeedNormal => 'Normal';

  @override
  String get settingsSoon => 'Soon';

  @override
  String get settingsStorageCache => 'Cache';

  @override
  String get settingsStorageClear => 'Clear';

  @override
  String get settingsStorageClearCache => 'Clear cache';

  @override
  String get settingsStorageClearConfirm =>
      'Clear the cache? Pictures load again when you need them.';

  @override
  String get settingsStorageCleared => 'Cache cleared';

  @override
  String get settingsStorageClearing => 'Clearing...';

  @override
  String get settingsStorageDescription => 'Space Later uses on this phone';

  @override
  String get settingsStorageFooter =>
      'Photos taken or picked for capsules and pictures loaded from the internet. Your capsules, chats and account stay.';

  @override
  String get settingsStreakFooter =>
      'This phone only: the reminder comes from this phone, even offline, and not from your other devices.';

  @override
  String settingsStreakReminderHint(String time) {
    return 'Every day at $time, unless a capsule already counts today';
  }

  @override
  String get settingsStreakReminderTime => 'Time';

  @override
  String settingsSupportInfoApp(String version) {
    return 'App: Later $version';
  }

  @override
  String settingsSupportInfoPhone(String system) {
    return 'Phone: $system';
  }

  @override
  String settingsSupportInfoUserId(String uid) {
    return 'User id: $uid';
  }

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeSystem => 'Same as phone';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsUnblock => 'Unblock';

  @override
  String get settingsUnblocking => 'Unblocking...';

  @override
  String get settingsUnitsKilometres => 'Kilometres';

  @override
  String get settingsUnitsMiles => 'Miles';

  @override
  String get settingsUploadsWifiOnly => 'Upload on Wi-Fi only';

  @override
  String get settingsUploadsWifiOnlyHint =>
      'Capsules made on mobile data wait on the phone for Wi-Fi.';

  @override
  String get settingsUsername => 'Username';

  @override
  String settingsUsernameAvailable(String username) {
    return '$username is free';
  }

  @override
  String get settingsUsernameDescription =>
      'This is how your friends find and add you on Later';

  @override
  String get settingsUsernameHint => 'Enter new username';

  @override
  String settingsUsernameTaken(String username) {
    return '$username is taken';
  }

  @override
  String get settingsUsernameUpdated => 'Username updated successfully!';

  @override
  String get settingsVisibilityFriends => 'Friends';

  @override
  String get settingsVisibilityFriendsHint => 'Only your friends';

  @override
  String get settingsVisibilityPrivate => 'Private';

  @override
  String get settingsVisibilityPrivateHint => 'Only you';

  @override
  String get settingsVisibilityPublic => 'Public';

  @override
  String get settingsVisibilityPublicHint => 'Everyone on the map';

  @override
  String get settingsYourPassword => 'Your password';

  @override
  String get stampChangePhoto => 'Change photo';

  @override
  String get stampColour => 'Colour';

  @override
  String get stampColourAny => 'Any colour';

  @override
  String get stampColourBlack => 'Black';

  @override
  String get stampColourBlue => 'Blue';

  @override
  String get stampColourForest => 'Forest';

  @override
  String get stampColourGreen => 'Green';

  @override
  String get stampColourHex => 'Colour code';

  @override
  String get stampColourOrange => 'Orange';

  @override
  String get stampColourPaper => 'Paper';

  @override
  String get stampColourRecent => 'Recent';

  @override
  String get stampColourRed => 'Red';

  @override
  String get stampColourWhite => 'White';

  @override
  String get stampColourYellow => 'Yellow';

  @override
  String get stampDone => 'Done';

  @override
  String get stampPreview => 'Preview';

  @override
  String get stampSaveFailed =>
      'Your stamp could not be saved. Please try again.';

  @override
  String get stampSeenWhere =>
      'Friends see it on your postcard and in their Friends card';

  @override
  String get stampShapeClassic => 'Classic';

  @override
  String get stampShapeLabel => 'Shape';

  @override
  String get stampShapePolaroid => 'Polaroid';

  @override
  String get stampShapeRound => 'Round';

  @override
  String get stampShapeRounded => 'Rounded';

  @override
  String get stampShapeSoft => 'Soft';

  @override
  String get stampShapeTicket => 'Ticket';

  @override
  String get stampTitle => 'Your stamp';

  @override
  String get stampsLater => 'Later';

  @override
  String get stampsNew => 'New stamp';

  @override
  String get stampsOpenPassport => 'Open passport';

  @override
  String get stampsPageLabel => 'STAMPS';

  @override
  String stampsTownNumber(String town, String ordinal) {
    return '$town, your $ordinal town';
  }

  @override
  String get streakAtRisk =>
      'Today isn\'t counted yet: leave a capsule before midnight to keep your streak.';

  @override
  String get streakBest => 'Best streak';

  @override
  String streakDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String streakKeepHoursLeft(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours left.',
      one: '1 hour left.',
    );
    return 'Make a capsule today to keep it. $_temp0';
  }

  @override
  String streakLongest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return 'Longest: $_temp0';
  }

  @override
  String get streakMakeCapsule => 'Make a capsule';

  @override
  String get streakNoneTitle => 'No streak yet';

  @override
  String get streakPageTitle => 'Streak';

  @override
  String streakRemindAt(String time) {
    return 'Remind me at $time';
  }

  @override
  String get streakReminderDenied =>
      'Allow notifications for Later in your phone\'s settings to get the reminder';

  @override
  String streakReminderKeepBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Your $count-day streak ends at midnight. A capsule today keeps it.',
      one: 'Your 1-day streak ends at midnight. A capsule today keeps it.',
    );
    return '$_temp0';
  }

  @override
  String get streakReminderKeepTitle => 'Keep your streak';

  @override
  String get streakReminderPushOff => 'Notifications are off in Settings';

  @override
  String get streakReminderStartTitle => 'A capsule today?';

  @override
  String get streakReminderTimeTitle => 'Remind me at';

  @override
  String get streakSafe => 'Today counts. See you tomorrow!';

  @override
  String get streakStartToday => 'Make a capsule today to start a streak';

  @override
  String get streakThisWeek => 'This week';

  @override
  String get viewerChange => 'Change';

  @override
  String get viewerCoverPhoto => 'Cover photo';

  @override
  String get viewerStamp => 'Stamp';

  @override
  String get viewerSwipeDown => 'Swipe down to close';

  @override
  String worldCapsules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capsules',
      one: '1 capsule',
    );
    return '$_temp0';
  }

  @override
  String get worldTitle => 'Passport';
}
