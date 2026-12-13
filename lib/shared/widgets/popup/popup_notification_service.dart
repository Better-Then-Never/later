import 'dart:async';

import 'package:flutter/material.dart';
import 'package:later/core/theme/app_colors.dart';
import 'package:later/shared/widgets/popup/popup_notification.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/assets/app_assets.dart';

/// The toast after an action (Figma PopupToast; owner, 2 Nov): always at the
/// top of the screen under the status bar, 16 dp from the sides. It slides
/// down, stays [defaultDuration] (errors [errorDuration]) and goes with a
/// swipe up or a tap; a new one replaces the one showing, never stacks.
class PopupNotificationService {
  static const defaultDuration = Duration(seconds: 2);
  static const errorDuration = Duration(milliseconds: 3500);

  static OverlayEntry? _overlayEntry;
  static Timer? _timer;
  static GlobalKey<PopupNotificationState>? _currentKey;

  static void show({
    required BuildContext context,
    required String message,
    Color? backgroundColor,
    Color textColor = AppColors.onAccent,
    Color iconColor = AppColors.onAccent,
    String? icon,
    Duration duration = defaultDuration,
    bool enableExitAnimation = true,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    if (!context.mounted) return;

    hide();

    // A navigator's own context (the root one, after a card closed) sits
    // above its overlay: use the navigator's.
    final overlay =
        Overlay.maybeOf(context) ?? Navigator.maybeOf(context)?.overlay;
    if (overlay == null) return;
    _currentKey = GlobalKey<PopupNotificationState>();

    _overlayEntry = OverlayEntry(
      builder: (context) => PopupNotification(
        key: _currentKey,
        message: message,
        backgroundColor: backgroundColor ?? context.palette.toastNeutral,
        textColor: textColor,
        iconColor: iconColor,
        icon: icon,
        enableExitAnimation: enableExitAnimation,
        onDismiss: hide,
        actionLabel: actionLabel,
        onAction: onAction == null
            ? null
            : () {
                onAction();
                dismiss();
              },
      ),
    );

    overlay.insert(_overlayEntry!);

    _timer = Timer(duration, () {
      if (enableExitAnimation) {
        dismiss();
      } else {
        hide();
      }
    });
  }

  static void showSuccess({
    required BuildContext context,
    required String message,
    Duration duration = defaultDuration,
    bool enableExitAnimation = true,
  }) {
    show(
      context: context,
      message: message,
      backgroundColor: AppColors.brandGreen,
      icon: AppIcons.drawnToastDone,
      duration: duration,
      enableExitAnimation: enableExitAnimation,
    );
  }

  /// An error stays longer: there is something to read.
  static void showError({
    required BuildContext context,
    required String message,
    Duration duration = errorDuration,
    bool enableExitAnimation = true,
  }) {
    show(
      context: context,
      message: message,
      backgroundColor: AppColors.errorPopup,
      icon: AppIcons.drawnToastError,
      duration: duration,
      enableExitAnimation: enableExitAnimation,
    );
  }

  static void showInfo({
    required BuildContext context,
    required String message,
    Duration duration = defaultDuration,
    bool enableExitAnimation = true,
  }) {
    show(
      context: context,
      message: message,
      backgroundColor: AppColors.infoBlue,
      icon: AppIcons.drawnToastInfo,
      duration: duration,
      enableExitAnimation: enableExitAnimation,
    );
  }

  /// A neutral toast with a button on its right ("Undo"), up for
  /// [undoDuration].
  static void showUndo({
    required BuildContext context,
    required String message,
    required String actionLabel,
    required VoidCallback onAction,
  }) {
    show(
      context: context,
      message: message,
      duration: undoDuration,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  /// How long a toast with Undo stays: time to change one's mind.
  static const undoDuration = Duration(seconds: 4);

  /// Lets the toast leave the way it came (the time is up, a swipe, a tap).
  static void dismiss() {
    _timer?.cancel();
    _timer = null;
    final state = _currentKey?.currentState;
    if (state != null) {
      state.startExitAnimation();
    } else {
      hide();
    }
  }

  /// Removes the toast at once.
  static void hide() {
    _timer?.cancel();
    _timer = null;
    _overlayEntry?.remove();
    _overlayEntry = null;
    _currentKey = null;
  }
}
