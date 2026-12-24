import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('pl'),
    Locale('ru'),
  ];

  /// No description provided for @achievementAnimator.
  ///
  /// In en, this message translates to:
  /// **'Animator'**
  String get achievementAnimator;

  /// No description provided for @achievementAnimatorGoal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Make 1 loop capsule} other{Make {count} loop capsules}}'**
  String achievementAnimatorGoal(int count);

  /// No description provided for @achievementChatterbox.
  ///
  /// In en, this message translates to:
  /// **'Chatterbox'**
  String get achievementChatterbox;

  /// No description provided for @achievementChatterboxGoal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Write 1 comment} other{Write {count} comments}}'**
  String achievementChatterboxGoal(int count);

  /// No description provided for @achievementCollector.
  ///
  /// In en, this message translates to:
  /// **'Collector'**
  String get achievementCollector;

  /// No description provided for @achievementCollectorGoal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Create 1 capsule} other{Create {count} capsules}}'**
  String achievementCollectorGoal(int count);

  /// No description provided for @achievementCrowdPleaser.
  ///
  /// In en, this message translates to:
  /// **'Crowd pleaser'**
  String get achievementCrowdPleaser;

  /// No description provided for @achievementCrowdPleaserGoal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Receive 1 reaction} other{Receive {count} reactions}}'**
  String achievementCrowdPleaserGoal(int count);

  /// Achievement for opening capsules other people left (B7).
  ///
  /// In en, this message translates to:
  /// **'Curious'**
  String get achievementCurious;

  /// Goal of the Curious achievement level.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Open 1 capsule left by someone else} other{Open {count} capsules left by others}}'**
  String achievementCuriousGoal(int count);

  /// No description provided for @achievementEarlyBird.
  ///
  /// In en, this message translates to:
  /// **'Early bird'**
  String get achievementEarlyBird;

  /// No description provided for @achievementEarlyBirdGoal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Create a capsule between 5 and 8 am} other{Create {count} capsules between 5 and 8 am}}'**
  String achievementEarlyBirdGoal(int count);

  /// No description provided for @achievementExplorer.
  ///
  /// In en, this message translates to:
  /// **'Explorer'**
  String get achievementExplorer;

  /// No description provided for @achievementExplorerGoal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Leave a capsule in 1 place} other{Leave capsules in {count} different places}}'**
  String achievementExplorerGoal(int count);

  /// No description provided for @achievementFirstCapsule.
  ///
  /// In en, this message translates to:
  /// **'First capsule'**
  String get achievementFirstCapsule;

  /// No description provided for @achievementFirstCapsuleGoal.
  ///
  /// In en, this message translates to:
  /// **'Create your first capsule'**
  String get achievementFirstCapsuleGoal;

  /// No description provided for @achievementFriendly.
  ///
  /// In en, this message translates to:
  /// **'Friendly'**
  String get achievementFriendly;

  /// No description provided for @achievementFriendlyGoal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Make 1 friend} other{Make {count} friends}}'**
  String achievementFriendlyGoal(int count);

  /// No description provided for @achievementNightOwl.
  ///
  /// In en, this message translates to:
  /// **'Night owl'**
  String get achievementNightOwl;

  /// No description provided for @achievementNightOwlGoal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Create a capsule between midnight and 5 am} other{Create {count} capsules between midnight and 5 am}}'**
  String achievementNightOwlGoal(int count);

  /// No description provided for @achievementOpenBook.
  ///
  /// In en, this message translates to:
  /// **'Open book'**
  String get achievementOpenBook;

  /// No description provided for @achievementOpenBookGoal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Share 1 public capsule} other{Share {count} public capsules}}'**
  String achievementOpenBookGoal(int count);

  /// No description provided for @achievementStreak.
  ///
  /// In en, this message translates to:
  /// **'On fire'**
  String get achievementStreak;

  /// No description provided for @achievementStreakGoal.
  ///
  /// In en, this message translates to:
  /// **'Keep a {count}-day streak'**
  String achievementStreakGoal(int count);

  /// No description provided for @achievementTraveler.
  ///
  /// In en, this message translates to:
  /// **'Traveler'**
  String get achievementTraveler;

  /// No description provided for @achievementTravelerGoal.
  ///
  /// In en, this message translates to:
  /// **'Travel {km} km between your capsules'**
  String achievementTravelerGoal(String km);

  /// One achievement sheet: every level of it is reached.
  ///
  /// In en, this message translates to:
  /// **'All {count} levels done'**
  String achievementsAllLevels(int count);

  /// Achievements page: how many achievements are earned of all of them.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String achievementsCount(int done, int total);

  /// No description provided for @achievementsDescription.
  ///
  /// In en, this message translates to:
  /// **'Unlocked by using Later, never by paying'**
  String get achievementsDescription;

  /// Under an achievement whose every level is reached (green).
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get achievementsDone;

  /// Achievements page: the group of capsule achievements (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'Capsules'**
  String get achievementsGroupCapsules;

  /// Achievements page: the group of social achievements (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get achievementsGroupFriends;

  /// Achievements page: the group of the streak, night owl and early bird (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get achievementsGroupHabits;

  /// Achievements page: the group of places and distance achievements (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'Places'**
  String get achievementsGroupPlaces;

  /// Under an achievement with a level reached: the level and how far along the next one is.
  ///
  /// In en, this message translates to:
  /// **'Level {level} · {percent} %'**
  String achievementsLevelPercent(int level, int percent);

  /// No description provided for @achievementsNoneYet.
  ///
  /// In en, this message translates to:
  /// **'Your first one is a capsule away.'**
  String get achievementsNoneYet;

  /// Under an achievement with no progress yet.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get achievementsNotStarted;

  /// Under an achievement: how far along its first level is.
  ///
  /// In en, this message translates to:
  /// **'{percent} %'**
  String achievementsPercent(int percent);

  /// One achievement sheet, under the progress bar. The numbers are already formatted.
  ///
  /// In en, this message translates to:
  /// **'{value} of {goal} · {left} to go'**
  String achievementsProgressOf(String value, String goal, String left);

  /// One achievement sheet, a places achievement: opens the Passport (the world page).
  ///
  /// In en, this message translates to:
  /// **'See your countries in the Passport'**
  String get achievementsSeePassport;

  /// No description provided for @achievementsStreakDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1-day streak} other{{count}-day streak}}'**
  String achievementsStreakDays(int count);

  /// No description provided for @achievementsStreakKeep.
  ///
  /// In en, this message translates to:
  /// **'Make a capsule today to keep it'**
  String get achievementsStreakKeep;

  /// No description provided for @achievementsStreakTodayDone.
  ///
  /// In en, this message translates to:
  /// **'Today counts already'**
  String get achievementsStreakTodayDone;

  /// No description provided for @achievementsTier.
  ///
  /// In en, this message translates to:
  /// **'Level {tier} of {tiers}'**
  String achievementsTier(int tier, int tiers);

  /// No description provided for @achievementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievementsTitle;

  /// The app's name. Never translated.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get appName;

  /// White button after the password reset link was sent.
  ///
  /// In en, this message translates to:
  /// **'Back to log in'**
  String get authBackToLogin;

  /// White button with Google's G that signs in with Google.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authContinueWithGoogle;

  /// Green button on the welcome page that opens the create account page. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get authCreateAccount;

  /// Placeholder of the email field (login, sign-up, password reset).
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmailHint;

  /// Error under the email field when it is empty.
  ///
  /// In en, this message translates to:
  /// **'Type your email.'**
  String get authEnterEmail;

  /// Error under the password field when it is empty.
  ///
  /// In en, this message translates to:
  /// **'Type your password.'**
  String get authEnterPassword;

  /// Under the loading animation shown for a moment after signing in, while the map loads. Short, one line.
  ///
  /// In en, this message translates to:
  /// **'Getting your map ready…'**
  String get authEntering;

  /// Error under the create account fields: the email already has an account.
  ///
  /// In en, this message translates to:
  /// **'This email already has an account. Log in instead.'**
  String get authErrorEmailInUse;

  /// No description provided for @authErrorEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'Another account already uses this email.'**
  String get authErrorEmailTaken;

  /// Error under the log in fields. Never says which of the two is wrong.
  ///
  /// In en, this message translates to:
  /// **'The email or the password is not right. Try again, or choose a new password.'**
  String get authErrorInvalidCredential;

  /// No description provided for @authErrorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'The email address is not valid.'**
  String get authErrorInvalidEmail;

  /// No description provided for @authErrorMethodDisabled.
  ///
  /// In en, this message translates to:
  /// **'This sign-in method is not enabled.'**
  String get authErrorMethodDisabled;

  /// No description provided for @authErrorPickGoogleAccount.
  ///
  /// In en, this message translates to:
  /// **'Please pick the Google account you sign in with.'**
  String get authErrorPickGoogleAccount;

  /// No description provided for @authErrorRecentLogin.
  ///
  /// In en, this message translates to:
  /// **'Please confirm it is you and try again.'**
  String get authErrorRecentLogin;

  /// No description provided for @authErrorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please try again later.'**
  String get authErrorTooManyRequests;

  /// No description provided for @authErrorUserDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled.'**
  String get authErrorUserDisabled;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'The password provided is too weak.'**
  String get authErrorWeakPassword;

  /// Changing the password, email or deleting the account: the current password is wrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong password.'**
  String get authErrorWrongPassword;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPassword;

  /// Bold link after authHaveAccount that opens the log in page.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get authGoToLogIn;

  /// Bold link after authNoAccount that opens the create account page.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get authGoToSignUp;

  /// No description provided for @authGoogleFailed.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in failed. Please try again.'**
  String get authGoogleFailed;

  /// Welcome and create account pages, followed by the authGoToLogIn link.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authHaveAccount;

  /// No description provided for @authHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// Welcome page picture: handwritten line under a sample photo, a town and a date. Very short.
  ///
  /// In en, this message translates to:
  /// **'Kraków, 4 Dec'**
  String get authIntroLeaveCaption;

  /// Welcome page, first intro slide text under the title. Two lines at most.
  ///
  /// In en, this message translates to:
  /// **'Take a photo, pin it to the place and choose who can open it.'**
  String get authIntroLeaveText;

  /// Welcome page, first intro slide title. Exactly two lines split by the line break; large bold font, keep each line short (about 18 characters).
  ///
  /// In en, this message translates to:
  /// **'Leave a moment\nwhere it happened'**
  String get authIntroLeaveTitle;

  /// Welcome page picture: line under a locked sample photo. Very short.
  ///
  /// In en, this message translates to:
  /// **'Waiting for you here'**
  String get authIntroOpenCaption;

  /// Welcome page picture: a small pill saying a sample friend (Bob) is close to the capsule. Very short; keep the name Bob.
  ///
  /// In en, this message translates to:
  /// **'Bob is 350 m away'**
  String get authIntroOpenFriend;

  /// Welcome page, second intro slide text. A capsule can open at its place, on a date, or both; the creator chooses. Two lines at most.
  ///
  /// In en, this message translates to:
  /// **'A capsule can wait at its place, until a date, or both. You decide.'**
  String get authIntroOpenText;

  /// Welcome page, second intro slide title. Exactly two lines split by the line break; keep each line short.
  ///
  /// In en, this message translates to:
  /// **'Friends open it\nwhen they get there'**
  String get authIntroOpenTitle;

  /// Welcome page, third intro slide text. Two lines at most.
  ///
  /// In en, this message translates to:
  /// **'Leave capsules as you travel and watch your Passport fill up.'**
  String get authIntroPassportText;

  /// Welcome page, third intro slide title. Exactly two lines split by the line break; keep each line short. Passport is the app's stamp book.
  ///
  /// In en, this message translates to:
  /// **'Every town is a stamp\nin your Passport'**
  String get authIntroPassportTitle;

  /// Small print on the welcome and create account pages. {terms} and {privacy} are tappable links (authTermsOfUse, authPrivacyPolicy).
  ///
  /// In en, this message translates to:
  /// **'By continuing you agree to the {terms} and the {privacy}'**
  String authLegalNotice(String terms, String privacy);

  /// No description provided for @authLinkOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the page.'**
  String get authLinkOpenFailed;

  /// Green button that signs in. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get authLogInButton;

  /// Under the log in page heading.
  ///
  /// In en, this message translates to:
  /// **'Log in to see your capsules and your friends’.'**
  String get authLoginSubtitle;

  /// Large heading of the log in page.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get authLoginTitle;

  /// Toast when no email app could be opened.
  ///
  /// In en, this message translates to:
  /// **'Could not open your email app.'**
  String get authMailOpenFailed;

  /// Bottom of the log in page, followed by the authGoToSignUp link.
  ///
  /// In en, this message translates to:
  /// **'New to Later?'**
  String get authNoAccount;

  /// Green button that opens the phone's email app. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'Open my email'**
  String get authOpenMail;

  /// Between the log in button and the Google button, with a line on each side. One short word.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get authOr;

  /// Hint under the new password field. {count} is the least number of characters.
  ///
  /// In en, this message translates to:
  /// **'{count} or more characters. A few words in a row work well.'**
  String authPasswordHelp(int count);

  /// Placeholder of the password field.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordHint;

  /// Error under the new password field: a well-known password such as 12345678.
  ///
  /// In en, this message translates to:
  /// **'This password is too easy to guess. Choose another.'**
  String get authPasswordTooCommon;

  /// Error under the new password field. {count} is the least number of characters.
  ///
  /// In en, this message translates to:
  /// **'Use {count} or more characters.'**
  String authPasswordTooShort(int count);

  /// Green button that asks for the camera permission. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'Allow camera'**
  String get authPermissionCameraAllow;

  /// Under the camera permission title. Three lines at most.
  ///
  /// In en, this message translates to:
  /// **'Later uses the camera for the photos and videos you leave.'**
  String get authPermissionCameraText;

  /// Title of the camera permission page shown after sign-in. Exactly two lines split by the line break; keep each line short.
  ///
  /// In en, this message translates to:
  /// **'Capsules start\nwith a photo'**
  String get authPermissionCameraTitle;

  /// Green button that asks for the location permission. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'Allow location'**
  String get authPermissionLocationAllow;

  /// Under the location permission title. Three lines at most. Location is used only while the app is in use.
  ///
  /// In en, this message translates to:
  /// **'Your location pins a capsule where you are and finds the ones waiting nearby. Only while you use Later.'**
  String get authPermissionLocationText;

  /// Title of the location permission page. Exactly two lines split by the line break; keep each line short.
  ///
  /// In en, this message translates to:
  /// **'A capsule lives\nat a place'**
  String get authPermissionLocationTitle;

  /// No description provided for @authPermissionNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get authPermissionNotNow;

  /// Green button that asks for the notifications permission. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get authPermissionNotificationsAllow;

  /// Under the notifications permission title. Three lines at most.
  ///
  /// In en, this message translates to:
  /// **'A note when a friend leaves you a capsule, writes to you or follows you.'**
  String get authPermissionNotificationsText;

  /// Title of the notifications permission page. Exactly two lines split by the line break; keep each line short.
  ///
  /// In en, this message translates to:
  /// **'Know when a capsule\nis waiting for you'**
  String get authPermissionNotificationsTitle;

  /// Link inside authLegalNotice: use the grammatical form that fits that sentence.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get authPrivacyPolicy;

  /// After the username rules on the new profile page: the name and the username can be changed later.
  ///
  /// In en, this message translates to:
  /// **'You can change both later.'**
  String get authProfileChangeLater;

  /// Under authProfileErrorTitle, above a Try again button.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get authProfileErrorText;

  /// Title of the page shown when the signed-in user's profile could not be loaded.
  ///
  /// In en, this message translates to:
  /// **'Can’t load your profile'**
  String get authProfileErrorTitle;

  /// Under the authProfileTitle heading.
  ///
  /// In en, this message translates to:
  /// **'Choose how your friends will see and find you.'**
  String get authProfileSubtitle;

  /// Heading of the page that asks a new account for a name and a username.
  ///
  /// In en, this message translates to:
  /// **'Almost there'**
  String get authProfileTitle;

  /// Under the password reset heading.
  ///
  /// In en, this message translates to:
  /// **'Type your email and we will send you a link to choose a new one.'**
  String get authResetDescription;

  /// Tappable line under the reset buttons once the wait is over: sends the link again.
  ///
  /// In en, this message translates to:
  /// **'No email? Look in spam, or send it again'**
  String get authResetNoEmail;

  /// The same line while it waits. {time} is a countdown like 0:42.
  ///
  /// In en, this message translates to:
  /// **'No email? Look in spam, or send it again in {time}'**
  String authResetNoEmailIn(String time);

  /// Green button of the password reset page. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'Send the link'**
  String get authResetSend;

  /// Under authResetSentTitle. It must not say whether an account exists. {email} is what the user typed.
  ///
  /// In en, this message translates to:
  /// **'If there is a Later account for {email}, a link to choose a new password is on its way.'**
  String authResetSentText(String email);

  /// Heading after the password reset link was requested.
  ///
  /// In en, this message translates to:
  /// **'Check your inbox'**
  String get authResetSentTitle;

  /// Heading of the password reset page.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get authResetTitle;

  /// White button: send the confirmation email again.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get authSendAgain;

  /// The same button while it waits. {time} is a countdown like 0:42.
  ///
  /// In en, this message translates to:
  /// **'Send again in {time}'**
  String authSendAgainIn(String time);

  /// No description provided for @authShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// No description provided for @authSignInAgain.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again.'**
  String get authSignInAgain;

  /// Under the create account heading.
  ///
  /// In en, this message translates to:
  /// **'It takes a minute.'**
  String get authSignupSubtitle;

  /// Large heading of the create account page.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get authSignupTitle;

  /// Screen reader label of the two small progress bars on the account steps.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String authStepOf(int step, int total);

  /// Password strength word next to the bars: a well-known password. Very short.
  ///
  /// In en, this message translates to:
  /// **'Easy to guess'**
  String get authStrengthCommon;

  /// Password strength word next to the bars: acceptable. Very short.
  ///
  /// In en, this message translates to:
  /// **'Fair password'**
  String get authStrengthFair;

  /// Password strength word next to the bars: good. Very short.
  ///
  /// In en, this message translates to:
  /// **'Good password'**
  String get authStrengthGood;

  /// Password strength word next to the bars: fewer characters than needed. Very short.
  ///
  /// In en, this message translates to:
  /// **'Too short'**
  String get authStrengthShort;

  /// Password strength word next to the bars: the best. Very short.
  ///
  /// In en, this message translates to:
  /// **'Strong password'**
  String get authStrengthStrong;

  /// Link inside authLegalNotice: use the grammatical form that fits that sentence.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get authTermsOfUse;

  /// Toast when the app notices the email was confirmed.
  ///
  /// In en, this message translates to:
  /// **'Your email is confirmed.'**
  String get authVerifyDone;

  /// Toast after the confirmation email was sent again.
  ///
  /// In en, this message translates to:
  /// **'Sent. Look in your inbox.'**
  String get authVerifySent;

  /// Under authVerifyTitle. {email} is the user's address.
  ///
  /// In en, this message translates to:
  /// **'We sent a link to {email}. Open it to confirm this is you.'**
  String authVerifyText(String email);

  /// Heading of the page shown after sign-up: a confirmation link was emailed.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email'**
  String get authVerifyTitle;

  /// Chip on the Create preview photo: choose which square of the photo the capsule shows.
  ///
  /// In en, this message translates to:
  /// **'Adjust'**
  String get capsulesAdjust;

  /// Under the Adjust title: the crop only changes the square, not the photo.
  ///
  /// In en, this message translates to:
  /// **'The whole photo opens when someone taps it.'**
  String get capsulesAdjustHint;

  /// Title over the photo in Adjust.
  ///
  /// In en, this message translates to:
  /// **'Drag to move, pinch to zoom'**
  String get capsulesAdjustTitle;

  /// Under Approximate location on Create after "Only when I'm back here" turned it off.
  ///
  /// In en, this message translates to:
  /// **'Off: opening only here needs the exact spot'**
  String get capsulesApproxOffForHere;

  /// Small chip next to the name of the capsule's author in its comments.
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get capsulesAuthorChip;

  /// In the menu of someone else's opened capsule: blocks its author.
  ///
  /// In en, this message translates to:
  /// **'Block {name}'**
  String capsulesBlockAuthor(String name);

  /// Screen reader label of the author line on a capsule (opens their profile).
  ///
  /// In en, this message translates to:
  /// **'By {name}'**
  String capsulesBy(String name);

  /// Author line on a capsule made with friends: the author, then the co-authors.
  ///
  /// In en, this message translates to:
  /// **'{name} with {others}'**
  String capsulesByWith(String name, String others);

  /// Arrow of the capsule calendar (screen reader).
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get capsulesCalendarNext;

  /// Arrow of the capsule calendar (screen reader).
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get capsulesCalendarPrevious;

  /// Camera screen when camera permission was denied. 'Settings' are the phone's settings.
  ///
  /// In en, this message translates to:
  /// **'Allow camera access in Settings to take a photo'**
  String get capsulesCameraAccessDenied;

  /// Screen reader label of the camera brightness (exposure) slider.
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get capsulesCameraExposure;

  /// Camera flash button, screen reader: the flash fires when it is dark
  ///
  /// In en, this message translates to:
  /// **'Flash auto'**
  String get capsulesCameraFlashAuto;

  /// One letter on the flash icon for 'automatic'
  ///
  /// In en, this message translates to:
  /// **'A'**
  String get capsulesCameraFlashAutoBadge;

  /// Accessibility label of the flash button while the flash is off.
  ///
  /// In en, this message translates to:
  /// **'Flash off'**
  String get capsulesCameraFlashOff;

  /// Accessibility label of the flash button while the flash is on.
  ///
  /// In en, this message translates to:
  /// **'Flash on'**
  String get capsulesCameraFlashOn;

  /// Screen reader label of the flash button when the light stays on (torch).
  ///
  /// In en, this message translates to:
  /// **'Light on'**
  String get capsulesCameraFlashTorch;

  /// One letter on the lit bolt when the light stays on (like "A" for automatic): the first letter of the word for torch/light.
  ///
  /// In en, this message translates to:
  /// **'L'**
  String get capsulesCameraFlashTorchBadge;

  /// Spoken name of the camera's grid button (lines of thirds).
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get capsulesCameraGrid;

  /// Under the shutter: hold it to record several frames played as a loop
  ///
  /// In en, this message translates to:
  /// **'Hold for a loop'**
  String get capsulesCameraHoldForLoop;

  /// Under the camera's shutter while a loop is recorded by holding it.
  ///
  /// In en, this message translates to:
  /// **'Release to finish'**
  String get capsulesCameraLoopRelease;

  /// Camera mode switch: a loop of frames.
  ///
  /// In en, this message translates to:
  /// **'Loop'**
  String get capsulesCameraModeLoop;

  /// Camera mode switch: a photo.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get capsulesCameraModePhoto;

  /// No description provided for @capsulesCameraStartFailed.
  ///
  /// In en, this message translates to:
  /// **'The camera could not be started'**
  String get capsulesCameraStartFailed;

  /// Screen reader label of the shutter in loop mode.
  ///
  /// In en, this message translates to:
  /// **'Start the loop'**
  String get capsulesCameraStartLoop;

  /// Screen reader label of the shutter while a loop records.
  ///
  /// In en, this message translates to:
  /// **'Stop the loop'**
  String get capsulesCameraStopLoop;

  /// Accessibility label of the button that switches between the front and back camera.
  ///
  /// In en, this message translates to:
  /// **'Switch camera'**
  String get capsulesCameraSwitch;

  /// Accessibility label of the shutter button.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get capsulesCameraTakePhoto;

  /// Screen reader label of the shutter when loops are on
  ///
  /// In en, this message translates to:
  /// **'Take photo. Hold to record a loop'**
  String get capsulesCameraTakePhotoOrLoop;

  /// Hint above the shutter in loop mode.
  ///
  /// In en, this message translates to:
  /// **'Tap to start, tap again to stop'**
  String get capsulesCameraTapForLoop;

  /// Under the shutter when the timer is on.
  ///
  /// In en, this message translates to:
  /// **'Photo in {seconds} s'**
  String capsulesCameraTimerHint(int seconds);

  /// Spoken name of the camera's timer button when the timer is off.
  ///
  /// In en, this message translates to:
  /// **'Timer off'**
  String get capsulesCameraTimerOff;

  /// Spoken name of the camera's timer button when it is on.
  ///
  /// In en, this message translates to:
  /// **'Timer, {seconds} seconds'**
  String capsulesCameraTimerOn(int seconds);

  /// On the camera's timer button: the seconds chosen, very short.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s'**
  String capsulesCameraTimerSeconds(int seconds);

  /// Shown on the camera screen when the phone has no camera.
  ///
  /// In en, this message translates to:
  /// **'No camera available'**
  String get capsulesCameraUnavailable;

  /// Screen reader label of a zoom stop button.
  ///
  /// In en, this message translates to:
  /// **'Zoom {zoom}×'**
  String capsulesCameraZoomTo(String zoom);

  /// Button closing the co-authors sheet with the pick.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get capsulesCoAuthorsDone;

  /// Title of the sheet that picks a capsule's co-authors.
  ///
  /// In en, this message translates to:
  /// **'Who made it with you'**
  String get capsulesCoAuthorsPick;

  /// Shown when more co-authors are picked than allowed.
  ///
  /// In en, this message translates to:
  /// **'Up to {count} co-authors'**
  String capsulesCoAuthorsTooMany(int count);

  /// No description provided for @capsulesColorBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get capsulesColorBlue;

  /// No description provided for @capsulesColorGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get capsulesColorGreen;

  /// No description provided for @capsulesColorOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get capsulesColorOrange;

  /// No description provided for @capsulesColorPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get capsulesColorPurple;

  /// Colour of the capsule's map pin. Agrees with the word 'colour'.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get capsulesColorRed;

  /// No description provided for @capsulesColorYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get capsulesColorYellow;

  /// No description provided for @capsulesCommentDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete comment'**
  String get capsulesCommentDelete;

  /// No description provided for @capsulesCommentDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this comment?'**
  String get capsulesCommentDeleteConfirm;

  /// No description provided for @capsulesCommentDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the comment'**
  String get capsulesCommentDeleteFailed;

  /// No description provided for @capsulesCommentFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not post your comment'**
  String get capsulesCommentFailed;

  /// No description provided for @capsulesCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Add a comment...'**
  String get capsulesCommentHint;

  /// No description provided for @capsulesCommentTooLong.
  ///
  /// In en, this message translates to:
  /// **'Comments can be up to 500 characters'**
  String get capsulesCommentTooLong;

  /// No description provided for @capsulesComments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get capsulesComments;

  /// First row of a long comment thread: loads older comments.
  ///
  /// In en, this message translates to:
  /// **'Show earlier comments'**
  String get capsulesCommentsEarlier;

  /// No description provided for @capsulesCommentsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No comments yet'**
  String get capsulesCommentsEmpty;

  /// No description provided for @capsulesCommentsEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Be the first to say something.'**
  String get capsulesCommentsEmptyHint;

  /// Under "No comments yet": who will read the first comment.
  ///
  /// In en, this message translates to:
  /// **'{name} will see what you write here.'**
  String capsulesCommentsEmptyHintFor(String name);

  /// The pill at the bottom of an opened capsule that opens its comments.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Comment} other{Comments · {count}}}'**
  String capsulesCommentsPill(int count);

  /// The capsule description composer (a sheet over creation).
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get capsulesComposerDone;

  /// The capsule description composer (a sheet over creation).
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get capsulesComposerTitle;

  /// Toast after a comment's text was copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get capsulesCopied;

  /// In the menu of a long-pressed comment.
  ///
  /// In en, this message translates to:
  /// **'Copy text'**
  String get capsulesCopyText;

  /// No description provided for @capsulesCreationAllowComments.
  ///
  /// In en, this message translates to:
  /// **'Allow comments'**
  String get capsulesCreationAllowComments;

  /// No description provided for @capsulesCreationAllowReactions.
  ///
  /// In en, this message translates to:
  /// **'Allow reactions'**
  String get capsulesCreationAllowReactions;

  /// Create page, "How it opens" row: no opening date.
  ///
  /// In en, this message translates to:
  /// **'Anytime'**
  String get capsulesCreationAnytime;

  /// No description provided for @capsulesCreationApproximate.
  ///
  /// In en, this message translates to:
  /// **'Approximate location'**
  String get capsulesCreationApproximate;

  /// No description provided for @capsulesCreationApproximateHint.
  ///
  /// In en, this message translates to:
  /// **'About a kilometre off, not the exact spot'**
  String get capsulesCreationApproximateHint;

  /// Capsule creation row: friends who made the capsule with the user.
  ///
  /// In en, this message translates to:
  /// **'Made with'**
  String get capsulesCreationCoAuthors;

  /// Value of the co-authors row: how many friends are picked.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 friend} other{{count} friends}}'**
  String capsulesCreationCoAuthorsCount(int count);

  /// Value of the co-authors row when nobody is picked.
  ///
  /// In en, this message translates to:
  /// **'Only me'**
  String get capsulesCreationCoAuthorsNone;

  /// Row title: the colour of the capsule's map pin (tapping cycles the colours).
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get capsulesCreationColor;

  /// Hint in the capsule description field.
  ///
  /// In en, this message translates to:
  /// **'Add description...'**
  String get capsulesCreationDescriptionHint;

  /// Under a new capsule's title: it is left today and opens anytime.
  ///
  /// In en, this message translates to:
  /// **'Left today · opens anytime'**
  String get capsulesCreationLeftToday;

  /// Under a new capsule's title: left today, opens anytime but only at this spot.
  ///
  /// In en, this message translates to:
  /// **'Left today · opens here'**
  String get capsulesCreationLeftTodayHere;

  /// Under a new capsule's title: it is left today and opens on {date}.
  ///
  /// In en, this message translates to:
  /// **'Left today · opens {date}'**
  String capsulesCreationLeftTodayOpens(String date);

  /// Under a new capsule's title: left today, opens on a day, only at this spot.
  ///
  /// In en, this message translates to:
  /// **'Left today · opens {date}, here'**
  String capsulesCreationLeftTodayOpensHere(String date);

  /// Row title: the day the capsule opens. The chosen date is shown next to it.
  ///
  /// In en, this message translates to:
  /// **'How it opens'**
  String get capsulesCreationOpenAt;

  /// Create page: the group label above the switches (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get capsulesCreationOptions;

  /// Row title: who can see the capsule (tapping cycles Public / Friends / Private).
  ///
  /// In en, this message translates to:
  /// **'Who sees it'**
  String get capsulesCreationPrivacy;

  /// Chip on the photo of a new capsule: back to the camera.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get capsulesCreationRetake;

  /// Section title above the privacy, open date and colour rows.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get capsulesCreationSettings;

  /// Creation setting: show the author on the capsule.
  ///
  /// In en, this message translates to:
  /// **'Show my name'**
  String get capsulesCreationShowAuthor;

  /// Under the setting.
  ///
  /// In en, this message translates to:
  /// **'Others see who left it'**
  String get capsulesCreationShowAuthorHint;

  /// Creation row of a loop capsule: how fast its frames play.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get capsulesCreationSpeed;

  /// Button at the bottom of the creation screen that saves the new capsule. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'Create capsule'**
  String get capsulesCreationSubmit;

  /// Header title of the screen where a new capsule is set up after taking the photo.
  ///
  /// In en, this message translates to:
  /// **'New capsule'**
  String get capsulesCreationTitle;

  /// Hint in the capsule title field (one line, large bold font, narrow: keep it very short).
  ///
  /// In en, this message translates to:
  /// **'Add Title...'**
  String get capsulesCreationTitleHint;

  /// An opened capsule without an opening date: the day it was left.
  ///
  /// In en, this message translates to:
  /// **'Left {date}'**
  String capsulesDatesLeft(String date);

  /// An opened capsule: the day it was left and the day it opened.
  ///
  /// In en, this message translates to:
  /// **'Left {left} · opened {opened}'**
  String capsulesDatesLeftOpened(String left, String opened);

  /// Title given to a capsule saved without one. It is stored with the capsule.
  ///
  /// In en, this message translates to:
  /// **'Capsule'**
  String get capsulesDefaultTitle;

  /// In the menu of your own opened capsule: deletes it (after a confirmation).
  ///
  /// In en, this message translates to:
  /// **'Delete capsule'**
  String get capsulesDeleteCapsule;

  /// Small label on the photo of the unfinished capsule's card in the camera.
  ///
  /// In en, this message translates to:
  /// **'Unfinished'**
  String get capsulesDraftBadge;

  /// Camera card for a capsule left unfinished (B4 drafts).
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get capsulesDraftContinue;

  /// Camera card for a capsule left unfinished (B4 drafts).
  ///
  /// In en, this message translates to:
  /// **'Throw the unfinished capsule away'**
  String get capsulesDraftDiscard;

  /// On the unfinished capsule's card, after when it was left: when the capsule opens.
  ///
  /// In en, this message translates to:
  /// **'opens {date}'**
  String capsulesDraftOpens(String date);

  /// Camera card for a capsule left unfinished (B4 drafts).
  ///
  /// In en, this message translates to:
  /// **'Unfinished capsule'**
  String get capsulesDraftTitle;

  /// Create fails: the server does not take place capsules yet.
  ///
  /// In en, this message translates to:
  /// **'Opening only here isn\'t available yet. Choose Anywhere and try again.'**
  String get capsulesErrorHereUnavailable;

  /// No description provided for @capsulesErrorNoLocation.
  ///
  /// In en, this message translates to:
  /// **'We could not detect your location'**
  String get capsulesErrorNoLocation;

  /// No description provided for @capsulesErrorSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save capsule'**
  String get capsulesErrorSaveFailed;

  /// The capsule for a friend was created but posting it to the chat failed; tapping the create button again retries.
  ///
  /// In en, this message translates to:
  /// **'The capsule was saved but not sent. Tap save to try again.'**
  String get capsulesErrorSavedNotSent;

  /// Title of the Create page when it was opened from a friend's profile (Send a capsule); {name} is the friend's first name.
  ///
  /// In en, this message translates to:
  /// **'A capsule for {name}'**
  String capsulesForFriendTitle(String name);

  /// Screen reader label of the cross on a frame.
  ///
  /// In en, this message translates to:
  /// **'Remove frame {number}'**
  String capsulesFrameRemove(int number);

  /// After the frame count: how to reorder frames (lower case, it follows a dot).
  ///
  /// In en, this message translates to:
  /// **'hold and drag to move'**
  String get capsulesFramesHint;

  /// Title of the frame strip of a loop being created.
  ///
  /// In en, this message translates to:
  /// **'Frames'**
  String get capsulesFramesTitle;

  /// Line under a comment's shown replies that folds them again.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get capsulesHideReplies;

  /// Under "Anytime" in the "How does it open?" sheet.
  ///
  /// In en, this message translates to:
  /// **'Open it whenever you like'**
  String get capsulesHowAnytimeHint;

  /// Where option: the capsule opens wherever you are.
  ///
  /// In en, this message translates to:
  /// **'Anywhere'**
  String get capsulesHowAnywhere;

  /// Under "Anywhere" in the "How does it open?" sheet.
  ///
  /// In en, this message translates to:
  /// **'Wherever you are when it opens'**
  String get capsulesHowAnywhereHint;

  /// Where option: the capsule opens only within 150 m of where it was left.
  ///
  /// In en, this message translates to:
  /// **'Only when I\'m back here'**
  String get capsulesHowHere;

  /// Under "Only when I'm back here" in How does it open?
  ///
  /// In en, this message translates to:
  /// **'Within 150 m of this spot'**
  String get capsulesHowHereHint;

  /// An option in the "How does it open?" sheet: choose the day on a calendar.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get capsulesHowPick;

  /// Under "Pick a date" before a day is chosen.
  ///
  /// In en, this message translates to:
  /// **'Choose a day on the calendar'**
  String get capsulesHowPickHint;

  /// The rule in words, at the bottom of the "How does it open?" sheet.
  ///
  /// In en, this message translates to:
  /// **'Opens anytime. It stays on the map where you left it.'**
  String get capsulesHowSummaryAnytime;

  /// The rule in words in How does it open?: anytime, only back at this spot.
  ///
  /// In en, this message translates to:
  /// **'Opens anytime, only within 150 m of this spot.'**
  String get capsulesHowSummaryAnytimeHere;

  /// The rule in words with a date.
  ///
  /// In en, this message translates to:
  /// **'Opens on {date}. It stays on the map where you left it.'**
  String capsulesHowSummaryDate(String date);

  /// The rule in words in How does it open?: on a day, only back at this spot.
  ///
  /// In en, this message translates to:
  /// **'Opens on {date}, only within 150 m of this spot.'**
  String capsulesHowSummaryDateHere(String date);

  /// Title of the sheet that sets when (and where) a capsule opens.
  ///
  /// In en, this message translates to:
  /// **'How does it open?'**
  String get capsulesHowTitle;

  /// Group label in the "How does it open?" sheet (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get capsulesHowWhen;

  /// Group label in the "How does it open?" sheet (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get capsulesHowWhere;

  /// Capsule menu item for a co-author: take themselves off the capsule.
  ///
  /// In en, this message translates to:
  /// **'Remove me as co-author'**
  String get capsulesLeaveCoAuthors;

  /// Shown after the user took themselves off a capsule.
  ///
  /// In en, this message translates to:
  /// **'You are no longer a co-author'**
  String get capsulesLeftCoAuthors;

  /// Shown when a capsule link opens a capsule the user may not see (or that is gone).
  ///
  /// In en, this message translates to:
  /// **'This capsule is not shared with you'**
  String get capsulesLinkNotShared;

  /// On the photo of an opened loop capsule: it is a loop of this many frames.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Loop · 1 frame} other{Loop · {count} frames}}'**
  String capsulesLoopBadge(int count);

  /// Screen reader label of the mark on a loop capsule's picture.
  ///
  /// In en, this message translates to:
  /// **'Loop'**
  String get capsulesLoopMark;

  /// Spoken name of the ⋯ button of an opened capsule.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get capsulesMore;

  /// No description provided for @capsulesOpenInMonth.
  ///
  /// In en, this message translates to:
  /// **'In a month'**
  String get capsulesOpenInMonth;

  /// No description provided for @capsulesOpenInYear.
  ///
  /// In en, this message translates to:
  /// **'In a year'**
  String get capsulesOpenInYear;

  /// Button on the pin map: back to the phone's position.
  ///
  /// In en, this message translates to:
  /// **'Back to where I am'**
  String get capsulesPinBack;

  /// How to move the pin; it stays within 1 km.
  ///
  /// In en, this message translates to:
  /// **'Drag the map to put the capsule on the exact spot, within 1 km.'**
  String get capsulesPinHint;

  /// Sheet title (and hint of the place pill): move the capsule's pin.
  ///
  /// In en, this message translates to:
  /// **'Move the pin'**
  String get capsulesPinTitle;

  /// Shown while the map is dragged past 1 km.
  ///
  /// In en, this message translates to:
  /// **'A capsule stays within 1 km of where you are.'**
  String get capsulesPinTooFar;

  /// Button: the capsule goes to the pin.
  ///
  /// In en, this message translates to:
  /// **'Put it here'**
  String get capsulesPinUse;

  /// No description provided for @capsulesQueued.
  ///
  /// In en, this message translates to:
  /// **'Saved on your phone. It will be uploaded when you are online again.'**
  String get capsulesQueued;

  /// Screen reader label of the reply button on someone's capsule.
  ///
  /// In en, this message translates to:
  /// **'Reply to the author'**
  String get capsulesQuickReply;

  /// Under the capsule's title in the quick reply card: the capsule is sent along.
  ///
  /// In en, this message translates to:
  /// **'goes with your message'**
  String get capsulesQuickReplyAttached;

  /// Hint of the quick reply field (the capsule's author).
  ///
  /// In en, this message translates to:
  /// **'Write to {name}…'**
  String capsulesQuickReplyHint(String name);

  /// Shown after a quick reply went to the author's chat.
  ///
  /// In en, this message translates to:
  /// **'Sent to {name}'**
  String capsulesQuickReplySent(String name);

  /// Accessibility label of a reaction button.
  ///
  /// In en, this message translates to:
  /// **'React with {emoji}'**
  String capsulesReactWith(String emoji);

  /// No description provided for @capsulesReactionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save your reaction'**
  String get capsulesReactionFailed;

  /// No description provided for @capsulesReply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get capsulesReply;

  /// The pill at the bottom of someone else's capsule that writes to them in chat, and the title of that card.
  ///
  /// In en, this message translates to:
  /// **'Reply to {name}'**
  String capsulesReplyTo(String name);

  /// Chip above the comment field while replying to someone.
  ///
  /// In en, this message translates to:
  /// **'Replying to {name}'**
  String capsulesReplyingTo(String name);

  /// No description provided for @capsulesReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get capsulesReport;

  /// No description provided for @capsulesReportAbuse.
  ///
  /// In en, this message translates to:
  /// **'Harassment or hate'**
  String get capsulesReportAbuse;

  /// No description provided for @capsulesReportCapsule.
  ///
  /// In en, this message translates to:
  /// **'Report capsule'**
  String get capsulesReportCapsule;

  /// Under "What is wrong with it?" when reporting.
  ///
  /// In en, this message translates to:
  /// **'The Later team will look at it. The author is not told who reported it.'**
  String get capsulesReportHint;

  /// No description provided for @capsulesReportNudity.
  ///
  /// In en, this message translates to:
  /// **'Nudity'**
  String get capsulesReportNudity;

  /// No description provided for @capsulesReportOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get capsulesReportOther;

  /// No description provided for @capsulesReportPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Private information'**
  String get capsulesReportPrivacy;

  /// No description provided for @capsulesReportSent.
  ///
  /// In en, this message translates to:
  /// **'Thanks for telling us. The Later team will look at it.'**
  String get capsulesReportSent;

  /// No description provided for @capsulesReportSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam'**
  String get capsulesReportSpam;

  /// No description provided for @capsulesReportTitle.
  ///
  /// In en, this message translates to:
  /// **'What is wrong with it?'**
  String get capsulesReportTitle;

  /// No description provided for @capsulesReportViolence.
  ///
  /// In en, this message translates to:
  /// **'Violence'**
  String get capsulesReportViolence;

  /// Line under a comment that shows its folded replies.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{See {count} reply} other{See {count} replies}}'**
  String capsulesSeeReplies(int count);

  /// Screen reader label of the share button in a capsule.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get capsulesShare;

  /// Text shared with a capsule link.
  ///
  /// In en, this message translates to:
  /// **'A time capsule on Later: {title}\n{link}'**
  String capsulesShareMessage(String title, String link);

  /// In the ⋯ menu of an opened capsule: closes it and centres the map on its pin.
  ///
  /// In en, this message translates to:
  /// **'Show on the map'**
  String get capsulesShowOnMap;

  /// Loop speed: 150 ms per frame.
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get capsulesSpeedFast;

  /// Loop speed: 300 ms per frame (default).
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get capsulesSpeedNormal;

  /// Loop speed: 500 ms per frame.
  ///
  /// In en, this message translates to:
  /// **'Slow'**
  String get capsulesSpeedSlow;

  /// Label before the friend a capsule is sent to, on the Create page.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get capsulesTo;

  /// Title when the cap is nearly unscrewed.
  ///
  /// In en, this message translates to:
  /// **'Almost…'**
  String get capsulesUnsealAlmost;

  /// Title as the cap comes off and a rolled scroll rises out of the time capsule.
  ///
  /// In en, this message translates to:
  /// **'Something is inside'**
  String get capsulesUnsealInside;

  /// Title while the cap is being unscrewed.
  ///
  /// In en, this message translates to:
  /// **'Keep turning…'**
  String get capsulesUnsealKeep;

  /// Engraved on the brass plate: the day the capsule may be opened. Capitals.
  ///
  /// In en, this message translates to:
  /// **'OPEN {date}'**
  String capsulesUnsealOpen(String date);

  /// Engraved on the brass plate of the time capsule, capitals, very short.
  ///
  /// In en, this message translates to:
  /// **'TIME CAPSULE'**
  String get capsulesUnsealPlate;

  /// Engraved on the brass plate: the day the capsule was left. Capitals.
  ///
  /// In en, this message translates to:
  /// **'SEALED {date}'**
  String capsulesUnsealSealed(String date);

  /// Under a sealed time capsule (a steel tube with a screw cap): a tap on the cap starts opening it.
  ///
  /// In en, this message translates to:
  /// **'Touch the cap'**
  String get capsulesUnsealTouch;

  /// Title while the user looks down at the cap of a time capsule and must unscrew it.
  ///
  /// In en, this message translates to:
  /// **'Turn it to open'**
  String get capsulesUnsealTurn;

  /// Under the title: how to unscrew the cap, by drawing circles on it with a finger.
  ///
  /// In en, this message translates to:
  /// **'Draw circles on the cap, anticlockwise'**
  String get capsulesUnsealTurnHint;

  /// Title over the rolled scroll that holds the photo.
  ///
  /// In en, this message translates to:
  /// **'Unroll it'**
  String get capsulesUnsealUnroll;

  /// Under the title: pull the scroll down with a finger to unroll it.
  ///
  /// In en, this message translates to:
  /// **'Pull the scroll down'**
  String get capsulesUnsealUnrollHint;

  /// Create page, "Who sees it" row: a public capsule.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get capsulesWhoEveryone;

  /// Create page, "Who sees it" row: a friends-only capsule.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get capsulesWhoFriends;

  /// Create page, "Who sees it" row: a private capsule.
  ///
  /// In en, this message translates to:
  /// **'Only me'**
  String get capsulesWhoOnlyMe;

  /// Line on the user's own capsule (or one they co-authored) naming the others who made it.
  ///
  /// In en, this message translates to:
  /// **'With {names}'**
  String capsulesWith(String names);

  /// The gift tag on a wrapped capsule: who left it (the name is shown bold).
  ///
  /// In en, this message translates to:
  /// **'From {name}'**
  String capsulesWrapFrom(String name);

  /// The gift tag on a wrapped capsule the user left themselves.
  ///
  /// In en, this message translates to:
  /// **'From you'**
  String get capsulesWrapFromYou;

  /// Screen reader label of a wrapped capsule; a double tap opens it at once.
  ///
  /// In en, this message translates to:
  /// **'Open the capsule'**
  String get capsulesWrapOpen;

  /// On a wrapped capsule, top: how long it waited since it was left.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Waited 1 day} other{Waited {count} days}}'**
  String capsulesWrapWaited(int count);

  /// No description provided for @capsulesYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get capsulesYou;

  /// Accessibility label of the back arrow.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// Under a text field: how many characters are typed out of the most allowed, e.g. 11 / 30.
  ///
  /// In en, this message translates to:
  /// **'{count} / {max}'**
  String commonCharCounter(int count, int max);

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get commonErrorGeneric;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get commonLoading;

  /// Accessibility label of a red count badge (new messages, requests).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} new} other{{count} new}}'**
  String commonNewCount(int count);

  /// No description provided for @commonNoConnection.
  ///
  /// In en, this message translates to:
  /// **'No connection. Please try again.'**
  String get commonNoConnection;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonRetry;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get commonSearchHint;

  /// File size in bytes.
  ///
  /// In en, this message translates to:
  /// **'{size} B'**
  String commonSizeBytes(String size);

  /// No description provided for @commonSizeGigabytes.
  ///
  /// In en, this message translates to:
  /// **'{size} GB'**
  String commonSizeGigabytes(String size);

  /// No description provided for @commonSizeKilobytes.
  ///
  /// In en, this message translates to:
  /// **'{size} KB'**
  String commonSizeKilobytes(String size);

  /// No description provided for @commonSizeMegabytes.
  ///
  /// In en, this message translates to:
  /// **'{size} MB'**
  String commonSizeMegabytes(String size);

  /// Under the loader after 8 seconds of waiting, above a Try again button.
  ///
  /// In en, this message translates to:
  /// **'Still loading. The connection looks slow.'**
  String get commonSlowLoading;

  /// On a photo that failed to load: a tap loads it again.
  ///
  /// In en, this message translates to:
  /// **'Tap to retry'**
  String get commonTapToRetry;

  /// A toast's button that takes back what was just done (a deleted notification comes back).
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get commonUndo;

  /// No description provided for @commonUnknownUser.
  ///
  /// In en, this message translates to:
  /// **'Unknown user'**
  String get commonUnknownUser;

  /// No description provided for @commonUnknownUsername.
  ///
  /// In en, this message translates to:
  /// **'unknown'**
  String get commonUnknownUsername;

  /// Title of a capsule that has none.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get commonUntitled;

  /// No description provided for @commonUsernameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a username'**
  String get commonUsernameRequired;

  /// Letters are a-z only (Latin, lower case).
  ///
  /// In en, this message translates to:
  /// **'Use 3-30 letters, numbers, dots, dashes or underscores'**
  String get commonUsernameRules;

  /// No description provided for @commonUsernameTaken.
  ///
  /// In en, this message translates to:
  /// **'Username already taken'**
  String get commonUsernameTaken;

  /// Small label above name, username, about me and home town on Edit profile.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get editProfileAboutYou;

  /// Value of an empty row on Edit profile (home town, about me).
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get editProfileAdd;

  /// Value of the cover photo and photo rows on Edit profile.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get editProfileChange;

  /// Row on Edit profile.
  ///
  /// In en, this message translates to:
  /// **'Cover photo'**
  String get editProfileCover;

  /// Row and sheet title: the town shown under the name on the postcard.
  ///
  /// In en, this message translates to:
  /// **'Home town'**
  String get editProfileHomeTown;

  /// Error after saving the home town.
  ///
  /// In en, this message translates to:
  /// **'Your home town could not be saved. Please try again.'**
  String get editProfileHomeTownFailed;

  /// Placeholder in the empty home town field.
  ///
  /// In en, this message translates to:
  /// **'Warsaw'**
  String get editProfileHomeTownHint;

  /// Under the home town field.
  ///
  /// In en, this message translates to:
  /// **'Shown on your postcard and in your Passport.'**
  String get editProfileHomeTownNote;

  /// Toast after the home town was saved on its settings page.
  ///
  /// In en, this message translates to:
  /// **'Home town updated'**
  String get editProfileHomeTownUpdated;

  /// Row on Edit profile: the profile photo (shown in the stamp).
  ///
  /// In en, this message translates to:
  /// **'Your photo'**
  String get editProfilePhoto;

  /// Row on Edit profile: the stamp's shape and colour.
  ///
  /// In en, this message translates to:
  /// **'Stamp'**
  String get editProfileStamp;

  /// Value of the Stamp row: shape and colour names.
  ///
  /// In en, this message translates to:
  /// **'{shape} · {colour}'**
  String editProfileStampValue(String shape, String colour);

  /// Title of the page where the user edits their postcard and details.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfileTitle;

  /// Small label above cover photo, photo and stamp on Edit profile.
  ///
  /// In en, this message translates to:
  /// **'Your postcard'**
  String get editProfileYourPostcard;

  /// No description provided for @failureNotFound.
  ///
  /// In en, this message translates to:
  /// **'This item no longer exists.'**
  String get failureNotFound;

  /// No description provided for @failurePermission.
  ///
  /// In en, this message translates to:
  /// **'You are not allowed to do that.'**
  String get failurePermission;

  /// Under followersEmptyTitle on the user's own profile.
  ///
  /// In en, this message translates to:
  /// **'People who follow your capsules show up here.'**
  String get followersEmptyHint;

  /// Under followersEmptyTitle on someone else's profile.
  ///
  /// In en, this message translates to:
  /// **'People who follow their capsules show up here.'**
  String get followersEmptyHintOther;

  /// Title of the empty Followers tab (the user's own profile or someone else's).
  ///
  /// In en, this message translates to:
  /// **'No followers yet'**
  String get followersEmptyTitle;

  /// Under followingEmptyTitle on the user's own profile.
  ///
  /// In en, this message translates to:
  /// **'People you follow show up here.'**
  String get followingEmptyHint;

  /// Under followingEmptyTitle on someone else's profile.
  ///
  /// In en, this message translates to:
  /// **'People they follow show up here.'**
  String get followingEmptyHintOther;

  /// Title of the empty Following tab (the user's own profile or someone else's).
  ///
  /// In en, this message translates to:
  /// **'Not following anyone yet'**
  String get followingEmptyTitle;

  /// Button that accepts a received friend request.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get friendsAccept;

  /// Accessibility label of the add icon on a suggestion when that user already sent a request.
  ///
  /// In en, this message translates to:
  /// **'Accept friend request'**
  String get friendsAcceptRequestLabel;

  /// Main button on the profile of someone who is not a friend yet: sends a friend request.
  ///
  /// In en, this message translates to:
  /// **'Add friend'**
  String get friendsAdd;

  /// Small button on a suggested person: sends them a friend request.
  ///
  /// In en, this message translates to:
  /// **'+ Add'**
  String get friendsAddPlus;

  /// No description provided for @friendsAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add friends'**
  String get friendsAddTitle;

  /// Small label above the received friend requests (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'Asked to be your friend'**
  String get friendsAskedToBeFriend;

  /// Menu item and confirm button that block a user.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get friendsBlock;

  /// Under the title of the Block card: what blocking does and where to undo it; {name} is their first name.
  ///
  /// In en, this message translates to:
  /// **'{name} will not see your profile or capsules and cannot message you. Unblock in Settings, Blocked users.'**
  String friendsBlockConfirmBody(String name);

  /// Title of the card that asks before blocking someone; {name} is their full name.
  ///
  /// In en, this message translates to:
  /// **'Block {name}?'**
  String friendsBlockConfirmTitle(String name);

  /// How many friends the user has, at the end of My friends.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 friend} other{{count} friends}}'**
  String friendsCount(int count);

  /// Closes the Pin to your profile sheet and saves the pins.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get friendsDone;

  /// Text button next to the pinned friends label: opens the Pin a friend sheet.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get friendsEdit;

  /// No description provided for @friendsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No friends added yet'**
  String get friendsEmpty;

  /// Under "No friends added yet" on My friends: how to find people.
  ///
  /// In en, this message translates to:
  /// **'Search by @username or scan a friend\'s QR code. People your friends know show up here.'**
  String get friendsEmptyHint;

  /// No description provided for @friendsErrorAcceptRequest.
  ///
  /// In en, this message translates to:
  /// **'Failed to accept request'**
  String get friendsErrorAcceptRequest;

  /// No description provided for @friendsErrorBlock.
  ///
  /// In en, this message translates to:
  /// **'Failed to block user'**
  String get friendsErrorBlock;

  /// No description provided for @friendsErrorCancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Failed to cancel request'**
  String get friendsErrorCancelRequest;

  /// No description provided for @friendsErrorFollow.
  ///
  /// In en, this message translates to:
  /// **'Failed to follow user'**
  String get friendsErrorFollow;

  /// Shown instead of the suggestions on Add Friends when the search fails; tapping it retries.
  ///
  /// In en, this message translates to:
  /// **'Could not load users'**
  String get friendsErrorLoadUsers;

  /// No description provided for @friendsErrorRejectRequest.
  ///
  /// In en, this message translates to:
  /// **'Failed to reject request'**
  String get friendsErrorRejectRequest;

  /// No description provided for @friendsErrorRemoveFriend.
  ///
  /// In en, this message translates to:
  /// **'Failed to remove friend'**
  String get friendsErrorRemoveFriend;

  /// No description provided for @friendsErrorSendRequest.
  ///
  /// In en, this message translates to:
  /// **'Failed to send friend request'**
  String get friendsErrorSendRequest;

  /// No description provided for @friendsErrorUnblock.
  ///
  /// In en, this message translates to:
  /// **'Failed to unblock user'**
  String get friendsErrorUnblock;

  /// No description provided for @friendsErrorUnfollow.
  ///
  /// In en, this message translates to:
  /// **'Failed to unfollow user'**
  String get friendsErrorUnfollow;

  /// No description provided for @friendsFindByUsernameHint.
  ///
  /// In en, this message translates to:
  /// **'Search by @username or scan a friend\'s QR code. People your friends know show up here.'**
  String get friendsFindByUsernameHint;

  /// Follows someone: the pill on their profile and on a row of the Followers / Following lists.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get friendsFollow;

  /// Row with a switch in a friend's menu: following the friend (notifications about their capsules). The name is the friend's first name.
  ///
  /// In en, this message translates to:
  /// **'Notifications about {name}\'s capsules'**
  String friendsFollowRow(String name);

  /// No description provided for @friendsFollowed.
  ///
  /// In en, this message translates to:
  /// **'Following! You\'ll get notifications about their capsules'**
  String get friendsFollowed;

  /// State of the follow button when the user already follows this friend.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get friendsFollowing;

  /// No description provided for @friendsFriendCapsulesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Friend\'s capsules will appear here'**
  String get friendsFriendCapsulesEmpty;

  /// No description provided for @friendsFriendCapsulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Friend\'s capsules'**
  String get friendsFriendCapsulesTitle;

  /// Add friends: look for friends among the phone's contacts (opt-in).
  ///
  /// In en, this message translates to:
  /// **'From your contacts'**
  String get friendsFromContacts;

  /// Contacts permission was refused.
  ///
  /// In en, this message translates to:
  /// **'Later needs access to your contacts for this'**
  String get friendsFromContactsDenied;

  /// Explains what the contacts look-up sends and keeps, before it starts.
  ///
  /// In en, this message translates to:
  /// **'Later reads the email addresses in your contacts on this phone and sends only scrambled fingerprints of them. You see the people who chose to be found; nothing from your contacts is kept. Once an hour.'**
  String get friendsFromContactsExplain;

  /// The look-up failed.
  ///
  /// In en, this message translates to:
  /// **'Could not look for friends now'**
  String get friendsFromContactsFailed;

  /// Button that starts the contacts look-up.
  ///
  /// In en, this message translates to:
  /// **'Look for friends'**
  String get friendsFromContactsGo;

  /// No one from the contacts was found.
  ///
  /// In en, this message translates to:
  /// **'None of your contacts can be found on Later yet'**
  String get friendsFromContactsNone;

  /// The look-up runs once an hour.
  ///
  /// In en, this message translates to:
  /// **'You looked a moment ago. Try again in an hour.'**
  String get friendsFromContactsTooSoon;

  /// Accessibility label of the cross that hides a suggested friend.
  ///
  /// In en, this message translates to:
  /// **'Hide suggestion'**
  String get friendsHideSuggestionLabel;

  /// Screen reader label of the three dots button on a friend's row.
  ///
  /// In en, this message translates to:
  /// **'More for {name}'**
  String friendsMoreFor(String name);

  /// After the @username of a suggested person.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 mutual friend} other{{count} mutual friends}}'**
  String friendsMutualCount(int count);

  /// No description provided for @friendsMyFriendsTitle.
  ///
  /// In en, this message translates to:
  /// **'My friends'**
  String get friendsMyFriendsTitle;

  /// Main button when the opened profile is the user's own.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get friendsMyProfile;

  /// No description provided for @friendsNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No friends match your search'**
  String get friendsNoMatches;

  /// Under 'No friend requests' on the Requests tab of Add friends.
  ///
  /// In en, this message translates to:
  /// **'When someone asks to be your friend, it shows up here'**
  String get friendsNoRequestsHint;

  /// No description provided for @friendsNoSuggestions.
  ///
  /// In en, this message translates to:
  /// **'No more suggested friends'**
  String get friendsNoSuggestions;

  /// Declines a friend request.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get friendsNotNow;

  /// No description provided for @friendsOpenChat.
  ///
  /// In en, this message translates to:
  /// **'Open chat'**
  String get friendsOpenChat;

  /// Small label above the suggested people (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'People you may know'**
  String get friendsPeopleYouMayKnow;

  /// Under the Pin to your profile title: how many friends are pinned of the most allowed.
  ///
  /// In en, this message translates to:
  /// **'{pinned} of {max} pinned'**
  String friendsPinSheetCount(int pinned, int max);

  /// Hint of the search field in the Pin to your profile sheet.
  ///
  /// In en, this message translates to:
  /// **'Find a friend'**
  String get friendsPinSheetSearch;

  /// Title of the sheet where the user chooses the friends pinned to their profile.
  ///
  /// In en, this message translates to:
  /// **'Pin to your profile'**
  String get friendsPinSheetTitle;

  /// Row in a friend's menu: pins the friend at the top of the user's profile friends.
  ///
  /// In en, this message translates to:
  /// **'Pin to my profile'**
  String get friendsPinToProfile;

  /// Small label above the row of pinned friends on My friends (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'Pinned on your profile'**
  String get friendsPinnedOnProfile;

  /// Under the scan window of the QR scanner.
  ///
  /// In en, this message translates to:
  /// **'Point at a Later code'**
  String get friendsQrHint;

  /// No description provided for @friendsQrInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid QR code. Please scan a Later profile QR code.'**
  String get friendsQrInvalid;

  /// No description provided for @friendsQrTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan QR Code'**
  String get friendsQrTitle;

  /// Button that rejects a received friend request.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get friendsReject;

  /// Confirm button of the remove-friend dialog.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get friendsRemoveAction;

  /// Under the title of the Remove friend card; {name} is their first name.
  ///
  /// In en, this message translates to:
  /// **'You can add {name} again later.'**
  String friendsRemoveConfirmBody(String name);

  /// Title of the card that asks before removing a friend; {name} is their first name.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from friends?'**
  String friendsRemoveConfirmTitle(String name);

  /// Row in a friend's menu: asks to confirm, then removes the friend.
  ///
  /// In en, this message translates to:
  /// **'Remove friend'**
  String get friendsRemoveFriend;

  /// Menu item that reports a user.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get friendsReport;

  /// No description provided for @friendsRequestAccepted.
  ///
  /// In en, this message translates to:
  /// **'Friend request accepted!'**
  String get friendsRequestAccepted;

  /// Toast when the user taps add on someone they already sent a request to.
  ///
  /// In en, this message translates to:
  /// **'Friend request already exists'**
  String get friendsRequestAlreadyExists;

  /// No description provided for @friendsRequestCancelled.
  ///
  /// In en, this message translates to:
  /// **'Friend request cancelled'**
  String get friendsRequestCancelled;

  /// No description provided for @friendsRequestRejected.
  ///
  /// In en, this message translates to:
  /// **'Friend request rejected'**
  String get friendsRequestRejected;

  /// No description provided for @friendsRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Friend request sent!'**
  String get friendsRequestSent;

  /// Shown instead of + Add when the user already sent a friend request.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get friendsRequested;

  /// Under "No requests yet".
  ///
  /// In en, this message translates to:
  /// **'When someone asks to be your friend, it shows up here'**
  String get friendsRequestsEmptySubtitle;

  /// Empty received friend requests.
  ///
  /// In en, this message translates to:
  /// **'No requests yet'**
  String get friendsRequestsEmptyTitle;

  /// Tab of the friend requests page: the requests received, with how many when there are any.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Received} other{Received ({count})}}'**
  String friendsRequestsReceivedTabCount(int count);

  /// Tab of the friend requests page: the requests sent, with how many when there are any.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Sent} other{Sent ({count})}}'**
  String friendsRequestsSentTabCount(int count);

  /// Tab on Add friends with the friend requests the user received, and how many.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Requests} other{Requests ({count})}}'**
  String friendsRequestsTab(int count);

  /// No description provided for @friendsRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Friend Requests'**
  String get friendsRequestsTitle;

  /// Tile on Add friends: opens the QR code scanner.
  ///
  /// In en, this message translates to:
  /// **'Scan a friend\'s code'**
  String get friendsScanTile;

  /// Search hint on My friends (searches only among the user's friends). Keep it short.
  ///
  /// In en, this message translates to:
  /// **'Find my friends'**
  String get friendsSearchHint;

  /// Hint of the people search on Add friends (by name or username).
  ///
  /// In en, this message translates to:
  /// **'Name or @username'**
  String get friendsSearchPeopleHint;

  /// Small label above the people found by the search on Add friends (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'Found'**
  String get friendsSearchResults;

  /// No description provided for @friendsSendCapsule.
  ///
  /// In en, this message translates to:
  /// **'Send Capsule'**
  String get friendsSendCapsule;

  /// Accessibility label of the add icon on a suggested friend.
  ///
  /// In en, this message translates to:
  /// **'Send friend request'**
  String get friendsSendRequestLabel;

  /// Small label above the friend requests the user sent (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'Sent by you'**
  String get friendsSentByYou;

  /// No description provided for @friendsSentEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Friend requests you send\nwill appear here'**
  String get friendsSentEmptySubtitle;

  /// No description provided for @friendsSentEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No sent requests'**
  String get friendsSentEmptyTitle;

  /// Tile on Add friends: opens the user's own shareable card (profile link and QR code).
  ///
  /// In en, this message translates to:
  /// **'Share your Later card'**
  String get friendsShareCardTile;

  /// No description provided for @friendsShareProfile.
  ///
  /// In en, this message translates to:
  /// **'Share Profile'**
  String get friendsShareProfile;

  /// Row in a friend's menu: shares the friend's profile link. The name is the friend's first name.
  ///
  /// In en, this message translates to:
  /// **'Share {name}\'s card'**
  String friendsShareTheirCard(String name);

  /// Tab on Add friends with people the user may know.
  ///
  /// In en, this message translates to:
  /// **'Suggested'**
  String get friendsSuggestedTab;

  /// No description provided for @friendsSuggestionRemoved.
  ///
  /// In en, this message translates to:
  /// **'Suggested friend removed from the list!'**
  String get friendsSuggestionRemoved;

  /// No description provided for @friendsThisIsYou.
  ///
  /// In en, this message translates to:
  /// **'This is your account'**
  String get friendsThisIsYou;

  /// No description provided for @friendsUnfollowed.
  ///
  /// In en, this message translates to:
  /// **'Unfollowed successfully'**
  String get friendsUnfollowed;

  /// Main button on the profile of someone who is already a friend: opens their friend profile.
  ///
  /// In en, this message translates to:
  /// **'View Profile'**
  String get friendsViewProfile;

  /// Accessibility label of the heart on a capsule that is not a favourite.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get historyAddToFavorites;

  /// Text of the 'Take it again' sheet. {distance} is like '350 m'.
  ///
  /// In en, this message translates to:
  /// **'You are {distance} away. Walk there and the camera opens with the old photo as a faint guide, so the new one lines up with it.'**
  String historyAgainHint(String distance);

  /// Text of the 'Take it again' sheet when the user is at the place.
  ///
  /// In en, this message translates to:
  /// **'You are right here. The camera opens with the old photo as a faint guide, so the new one lines up with it.'**
  String get historyAgainHintHere;

  /// Grey line under the title of the 'Take it again' sheet. {place} is a town or a district.
  ///
  /// In en, this message translates to:
  /// **'{place} · one place, year after year'**
  String historyAgainSubtitle(String place);

  /// Tile in the menu of a held place: opens the list of capsules left there.
  ///
  /// In en, this message translates to:
  /// **'All capsules here'**
  String get historyAllCapsulesHere;

  /// Label of the clock button on My places: back to the capsules by time.
  ///
  /// In en, this message translates to:
  /// **'By time'**
  String get historyByTime;

  /// How many capsules, in labels of My capsules ("December 2026 · 9 capsules, 3 towns").
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 capsule} other{{count} capsules}}'**
  String historyCapsulesCount(int count);

  /// Chip under the title of My capsules: every capsule. One short word.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get historyChipAll;

  /// A chip with a number after its word, on the Waiting and year pages.
  ///
  /// In en, this message translates to:
  /// **'{label} {count}'**
  String historyChipCount(String label, int count);

  /// Chip under the title of My capsules: the capsules with a heart. One short word.
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get historyChipFavourites;

  /// Chip of My places: only what is close to the user.
  ///
  /// In en, this message translates to:
  /// **'Near me'**
  String get historyChipNearMe;

  /// Chip under the title of My capsules: the capsules that can be opened. One short word.
  ///
  /// In en, this message translates to:
  /// **'Opened'**
  String get historyChipOpened;

  /// Row of the menu of a capsule in My capsules: starts choosing several capsules.
  ///
  /// In en, this message translates to:
  /// **'Choose several'**
  String get historyChooseSeveral;

  /// Green word after the chips of the filters that are on: turns them all off.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get historyClear;

  /// No description provided for @historyColorBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get historyColorBlue;

  /// No description provided for @historyColorGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get historyColorGreen;

  /// No description provided for @historyColorOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get historyColorOrange;

  /// No description provided for @historyColorPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get historyColorPurple;

  /// Capsule pin colour in the filter menu and on the filter button.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get historyColorRed;

  /// No description provided for @historyColorYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get historyColorYellow;

  /// No description provided for @historyCreateFirst.
  ///
  /// In en, this message translates to:
  /// **'Create a capsule'**
  String get historyCreateFirst;

  /// Label of several days in a row on a month's page, in capitals on screen. {from} is a day number, {to} a day with its month as the language writes it.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String historyDayRange(String from, String to);

  /// Title of the dialog that confirms deleting the selected capsules.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Delete {count} capsule?} other{Delete {count} capsules?}}'**
  String historyDeleteConfirm(int count);

  /// Toast after the selected capsules were deleted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} capsule deleted} other{{count} capsules deleted}}'**
  String historyDeleted(int count);

  /// Distance to a town, in kilometres.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String historyDistanceKm(String km);

  /// Distance to a town, in metres.
  ///
  /// In en, this message translates to:
  /// **'{metres} m'**
  String historyDistanceMetres(int metres);

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No capsules yet'**
  String get historyEmpty;

  /// No description provided for @historyEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Take a photo, leave it at a place and choose when it opens.'**
  String get historyEmptySubtitle;

  /// No description provided for @historyErrorDelete.
  ///
  /// In en, this message translates to:
  /// **'Could not delete capsules'**
  String get historyErrorDelete;

  /// No description provided for @historyErrorFavorites.
  ///
  /// In en, this message translates to:
  /// **'Could not update favorites'**
  String get historyErrorFavorites;

  /// Label above the list of the towns that are not shown as cards on My places, when the towns are in order of distance.
  ///
  /// In en, this message translates to:
  /// **'Farther away'**
  String get historyFartherAway;

  /// Toast after the heart is tapped.
  ///
  /// In en, this message translates to:
  /// **'{title} added to favorites'**
  String historyFavoriteAdded(String title);

  /// Toast after the heart is tapped again.
  ///
  /// In en, this message translates to:
  /// **'{title} removed from favorites'**
  String historyFavoriteRemoved(String title);

  /// Switch at the end of the sort and filter sheet.
  ///
  /// In en, this message translates to:
  /// **'Favourites only'**
  String get historyFavouritesOnly;

  /// Filter choice that filters nothing, first in every row of the sort and filter sheet.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get historyFilterAny;

  /// Screen reader label of the filter button in the header of My capsules, and the title of the sheet it opens.
  ///
  /// In en, this message translates to:
  /// **'Sort and filter'**
  String get historyFilterButton;

  /// Filter button (when no filter is chosen) and title of the filter menu. Short.
  ///
  /// In en, this message translates to:
  /// **'Filter By'**
  String get historyFilterBy;

  /// Filter option (also on the filter button): only capsules marked as favourite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get historyFilterFavorite;

  /// Label of a filter row: made alone or with friends.
  ///
  /// In en, this message translates to:
  /// **'Made'**
  String get historyFilterMade;

  /// Label of a filter row: what keeps the capsule closed (a day, a place).
  ///
  /// In en, this message translates to:
  /// **'It opens'**
  String get historyFilterOpens;

  /// Label of the filter row with the six pin colours.
  ///
  /// In en, this message translates to:
  /// **'Pin colour'**
  String get historyFilterPinColour;

  /// Label of a filter row: whether the capsule still waits or is opened.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get historyFilterState;

  /// Label of a filter row: who can see the capsule.
  ///
  /// In en, this message translates to:
  /// **'Who can see it'**
  String get historyFilterWho;

  /// End of the line under the years in the month picker, for the user's first year. {month} is the month's name on its own.
  ///
  /// In en, this message translates to:
  /// **'your first one was in {month}'**
  String historyFirstOneIn(String month);

  /// Small green pill on the shared picture of a year. Short.
  ///
  /// In en, this message translates to:
  /// **'Get Later'**
  String get historyGetLater;

  /// The end of the last line of My capsules, after the number of capsules ("1 024 capsules in 212 towns").
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{in 1 town} other{in {count} towns}}'**
  String historyInTowns(int count);

  /// Line in the menu of a held place: when its newest capsule was left.
  ///
  /// In en, this message translates to:
  /// **'Last one {date}'**
  String historyLastOne(String date);

  /// Red row of the menu of a friend's capsule the user co-authored: takes the user off it.
  ///
  /// In en, this message translates to:
  /// **'Leave this capsule'**
  String get historyLeaveCapsule;

  /// Today card title inviting to leave a capsule.
  ///
  /// In en, this message translates to:
  /// **'Leave a capsule'**
  String get historyLeaveHere;

  /// Today card action: opens the camera to leave today's capsule.
  ///
  /// In en, this message translates to:
  /// **'Leave one today'**
  String get historyLeaveToday;

  /// Tag on the photo of the capsule left today.
  ///
  /// In en, this message translates to:
  /// **'Left today'**
  String get historyLeftToday;

  /// No description provided for @historyLoadError.
  ///
  /// In en, this message translates to:
  /// **'Your capsules could not be loaded'**
  String get historyLoadError;

  /// Title of a card on My places when the phone's location is unknown.
  ///
  /// In en, this message translates to:
  /// **'Location is off'**
  String get historyLocationOff;

  /// Under the title of the location card on My places.
  ///
  /// In en, this message translates to:
  /// **'Turn it on to see what is near you'**
  String get historyLocationOffHint;

  /// Filter choice: capsules the user made alone.
  ///
  /// In en, this message translates to:
  /// **'By me alone'**
  String get historyMadeAlone;

  /// Filter choice: capsules made with friends as co-authors.
  ///
  /// In en, this message translates to:
  /// **'With friends'**
  String get historyMadeWithFriends;

  /// Small grey label above the capsules a search, a chip or a filter found in My capsules.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 capsule found} other{{count} capsules found}}'**
  String historyMatches(int count);

  /// Label above search results in My capsules. {query} is what the user typed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 capsule for “{query}”} other{{count} capsules for “{query}”}}'**
  String historyMatchesFor(int count, String query);

  /// Under Other months: the first and the last of those months, by name.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String historyMonthRange(String from, String to);

  /// Part of the grey line of the row that opens a year.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String historyMonthsCount(int count);

  /// Start of the label above the towns of My places when the phone's location is unknown.
  ///
  /// In en, this message translates to:
  /// **'Most capsules first'**
  String get historyMostFirst;

  /// Green pill on a Today card of a place near the phone. {distance} is like '350 m'.
  ///
  /// In en, this message translates to:
  /// **'{distance} from you'**
  String historyNearFromYou(String distance);

  /// Green note beside the label of the capsules that wait for the user to be there.
  ///
  /// In en, this message translates to:
  /// **'nearest first'**
  String get historyNearestFirst;

  /// Today card line: the waiting capsule that opens soonest, with its day ("24 Dec"). At most about 22 characters.
  ///
  /// In en, this message translates to:
  /// **'Opens next · {date}'**
  String historyNextToOpen(String date);

  /// Grey line under a year's months: the months without capsules, as a list of month names.
  ///
  /// In en, this message translates to:
  /// **'No capsules: {months}'**
  String historyNoCapsulesIn(String months);

  /// No description provided for @historyNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No capsules match your search'**
  String get historyNoMatches;

  /// No description provided for @historyNoMatchesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Try another word, or reset the filters.'**
  String get historyNoMatchesSubtitle;

  /// Title of the empty card of My places when a chip leaves no capsules.
  ///
  /// In en, this message translates to:
  /// **'Nothing here'**
  String get historyNothingNear;

  /// Today card line when no capsule was left today.
  ///
  /// In en, this message translates to:
  /// **'Nothing left today yet'**
  String get historyNothingToday;

  /// Small switch on the camera that shows or hides the old photo of the place over the picture.
  ///
  /// In en, this message translates to:
  /// **'Old photo'**
  String get historyOldPhoto;

  /// Title above the user's capsules made on today's date in earlier years
  ///
  /// In en, this message translates to:
  /// **'On this day'**
  String get historyOnThisDay;

  /// On an On this day card: how long ago and the town ("1 year ago, Zegrze").
  ///
  /// In en, this message translates to:
  /// **'{ago}, {town}'**
  String historyOnThisDayWhere(String ago, String town);

  /// Today card action: opens the camera.
  ///
  /// In en, this message translates to:
  /// **'Open the camera'**
  String get historyOpenCamera;

  /// Row on Other years: opens that year's page.
  ///
  /// In en, this message translates to:
  /// **'Open {year}'**
  String historyOpenYear(String year);

  /// Small pill on the photo of a card at the top of My capsules: this capsule was opened today. Two words.
  ///
  /// In en, this message translates to:
  /// **'Opened today'**
  String get historyOpenedToday;

  /// Filter choice: capsules that could be opened at once.
  ///
  /// In en, this message translates to:
  /// **'At once'**
  String get historyOpensAtOnce;

  /// Filter choice and chip: capsules that open at their place.
  ///
  /// In en, this message translates to:
  /// **'At a place'**
  String get historyOpensAtPlace;

  /// Filter choice and chip: capsules that need both a day and the place.
  ///
  /// In en, this message translates to:
  /// **'Both'**
  String get historyOpensBoth;

  /// Filter choice and chip: capsules that open on a day.
  ///
  /// In en, this message translates to:
  /// **'On a day'**
  String get historyOpensOnDay;

  /// Row in My capsules that opens the grid of the year's earlier months.
  ///
  /// In en, this message translates to:
  /// **'Other months of {year}'**
  String historyOtherMonths(String year);

  /// Pill in a town's header that opens the list of its other places, with how many.
  ///
  /// In en, this message translates to:
  /// **'Other places {count}'**
  String historyOtherPlaces(int count);

  /// Label above the list of the towns that are not shown as cards on My places, when the phone's location is unknown.
  ///
  /// In en, this message translates to:
  /// **'Other towns'**
  String get historyOtherTowns;

  /// Small button at the bottom of My capsules: opens the page with the earlier years. Two words.
  ///
  /// In en, this message translates to:
  /// **'Other years'**
  String get historyOtherYears;

  /// Small grey words at the bottom of the shared picture of a year, beside the app's name: what Later is.
  ///
  /// In en, this message translates to:
  /// **'photos left at places'**
  String get historyPhotosLeftAtPlaces;

  /// Title of the sheet with years and their months.
  ///
  /// In en, this message translates to:
  /// **'Pick a month'**
  String get historyPickMonth;

  /// How many places (spots inside towns) there are.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 place} other{{count} places}}'**
  String historyPlacesCount(int count);

  /// Title of the page of My capsules that lays the capsules out by where they were left, and the label of the pin button that opens it.
  ///
  /// In en, this message translates to:
  /// **'My places'**
  String get historyPlacesTitle;

  /// Capsule visibility: only friends can see it.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get historyPrivacyFriends;

  /// No description provided for @historyPrivacyPrivate.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get historyPrivacyPrivate;

  /// Capsule visibility in the filter menu and on the filter button.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get historyPrivacyPublic;

  /// Screen reader label of the cross on a filter chip. {filter} is the chip's words.
  ///
  /// In en, this message translates to:
  /// **'Remove {filter}'**
  String historyRemoveFilter(String filter);

  /// Accessibility label of the heart on a favourite capsule.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get historyRemoveFromFavorites;

  /// Button and menu item that clear the sort and/or the filters. Short.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get historyReset;

  /// In the grey line of a capsule's row, after the town: the day a waiting capsule was left. Lower case, it continues a line ("Kraków · left 12 Nov 2026").
  ///
  /// In en, this message translates to:
  /// **'left {date}'**
  String historyRowLeft(String date);

  /// In the grey line of a capsule's row: the day a capsule that waited for a date opened. Lower case, it continues a line ("left 12 Nov · opened 6 Dec").
  ///
  /// In en, this message translates to:
  /// **'opened {date}'**
  String historyRowOpened(String date);

  /// In the grey line of a capsule's row: a capsule made today, with the time ("today, 09:12"). Lower case.
  ///
  /// In en, this message translates to:
  /// **'today, {time}'**
  String historyRowToday(String time);

  /// In the grey line of a capsule's row: the friends it was made with. Lower case, it continues a line ("3 Dec 2026 · with Bob, Ola").
  ///
  /// In en, this message translates to:
  /// **'with {names}'**
  String historyRowWith(String names);

  /// No description provided for @historySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Find Capsules...'**
  String get historySearchHint;

  /// Row under the first waiting capsules in My capsules: opens the page with all of them.
  ///
  /// In en, this message translates to:
  /// **'See all {count} waiting'**
  String historySeeAllWaiting(int count);

  /// Today card action: opens the page of waiting capsules.
  ///
  /// In en, this message translates to:
  /// **'See all waiting'**
  String get historySeeWaiting;

  /// Button at the bottom of the month picker: opens the year's page.
  ///
  /// In en, this message translates to:
  /// **'See the whole of {year}'**
  String historySeeWholeYear(String year);

  /// Selection bar: how many capsules are selected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} selected} other{{count} selected}}'**
  String historySelectedCount(int count);

  /// Green action that shares the picture of a year.
  ///
  /// In en, this message translates to:
  /// **'Share it'**
  String get historyShareIt;

  /// Link on a year's card: share the year as one picture of squares.
  ///
  /// In en, this message translates to:
  /// **'Share {year} in squares'**
  String historyShareYear(String year);

  /// Row under the first capsules of a month in My capsules: opens that month's page. {month} is the month's name on its own, as the language writes it.
  ///
  /// In en, this message translates to:
  /// **'Show all {count} from {month}'**
  String historyShowAllFrom(int count, String month);

  /// Row under a town's card on My places: opens the town's page.
  ///
  /// In en, this message translates to:
  /// **'Show all {count} from {town}'**
  String historyShowAllIn(int count, String town);

  /// Row under the first towns of the list on My places: shows them all.
  ///
  /// In en, this message translates to:
  /// **'Show all {count} towns'**
  String historyShowAllTowns(int count);

  /// Green button of the sort and filter sheet: closes it and shows the capsules that match.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Show 1 capsule} other{Show {count} capsules}}'**
  String historyShowCount(int count);

  /// Button of the 'Take it again' sheet: shows the place on the map. Short.
  ///
  /// In en, this message translates to:
  /// **'Show the way'**
  String get historyShowTheWay;

  /// Sort button (when no sort is chosen) and title of the sort menu. Short: the button is a third of the screen.
  ///
  /// In en, this message translates to:
  /// **'Sort By'**
  String get historySortBy;

  /// Sort option: capsules closest to the user first.
  ///
  /// In en, this message translates to:
  /// **'Nearest first'**
  String get historySortClosest;

  /// No description provided for @historySortFarthest.
  ///
  /// In en, this message translates to:
  /// **'Farthest first'**
  String get historySortFarthest;

  /// No description provided for @historySortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get historySortNewest;

  /// Sort option (also shown on the sort button): oldest capsules first.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get historySortOldest;

  /// Sort choice in the sort and filter sheet: one short word.
  ///
  /// In en, this message translates to:
  /// **'Farthest'**
  String get historySortShortFarthest;

  /// Sort choice in the sort and filter sheet: one short word.
  ///
  /// In en, this message translates to:
  /// **'Nearest'**
  String get historySortShortNearest;

  /// Sort choice in the sort and filter sheet: one short word.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get historySortShortNewest;

  /// Sort choice in the sort and filter sheet: one short word.
  ///
  /// In en, this message translates to:
  /// **'Oldest'**
  String get historySortShortOldest;

  /// Title of the sort and filter sheet of My capsules.
  ///
  /// In en, this message translates to:
  /// **'Sort and filter'**
  String get historySortTitle;

  /// State of a capsule in its row: it is open (it never waited for anything). An adjective about the capsule, not a button. Followed by who can see it ("Open · Friends").
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get historyStateOpen;

  /// State of a capsule that waits for a day, in its row: how long is left and the day ("Opens in 12d 4h · on 19 Dec 2026"). One line, keep it short.
  ///
  /// In en, this message translates to:
  /// **'Opens in {time} · on {date}'**
  String historyStateOpensInOn(String time, String date);

  /// Part of the line under a year's title: how many of its capsules still wait.
  ///
  /// In en, this message translates to:
  /// **'{count} still waiting'**
  String historyStillWaiting(int count);

  /// Grey line on a Today card of a place near the phone where the user took a photo in an earlier year. Short: about 26 characters fit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You stood here 1 year ago} other{You stood here {count} years ago}}'**
  String historyStoodHere(int count);

  /// Today card line: whole hours until midnight, when the streak ends. At most about 22 characters.
  ///
  /// In en, this message translates to:
  /// **'Ends in {hours} h'**
  String historyStreakEnds(int hours);

  /// Today card title when the streak ends tonight (its days are drawn above). Short: one line of a 168 dp card.
  ///
  /// In en, this message translates to:
  /// **'Keep your streak'**
  String get historyStreakKeep;

  /// Today card line: today already counts for the streak of this many days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Streak safe · 1 day} other{Streak safe · {count} days}}'**
  String historyStreakSafe(int count);

  /// Green action on a Today card: take a new photo at the same place. Short: about 16 characters fit.
  ///
  /// In en, this message translates to:
  /// **'Take it again'**
  String get historyTakeAgain;

  /// Green button of the 'Take it again' sheet: opens the camera. Short: about 20 characters fit.
  ///
  /// In en, this message translates to:
  /// **'Take this year\'s photo'**
  String get historyTakeYearPhoto;

  /// Small grey hint above the grid of a year's months in My capsules.
  ///
  /// In en, this message translates to:
  /// **'Tap a month to open it'**
  String get historyTapMonth;

  /// Title of the History tab: the user's own capsules.
  ///
  /// In en, this message translates to:
  /// **'My capsules'**
  String get historyTitle;

  /// Small grey label above the cards at the top of My capsules: what there is to do today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get historyTodayLabel;

  /// Green action at the bottom of a wrapped capsule card at the top of My capsules: a tap shows the capsule on the map, where it is opened. At most 17 characters.
  ///
  /// In en, this message translates to:
  /// **'Open on the map'**
  String get historyTodayOnMap;

  /// Green action at the bottom of an On this day card in My capsules: a tap opens that capsule. Two or three words.
  ///
  /// In en, this message translates to:
  /// **'Open it'**
  String get historyTodayOpenIt;

  /// On a card at the top of My capsules: this capsule's day has come today, and how many days it waited. Short, one line of at most 20 characters.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Opens today} =1{Waited 1 day} other{Waited {count} days}}'**
  String historyTodayOpens(int count);

  /// On a card at the top of My capsules: this capsule's day came on an earlier day and it has not been opened yet, and how many days it waited. Short, one line of at most 20 characters.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Yours to open} =1{Waited 1 day} other{Waited {count} days}}'**
  String historyTodayYours(int count);

  /// How many towns, after the number of capsules in a month's label ("9 capsules, 3 towns").
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 town} other{{count} towns}}'**
  String historyTownsCount(int count);

  /// Button of the location card on My places: opens the phone's location settings.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get historyTurnOn;

  /// Small grey label above the capsules saved on the phone that are not sent yet, in My capsules.
  ///
  /// In en, this message translates to:
  /// **'Not sent yet'**
  String get historyUploadingLabel;

  /// No description provided for @historyVisibilityFriends.
  ///
  /// In en, this message translates to:
  /// **'Friends visibility'**
  String get historyVisibilityFriends;

  /// No description provided for @historyVisibilityPrivate.
  ///
  /// In en, this message translates to:
  /// **'Private visibility'**
  String get historyVisibilityPrivate;

  /// Info row of a capsule in the list, next to a privacy icon. One short line.
  ///
  /// In en, this message translates to:
  /// **'Public visibility'**
  String get historyVisibilityPublic;

  /// Part of a town's grey line: how many of its capsules still wait.
  ///
  /// In en, this message translates to:
  /// **'{count} waiting'**
  String historyWaitingCount(int count);

  /// Small grey label above the waiting capsules in My capsules, with how many there are.
  ///
  /// In en, this message translates to:
  /// **'Waiting · {count}'**
  String historyWaitingLabel(int count);

  /// Small grey label on the Waiting page: capsules whose day is after this month.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get historyWaitingLater;

  /// Small grey label on the Waiting page: capsules whose day is later this month.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get historyWaitingThisMonth;

  /// Small grey label on the Waiting page: capsules whose day is within seven days.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get historyWaitingThisWeek;

  /// Title of the page with every capsule that cannot be opened yet. One word.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get historyWaitingTitle;

  /// No description provided for @historyWaitingUpload.
  ///
  /// In en, this message translates to:
  /// **'Waiting for connection'**
  String get historyWaitingUpload;

  /// Small grey label on the Waiting page: capsules that open only when the user stands at their place.
  ///
  /// In en, this message translates to:
  /// **'When you are there'**
  String get historyWaitingWhenThere;

  /// Label of a capsule waiting on the phone because uploads are Wi-Fi only.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Wi-Fi'**
  String get historyWaitingWifi;

  /// Row in My capsules that opens the page with every capsule of the year.
  ///
  /// In en, this message translates to:
  /// **'The whole of {year}'**
  String historyWholeYear(String year);

  /// Under The whole of the year: what the page shows, then the number of capsules.
  ///
  /// In en, this message translates to:
  /// **'Every capsule of the year on one page · {count}'**
  String historyWholeYearHint(String count);

  /// Title of a card on Other years: the year's capsules as small squares.
  ///
  /// In en, this message translates to:
  /// **'{year} in squares'**
  String historyYearInSquares(String year);

  /// Text sent with the picture of a year. {year} is like 2025.
  ///
  /// In en, this message translates to:
  /// **'My {year} in Later'**
  String historyYearShareText(String year);

  /// Grey line under 'YEAR in squares': the year's picture can be saved or sent.
  ///
  /// In en, this message translates to:
  /// **'Your year, to keep or to share'**
  String get historyYearToKeep;

  /// Under an 'On this day' capsule.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year ago} other{{count} years ago}}'**
  String historyYearsAgo(int count);

  /// Part of the line under the title of Other years.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year} other{{count} years}}'**
  String historyYearsCount(int count);

  /// Green pill on the card of the town the user is in.
  ///
  /// In en, this message translates to:
  /// **'You are here'**
  String get historyYouAreHere;

  /// Screen reader label of the back of the Later card.
  ///
  /// In en, this message translates to:
  /// **'The back of your card: your words, your stamp and your code'**
  String get laterCardBack;

  /// Text on the postmark on the back of the Later card (a brand mark; keep it as is unless your language needs otherwise).
  ///
  /// In en, this message translates to:
  /// **'LATER POST'**
  String get laterCardPost;

  /// Link under the Later card: opens the QR scanner.
  ///
  /// In en, this message translates to:
  /// **'Scan a friend\'s code'**
  String get laterCardScanFriend;

  /// On the back of the Later card, next to the QR code.
  ///
  /// In en, this message translates to:
  /// **'Scan to add me on Later'**
  String get laterCardScanMe;

  /// Screen reader text of the two dots under the card.
  ///
  /// In en, this message translates to:
  /// **'Side {number} of 2'**
  String laterCardSide(int number);

  /// Title of the share page: your postcard as a card to send.
  ///
  /// In en, this message translates to:
  /// **'Your Later card'**
  String get laterCardTitle;

  /// Under the front of the Later card.
  ///
  /// In en, this message translates to:
  /// **'Tap the card to turn it over'**
  String get laterCardTurn;

  /// Under the back of the Later card.
  ///
  /// In en, this message translates to:
  /// **'Tap to turn it back'**
  String get laterCardTurnBack;

  /// How far a place capsule is (km with one decimal).
  ///
  /// In en, this message translates to:
  /// **'{km} km away'**
  String mapCapsuleAwayKm(String km);

  /// How far a place capsule is.
  ///
  /// In en, this message translates to:
  /// **'{metres} m away'**
  String mapCapsuleAwayMetres(int metres);

  /// Map card of a capsule that opens only at its spot.
  ///
  /// In en, this message translates to:
  /// **'Be there to open'**
  String get mapCapsuleBeThere;

  /// Pill on a place capsule's map card: opens directions to it.
  ///
  /// In en, this message translates to:
  /// **'Go there'**
  String get mapCapsuleGoThere;

  /// Second line of a locked capsule's map card: who left it and when.
  ///
  /// In en, this message translates to:
  /// **'Left by {name} · {date}'**
  String mapCapsuleLeftBy(String name, String date);

  /// Second line of a map card when the author is not shown: when it was left.
  ///
  /// In en, this message translates to:
  /// **'Left {date}'**
  String mapCapsuleLeftOn(String date);

  /// Disabled button in the window above a capsule that has not opened yet. Agrees with 'capsule'.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get mapCapsuleLocked;

  /// Button in the window above an open capsule's pin: shows the capsule. A verb.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get mapCapsuleOpen;

  /// The map card of a capsule without an opening date.
  ///
  /// In en, this message translates to:
  /// **'Open anytime'**
  String get mapCapsuleOpenAnytime;

  /// The map card of an open capsule: by the check, with the day it opened on the line below.
  ///
  /// In en, this message translates to:
  /// **'Opened on'**
  String get mapCapsuleOpenedOnLabel;

  /// The map card of a capsule that opened today.
  ///
  /// In en, this message translates to:
  /// **'Opened today'**
  String get mapCapsuleOpenedToday;

  /// The map card of a capsule that opened yesterday.
  ///
  /// In en, this message translates to:
  /// **'Opened yesterday'**
  String get mapCapsuleOpenedYesterday;

  /// Countdown in the small window above a locked capsule's pin. {time} is a compact duration made of the mapDuration* parts, e.g. '2d 5h 30m 15s'.
  ///
  /// In en, this message translates to:
  /// **'Opens in {time}'**
  String mapCapsuleOpensIn(String time);

  /// Under the countdown of a locked capsule on its map card. {date} like "1 Dec 2026".
  ///
  /// In en, this message translates to:
  /// **'Opens on {date}'**
  String mapCapsuleOpensOn(String date);

  /// Map card of a locked place capsule: its day, only at its spot.
  ///
  /// In en, this message translates to:
  /// **'Opens on {date}, here'**
  String mapCapsuleOpensOnHere(String date);

  /// A pin tapped while the map was still loading: the capsule was deleted, hidden or is no longer visible to the user.
  ///
  /// In en, this message translates to:
  /// **'This capsule is no longer available'**
  String get mapCapsuleUnavailable;

  /// Opening a place capsule failed for another reason.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open it. Try again.'**
  String get mapCapsuleUnlockFailed;

  /// Opening a place capsule failed: no location fix.
  ///
  /// In en, this message translates to:
  /// **'Your location is needed to open it here.'**
  String get mapCapsuleUnlockNoLocation;

  /// Opening a place capsule failed: its date hasn't come.
  ///
  /// In en, this message translates to:
  /// **'It isn\'t ready to open yet.'**
  String get mapCapsuleUnlockNotYet;

  /// Opening a place capsule failed: too far.
  ///
  /// In en, this message translates to:
  /// **'You\'re {metres} m away. Come within 150 m to open it.'**
  String mapCapsuleUnlockTooFar(int metres);

  /// Map card of a place capsule when the user's location is unknown.
  ///
  /// In en, this message translates to:
  /// **'Turn on location to see how far'**
  String get mapCapsuleWhereUnknown;

  /// Map card of a place capsule: the user is within 150 m of it.
  ///
  /// In en, this message translates to:
  /// **'You\'re here'**
  String get mapCapsuleYouAreHere;

  /// The map card of an open capsule the user has not unwrapped yet.
  ///
  /// In en, this message translates to:
  /// **'Yours to open'**
  String get mapCapsuleYoursToOpen;

  /// Screen reader label of the map compass, shown while the map is turned; a tap points it north.
  ///
  /// In en, this message translates to:
  /// **'Turn the map to north'**
  String get mapCompass;

  /// Screen reader label of the map's (i) button.
  ///
  /// In en, this message translates to:
  /// **'Map data and credits'**
  String get mapCreditsButton;

  /// Under the title of the map data sheet.
  ///
  /// In en, this message translates to:
  /// **'The map is made from these sources. Tap one to open it.'**
  String get mapCreditsDescription;

  /// Opens OpenStreetMap's page for reporting a mistake in the map.
  ///
  /// In en, this message translates to:
  /// **'Improve this map'**
  String get mapCreditsImprove;

  /// The open source library that draws the map; opens its website.
  ///
  /// In en, this message translates to:
  /// **'Map rendered with MapLibre'**
  String get mapCreditsRenderer;

  /// Title of the sheet with the map's data sources and their licences.
  ///
  /// In en, this message translates to:
  /// **'Map data'**
  String get mapCreditsTitle;

  /// Days part of the compact countdown. Keep it as short as possible.
  ///
  /// In en, this message translates to:
  /// **'{count}d'**
  String mapDurationDays(int count);

  /// Hours part of the compact countdown. Keep it as short as possible.
  ///
  /// In en, this message translates to:
  /// **'{count}h'**
  String mapDurationHours(int count);

  /// Minutes part of the compact countdown. Keep it as short as possible.
  ///
  /// In en, this message translates to:
  /// **'{count}m'**
  String mapDurationMinutes(int count);

  /// Seconds part of the compact countdown. Keep it as short as possible.
  ///
  /// In en, this message translates to:
  /// **'{count}s'**
  String mapDurationSeconds(int count);

  /// Map button (screen reader): open the map filter.
  ///
  /// In en, this message translates to:
  /// **'Filter the map'**
  String get mapFilter;

  /// Map filter button while some choices narrow the map.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Filter the map, 1 choice on} other{Filter the map, {count} choices on}}'**
  String mapFilterActive(int count);

  /// Map filter section: pin colours (none chosen = all).
  ///
  /// In en, this message translates to:
  /// **'Pin colour'**
  String get mapFilterColors;

  /// Map filter: friends' capsules.
  ///
  /// In en, this message translates to:
  /// **'Friends\''**
  String get mapFilterFriends;

  /// Map filter: capsules that open later.
  ///
  /// In en, this message translates to:
  /// **'Opening later'**
  String get mapFilterLocked;

  /// Map filter: the user's own capsules (and co-authored).
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get mapFilterMine;

  /// Map filter: capsules already open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get mapFilterOpen;

  /// Map filter: public capsules of people who are not friends.
  ///
  /// In en, this message translates to:
  /// **'Everyone else\'s'**
  String get mapFilterOthers;

  /// Map filter: back to showing everything.
  ///
  /// In en, this message translates to:
  /// **'Show everything'**
  String get mapFilterReset;

  /// Map filter section: open capsules or ones that open later.
  ///
  /// In en, this message translates to:
  /// **'Open or not'**
  String get mapFilterState;

  /// Title of the map filter sheet.
  ///
  /// In en, this message translates to:
  /// **'On the map'**
  String get mapFilterTitle;

  /// Map filter section: whose capsules.
  ///
  /// In en, this message translates to:
  /// **'Whose'**
  String get mapFilterWhose;

  /// No description provided for @mapFirstCapsuleBody.
  ///
  /// In en, this message translates to:
  /// **'Take a photo here and choose when it opens.'**
  String get mapFirstCapsuleBody;

  /// No description provided for @mapFirstCapsuleTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave your first capsule'**
  String get mapFirstCapsuleTitle;

  /// Toast on the map when location permission was denied.
  ///
  /// In en, this message translates to:
  /// **'Allow location access to see capsules near you'**
  String get mapLocationDenied;

  /// Toast on the map when the phone's location service is switched off.
  ///
  /// In en, this message translates to:
  /// **'Turn on location to see capsules near you'**
  String get mapLocationServiceOff;

  /// Toast on the map when no position could be found although location is allowed.
  ///
  /// In en, this message translates to:
  /// **'We could not detect your location'**
  String get mapLocationUnknown;

  /// No description provided for @mapMyLocation.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get mapMyLocation;

  /// Screen reader label of the map's + button.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get mapZoomIn;

  /// Screen reader label of the map's − button.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get mapZoomOut;

  /// No description provided for @messagesBlockedByYou.
  ///
  /// In en, this message translates to:
  /// **'You blocked this user'**
  String get messagesBlockedByYou;

  /// No description provided for @messagesCantSend.
  ///
  /// In en, this message translates to:
  /// **'You can\'t send messages to this user'**
  String get messagesCantSend;

  /// Small label on the photo of a capsule sent in a chat.
  ///
  /// In en, this message translates to:
  /// **'Capsule'**
  String get messagesCapsuleLabel;

  /// No description provided for @messagesCapsuleUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This capsule is no longer available'**
  String get messagesCapsuleUnavailable;

  /// Chat header title while the friend's name is not known yet.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get messagesChatFallbackTitle;

  /// Accessibility label of the chat menu button.
  ///
  /// In en, this message translates to:
  /// **'Chat options'**
  String get messagesChatOptions;

  /// No description provided for @messagesChatsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your chats'**
  String get messagesChatsLoadError;

  /// No description provided for @messagesCheckConnection.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again'**
  String get messagesCheckConnection;

  /// Menu item: pick a photo from the phone's gallery for the chat.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get messagesChoosePhoto;

  /// Confirm button of the clear-history dialog.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get messagesClearConfirm;

  /// No description provided for @messagesClearConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to clear chat history?'**
  String get messagesClearConfirmTitle;

  /// No description provided for @messagesClearFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to clear history'**
  String get messagesClearFailed;

  /// Toast after copying a message
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get messagesCopied;

  /// Message menu: copy the text
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get messagesCopy;

  /// No description provided for @messagesDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this message for both of you?'**
  String get messagesDeleteConfirmTitle;

  /// No description provided for @messagesDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the message'**
  String get messagesDeleteFailed;

  /// Message menu: delete the user's own message for everyone in the chat.
  ///
  /// In en, this message translates to:
  /// **'Delete for everyone'**
  String get messagesDeleteForEveryone;

  /// Message menu: hide it on this phone only.
  ///
  /// In en, this message translates to:
  /// **'Delete for me'**
  String get messagesDeleteForMe;

  /// Empty chat. The name cannot be inflected: phrase it so the name stays in its base form.
  ///
  /// In en, this message translates to:
  /// **'Say hello to {name}!'**
  String messagesEmptySubtitle(String name);

  /// No description provided for @messagesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get messagesEmptyTitle;

  /// No description provided for @messagesFindChatsHint.
  ///
  /// In en, this message translates to:
  /// **'Find chats'**
  String get messagesFindChatsHint;

  /// Row under the chat search: search everyone for the typed text.
  ///
  /// In en, this message translates to:
  /// **'Find people: “{query}”'**
  String messagesFindPeople(String query);

  /// Message menu item.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get messagesForward;

  /// Title of the sheet that picks where to forward a message.
  ///
  /// In en, this message translates to:
  /// **'Forward to'**
  String get messagesForwardTo;

  /// Small label over a forwarded message.
  ///
  /// In en, this message translates to:
  /// **'Forwarded'**
  String get messagesForwarded;

  /// Shown after forwarding a message.
  ///
  /// In en, this message translates to:
  /// **'Forwarded to {name}'**
  String messagesForwardedTo(String name);

  /// Group menu item and title of the page that invites friends.
  ///
  /// In en, this message translates to:
  /// **'Add people'**
  String get messagesGroupAddPeople;

  /// Button that creates the group.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get messagesGroupCreate;

  /// Shown when creating, renaming, leaving or inviting to a group fails.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong with the group. Try again.'**
  String get messagesGroupFailed;

  /// Empty state of a new group chat.
  ///
  /// In en, this message translates to:
  /// **'Say hello to everyone'**
  String get messagesGroupHello;

  /// Shown after inviting friends to a group (the server adds them).
  ///
  /// In en, this message translates to:
  /// **'Invited. Your friends join in a moment.'**
  String get messagesGroupInvited;

  /// Group menu item.
  ///
  /// In en, this message translates to:
  /// **'Leave group'**
  String get messagesGroupLeave;

  /// Confirmation before leaving a group.
  ///
  /// In en, this message translates to:
  /// **'Leave “{name}”? Its messages will no longer show here.'**
  String messagesGroupLeaveConfirm(String name);

  /// Instead of the message field when the user is no longer in the group.
  ///
  /// In en, this message translates to:
  /// **'You are no longer in this group'**
  String get messagesGroupLeft;

  /// Under a group's name in its header.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member} other{{count} members}}'**
  String messagesGroupMembers(int count);

  /// Group menu item and title of the members list.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get messagesGroupMembersTitle;

  /// Hint of the group name field.
  ///
  /// In en, this message translates to:
  /// **'Group name'**
  String get messagesGroupName;

  /// Shown when a group name is longer than allowed.
  ///
  /// In en, this message translates to:
  /// **'A group name can have at most 60 characters'**
  String get messagesGroupNameTooLong;

  /// Shown when creating a group without a name.
  ///
  /// In en, this message translates to:
  /// **'Give the group a name'**
  String get messagesGroupNeedsName;

  /// Shown when creating a group without picking friends.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one friend'**
  String get messagesGroupNeedsPeople;

  /// Group menu item and title of the rename card.
  ///
  /// In en, this message translates to:
  /// **'Rename group'**
  String get messagesGroupRename;

  /// Button saving a group's new name.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get messagesGroupSave;

  /// Shown when more people are picked than a group holds.
  ///
  /// In en, this message translates to:
  /// **'A group has at most 20 people'**
  String get messagesGroupTooMany;

  /// Title above the friends to pick for a new group.
  ///
  /// In en, this message translates to:
  /// **'Who is in it?'**
  String get messagesGroupWho;

  /// No description provided for @messagesInputHint.
  ///
  /// In en, this message translates to:
  /// **'Write a message...'**
  String get messagesInputHint;

  /// No description provided for @messagesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the messages'**
  String get messagesLoadError;

  /// No description provided for @messagesMenuBlock.
  ///
  /// In en, this message translates to:
  /// **'Block user'**
  String get messagesMenuBlock;

  /// No description provided for @messagesMenuClearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get messagesMenuClearHistory;

  /// No description provided for @messagesMenuMute.
  ///
  /// In en, this message translates to:
  /// **'Mute notifications'**
  String get messagesMenuMute;

  /// Chat menu item. Menu items are one short line (about 22 characters at most).
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get messagesMenuSearch;

  /// No description provided for @messagesMenuUnblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock user'**
  String get messagesMenuUnblock;

  /// No description provided for @messagesMenuUnmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute notifications'**
  String get messagesMenuUnmute;

  /// Shown when the microphone permission is refused.
  ///
  /// In en, this message translates to:
  /// **'Allow the microphone to send voice messages'**
  String get messagesMicPermission;

  /// No description provided for @messagesMutedToast.
  ///
  /// In en, this message translates to:
  /// **'Chat muted'**
  String get messagesMutedToast;

  /// No description provided for @messagesNewChatFindFriends.
  ///
  /// In en, this message translates to:
  /// **'Find friends'**
  String get messagesNewChatFindFriends;

  /// No description provided for @messagesNewChatNoFriends.
  ///
  /// In en, this message translates to:
  /// **'No friends yet'**
  String get messagesNewChatNoFriends;

  /// No description provided for @messagesNewChatNoFriendsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add some friends to start chatting!'**
  String get messagesNewChatNoFriendsSubtitle;

  /// No description provided for @messagesNewChatNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No friends found'**
  String get messagesNewChatNoMatch;

  /// No description provided for @messagesNewChatSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search friends'**
  String get messagesNewChatSearchHint;

  /// No description provided for @messagesNewChatTitle.
  ///
  /// In en, this message translates to:
  /// **'New Chat'**
  String get messagesNewChatTitle;

  /// Button at the top of the new-chat sheet; title of the page that makes a group.
  ///
  /// In en, this message translates to:
  /// **'New group'**
  String get messagesNewGroup;

  /// No description provided for @messagesNoChatsFound.
  ///
  /// In en, this message translates to:
  /// **'No chats found'**
  String get messagesNoChatsFound;

  /// No description provided for @messagesNoChatsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap the new message button to start chatting with friends!'**
  String get messagesNoChatsSubtitle;

  /// No description provided for @messagesNoChatsTitle.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet'**
  String get messagesNoChatsTitle;

  /// No description provided for @messagesNoMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'No messages found'**
  String get messagesNoMatchTitle;

  /// Empty search result in the chat list, a chat and the new-chat sheet.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches \"{query}\"'**
  String messagesNothingMatches(String query);

  /// Small line under the friend's name in a muted chat. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'Notifications muted'**
  String get messagesNotificationsMuted;

  /// Accessibility label of a capsule's photo in a chat.
  ///
  /// In en, this message translates to:
  /// **'Open capsule {title}'**
  String messagesOpenCapsule(String title);

  /// Screen reader label of a group in the chat list.
  ///
  /// In en, this message translates to:
  /// **'Open group {name}'**
  String messagesOpenGroup(String name);

  /// Screen reader label of a photo in a chat bubble.
  ///
  /// In en, this message translates to:
  /// **'Open photo'**
  String get messagesOpenPhoto;

  /// Screen reader label of the pause button of a voice message.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get messagesPauseVoice;

  /// A photo message: chat list preview and quotes (after a camera sign).
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get messagesPhoto;

  /// Hint of the caption field under a photo about to be sent.
  ///
  /// In en, this message translates to:
  /// **'Add a caption…'**
  String get messagesPhotoCaption;

  /// Shown when the chosen file cannot be read as a picture.
  ///
  /// In en, this message translates to:
  /// **'This picture can\'t be sent'**
  String get messagesPhotoUnreadable;

  /// Chat menu and swipe action: keep the chat at the top of the list.
  ///
  /// In en, this message translates to:
  /// **'Pin to top'**
  String get messagesPin;

  /// Shown when pinning more chats than allowed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You can pin 1 chat} other{You can pin up to {count} chats}}'**
  String messagesPinLimit(int count);

  /// Screen reader word for the pin mark on a chat row.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get messagesPinned;

  /// Screen reader label of the play button of a voice message.
  ///
  /// In en, this message translates to:
  /// **'Play voice message'**
  String get messagesPlayVoice;

  /// Shown when the quoted message was deleted or cannot be found.
  ///
  /// In en, this message translates to:
  /// **'That message is no longer in this chat'**
  String get messagesQuoteGone;

  /// No description provided for @messagesReactFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save your reaction'**
  String get messagesReactFailed;

  /// No description provided for @messagesReceiptFailed.
  ///
  /// In en, this message translates to:
  /// **'Not sent · Tap to retry'**
  String get messagesReceiptFailed;

  /// Receipt: the friend has read the message (past participle).
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get messagesReceiptRead;

  /// Receipt under the user's newest message.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get messagesReceiptSending;

  /// No description provided for @messagesReceiptSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get messagesReceiptSent;

  /// Screen reader label of the microphone button in the chat input.
  ///
  /// In en, this message translates to:
  /// **'Record a voice message'**
  String get messagesRecordVoice;

  /// Message menu item (someone else's message).
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get messagesReport;

  /// Shown when reporting a message fails.
  ///
  /// In en, this message translates to:
  /// **'The report could not be sent. Try again.'**
  String get messagesReportFailed;

  /// Accessibility label of the round button that jumps to the newest message.
  ///
  /// In en, this message translates to:
  /// **'Scroll to the latest message'**
  String get messagesScrollToLatest;

  /// No description provided for @messagesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search messages'**
  String get messagesSearchHint;

  /// Accessibility label of the send button.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get messagesSend;

  /// Accessibility label of the capsule button next to the message field.
  ///
  /// In en, this message translates to:
  /// **'Send a capsule'**
  String get messagesSendCapsule;

  /// No description provided for @messagesSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to send message'**
  String get messagesSendFailed;

  /// Screen reader label and title of the chat input's photo button.
  ///
  /// In en, this message translates to:
  /// **'Send a photo'**
  String get messagesSendPhoto;

  /// No description provided for @messagesSignedOut.
  ///
  /// In en, this message translates to:
  /// **'You are signed out'**
  String get messagesSignedOut;

  /// Accessibility label of a friend in the new-chat sheet.
  ///
  /// In en, this message translates to:
  /// **'Start chat with {name}'**
  String messagesStartChatWith(String name);

  /// Title of the sticker panel and screen reader label of its button in the message field.
  ///
  /// In en, this message translates to:
  /// **'Stickers'**
  String get messagesStickers;

  /// Sticker panel group.
  ///
  /// In en, this message translates to:
  /// **'Faces'**
  String get messagesStickersFaces;

  /// Sticker panel group (thumbs up, clapping, waving...).
  ///
  /// In en, this message translates to:
  /// **'Hands'**
  String get messagesStickersHands;

  /// Sticker panel group (hearts, party popper, cake...).
  ///
  /// In en, this message translates to:
  /// **'Hearts and parties'**
  String get messagesStickersHearts;

  /// Sticker panel group (flowers, weather, animals).
  ///
  /// In en, this message translates to:
  /// **'Nature'**
  String get messagesStickersNature;

  /// Sticker panel group (camera, map, pin, beach, plane...).
  ///
  /// In en, this message translates to:
  /// **'Places and things'**
  String get messagesStickersPlaces;

  /// Sticker panel group: the ones the user sent lately.
  ///
  /// In en, this message translates to:
  /// **'Recently used'**
  String get messagesStickersRecent;

  /// Menu item: take a photo with the camera for the chat.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get messagesTakePhoto;

  /// Title of the messages tab (the list of chats).
  ///
  /// In en, this message translates to:
  /// **'My Laters'**
  String get messagesTitle;

  /// Day separator in a chat.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get messagesToday;

  /// No description provided for @messagesTooLong.
  ///
  /// In en, this message translates to:
  /// **'This message is too long'**
  String get messagesTooLong;

  /// Under the friend's name in the chat header while they type (animated dots follow).
  ///
  /// In en, this message translates to:
  /// **'typing'**
  String get messagesTyping;

  /// Group header while several people type (animated dots follow).
  ///
  /// In en, this message translates to:
  /// **'{count} people are typing'**
  String messagesTypingMany(int count);

  /// Group header while one person types (animated dots follow).
  ///
  /// In en, this message translates to:
  /// **'{name} is typing'**
  String messagesTypingName(String name);

  /// No description provided for @messagesUnmutedToast.
  ///
  /// In en, this message translates to:
  /// **'Chat unmuted'**
  String get messagesUnmutedToast;

  /// Chat menu and swipe action: stop keeping it at the top.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get messagesUnpin;

  /// Line above the first message that was unread when the chat opened.
  ///
  /// In en, this message translates to:
  /// **'Unread messages'**
  String get messagesUnreadDivider;

  /// Menu item of a chat with one person: opens their profile.
  ///
  /// In en, this message translates to:
  /// **'View profile'**
  String get messagesViewProfile;

  /// A voice message: chat list preview and quotes (after a microphone sign).
  ///
  /// In en, this message translates to:
  /// **'Voice message'**
  String get messagesVoice;

  /// Screen reader label of the button that throws a recording away.
  ///
  /// In en, this message translates to:
  /// **'Cancel recording'**
  String get messagesVoiceCancel;

  /// Shown when a voice message cannot be downloaded or played.
  ///
  /// In en, this message translates to:
  /// **'This voice message cannot be played'**
  String get messagesVoiceFailed;

  /// Shown next to the timer while a voice message is recorded.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get messagesVoiceRecording;

  /// Screen reader label of the button that sends a recording.
  ///
  /// In en, this message translates to:
  /// **'Send voice message'**
  String get messagesVoiceSend;

  /// Shown when a recording is under a second.
  ///
  /// In en, this message translates to:
  /// **'Too short to send'**
  String get messagesVoiceTooShort;

  /// Day separator in a chat and the time label in the chat list.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get messagesYesterday;

  /// Chat list preview when the user sent the last message.
  ///
  /// In en, this message translates to:
  /// **'You: {message}'**
  String messagesYouPrefix(String message);

  /// Small label of the in-app card shown when the server unlocks an achievement.
  ///
  /// In en, this message translates to:
  /// **'Achievement unlocked'**
  String get momentsAchievementLabel;

  /// After the level on the unlock card: other achievements unlocked at the same time.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{and 1 more} other{and {count} more}}'**
  String momentsAchievementMore(int count);

  /// Text of the streak milestone card.
  ///
  /// In en, this message translates to:
  /// **'A capsule every day. See you tomorrow!'**
  String get momentsStreakBody;

  /// Small label of the in-app card when the streak reaches a milestone (3, 7, 14... days).
  ///
  /// In en, this message translates to:
  /// **'Your streak grows'**
  String get momentsStreakLabel;

  /// No description provided for @navMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get navMap;

  /// No description provided for @navMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get navMessages;

  /// No description provided for @navMyCapsules.
  ///
  /// In en, this message translates to:
  /// **'My capsules'**
  String get navMyCapsules;

  /// No description provided for @navNewCapsule.
  ///
  /// In en, this message translates to:
  /// **'New capsule'**
  String get navNewCapsule;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// {name} is the app's name (Later), shown in bold.
  ///
  /// In en, this message translates to:
  /// **'{name}: you unlocked a new achievement'**
  String notificationsAchievementBody(String name);

  /// Notification text: a friend created a capsule. The name is bold and cannot be inflected.
  ///
  /// In en, this message translates to:
  /// **'{name} created a new capsule'**
  String notificationsCapsuleBody(String name);

  /// In-app notification: a capsule opened on its date ({name} is shown bold).
  ///
  /// In en, this message translates to:
  /// **'The capsule “{title}” from {name} is open'**
  String notificationsCapsuleOpenBody(String title, String name);

  /// In-app notification: a place capsule became ready ({name} bold).
  ///
  /// In en, this message translates to:
  /// **'The capsule “{title}” from {name} is ready. It\'s waiting in {place}'**
  String notificationsCapsuleReadyBody(String title, String name, String place);

  /// In-app notification: a place capsule became ready, its place unknown ({name} bold).
  ///
  /// In en, this message translates to:
  /// **'The capsule “{title}” from {name} is ready. It\'s waiting where it was left'**
  String notificationsCapsuleReadyHereBody(String title, String name);

  /// No description provided for @notificationsChannelActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get notificationsChannelActivity;

  /// No description provided for @notificationsChannelActivityDescription.
  ///
  /// In en, this message translates to:
  /// **'Followers, friend requests, reactions, comments and new capsules'**
  String get notificationsChannelActivityDescription;

  /// Android notification channel name: activity with sound, without vibration.
  ///
  /// In en, this message translates to:
  /// **'Activity (no vibration)'**
  String get notificationsChannelActivityNoVibration;

  /// No description provided for @notificationsChannelActivitySilent.
  ///
  /// In en, this message translates to:
  /// **'Activity (silent)'**
  String get notificationsChannelActivitySilent;

  /// No description provided for @notificationsChannelActivitySilentDescription.
  ///
  /// In en, this message translates to:
  /// **'Activity, without sound or vibration'**
  String get notificationsChannelActivitySilentDescription;

  /// Android notification channel name (phone settings).
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get notificationsChannelMessages;

  /// No description provided for @notificationsChannelMessagesDescription.
  ///
  /// In en, this message translates to:
  /// **'New messages from your friends'**
  String get notificationsChannelMessagesDescription;

  /// Android notification channel name: messages with sound, without vibration.
  ///
  /// In en, this message translates to:
  /// **'Messages (no vibration)'**
  String get notificationsChannelMessagesNoVibration;

  /// No description provided for @notificationsChannelMessagesSilent.
  ///
  /// In en, this message translates to:
  /// **'Messages (silent)'**
  String get notificationsChannelMessagesSilent;

  /// No description provided for @notificationsChannelMessagesSilentDescription.
  ///
  /// In en, this message translates to:
  /// **'New messages, without sound or vibration'**
  String get notificationsChannelMessagesSilentDescription;

  /// No description provided for @notificationsChannelOther.
  ///
  /// In en, this message translates to:
  /// **'Other notifications'**
  String get notificationsChannelOther;

  /// No description provided for @notificationsChannelOtherDescription.
  ///
  /// In en, this message translates to:
  /// **'Other notifications from Later'**
  String get notificationsChannelOtherDescription;

  /// Under a co-author request notification once accepted.
  ///
  /// In en, this message translates to:
  /// **'You are a co-author now'**
  String get notificationsCoAuthorAccepted;

  /// Error when accepting or declining a co-author request could not be saved.
  ///
  /// In en, this message translates to:
  /// **'Could not save your answer. Try again.'**
  String get notificationsCoAuthorAnswerFailed;

  /// Notification: a friend added the user as a co-author of a new capsule.
  ///
  /// In en, this message translates to:
  /// **'{name} made a capsule with you'**
  String notificationsCoAuthorBody(String name);

  /// Under a co-author request notification once declined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get notificationsCoAuthorDeclined;

  /// Notification: a friend asks the user to be a co-author of a capsule; the user accepts or declines.
  ///
  /// In en, this message translates to:
  /// **'{name} wants to add you as a co-author'**
  String notificationsCoAuthorInviteBody(String name);

  /// Notification text: a comment on the user's capsule (no comment text stored). The name is bold and cannot be inflected.
  ///
  /// In en, this message translates to:
  /// **'{name} commented on your capsule'**
  String notificationsCommentBody(String name);

  /// Notification text: a comment on the user's capsule, followed by the comment itself. The name is bold and cannot be inflected.
  ///
  /// In en, this message translates to:
  /// **'{name} commented: {text}'**
  String notificationsCommentBodyWithText(String name, String text);

  /// Time of a notification less than a week old; older ones show the date.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count}d ago} other{{count}d ago}}'**
  String notificationsDaysAgo(int count);

  /// Title of the dialog that confirms deleting the selected notifications.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Delete {count} notification?} other{Delete {count} notifications?}}'**
  String notificationsDeleteConfirm(int count);

  /// Toast after the selected notifications were deleted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} notification deleted} other{{count} notifications deleted}}'**
  String notificationsDeleted(int count);

  /// Label above the notifications older than today (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get notificationsEarlier;

  /// No description provided for @notificationsEmptyAll.
  ///
  /// In en, this message translates to:
  /// **'Your notifications and activity will appear here'**
  String get notificationsEmptyAll;

  /// Empty state of the Capsules filter on the notifications page.
  ///
  /// In en, this message translates to:
  /// **'Reactions, comments and opened capsules will appear here'**
  String get notificationsEmptyCapsules;

  /// Empty state of the Friends filter on the notifications page.
  ///
  /// In en, this message translates to:
  /// **'New followers and friends will appear here'**
  String get notificationsEmptyFriends;

  /// Empty state of the Places filter on the notifications page.
  ///
  /// In en, this message translates to:
  /// **'Capsules waiting for you at their places will appear here'**
  String get notificationsEmptyPlaces;

  /// Title of the empty notifications list (the All filter).
  ///
  /// In en, this message translates to:
  /// **'Nothing new yet'**
  String get notificationsEmptyTitle;

  /// Filter pill on the notifications page: new capsules, reactions, comments, opened capsules. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'Capsules'**
  String get notificationsFilterCapsules;

  /// Filter pill on the notifications page: followers, friend requests and new friends. Pills sit side by side: keep it short.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get notificationsFilterFriends;

  /// Filter pill on the notifications page: capsules waiting at their places. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'Places'**
  String get notificationsFilterPlaces;

  /// Small button on a "started following you" notification: follow that person too. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'Follow back'**
  String get notificationsFollowBack;

  /// Notification text; the name is shown in bold. The name cannot be inflected: phrase it so the name stays in its base form.
  ///
  /// In en, this message translates to:
  /// **'{name} started following you'**
  String notificationsFollowBody(String name);

  /// No description provided for @notificationsFriendAcceptedBody.
  ///
  /// In en, this message translates to:
  /// **'{name} accepted your friend request'**
  String notificationsFriendAcceptedBody(String name);

  /// No description provided for @notificationsFriendRequestBody.
  ///
  /// In en, this message translates to:
  /// **'{name} wants to be your friend'**
  String notificationsFriendRequestBody(String name);

  /// Bold title of the card on top of the notifications page that leads to the waiting friend requests.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} friend request} other{{count} friend requests}}'**
  String notificationsFriendRequests(int count);

  /// Label of an announcement in the notifications list.
  ///
  /// In en, this message translates to:
  /// **'From the Later team'**
  String get notificationsFromLater;

  /// Time of a notification less than a day old.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count}h ago} other{{count}h ago}}'**
  String notificationsHoursAgo(int count);

  /// Time of a notification less than a minute old.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get notificationsJustNow;

  /// Accessibility label of the selection bar button that marks the selected notifications as read.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get notificationsMarkAsRead;

  /// Toast after marking the selected notifications as read.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} notification marked as read} other{{count} notifications marked as read}}'**
  String notificationsMarkedRead(int count);

  /// Notification text: a chat message. The name is bold and cannot be inflected.
  ///
  /// In en, this message translates to:
  /// **'{name} sent you a message'**
  String notificationsMessageBody(String name);

  /// Time of a notification less than an hour old (English abbreviates; write it the way your language shows recent times).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count}m ago} other{{count}m ago}}'**
  String notificationsMinutesAgo(int count);

  /// Under a friend request notification once accepted.
  ///
  /// In en, this message translates to:
  /// **'You are friends now'**
  String get notificationsNowFriends;

  /// A notification: someone reacted to one of the user's capsules (no emoji in the text, G-01).
  ///
  /// In en, this message translates to:
  /// **'{name} reacted to your capsule'**
  String notificationsReactionBody(String name);

  /// The same notification when the capsule's title is known.
  ///
  /// In en, this message translates to:
  /// **'{name} reacted to your capsule “{title}”'**
  String notificationsReactionBodyWithTitle(String name, String title);

  /// Notification text: a reply to the user (no reply text stored). The name is bold and cannot be inflected.
  ///
  /// In en, this message translates to:
  /// **'{name} replied to you'**
  String notificationsReplyBody(String name);

  /// Notification text: a reply to the user, followed by the reply itself. The name is bold and cannot be inflected.
  ///
  /// In en, this message translates to:
  /// **'{name} replied: {text}'**
  String notificationsReplyBodyWithText(String name, String text);

  /// Under the friend requests card's title when more than two people asked: the first two first names and how many others.
  ///
  /// In en, this message translates to:
  /// **'{first}, {second} and {count} more'**
  String notificationsRequestNamesMore(String first, String second, int count);

  /// Under the friend requests card's title: the two people who asked (full names).
  ///
  /// In en, this message translates to:
  /// **'{first} and {second}'**
  String notificationsRequestNamesTwo(String first, String second);

  /// Selection bar: how many notifications are selected. Starts with the number, which is shown large and bold.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} selected} other{{count} selected}}'**
  String notificationsSelectedCount(int count);

  /// Filter tab: every notification. Tabs sit side by side: keep them short.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get notificationsTabAll;

  /// Title of the notifications page and of its empty state.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// Label above today's notifications (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get notificationsToday;

  /// No description provided for @notificationsTypeAchievement.
  ///
  /// In en, this message translates to:
  /// **'Achievement'**
  String get notificationsTypeAchievement;

  /// No description provided for @notificationsTypeCapsule.
  ///
  /// In en, this message translates to:
  /// **'New Capsule'**
  String get notificationsTypeCapsule;

  /// Kind of notification: a capsule the user may open is near (shown by the phone).
  ///
  /// In en, this message translates to:
  /// **'Capsule Nearby'**
  String get notificationsTypeCapsuleNearby;

  /// Kind of notification: a capsule with a date opened.
  ///
  /// In en, this message translates to:
  /// **'Capsule Open'**
  String get notificationsTypeCapsuleOpen;

  /// Kind of notification: a place capsule became ready to open there.
  ///
  /// In en, this message translates to:
  /// **'Capsule Ready'**
  String get notificationsTypeCapsuleReady;

  /// Title of a notification: a friend made a capsule with the user (co-author).
  ///
  /// In en, this message translates to:
  /// **'Made Together'**
  String get notificationsTypeCoAuthor;

  /// Title of a notification: a friend asks the user to be a co-author of their capsule.
  ///
  /// In en, this message translates to:
  /// **'Co-author Request'**
  String get notificationsTypeCoAuthorInvite;

  /// No description provided for @notificationsTypeComment.
  ///
  /// In en, this message translates to:
  /// **'New Comment'**
  String get notificationsTypeComment;

  /// Title of a notification of this type.
  ///
  /// In en, this message translates to:
  /// **'New Follower'**
  String get notificationsTypeFollow;

  /// No description provided for @notificationsTypeFriendAccepted.
  ///
  /// In en, this message translates to:
  /// **'New Friend'**
  String get notificationsTypeFriendAccepted;

  /// No description provided for @notificationsTypeFriendRequest.
  ///
  /// In en, this message translates to:
  /// **'Friend Request'**
  String get notificationsTypeFriendRequest;

  /// No description provided for @notificationsTypeMessage.
  ///
  /// In en, this message translates to:
  /// **'New Message'**
  String get notificationsTypeMessage;

  /// Kind of notification: welcome to a new country (shown by the phone).
  ///
  /// In en, this message translates to:
  /// **'New Country'**
  String get notificationsTypeNewCountry;

  /// No description provided for @notificationsTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get notificationsTypeOther;

  /// No description provided for @notificationsTypeReaction.
  ///
  /// In en, this message translates to:
  /// **'New Reaction'**
  String get notificationsTypeReaction;

  /// No description provided for @notificationsTypeReply.
  ///
  /// In en, this message translates to:
  /// **'New Reply'**
  String get notificationsTypeReply;

  /// Accessibility label of the red badge on the notifications bell.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} unread notification} other{{count} unread notifications}}'**
  String notificationsUnreadBadge(int count);

  /// Passport, You and a friend: a handwritten note before a town you were both in (followed by the town).
  ///
  /// In en, this message translates to:
  /// **'both:'**
  String get passportBothNote;

  /// Passport year page: a narrow column header, short for capsules.
  ///
  /// In en, this message translates to:
  /// **'CAPS'**
  String get passportCapsShort;

  /// Small caps label under a number on a Passport page: capsules.
  ///
  /// In en, this message translates to:
  /// **'CAPSULES'**
  String get passportCapsulesLabel;

  /// On the year's exit stamp in the Passport: capsules left that year.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 capsule left} other{{count} capsules left}}'**
  String passportCapsulesLeft(int count);

  /// In a town's stamp pop-up: how many of the holder's capsules are in that town now.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No capsules there now} =1{1 capsule there now} other{{count} capsules there now}}'**
  String passportCapsulesThereNow(int count);

  /// You and a friend page: how many countries both passports have.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No countries in common yet} =1{1 country in common} other{{count} countries in common}}'**
  String passportCountriesInCommon(int count);

  /// Small caps label under a number on a Passport page: countries.
  ///
  /// In en, this message translates to:
  /// **'COUNTRIES'**
  String get passportCountriesLabel;

  /// Passport year page: the column header of the countries (singular).
  ///
  /// In en, this message translates to:
  /// **'COUNTRY'**
  String get passportCountryLabel;

  /// The app's name in foil letters on the Passport's cover (the brand, the same in every language).
  ///
  /// In en, this message translates to:
  /// **'LATER'**
  String get passportCoverBrand;

  /// The word printed in foil under the globe on the Passport's cover.
  ///
  /// In en, this message translates to:
  /// **'PASSPORT'**
  String get passportCoverTitle;

  /// On an empty Passport's stamps page: how to earn the first stamp.
  ///
  /// In en, this message translates to:
  /// **'Leave a capsule in a town and its stamp is pressed right here.'**
  String get passportEmptyBody;

  /// Text of a friend's empty Passport; name is their first name.
  ///
  /// In en, this message translates to:
  /// **'{name} has no stamps yet.'**
  String passportEmptyFriend(String name);

  /// Under an empty Passport's first stamps page.
  ///
  /// In en, this message translates to:
  /// **'Your passport grows a page at a time'**
  String get passportEmptyHint;

  /// On an empty Passport's stamps page, under the main line.
  ///
  /// In en, this message translates to:
  /// **'Every town gets its own stamp. Every country gets a visa.'**
  String get passportEmptySub;

  /// Title of an empty Passport's stamps page.
  ///
  /// In en, this message translates to:
  /// **'Your first stamp'**
  String get passportEmptyTitle;

  /// On a visa and on the photo page's stamp: the day of the first capsule in a country.
  ///
  /// In en, this message translates to:
  /// **'FIRST ENTRY'**
  String get passportFirstEntry;

  /// Passport data page, a field: the day of the holder's first stamp.
  ///
  /// In en, this message translates to:
  /// **'FIRST STAMP'**
  String get passportFirstStamp;

  /// Passport year page: the column header of each country's first visit.
  ///
  /// In en, this message translates to:
  /// **'FIRST VISIT'**
  String get passportFirstVisitLabel;

  /// In a town's stamp pop-up, after the country: when the first capsule was left in the town.
  ///
  /// In en, this message translates to:
  /// **'first visit {date}'**
  String passportFirstVisitOn(String date);

  /// Hint under the You and a friend page; name is the friend's first name.
  ///
  /// In en, this message translates to:
  /// **'Swipe for {name}\'s own pages'**
  String passportFriendHint(String name);

  /// Field label on the Passport's photo page: the person's name without the surname.
  ///
  /// In en, this message translates to:
  /// **'GIVEN NAMES'**
  String get passportGivenNames;

  /// Field label on the Passport's photo page: the home town from the profile.
  ///
  /// In en, this message translates to:
  /// **'HOME TOWN'**
  String get passportHomeTown;

  /// On a country's visa in the Passport: the day of the latest capsule there.
  ///
  /// In en, this message translates to:
  /// **'LAST VISIT'**
  String get passportLastVisit;

  /// Button on an empty Passport's stamps page: opens the camera to leave a capsule.
  ///
  /// In en, this message translates to:
  /// **'Leave a capsule'**
  String get passportMakeCapsule;

  /// Passport year page: the label over the town with the most capsules.
  ///
  /// In en, this message translates to:
  /// **'MOST CAPSULES IN ONE TOWN'**
  String get passportMostInOneTown;

  /// Field label on the Passport's photo page when the person's name is one word.
  ///
  /// In en, this message translates to:
  /// **'NAME'**
  String get passportName;

  /// Small caps label under a number on the Your year page: countries first entered this year.
  ///
  /// In en, this message translates to:
  /// **'NEW'**
  String get passportNewLabel;

  /// Handwritten beside a stamp that was just pressed into the Passport.
  ///
  /// In en, this message translates to:
  /// **'new!'**
  String get passportNewStamp;

  /// On the You and a friend page when the two have no town in common.
  ///
  /// In en, this message translates to:
  /// **'No towns in common yet'**
  String get passportNothingShared;

  /// In a town's stamp pop-up: a tile that opens My capsules filtered to that town.
  ///
  /// In en, this message translates to:
  /// **'Open capsules'**
  String get passportOpenCapsules;

  /// Printed along the top of the Passport's data page, beside LATER.
  ///
  /// In en, this message translates to:
  /// **'PASSPORT · PASZPORT'**
  String get passportPhotoLabel;

  /// In a town's stamp pop-up: a tile that shows the town's capsule on the map.
  ///
  /// In en, this message translates to:
  /// **'See on map'**
  String get passportSeeOnMap;

  /// The share button in the Passport's header (screen readers): sends the open page as a picture.
  ///
  /// In en, this message translates to:
  /// **'Share this page'**
  String get passportShare;

  /// Text sent with a shared picture of a Passport page.
  ///
  /// In en, this message translates to:
  /// **'A page from a Later passport'**
  String get passportShareText;

  /// Passport data page: the label over the holder's handwritten signature.
  ///
  /// In en, this message translates to:
  /// **'HOLDER\'S SIGNATURE'**
  String get passportSignature;

  /// In a town's stamp sheet or a visa's sheet: the day of the first capsule in the country (the app does not know the day per town).
  ///
  /// In en, this message translates to:
  /// **'First capsule in {country} on {date}'**
  String passportStampFirstIn(String country, String date);

  /// Under a Passport page of stamps.
  ///
  /// In en, this message translates to:
  /// **'Tap a stamp · swipe to turn'**
  String get passportStampsHint;

  /// Field label on the Passport's photo page: the last word of the person's name.
  ///
  /// In en, this message translates to:
  /// **'SURNAME'**
  String get passportSurname;

  /// Hint under a Passport page.
  ///
  /// In en, this message translates to:
  /// **'Swipe to turn the page'**
  String get passportSwipeHint;

  /// Under the Passport's closed cover: how to open it.
  ///
  /// In en, this message translates to:
  /// **'Tap or swipe to open'**
  String get passportTapToOpen;

  /// Under the Passport's data page: tilting the phone moves the shine; swiping turns the page.
  ///
  /// In en, this message translates to:
  /// **'Tilt: the laminate shines · swipe to turn'**
  String get passportTiltHint;

  /// The printed label of the You and a friend page in a friend's Passport; name is the friend's first name in capitals.
  ///
  /// In en, this message translates to:
  /// **'YOU & {name}'**
  String passportTogetherLabel(String name);

  /// Small caps label under a number on a Passport page: towns.
  ///
  /// In en, this message translates to:
  /// **'TOWNS'**
  String get passportTownsLabel;

  /// Field label on the Passport's photo page: the @username.
  ///
  /// In en, this message translates to:
  /// **'USERNAME'**
  String get passportUsername;

  /// On a visa in the Passport, before the country code ("VISA · PL").
  ///
  /// In en, this message translates to:
  /// **'VISA'**
  String get passportVisa;

  /// Hint under a Passport page of visas (one per country).
  ///
  /// In en, this message translates to:
  /// **'Tap a visa to see its towns'**
  String get passportVisasHint;

  /// Printed at the top of a Passport page of visas (one per country).
  ///
  /// In en, this message translates to:
  /// **'VISAS'**
  String get passportVisasLabel;

  /// Passport year page: the line under the big year number.
  ///
  /// In en, this message translates to:
  /// **'A YEAR IN LATER'**
  String get passportYearInLater;

  /// Printed at the top of the Passport's last page: the current year in places.
  ///
  /// In en, this message translates to:
  /// **'YOUR YEAR'**
  String get passportYearLabel;

  /// Passport, You and a friend: the header over your column.
  ///
  /// In en, this message translates to:
  /// **'YOU'**
  String get passportYou;

  /// Place pill on a capsule when the phone has no location yet.
  ///
  /// In en, this message translates to:
  /// **'No location'**
  String get placeNoLocation;

  /// No description provided for @placeUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown location'**
  String get placeUnknown;

  /// Button on the "Welcome to …" notification: opens the camera.
  ///
  /// In en, this message translates to:
  /// **'Leave a capsule'**
  String get placesLeaveCapsule;

  /// Under "You're near …".
  ///
  /// In en, this message translates to:
  /// **'It\'s {metres} m away. Hold to open it there.'**
  String placesNearbyBody(int metres);

  /// Phone notification: a capsule the user may open is close (F4).
  ///
  /// In en, this message translates to:
  /// **'You\'re near {title}'**
  String placesNearbyTitle(String title);

  /// Under "Welcome to …".
  ///
  /// In en, this message translates to:
  /// **'You\'ve been here for 2 hours. Leave a memory?'**
  String get placesWelcomeBody;

  /// Phone notification after two hours in a new country (F3).
  ///
  /// In en, this message translates to:
  /// **'Welcome to {country}'**
  String placesWelcomeTitle(String country);

  /// On the own profile when there is no "about me" line yet; opens its editor.
  ///
  /// In en, this message translates to:
  /// **'Add a few words about you'**
  String get profileAboutPrompt;

  /// On a profile postcard without a cover photo; opens the photo picker.
  ///
  /// In en, this message translates to:
  /// **'Add a cover photo'**
  String get profileAddCover;

  /// Card on the own profile page that opens Add Friends.
  ///
  /// In en, this message translates to:
  /// **'Add friends'**
  String get profileAddFriends;

  /// Last row of the achievements card on the profile; opens the achievements page.
  ///
  /// In en, this message translates to:
  /// **'All achievements'**
  String get profileAllAchievements;

  /// Red option in the background picture menu.
  ///
  /// In en, this message translates to:
  /// **'Delete background picture'**
  String get profileBackgroundDelete;

  /// Title of the menu shown when the user taps their profile background (narrow, large bold text).
  ///
  /// In en, this message translates to:
  /// **'Background picture'**
  String get profileBackgroundTitle;

  /// No description provided for @profileBackgroundUpdated.
  ///
  /// In en, this message translates to:
  /// **'Background picture updated successfully!'**
  String get profileBackgroundUpdated;

  /// Title of the My capsules card on the profile.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 capsule} other{{count} capsules}}'**
  String profileCapsulesCount(int count);

  /// Under the capsule count on the profile: in how many places, how many made together with friends.
  ///
  /// In en, this message translates to:
  /// **'{places, plural, =1{in 1 place} other{in {places} places}} · {together} made with friends'**
  String profileCapsulesLine(int places, int together);

  /// Option in the menu of a pinned friend: opens the list to choose which friends are pinned to the profile.
  ///
  /// In en, this message translates to:
  /// **'Choose pinned friends'**
  String get profileChoosePinned;

  /// Button on Share Profile that copies the profile link (half-width button with an icon: keep it short).
  ///
  /// In en, this message translates to:
  /// **'Copy Link'**
  String get profileCopyLink;

  /// On the profile postcard after followers and following: countries with the person's capsules.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 country} other{{count} countries}}'**
  String profileCountries(int count);

  /// Under a Passport row: the countries and the towns, each already worded ("7 countries", "15 towns").
  ///
  /// In en, this message translates to:
  /// **'{countries} · {towns}'**
  String profileCountriesTowns(String countries, String towns);

  /// Under 'Background picture' in its pop-up: who sees it.
  ///
  /// In en, this message translates to:
  /// **'Everyone who opens your profile sees it'**
  String get profileCoverSeenBy;

  /// No description provided for @profileErrorCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Failed to copy link'**
  String get profileErrorCopyLink;

  /// No description provided for @profileErrorDeleteBackground.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete background picture'**
  String get profileErrorDeleteBackground;

  /// No description provided for @profileErrorDeletePicture.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete profile picture'**
  String get profileErrorDeletePicture;

  /// No description provided for @profileErrorShare.
  ///
  /// In en, this message translates to:
  /// **'Failed to share profile'**
  String get profileErrorShare;

  /// No description provided for @profileErrorUploadBackground.
  ///
  /// In en, this message translates to:
  /// **'Failed to upload background picture'**
  String get profileErrorUploadBackground;

  /// No description provided for @profileErrorUploadPicture.
  ///
  /// In en, this message translates to:
  /// **'Failed to upload profile picture'**
  String get profileErrorUploadPicture;

  /// No description provided for @profileFollowers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 follower} other{{count} followers}}'**
  String profileFollowers(int count);

  /// No description provided for @profileFollowing.
  ///
  /// In en, this message translates to:
  /// **'{count} following'**
  String profileFollowing(int count);

  /// Section title on a friend's profile above their capsules.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s capsules'**
  String profileFriendCapsules(String name);

  /// Row on a friend's profile: opens their Passport (countries and towns of their capsules).
  ///
  /// In en, this message translates to:
  /// **'{name}\'s Passport'**
  String profileFriendPassport(String name);

  /// Small title at the top of the friends card on the profile.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get profileFriendsSection;

  /// Option in the profile / background picture menu.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get profileImageFromGallery;

  /// Option in the profile / background picture menu: opens the camera.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get profileImageTakePhoto;

  /// No description provided for @profileLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied to clipboard!'**
  String get profileLinkCopied;

  /// Under the buttons on the profile of someone who is not a friend: how many friends the two have in common and their first names, comma-separated.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 friend in common: {names}} other{{count} friends in common: {names}}}'**
  String profileMutualFriendsNames(int count, String names);

  /// Section title on the own profile page.
  ///
  /// In en, this message translates to:
  /// **'My capsules'**
  String get profileMyCapsules;

  /// Row under the pinned friends on the profile page: opens the friends list.
  ///
  /// In en, this message translates to:
  /// **'My friends'**
  String get profileMyFriends;

  /// Screen reader start of the new-capsule buttons on the profile ("New capsule: For friends").
  ///
  /// In en, this message translates to:
  /// **'New capsule'**
  String get profileNewCapsule;

  /// My capsules card on the profile of a new user.
  ///
  /// In en, this message translates to:
  /// **'No capsules yet'**
  String get profileNoCapsules;

  /// Under "No capsules yet".
  ///
  /// In en, this message translates to:
  /// **'Your first one will show up here'**
  String get profileNoCapsulesHint;

  /// Shown instead of the pinned friends on the profile page when the user has no friends.
  ///
  /// In en, this message translates to:
  /// **'You have no friends yet'**
  String get profileNoFriends;

  /// Under "You have no friends yet" on the profile: tap to open Add friends.
  ///
  /// In en, this message translates to:
  /// **'Find people you know'**
  String get profileNoFriendsAction;

  /// Screen reader label of the small map on the profile's Places card.
  ///
  /// In en, this message translates to:
  /// **'Open the map'**
  String get profileOpenMap;

  /// Red option in the profile picture menu.
  ///
  /// In en, this message translates to:
  /// **'Delete profile icon'**
  String get profilePictureDelete;

  /// Title of the menu shown when the user taps their profile picture (narrow, large bold text).
  ///
  /// In en, this message translates to:
  /// **'Profile picture'**
  String get profilePictureTitle;

  /// No description provided for @profilePictureUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile picture updated successfully!'**
  String get profilePictureUpdated;

  /// Quick action: pin the friend at the start of the profile's friends.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get profilePin;

  /// Shown when more friends are pinned than allowed.
  ///
  /// In en, this message translates to:
  /// **'Up to {count} pinned friends'**
  String profilePinLimit(int count);

  /// Toast after pinning a friend.
  ///
  /// In en, this message translates to:
  /// **'{name} pinned'**
  String profilePinned(String name);

  /// No description provided for @profilePinnedUpdated.
  ///
  /// In en, this message translates to:
  /// **'Pinned friends updated successfully!'**
  String get profilePinnedUpdated;

  /// Section title on a profile above the Places card (map and Passport).
  ///
  /// In en, this message translates to:
  /// **'Places'**
  String get profilePlacesSection;

  /// Screen reader hint on the profile postcard: pulling down opens the cover photo.
  ///
  /// In en, this message translates to:
  /// **'Pull down to see the whole photo'**
  String get profilePostcardOpen;

  /// Quick action on a friend in the profile: send them a capsule.
  ///
  /// In en, this message translates to:
  /// **'Send a capsule'**
  String get profileQuickCapsule;

  /// Quick action on a friend in the profile: open the chat.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get profileQuickMessage;

  /// Button on Share Profile that opens the system share sheet (half-width button with an icon: keep it short).
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get profileShare;

  /// Text passed to the system share sheet when sharing a profile (the user's own or a friend's).
  ///
  /// In en, this message translates to:
  /// **'Check out {name} on Later!\n{link}'**
  String profileShareMessage(String name, String link);

  /// Subject passed to the system share sheet (used by e-mail apps) when sharing a profile.
  ///
  /// In en, this message translates to:
  /// **'Connect with {name} on Later'**
  String profileShareSubject(String name);

  /// Screen reader label of a person's stamp (their photo as a postage stamp).
  ///
  /// In en, this message translates to:
  /// **'{name}\'s stamp'**
  String profileStampLabel(String name);

  /// Under Passport on the profile when there are no countries yet.
  ///
  /// In en, this message translates to:
  /// **'Stamps come with your capsules'**
  String get profileStampsHint;

  /// How many towns have someone's capsules.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 town} other{{count} towns}}'**
  String profileTowns(int count);

  /// Toast after unpinning a friend.
  ///
  /// In en, this message translates to:
  /// **'{name} unpinned'**
  String profileUnpinned(String name);

  /// Shown on the profile or background picture while it uploads or is deleted.
  ///
  /// In en, this message translates to:
  /// **'Updating...'**
  String get profileUpdating;

  /// No description provided for @profileVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified account'**
  String get profileVerified;

  /// Pop-up action on your own cover or profile picture: opens it in the full-photo viewer.
  ///
  /// In en, this message translates to:
  /// **'View full'**
  String get profileViewFull;

  /// Pop-up action on a friend: opens their profile picture in the full-photo viewer.
  ///
  /// In en, this message translates to:
  /// **'View photo'**
  String get profileViewPhoto;

  /// Option in the menu of a pinned friend: opens that friend's profile.
  ///
  /// In en, this message translates to:
  /// **'View profile page'**
  String get profileViewProfile;

  /// Settings row and page title: the "about me" line on the profile.
  ///
  /// In en, this message translates to:
  /// **'About me'**
  String get settingsAbout;

  /// Explanation on the "About me" page.
  ///
  /// In en, this message translates to:
  /// **'A few words under your name, for everyone who opens your profile.'**
  String get settingsAboutDescription;

  /// Example text in the empty "about me" field.
  ///
  /// In en, this message translates to:
  /// **'Collecting sunsets since 2019'**
  String get settingsAboutHint;

  /// Settings row (Support section) and the title of the page about the app: version, privacy, terms, map data, licenses.
  ///
  /// In en, this message translates to:
  /// **'About Later'**
  String get settingsAboutLater;

  /// No description provided for @settingsAboutLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get settingsAboutLicenses;

  /// No description provided for @settingsAboutOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the page.'**
  String get settingsAboutOpenFailed;

  /// No description provided for @settingsAboutPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsAboutPrivacy;

  /// No description provided for @settingsAboutTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get settingsAboutTerms;

  /// Error when the "about me" line is too long.
  ///
  /// In en, this message translates to:
  /// **'At most {count} characters'**
  String settingsAboutTooLong(int count);

  /// Toast after saving the "about me" line.
  ///
  /// In en, this message translates to:
  /// **'About me updated'**
  String get settingsAboutUpdated;

  /// No description provided for @settingsAboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsAboutVersion;

  /// Shown as the app version when it could not be read.
  ///
  /// In en, this message translates to:
  /// **'unknown'**
  String get settingsAboutVersionUnknown;

  /// No description provided for @settingsAppPermissions.
  ///
  /// In en, this message translates to:
  /// **'App permissions'**
  String get settingsAppPermissions;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsAppearanceDescription.
  ///
  /// In en, this message translates to:
  /// **'How Later looks on this phone'**
  String get settingsAppearanceDescription;

  /// Under the Blocked users row: how many people are blocked (1 or more).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} blocked} other{{count} blocked}}'**
  String settingsBlockedCount(int count);

  /// No description provided for @settingsBlockedDescription.
  ///
  /// In en, this message translates to:
  /// **'They cannot message you or send you friend requests'**
  String get settingsBlockedDescription;

  /// No description provided for @settingsBlockedEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nobody is blocked'**
  String get settingsBlockedEmpty;

  /// Empty state of the blocked users list. Two short lines.
  ///
  /// In en, this message translates to:
  /// **'Block someone from their profile\nor from a chat'**
  String get settingsBlockedEmptyHint;

  /// Under the Blocked users row when nobody is blocked.
  ///
  /// In en, this message translates to:
  /// **'Nobody'**
  String get settingsBlockedNobody;

  /// No description provided for @settingsBlockedUsers.
  ///
  /// In en, this message translates to:
  /// **'Blocked users'**
  String get settingsBlockedUsers;

  /// No description provided for @settingsCameraBack.
  ///
  /// In en, this message translates to:
  /// **'Back camera'**
  String get settingsCameraBack;

  /// No description provided for @settingsCameraFooter.
  ///
  /// In en, this message translates to:
  /// **'The camera that opens when you create a capsule.'**
  String get settingsCameraFooter;

  /// No description provided for @settingsCameraFront.
  ///
  /// In en, this message translates to:
  /// **'Front camera'**
  String get settingsCameraFront;

  /// No description provided for @settingsDataAndStorage.
  ///
  /// In en, this message translates to:
  /// **'Data and storage'**
  String get settingsDataAndStorage;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get settingsDeleteAccount;

  /// No description provided for @settingsDeleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get settingsDeleteButton;

  /// No description provided for @settingsDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete your account? This cannot be undone.'**
  String get settingsDeleteConfirm;

  /// No description provided for @settingsDeleteDescription.
  ///
  /// In en, this message translates to:
  /// **'This removes your account and everything in it'**
  String get settingsDeleteDescription;

  /// No description provided for @settingsDeleteNote.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account removes your profile, pictures, capsules, chats, friends and followers. Your friends will no longer see you or your messages. This cannot be undone.'**
  String get settingsDeleteNote;

  /// Name shown for a blocked user whose account no longer exists.
  ///
  /// In en, this message translates to:
  /// **'Deleted account'**
  String get settingsDeletedAccount;

  /// No description provided for @settingsDeviceDescription.
  ///
  /// In en, this message translates to:
  /// **'How Later looks and works on this phone'**
  String get settingsDeviceDescription;

  /// Data and storage row: export the user's data as a file.
  ///
  /// In en, this message translates to:
  /// **'Download my data'**
  String get settingsDownloadData;

  /// Error when the data export could not be made.
  ///
  /// In en, this message translates to:
  /// **'Could not prepare your data'**
  String get settingsDownloadDataFailed;

  /// Explains what the data export contains.
  ///
  /// In en, this message translates to:
  /// **'Your profile, settings, capsules, friends and chats as one file (photos as links).'**
  String get settingsDownloadDataHint;

  /// No description provided for @settingsEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get settingsEmail;

  /// No description provided for @settingsEmailDescription.
  ///
  /// In en, this message translates to:
  /// **'You sign in to Later with {email}'**
  String settingsEmailDescription(String email);

  /// No description provided for @settingsEmailGoogleDescription.
  ///
  /// In en, this message translates to:
  /// **'You sign in with Google as {email}'**
  String settingsEmailGoogleDescription(String email);

  /// No description provided for @settingsEmailGoogleNote.
  ///
  /// In en, this message translates to:
  /// **'Your email comes from your Google account. To use another one, change it in your Google account.'**
  String get settingsEmailGoogleNote;

  /// No description provided for @settingsEmailLinkSent.
  ///
  /// In en, this message translates to:
  /// **'We sent a link to {newEmail}. Open it to confirm: your email changes then. Until you do, keep signing in with {currentEmail}.'**
  String settingsEmailLinkSent(String newEmail, String currentEmail);

  /// No description provided for @settingsEmailNewHint.
  ///
  /// In en, this message translates to:
  /// **'New email'**
  String get settingsEmailNewHint;

  /// Button: sends a confirmation link to the new email address. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'Send confirmation link'**
  String get settingsEmailSendLink;

  /// No description provided for @settingsErrorChatUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update the chat.'**
  String get settingsErrorChatUpdateFailed;

  /// No description provided for @settingsErrorCouldNotSave.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Please try again.'**
  String get settingsErrorCouldNotSave;

  /// No description provided for @settingsErrorCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your current password.'**
  String get settingsErrorCurrentPassword;

  /// No description provided for @settingsErrorEnterName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name.'**
  String get settingsErrorEnterName;

  /// No description provided for @settingsErrorEnterNewName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a new name!'**
  String get settingsErrorEnterNewName;

  /// No description provided for @settingsErrorEnterNewUsername.
  ///
  /// In en, this message translates to:
  /// **'Please enter a new username!'**
  String get settingsErrorEnterNewUsername;

  /// No description provided for @settingsErrorEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password.'**
  String get settingsErrorEnterPassword;

  /// No description provided for @settingsErrorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get settingsErrorInvalidEmail;

  /// No description provided for @settingsErrorNameFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update name!'**
  String get settingsErrorNameFailed;

  /// No description provided for @settingsErrorPasswordSame.
  ///
  /// In en, this message translates to:
  /// **'The new password is the same as the current one.'**
  String get settingsErrorPasswordSame;

  /// No description provided for @settingsErrorPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{The new password needs at least {count} character.} other{The new password needs at least {count} characters.}}'**
  String settingsErrorPasswordTooShort(int count);

  /// No description provided for @settingsErrorPasswordsMismatch.
  ///
  /// In en, this message translates to:
  /// **'The new passwords do not match.'**
  String get settingsErrorPasswordsMismatch;

  /// No description provided for @settingsErrorSameEmail.
  ///
  /// In en, this message translates to:
  /// **'This is already your email.'**
  String get settingsErrorSameEmail;

  /// No description provided for @settingsErrorSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save settings.'**
  String get settingsErrorSaveFailed;

  /// No description provided for @settingsErrorSignInAgain.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again.'**
  String get settingsErrorSignInAgain;

  /// No description provided for @settingsErrorUsernameFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update username!'**
  String get settingsErrorUsernameFailed;

  /// No description provided for @settingsFaqBlockAnswer.
  ///
  /// In en, this message translates to:
  /// **'Block them from their profile or from the chat menu. You can unblock them in Settings > Blocked users.'**
  String get settingsFaqBlockAnswer;

  /// No description provided for @settingsFaqBlockQuestion.
  ///
  /// In en, this message translates to:
  /// **'How do I stop someone contacting me?'**
  String get settingsFaqBlockQuestion;

  /// No description provided for @settingsFaqCapsuleAnswer.
  ///
  /// In en, this message translates to:
  /// **'A photo with a title and a note, pinned on the map where you made it. You can set a date: until then the capsule stays locked.'**
  String get settingsFaqCapsuleAnswer;

  /// No description provided for @settingsFaqCapsuleQuestion.
  ///
  /// In en, this message translates to:
  /// **'What is a capsule?'**
  String get settingsFaqCapsuleQuestion;

  /// No description provided for @settingsFaqDeleteAnswer.
  ///
  /// In en, this message translates to:
  /// **'Settings > Delete account. Everything you made is removed and cannot be brought back.'**
  String get settingsFaqDeleteAnswer;

  /// No description provided for @settingsFaqDeleteQuestion.
  ///
  /// In en, this message translates to:
  /// **'How do I delete my account?'**
  String get settingsFaqDeleteQuestion;

  /// No description provided for @settingsFaqFriendsAnswer.
  ///
  /// In en, this message translates to:
  /// **'Search by username in Friends, scan their QR code, or share your profile link from your profile.'**
  String get settingsFaqFriendsAnswer;

  /// No description provided for @settingsFaqFriendsQuestion.
  ///
  /// In en, this message translates to:
  /// **'How do I add friends?'**
  String get settingsFaqFriendsQuestion;

  /// No description provided for @settingsFaqNotificationsAnswer.
  ///
  /// In en, this message translates to:
  /// **'Check Settings > Notifications: the phone must allow Later to notify you, and push notifications must be on. Quiet hours and muted chats also keep pushes silent.'**
  String get settingsFaqNotificationsAnswer;

  /// No description provided for @settingsFaqNotificationsQuestion.
  ///
  /// In en, this message translates to:
  /// **'I do not get notifications'**
  String get settingsFaqNotificationsQuestion;

  /// The words in brackets are the visibility options of a capsule (see the glossary).
  ///
  /// In en, this message translates to:
  /// **'You choose when you create one: only you (Private), your friends (Friends) or everyone (Public).'**
  String get settingsFaqVisibilityAnswer;

  /// No description provided for @settingsFaqVisibilityQuestion.
  ///
  /// In en, this message translates to:
  /// **'Who can see my capsules?'**
  String get settingsFaqVisibilityQuestion;

  /// No description provided for @settingsGoogleConfirmsNote.
  ///
  /// In en, this message translates to:
  /// **'Google confirms it is you: pick your account when asked.'**
  String get settingsGoogleConfirmsNote;

  /// No description provided for @settingsHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get settingsHelp;

  /// No description provided for @settingsHelpContactFooter.
  ///
  /// In en, this message translates to:
  /// **'Emails from the app include your app version and phone. You can also write to {email}.'**
  String settingsHelpContactFooter(String email);

  /// No description provided for @settingsHelpContactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get settingsHelpContactSupport;

  /// No description provided for @settingsHelpCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied. Paste it into your message to us.'**
  String get settingsHelpCopied;

  /// No description provided for @settingsHelpCopyInfo.
  ///
  /// In en, this message translates to:
  /// **'Copy app information'**
  String get settingsHelpCopyInfo;

  /// No description provided for @settingsHelpDescription.
  ///
  /// In en, this message translates to:
  /// **'Answers and ways to reach us'**
  String get settingsHelpDescription;

  /// No description provided for @settingsHelpNoEmailApp.
  ///
  /// In en, this message translates to:
  /// **'No email app found. Write to {email}'**
  String settingsHelpNoEmailApp(String email);

  /// No description provided for @settingsHelpReportProblem.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get settingsHelpReportProblem;

  /// Subject of the problem report email that the app prepares. Keep "Later".
  ///
  /// In en, this message translates to:
  /// **'Later: problem report'**
  String get settingsHelpSubjectProblem;

  /// Subject of the email to support that the app prepares. Keep "Later".
  ///
  /// In en, this message translates to:
  /// **'Later: question'**
  String get settingsHelpSubjectQuestion;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageDescription.
  ///
  /// In en, this message translates to:
  /// **'The language of the app and of your notifications'**
  String get settingsLanguageDescription;

  /// No description provided for @settingsLanguageFooter.
  ///
  /// In en, this message translates to:
  /// **'Notifications from Later arrive in this language too.'**
  String get settingsLanguageFooter;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'Phone\'s language'**
  String get settingsLanguageSystem;

  /// Under 'Phone's language': the language that choice gives right now, in its own name (e.g. 'Deutsch').
  ///
  /// In en, this message translates to:
  /// **'Now: {language}'**
  String settingsLanguageSystemHint(String language);

  /// No description provided for @settingsLogOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get settingsLogOut;

  /// No description provided for @settingsLogOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out?'**
  String get settingsLogOutConfirm;

  /// No description provided for @settingsMapAndCamera.
  ///
  /// In en, this message translates to:
  /// **'Map and camera'**
  String get settingsMapAndCamera;

  /// Settings > Support row and the title of the page with the map's data sources and the open-source licenses.
  ///
  /// In en, this message translates to:
  /// **'Map data and licenses'**
  String get settingsMapData;

  /// Map type: satellite imagery with street and place names.
  ///
  /// In en, this message translates to:
  /// **'Satellite with labels'**
  String get settingsMapLookHybrid;

  /// Map type: satellite imagery without labels.
  ///
  /// In en, this message translates to:
  /// **'Satellite'**
  String get settingsMapLookSatellite;

  /// Map type: the normal street map.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get settingsMapLookStandard;

  /// The display name: settings row, page title and input hint.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get settingsName;

  /// No description provided for @settingsNameDescription.
  ///
  /// In en, this message translates to:
  /// **'This is how you will be shown on Later, pick a name wisely, so your friends know you by'**
  String get settingsNameDescription;

  /// No description provided for @settingsNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter new name'**
  String get settingsNameHint;

  /// No description provided for @settingsNameUpdated.
  ///
  /// In en, this message translates to:
  /// **'Name updated successfully!'**
  String get settingsNameUpdated;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsNotificationsAchievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get settingsNotificationsAchievements;

  /// No description provided for @settingsNotificationsAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get settingsNotificationsAllow;

  /// No description provided for @settingsNotificationsBlockedFooter.
  ///
  /// In en, this message translates to:
  /// **'Your phone does not let Later show notifications, so none arrive whatever you choose below.'**
  String get settingsNotificationsBlockedFooter;

  /// No description provided for @settingsNotificationsCapsules.
  ///
  /// In en, this message translates to:
  /// **'New capsules'**
  String get settingsNotificationsCapsules;

  /// No description provided for @settingsNotificationsCapsulesHint.
  ///
  /// In en, this message translates to:
  /// **'From people you follow with notifications on'**
  String get settingsNotificationsCapsulesHint;

  /// No description provided for @settingsNotificationsComments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get settingsNotificationsComments;

  /// No description provided for @settingsNotificationsCommentsHint.
  ///
  /// In en, this message translates to:
  /// **'On your capsules and replies to you'**
  String get settingsNotificationsCommentsHint;

  /// No description provided for @settingsNotificationsDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose what Later tells you about'**
  String get settingsNotificationsDescription;

  /// No description provided for @settingsNotificationsFollowers.
  ///
  /// In en, this message translates to:
  /// **'New followers'**
  String get settingsNotificationsFollowers;

  /// No description provided for @settingsNotificationsFriendRequests.
  ///
  /// In en, this message translates to:
  /// **'Friend requests'**
  String get settingsNotificationsFriendRequests;

  /// No description provided for @settingsNotificationsFriendRequestsHint.
  ///
  /// In en, this message translates to:
  /// **'Received and accepted'**
  String get settingsNotificationsFriendRequestsHint;

  /// No description provided for @settingsNotificationsMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get settingsNotificationsMessages;

  /// No description provided for @settingsNotificationsMuteHint.
  ///
  /// In en, this message translates to:
  /// **'Mute a single chat from its menu in Messages.'**
  String get settingsNotificationsMuteHint;

  /// No description provided for @settingsNotificationsNews.
  ///
  /// In en, this message translates to:
  /// **'News from Later'**
  String get settingsNotificationsNews;

  /// No description provided for @settingsNotificationsNewsHint.
  ///
  /// In en, this message translates to:
  /// **'Rare announcements from the team'**
  String get settingsNotificationsNewsHint;

  /// Under the Notifications row: push notifications are off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsNotificationsOff;

  /// No description provided for @settingsNotificationsOffInPhone.
  ///
  /// In en, this message translates to:
  /// **'Off in your phone settings'**
  String get settingsNotificationsOffInPhone;

  /// Under the Notifications row: push notifications are on.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get settingsNotificationsOn;

  /// No description provided for @settingsNotificationsPreview.
  ///
  /// In en, this message translates to:
  /// **'Show message text'**
  String get settingsNotificationsPreview;

  /// No description provided for @settingsNotificationsPreviewOff.
  ///
  /// In en, this message translates to:
  /// **'Pushes say \"New message\" only'**
  String get settingsNotificationsPreviewOff;

  /// No description provided for @settingsNotificationsPush.
  ///
  /// In en, this message translates to:
  /// **'Push notifications'**
  String get settingsNotificationsPush;

  /// No description provided for @settingsNotificationsPushOff.
  ///
  /// In en, this message translates to:
  /// **'You get no pushes from Later'**
  String get settingsNotificationsPushOff;

  /// No description provided for @settingsNotificationsReactions.
  ///
  /// In en, this message translates to:
  /// **'Reactions'**
  String get settingsNotificationsReactions;

  /// No description provided for @settingsNotificationsSound.
  ///
  /// In en, this message translates to:
  /// **'Sound and vibration'**
  String get settingsNotificationsSound;

  /// No description provided for @settingsNotificationsStreak.
  ///
  /// In en, this message translates to:
  /// **'Streak reminder'**
  String get settingsNotificationsStreak;

  /// Notification settings switch: pushes vibrate.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get settingsNotificationsVibrate;

  /// Under the vibration switch while sound is off (it is greyed out then).
  ///
  /// In en, this message translates to:
  /// **'Comes with the sound'**
  String get settingsNotificationsVibrateNeedsSound;

  /// No description provided for @settingsPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get settingsPassword;

  /// No description provided for @settingsPasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get settingsPasswordChanged;

  /// No description provided for @settingsPasswordConfirmsNote.
  ///
  /// In en, this message translates to:
  /// **'Your password confirms it is you.'**
  String get settingsPasswordConfirmsNote;

  /// No description provided for @settingsPasswordCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get settingsPasswordCurrent;

  /// No description provided for @settingsPasswordDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose a password you do not use anywhere else'**
  String get settingsPasswordDescription;

  /// No description provided for @settingsPasswordForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get settingsPasswordForgot;

  /// No description provided for @settingsPasswordGoogleDescription.
  ///
  /// In en, this message translates to:
  /// **'You sign in with Google'**
  String get settingsPasswordGoogleDescription;

  /// No description provided for @settingsPasswordGoogleNote.
  ///
  /// In en, this message translates to:
  /// **'Your account has no Later password: Google confirms it is you. Change your password in your Google account.'**
  String get settingsPasswordGoogleNote;

  /// Hint of the new password field with the minimum length.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{New password ({count}+ character)} other{New password ({count}+ characters)}}'**
  String settingsPasswordNew(int count);

  /// No description provided for @settingsPasswordRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat new password'**
  String get settingsPasswordRepeat;

  /// No description provided for @settingsPasswordResetFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the link. Please try again.'**
  String get settingsPasswordResetFailed;

  /// No description provided for @settingsPasswordResetSent.
  ///
  /// In en, this message translates to:
  /// **'We sent a reset link to {email}'**
  String settingsPasswordResetSent(String email);

  /// No description provided for @settingsPermissionCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get settingsPermissionCamera;

  /// No description provided for @settingsPermissionCameraDescription.
  ///
  /// In en, this message translates to:
  /// **'Access camera to create time capsules'**
  String get settingsPermissionCameraDescription;

  /// No description provided for @settingsPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Denied'**
  String get settingsPermissionDenied;

  /// Status of an app permission.
  ///
  /// In en, this message translates to:
  /// **'Granted'**
  String get settingsPermissionGranted;

  /// No description provided for @settingsPermissionLimited.
  ///
  /// In en, this message translates to:
  /// **'Limited'**
  String get settingsPermissionLimited;

  /// No description provided for @settingsPermissionLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get settingsPermissionLocation;

  /// No description provided for @settingsPermissionLocationDescription.
  ///
  /// In en, this message translates to:
  /// **'Find capsules nearby and location-based features'**
  String get settingsPermissionLocationDescription;

  /// No description provided for @settingsPermissionNotificationsDescription.
  ///
  /// In en, this message translates to:
  /// **'Receive updates about followers and capsules'**
  String get settingsPermissionNotificationsDescription;

  /// No description provided for @settingsPermissionOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get settingsPermissionOpenSettings;

  /// No description provided for @settingsPermissionPermanentlyDenied.
  ///
  /// In en, this message translates to:
  /// **'Permanently Denied'**
  String get settingsPermissionPermanentlyDenied;

  /// Status of an app permission: iOS allows quiet notifications for now.
  ///
  /// In en, this message translates to:
  /// **'Provisional'**
  String get settingsPermissionProvisional;

  /// No description provided for @settingsPermissionRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'This permission has been permanently denied. Please enable it in your device settings.'**
  String get settingsPermissionRequiredBody;

  /// No description provided for @settingsPermissionRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Permission Required'**
  String get settingsPermissionRequiredTitle;

  /// No description provided for @settingsPermissionRestricted.
  ///
  /// In en, this message translates to:
  /// **'Restricted'**
  String get settingsPermissionRestricted;

  /// No description provided for @settingsPermissionRevokeBody.
  ///
  /// In en, this message translates to:
  /// **'To revoke this permission, you need to go to your device settings. This will disable the related features in the app.'**
  String get settingsPermissionRevokeBody;

  /// No description provided for @settingsPermissionRevokeTitle.
  ///
  /// In en, this message translates to:
  /// **'Revoke Permission'**
  String get settingsPermissionRevokeTitle;

  /// No description provided for @settingsPermissionsDescription.
  ///
  /// In en, this message translates to:
  /// **'What Later may use on this phone'**
  String get settingsPermissionsDescription;

  /// Photo quality choice: 2560 px, sharper and larger.
  ///
  /// In en, this message translates to:
  /// **'High (sharper, larger)'**
  String get settingsPhotoQualityHigh;

  /// Photo quality choice: 1600 px, quicker to upload.
  ///
  /// In en, this message translates to:
  /// **'Standard (sent faster)'**
  String get settingsPhotoQualityStandard;

  /// Button: go on to the location permission.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get settingsPlacesAlwaysContinue;

  /// Background location was not given.
  ///
  /// In en, this message translates to:
  /// **'Allow location “All the time” in Settings to turn this on.'**
  String get settingsPlacesAlwaysDenied;

  /// Why background location is asked for.
  ///
  /// In en, this message translates to:
  /// **'To tell you about capsules and countries while Later is closed, Android must let it use your location all the time. Choose “Allow all the time” next.'**
  String get settingsPlacesAlwaysMessage;

  /// Before asking for background location.
  ///
  /// In en, this message translates to:
  /// **'Location all the time'**
  String get settingsPlacesAlwaysTitle;

  /// Switch: "Welcome to …" alerts.
  ///
  /// In en, this message translates to:
  /// **'Welcome to a new country'**
  String get settingsPlacesCountry;

  /// Under "Welcome to a new country".
  ///
  /// In en, this message translates to:
  /// **'After two hours in a country you\'re visiting'**
  String get settingsPlacesCountryHint;

  /// Under the Places section.
  ///
  /// In en, this message translates to:
  /// **'Your phone checks where it is about every half hour, even when Later is closed. Later doesn\'t save or share your location.'**
  String get settingsPlacesFooter;

  /// Switch: "You're near …" alerts.
  ///
  /// In en, this message translates to:
  /// **'Capsules near you'**
  String get settingsPlacesNearby;

  /// Under "Capsules near you".
  ///
  /// In en, this message translates to:
  /// **'Within 200 m of one you can open'**
  String get settingsPlacesNearbyHint;

  /// Notification settings: on the right of the Places and Streak group labels, these settings live on this phone, not in the account.
  ///
  /// In en, this message translates to:
  /// **'This phone only'**
  String get settingsPlacesThisPhoneOnly;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacy;

  /// No description provided for @settingsPrivacyAchievements.
  ///
  /// In en, this message translates to:
  /// **'Show my achievements'**
  String get settingsPrivacyAchievements;

  /// No description provided for @settingsPrivacyAchievementsHint.
  ///
  /// In en, this message translates to:
  /// **'Friends see them on your profile'**
  String get settingsPrivacyAchievementsHint;

  /// No description provided for @settingsPrivacyApproximate.
  ///
  /// In en, this message translates to:
  /// **'Approximate location'**
  String get settingsPrivacyApproximate;

  /// No description provided for @settingsPrivacyApproximateHint.
  ///
  /// In en, this message translates to:
  /// **'Places new capsules within about a kilometre, not at the exact spot'**
  String get settingsPrivacyApproximateHint;

  /// No description provided for @settingsPrivacyDescription.
  ///
  /// In en, this message translates to:
  /// **'What others see and what new capsules start with'**
  String get settingsPrivacyDescription;

  /// Privacy switch: people who have the user's email in their contacts may find them (opt-in).
  ///
  /// In en, this message translates to:
  /// **'Found by people with my email'**
  String get settingsPrivacyFindByContacts;

  /// Explains the contacts switch.
  ///
  /// In en, this message translates to:
  /// **'People with your email in their contacts may see you as a suggestion. Only a fingerprint of a confirmed address is stored.'**
  String get settingsPrivacyFindByContactsHint;

  /// Privacy switch: others may find the user by searching their name.
  ///
  /// In en, this message translates to:
  /// **'Find me by name'**
  String get settingsPrivacyFindByName;

  /// Explains the "find me by name" switch.
  ///
  /// In en, this message translates to:
  /// **'People can search for your name. By username they always can.'**
  String get settingsPrivacyFindByNameHint;

  /// No description provided for @settingsPrivacyNewCapsulesFooter.
  ///
  /// In en, this message translates to:
  /// **'You can change both for each capsule when you create it.'**
  String get settingsPrivacyNewCapsulesFooter;

  /// No description provided for @settingsPrivacyReadReceipts.
  ///
  /// In en, this message translates to:
  /// **'Read receipts'**
  String get settingsPrivacyReadReceipts;

  /// No description provided for @settingsPrivacyReadReceiptsHint.
  ///
  /// In en, this message translates to:
  /// **'Turned off, friends do not see when you have read their messages, and you do not see theirs'**
  String get settingsPrivacyReadReceiptsHint;

  /// Title of the time picker for the start of quiet hours.
  ///
  /// In en, this message translates to:
  /// **'Quiet from'**
  String get settingsQuietFrom;

  /// No description provided for @settingsQuietHours.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours'**
  String get settingsQuietHours;

  /// No description provided for @settingsQuietHoursFooter.
  ///
  /// In en, this message translates to:
  /// **'No pushes during these hours. Messages still arrive in the app.'**
  String get settingsQuietHoursFooter;

  /// Row with the start time of quiet hours.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get settingsQuietHoursFrom;

  /// Row with the end time of quiet hours.
  ///
  /// In en, this message translates to:
  /// **'Until'**
  String get settingsQuietHoursUntil;

  /// Title of the time picker for the end of quiet hours.
  ///
  /// In en, this message translates to:
  /// **'Quiet until'**
  String get settingsQuietUntil;

  /// Switch: also save capsule photos to the phone gallery (Android).
  ///
  /// In en, this message translates to:
  /// **'Save capsule photos to the gallery'**
  String get settingsSaveToGallery;

  /// Explains where the gallery copy goes (folder names stay in English: Android shows them so).
  ///
  /// In en, this message translates to:
  /// **'In Pictures/Later, once the capsule is made.'**
  String get settingsSaveToGalleryHint;

  /// Upper-case label above a card of rows on the Settings page.
  ///
  /// In en, this message translates to:
  /// **'MY ACCOUNT'**
  String get settingsSectionAccount;

  /// No description provided for @settingsSectionCamera.
  ///
  /// In en, this message translates to:
  /// **'CAMERA'**
  String get settingsSectionCamera;

  /// No description provided for @settingsSectionContact.
  ///
  /// In en, this message translates to:
  /// **'CONTACT'**
  String get settingsSectionContact;

  /// Settings section: the unit distances are shown in.
  ///
  /// In en, this message translates to:
  /// **'DISTANCES'**
  String get settingsSectionDistances;

  /// Label above the switches that shape how pushes look and sound.
  ///
  /// In en, this message translates to:
  /// **'HOW'**
  String get settingsSectionHow;

  /// No description provided for @settingsSectionMap.
  ///
  /// In en, this message translates to:
  /// **'MAP'**
  String get settingsSectionMap;

  /// No description provided for @settingsSectionMoreActivity.
  ///
  /// In en, this message translates to:
  /// **'ACTIVITY'**
  String get settingsSectionMoreActivity;

  /// No description provided for @settingsSectionNewCapsules.
  ///
  /// In en, this message translates to:
  /// **'NEW CAPSULES'**
  String get settingsSectionNewCapsules;

  /// No description provided for @settingsSectionNotificationsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'NOTIFICATIONS AND PRIVACY'**
  String get settingsSectionNotificationsPrivacy;

  /// Label above the switches Messages / New followers / New capsules.
  ///
  /// In en, this message translates to:
  /// **'NOTIFY ME ABOUT'**
  String get settingsSectionNotifyAbout;

  /// Settings section: how capsule photos are sent and kept.
  ///
  /// In en, this message translates to:
  /// **'PHOTOS'**
  String get settingsSectionPhotos;

  /// Notification settings section: alerts from where the phone is.
  ///
  /// In en, this message translates to:
  /// **'PLACES'**
  String get settingsSectionPlaces;

  /// No description provided for @settingsSectionQuestions.
  ///
  /// In en, this message translates to:
  /// **'QUESTIONS'**
  String get settingsSectionQuestions;

  /// No description provided for @settingsSectionQuietHours.
  ///
  /// In en, this message translates to:
  /// **'QUIET HOURS'**
  String get settingsSectionQuietHours;

  /// No description provided for @settingsSectionSize.
  ///
  /// In en, this message translates to:
  /// **'SIZE'**
  String get settingsSectionSize;

  /// Settings > Snow: upper-case label above Auto, Light, Normal and Heavy.
  ///
  /// In en, this message translates to:
  /// **'AMOUNT'**
  String get settingsSectionSnowAmount;

  /// Settings > Snow: upper-case label above Calm, Normal and Brisk.
  ///
  /// In en, this message translates to:
  /// **'SPEED'**
  String get settingsSectionSnowSpeed;

  /// Notification settings section: the daily streak reminder.
  ///
  /// In en, this message translates to:
  /// **'STREAK'**
  String get settingsSectionStreak;

  /// No description provided for @settingsSectionSupport.
  ///
  /// In en, this message translates to:
  /// **'SUPPORT'**
  String get settingsSectionSupport;

  /// No description provided for @settingsSectionTheme.
  ///
  /// In en, this message translates to:
  /// **'THEME'**
  String get settingsSectionTheme;

  /// No description provided for @settingsSectionThisPhone.
  ///
  /// In en, this message translates to:
  /// **'THIS PHONE'**
  String get settingsSectionThisPhone;

  /// No description provided for @settingsSectionVisibility.
  ///
  /// In en, this message translates to:
  /// **'WHAT OTHERS SEE'**
  String get settingsSectionVisibility;

  /// Sign-in method: email address and password.
  ///
  /// In en, this message translates to:
  /// **'Email and password'**
  String get settingsSignInEmail;

  /// Account row: how the user can sign in (email, Google).
  ///
  /// In en, this message translates to:
  /// **'Sign-in methods'**
  String get settingsSignInMethods;

  /// No description provided for @settingsSizeFooter.
  ///
  /// In en, this message translates to:
  /// **'Makes everything on screen smaller or larger, text included.'**
  String get settingsSizeFooter;

  /// No description provided for @settingsSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get settingsSizeLarge;

  /// No description provided for @settingsSizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get settingsSizeSmall;

  /// No description provided for @settingsSizeStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get settingsSizeStandard;

  /// Settings row, page title and the page's first switch: the snow that falls over the app in winter.
  ///
  /// In en, this message translates to:
  /// **'Snow'**
  String get settingsSnow;

  /// Settings > Snow, amount: the app decides by how fast the phone is.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get settingsSnowAmountAuto;

  /// Settings > Snow, under Auto.
  ///
  /// In en, this message translates to:
  /// **'As much as this phone can show smoothly'**
  String get settingsSnowAmountAutoHint;

  /// Settings > Snow, amount: many flakes.
  ///
  /// In en, this message translates to:
  /// **'Heavy'**
  String get settingsSnowAmountHeavy;

  /// Settings > Snow, amount: few flakes.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsSnowAmountLight;

  /// Settings > Snow, amount: the usual number of flakes.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get settingsSnowAmountNormal;

  /// Settings > Snow, under the title "Snow": when it snows in the app.
  ///
  /// In en, this message translates to:
  /// **'Falls from 1 December to the end of February'**
  String get settingsSnowDescription;

  /// Settings > Snow, under the Snow switch while it is on but the phone's accessibility settings reduce motion (Android: Remove animations; iOS: Reduce Motion): why nothing falls.
  ///
  /// In en, this message translates to:
  /// **'Your phone is set to reduce animations, so no snow falls.'**
  String get settingsSnowMotionReduced;

  /// Settings > Snow, a switch: the snow follows the phone's tilt.
  ///
  /// In en, this message translates to:
  /// **'React to phone movement'**
  String get settingsSnowMovement;

  /// Under the switch "React to phone movement". True with and without snow that has piled up.
  ///
  /// In en, this message translates to:
  /// **'Tilt your phone and the snow goes with it. Uses a little more battery.'**
  String get settingsSnowMovementHint;

  /// On the right of the Snow row: it is off. Agrees with the word for snow.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsSnowOff;

  /// On the right of the Snow row: it is on. Agrees with the word for snow.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get settingsSnowOn;

  /// Settings > Snow, a switch: snow also lies on the menu at the bottom and on the message field.
  ///
  /// In en, this message translates to:
  /// **'Snow piles up'**
  String get settingsSnowPilesUp;

  /// Under the switch "Snow piles up": where, and what one can do with it.
  ///
  /// In en, this message translates to:
  /// **'On the menu and the message field. Sweep it off with your finger.'**
  String get settingsSnowPilesUpHint;

  /// Settings > Snow, speed: the flakes fall fast.
  ///
  /// In en, this message translates to:
  /// **'Brisk'**
  String get settingsSnowSpeedBrisk;

  /// Settings > Snow, speed: the flakes fall slowly.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get settingsSnowSpeedCalm;

  /// Settings > Snow, speed: the usual one.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get settingsSnowSpeedNormal;

  /// Settings > Appearance: an option that is not available yet (the dark theme, Same as phone).
  ///
  /// In en, this message translates to:
  /// **'Soon'**
  String get settingsSoon;

  /// No description provided for @settingsStorageCache.
  ///
  /// In en, this message translates to:
  /// **'Cache'**
  String get settingsStorageCache;

  /// No description provided for @settingsStorageClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get settingsStorageClear;

  /// No description provided for @settingsStorageClearCache.
  ///
  /// In en, this message translates to:
  /// **'Clear cache'**
  String get settingsStorageClearCache;

  /// No description provided for @settingsStorageClearConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear the cache? Pictures load again when you need them.'**
  String get settingsStorageClearConfirm;

  /// No description provided for @settingsStorageCleared.
  ///
  /// In en, this message translates to:
  /// **'Cache cleared'**
  String get settingsStorageCleared;

  /// No description provided for @settingsStorageClearing.
  ///
  /// In en, this message translates to:
  /// **'Clearing...'**
  String get settingsStorageClearing;

  /// No description provided for @settingsStorageDescription.
  ///
  /// In en, this message translates to:
  /// **'Space Later uses on this phone'**
  String get settingsStorageDescription;

  /// No description provided for @settingsStorageFooter.
  ///
  /// In en, this message translates to:
  /// **'Photos taken or picked for capsules and pictures loaded from the internet. Your capsules, chats and account stay.'**
  String get settingsStorageFooter;

  /// Under the Streak section of notification settings.
  ///
  /// In en, this message translates to:
  /// **'This phone only: the reminder comes from this phone, even offline, and not from your other devices.'**
  String get settingsStreakFooter;

  /// Under the Streak reminder switch.
  ///
  /// In en, this message translates to:
  /// **'Every day at {time}, unless a capsule already counts today'**
  String settingsStreakReminderHint(String time);

  /// Row: when the streak reminder comes; tap to change.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get settingsStreakReminderTime;

  /// Line of the app information for support (copied or added to support emails).
  ///
  /// In en, this message translates to:
  /// **'App: Later {version}'**
  String settingsSupportInfoApp(String version);

  /// Line of the app information for support: the phone's operating system and its version.
  ///
  /// In en, this message translates to:
  /// **'Phone: {system}'**
  String settingsSupportInfoPhone(String system);

  /// Line of the app information for support: the account's technical id.
  ///
  /// In en, this message translates to:
  /// **'User id: {uid}'**
  String settingsSupportInfoUserId(String uid);

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'Same as phone'**
  String get settingsThemeSystem;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsUnblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get settingsUnblock;

  /// No description provided for @settingsUnblocking.
  ///
  /// In en, this message translates to:
  /// **'Unblocking...'**
  String get settingsUnblocking;

  /// Distance unit choice.
  ///
  /// In en, this message translates to:
  /// **'Kilometres'**
  String get settingsUnitsKilometres;

  /// Distance unit choice.
  ///
  /// In en, this message translates to:
  /// **'Miles'**
  String get settingsUnitsMiles;

  /// Switch: capsules upload only on Wi-Fi (not on metered mobile data).
  ///
  /// In en, this message translates to:
  /// **'Upload on Wi-Fi only'**
  String get settingsUploadsWifiOnly;

  /// Explains the Wi-Fi only switch.
  ///
  /// In en, this message translates to:
  /// **'Capsules made on mobile data wait on the phone for Wi-Fi.'**
  String get settingsUploadsWifiOnlyHint;

  /// No description provided for @settingsUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get settingsUsername;

  /// Username page, under the field: the typed username is not taken (a green check next to it).
  ///
  /// In en, this message translates to:
  /// **'{username} is free'**
  String settingsUsernameAvailable(String username);

  /// No description provided for @settingsUsernameDescription.
  ///
  /// In en, this message translates to:
  /// **'This is how your friends find and add you on Later'**
  String get settingsUsernameDescription;

  /// No description provided for @settingsUsernameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter new username'**
  String get settingsUsernameHint;

  /// Username page, under the field: someone else has the typed username (in red).
  ///
  /// In en, this message translates to:
  /// **'{username} is taken'**
  String settingsUsernameTaken(String username);

  /// No description provided for @settingsUsernameUpdated.
  ///
  /// In en, this message translates to:
  /// **'Username updated successfully!'**
  String get settingsUsernameUpdated;

  /// No description provided for @settingsVisibilityFriends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get settingsVisibilityFriends;

  /// No description provided for @settingsVisibilityFriendsHint.
  ///
  /// In en, this message translates to:
  /// **'Only your friends'**
  String get settingsVisibilityFriendsHint;

  /// No description provided for @settingsVisibilityPrivate.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get settingsVisibilityPrivate;

  /// No description provided for @settingsVisibilityPrivateHint.
  ///
  /// In en, this message translates to:
  /// **'Only you'**
  String get settingsVisibilityPrivateHint;

  /// No description provided for @settingsVisibilityPublic.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get settingsVisibilityPublic;

  /// No description provided for @settingsVisibilityPublicHint.
  ///
  /// In en, this message translates to:
  /// **'Everyone on the map'**
  String get settingsVisibilityPublicHint;

  /// Hint of the password field that confirms an account change.
  ///
  /// In en, this message translates to:
  /// **'Your password'**
  String get settingsYourPassword;

  /// Button on the stamp sheet: pick another profile photo.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get stampChangePhoto;

  /// Label above the stamp colours.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get stampColour;

  /// The last colour swatch (a rainbow); opens a picker for any colour. Also the title of that picker.
  ///
  /// In en, this message translates to:
  /// **'Any colour'**
  String get stampColourAny;

  /// A stamp colour.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get stampColourBlack;

  /// A stamp colour.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get stampColourBlue;

  /// A stamp colour: the dark green of the passport cover.
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get stampColourForest;

  /// A stamp colour.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get stampColourGreen;

  /// Label of the field with the colour as #RRGGBB.
  ///
  /// In en, this message translates to:
  /// **'Colour code'**
  String get stampColourHex;

  /// A stamp colour.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get stampColourOrange;

  /// A stamp colour: the cream of the passport pages.
  ///
  /// In en, this message translates to:
  /// **'Paper'**
  String get stampColourPaper;

  /// Label before the colours picked recently in the Any colour picker.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get stampColourRecent;

  /// A stamp colour.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get stampColourRed;

  /// A stamp colour.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get stampColourWhite;

  /// A stamp colour.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get stampColourYellow;

  /// Button that closes the stamp sheet and keeps the choice.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get stampDone;

  /// Under the stamp in the Any colour picker.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get stampPreview;

  /// Error after choosing a stamp shape or colour.
  ///
  /// In en, this message translates to:
  /// **'Your stamp could not be saved. Please try again.'**
  String get stampSaveFailed;

  /// In the 'Your stamp' pop-up: where the stamp shows.
  ///
  /// In en, this message translates to:
  /// **'Friends see it on your postcard and in their Friends card'**
  String get stampSeenWhere;

  /// Stamp shape: perforated, square corners.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get stampShapeClassic;

  /// Small caps label over the stamp shape choices.
  ///
  /// In en, this message translates to:
  /// **'Shape'**
  String get stampShapeLabel;

  /// Stamp shape: an instant print with your name under the photo.
  ///
  /// In en, this message translates to:
  /// **'Polaroid'**
  String get stampShapePolaroid;

  /// Stamp shape: a perforated circle.
  ///
  /// In en, this message translates to:
  /// **'Round'**
  String get stampShapeRound;

  /// Stamp shape: perforated, round corners.
  ///
  /// In en, this message translates to:
  /// **'Rounded'**
  String get stampShapeRounded;

  /// Stamp shape: no perforation, very round corners.
  ///
  /// In en, this message translates to:
  /// **'Soft'**
  String get stampShapeSoft;

  /// Stamp shape: two notches on the sides, like a pass.
  ///
  /// In en, this message translates to:
  /// **'Ticket'**
  String get stampShapeTicket;

  /// Title of the sheet where you choose your stamp's shape and colour (your photo as a postage stamp on your postcard).
  ///
  /// In en, this message translates to:
  /// **'Your stamp'**
  String get stampTitle;

  /// Button on the new stamp: close it.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get stampsLater;

  /// After a capsule in a new town (E1).
  ///
  /// In en, this message translates to:
  /// **'New stamp'**
  String get stampsNew;

  /// Button on the new stamp: the passport (for now the countries and towns view).
  ///
  /// In en, this message translates to:
  /// **'Open passport'**
  String get stampsOpenPassport;

  /// Printed at the top of a passport page, as on a real passport (the same in every language).
  ///
  /// In en, this message translates to:
  /// **'STAMPS'**
  String get stampsPageLabel;

  /// Under "New stamp": the town and how many towns the user has now. {ordinal} is the number as an ordinal in the language ("22nd", "22.", "22-й").
  ///
  /// In en, this message translates to:
  /// **'{town}, your {ordinal} town'**
  String stampsTownNumber(String town, String ordinal);

  /// Streak card while today is not counted yet (the streak ends tonight without a capsule).
  ///
  /// In en, this message translates to:
  /// **'Today isn\'t counted yet: leave a capsule before midnight to keep your streak.'**
  String get streakAtRisk;

  /// Streak page: row with the longest streak.
  ///
  /// In en, this message translates to:
  /// **'Best streak'**
  String get streakBest;

  /// Streak page: the streak's length (large) and the best streak.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String streakDaysCount(int count);

  /// Streak page, today not counted yet: hours until midnight.
  ///
  /// In en, this message translates to:
  /// **'Make a capsule today to keep it. {hours, plural, =1{1 hour left.} other{{hours} hours left.}}'**
  String streakKeepHoursLeft(int hours);

  /// Streak card: the longest streak so far, in days.
  ///
  /// In en, this message translates to:
  /// **'Longest: {count, plural, =1{1 day} other{{count} days}}'**
  String streakLongest(int count);

  /// Streak card button (at risk): opens the camera.
  ///
  /// In en, this message translates to:
  /// **'Make a capsule'**
  String get streakMakeCapsule;

  /// Achievements page, the streak row, when there is no streak.
  ///
  /// In en, this message translates to:
  /// **'No streak yet'**
  String get streakNoneTitle;

  /// Title of the Streak page.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get streakPageTitle;

  /// Streak page: the daily reminder's switch row; tap to change the time.
  ///
  /// In en, this message translates to:
  /// **'Remind me at {time}'**
  String streakRemindAt(String time);

  /// Error when the phone refuses notifications for the streak reminder.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications for Later in your phone\'s settings to get the reminder'**
  String get streakReminderDenied;

  /// Streak reminder notification body, when a streak would end tonight.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Your 1-day streak ends at midnight. A capsule today keeps it.} other{Your {count}-day streak ends at midnight. A capsule today keeps it.}}'**
  String streakReminderKeepBody(int count);

  /// Streak reminder notification title.
  ///
  /// In en, this message translates to:
  /// **'Keep your streak'**
  String get streakReminderKeepTitle;

  /// Streak page: under the reminder when all notifications are off.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off in Settings'**
  String get streakReminderPushOff;

  /// Streak reminder notification title, when there is no streak to keep.
  ///
  /// In en, this message translates to:
  /// **'A capsule today?'**
  String get streakReminderStartTitle;

  /// Title of the time picker for the streak reminder.
  ///
  /// In en, this message translates to:
  /// **'Remind me at'**
  String get streakReminderTimeTitle;

  /// Streak card once today counts.
  ///
  /// In en, this message translates to:
  /// **'Today counts. See you tomorrow!'**
  String get streakSafe;

  /// Streak row and page (and the reminder) when there is no streak to keep.
  ///
  /// In en, this message translates to:
  /// **'Make a capsule today to start a streak'**
  String get streakStartToday;

  /// Streak page: label above the week's days (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get streakThisWeek;

  /// Full-photo viewer button on your own photo: change it.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get viewerChange;

  /// Full-photo viewer: what is shown (a cover photo).
  ///
  /// In en, this message translates to:
  /// **'Cover photo'**
  String get viewerCoverPhoto;

  /// Full-photo viewer: what is shown (the profile picture as a stamp), before its shape and paper.
  ///
  /// In en, this message translates to:
  /// **'Stamp'**
  String get viewerStamp;

  /// Hint at the bottom of the full-photo viewer.
  ///
  /// In en, this message translates to:
  /// **'Swipe down to close'**
  String get viewerSwipeDown;

  /// On a country stamp: capsules left there.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 capsule} other{{count} capsules}}'**
  String worldCapsules(int count);

  /// The world view (B7): a passport of the countries where the user left capsules.
  ///
  /// In en, this message translates to:
  /// **'Passport'**
  String get worldTitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'es', 'pl', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'pl':
      return AppLocalizationsPl();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
