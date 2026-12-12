import 'package:flutter/widgets.dart';

/// Motion tokens (docs/polish/DESIGN_DECISIONS.md §6). Every value is one the
/// app already used: quick and subtle, ease-out to enter, ease-in to leave.
abstract final class AppMotion {
  /// Press feedback, icon swaps.
  static const quick = Duration(milliseconds: 100);

  /// Fades, cross-fades and page transitions.
  static const fast = Duration(milliseconds: 150);

  /// State changes: navbar selection, toggles, badges.
  static const standard = Duration(milliseconds: 200);

  /// Size changes and bottom sheets.
  static const emphasized = Duration(milliseconds: 250);

  /// Toasts and scrolling to a position.
  static const slow = Duration(milliseconds: 300);

  /// Larger reveals (permission gate pages).
  static const reveal = Duration(milliseconds: 350);

  /// The curtain opening onto the home screen after a sign-in.
  static const entry = Duration(milliseconds: 520);

  /// One sweep of the skeletons' shimmer (Figma "Loading states").
  static const shimmer = Duration(milliseconds: 1200);

  /// One round of the Later dots in a busy button.
  static const loaderBeat = Duration(milliseconds: 900);

  /// Something appearing or arriving.
  static const enter = Curves.easeOut;

  /// Something leaving.
  static const exit = Curves.easeIn;

  /// A state changing in place.
  static const standardCurve = Curves.easeInOut;

  /// Size and layout changes.
  static const emphasizedCurve = Curves.fastOutSlowIn;

  /// Scale of a pressed button or card.
  static const pressedScale = 0.97;

  /// Opening a capsule (Figma page 23): the view tipping down onto the cap;
  /// the cap coming off and the scroll rising and lying across; the scroll
  /// settling when it is let go; the open photo before the sheet shows.
  static const unsealView = Duration(milliseconds: 450);
  static const unsealOpen = Duration(milliseconds: 2600);
  static const unsealSettle = Duration(milliseconds: 240);
  static const unsealDone = Duration(milliseconds: 1900);

  /// How far the cap turns before it comes off, in degrees, and how many
  /// clicks that is.
  static const unsealTurn = 720.0;
  static const unsealClicks = 12;

  /// A fine tick of the cap, in degrees; how closely it follows the finger,
  /// and how fast it screws itself back on when let go.
  static const unsealTick = 7.5;
  static const unsealFollow = Duration(milliseconds: 45);
  static const unsealReturn = Duration(milliseconds: 130);

  /// A new passport stamp dropping onto its page (E1).
  static const stampLand = Duration(milliseconds: 280);

  /// Whether the user asked the system to reduce motion.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// [duration], or zero when motion is reduced.
  static Duration of(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;
}
