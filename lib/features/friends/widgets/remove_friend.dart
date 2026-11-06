import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/l10n.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/popup/popup_notification_service.dart';
import '../../users/user_directory.dart';
import '../friends_store.dart';

/// Asks for confirmation (Figma page 15, `7215:11426`: "Remove Bob from
/// friends?"), then removes [friendUid]. [leavePage]: their profile under
/// the card closes too (false where the page lists all friends). The
/// navigator is read before the card closes so the pop targets the right
/// route (BUG-089).
Future<void> confirmRemoveFriend(
  BuildContext context,
  String friendUid, {
  bool leavePage = true,
}) {
  final store = context.read<FriendsStore>();
  final navigator = Navigator.of(context);
  final l10n = context.l10n;
  final name =
      context.read<UserDirectory>().profile(friendUid)?.name.trim() ?? '';
  final first = name.isEmpty
      ? l10n.commonUnknownUser
      : name.split(RegExp(r'\s+')).first;
  return ConfirmDialog.show(
    context: context,
    title: l10n.friendsRemoveConfirmTitle(first),
    message: l10n.friendsRemoveConfirmBody(first),
    confirmText: l10n.friendsRemoveAction,
    onConfirm: () async {
      if (store.isBusy(friendUid)) return;
      final failure = await store.removeFriend(friendUid);
      if (failure == null) {
        if (leavePage) await navigator.maybePop('friend_removed');
      } else if (context.mounted) {
        PopupNotificationService.showError(
          context: context,
          message: failure.message,
        );
      }
    },
  );
}
