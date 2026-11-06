import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/popup/popup_notification_service.dart';
import '../../users/user_directory.dart';
import '../friends_store.dart';

/// Asks for confirmation (Figma page 15, `7236:21197`: "Block Bob Stone?"
/// and what that means), then blocks [uid]: they can no longer send this
/// user messages. Used by the friend menu, the stranger's menu and the
/// chat menu.
Future<void> confirmBlockUser(BuildContext context, String uid) {
  // Read now: the menu that opened this is usually closing already.
  final store = context.read<FriendsStore>();
  final l10n = context.l10n;
  final name = context.read<UserDirectory>().profile(uid)?.name.trim() ?? '';
  final first = name.isEmpty
      ? l10n.commonUnknownUser
      : name.split(RegExp(r'\s+')).first;
  return ConfirmDialog.show(
    context: context,
    title: l10n.friendsBlockConfirmTitle(name.isEmpty ? first : name),
    message: l10n.friendsBlockConfirmBody(first),
    confirmText: l10n.friendsBlock,
    onConfirm: () async {
      if (store.isBusy(uid)) return;
      _report((await store.block(uid))?.message);
    },
  );
}

Future<void> unblockUser(BuildContext context, String uid) async {
  final store = context.read<FriendsStore>();
  if (store.isBusy(uid)) return;
  _report((await store.unblock(uid))?.message);
}

void _report(String? error) {
  final context = AppRoutes.navigatorKey.currentContext;
  if (error == null || context == null) return;
  PopupNotificationService.showError(context: context, message: error);
}
