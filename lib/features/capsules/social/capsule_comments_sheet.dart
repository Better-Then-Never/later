import '../../../shared/loading/later_loading.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/session/session_controller.dart';
import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/social.dart';
import '../../../shared/motion/app_motion_widgets.dart';
import '../../../shared/widgets/anchored_menu.dart';
import '../../../shared/widgets/app_sheets.dart';
import '../../../shared/widgets/capsule/capsule_author_row.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/popup/popup_notification_service.dart';
import '../../../shared/widgets/user/user_round_avatar.dart';
import '../../history/widgets/history_sections.dart' show Chevron;
import '../../notifications/notification_texts.dart';
import '../../users/user_directory.dart';
import 'capsule_social_controller.dart';
import 'capsule_social_panel.dart';

/// The comments of a capsule (Figma page 25, "Comments with replying"): one
/// level of replies on a thread line, folded under their comment ("See 2
/// replies") until opened; the author's comments marked by a word; a
/// composer under the list. "Reply" keeps the same field: it says who the
/// answer is for, the answered comment stays right above it and the list is
/// dimmed (a tap there, or Back, calls the reply off). Long press a comment
/// for a small menu by it: reply, copy, and delete (author or capsule owner)
/// or report.
class CapsuleCommentsSheet extends StatefulWidget {
  const CapsuleCommentsSheet({super.key, required this.controller});

  final CapsuleSocialController controller;

  /// Opens the profile of whoever wrote a comment (a tap on their picture
  /// or name); the router's, replaced in tests.
  @visibleForTesting
  static Future<void> Function(BuildContext context, String uid) openProfile =
      AppRoutes.toProfile;

  static Future<void> show(
    BuildContext context,
    CapsuleSocialController controller,
  ) => showEdgeSheet<void>(
    context,
    (_) => CapsuleCommentsSheet(controller: controller),
  );

  @override
  State<CapsuleCommentsSheet> createState() => _CapsuleCommentsSheetState();
}

class _CapsuleCommentsSheetState extends State<CapsuleCommentsSheet> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  CapsuleComment? _replyTo;
  bool _sending = false;

  /// The comments whose replies are shown.
  final _open = <String>{};

  /// Where each comment's row is, to bring the answered one above the
  /// field.
  final _rows = <String, BuildContext>{};

  @override
  void initState() {
    super.initState();
    _focus.addListener(_focusMoved);
  }

  /// The keyboard went away with nothing written: the reply is off.
  void _focusMoved() {
    if (!_focus.hasFocus && _replyTo != null && _text.text.trim().isEmpty) {
      setState(() => _replyTo = null);
    }
  }

  void _cancelReply() {
    setState(() => _replyTo = null);
    _focus.unfocus();
  }

  /// The comment whose menu is open: it is tinted meanwhile.
  String? _pressedId;

  CapsuleSocialController get _c => widget.controller;

  @override
  void dispose() {
    _text.dispose();
    _focus
      ..removeListener(_focusMoved)
      ..dispose();
    super.dispose();
  }

  void _showError(String message) =>
      PopupNotificationService.showError(context: context, message: message);

  Future<void> _send() async {
    if (_sending || _text.text.trim().isEmpty) return;
    setState(() => _sending = true);
    // Replies always attach to the top-level comment (one level).
    final reply = _replyTo;
    final failure = await _c.addComment(
      _text.text,
      replyTo: reply == null ? null : (reply.replyTo ?? reply.id),
      // An answer to a reply says whose ("You ▸ Bob").
      replyToAuthorId: reply?.replyTo == null ? null : reply?.authorId,
    );
    if (!mounted) return;
    setState(() => _sending = false);
    if (failure != null) {
      _showError(failure.message);
      return;
    }
    _text.clear();
    setState(() {
      // The answer shows under its comment.
      if (reply != null) _open.add(reply.replyTo ?? reply.id);
      _replyTo = null;
    });
  }

  void _startReply(CapsuleComment comment) {
    setState(() => _replyTo = comment);
    _focus.requestFocus();
    // Once the keyboard is up and the list is shorter, the answered comment
    // sits right above the field.
    final glide = AppMotion.of(context, AppMotion.standard);
    for (final wait in [AppMotion.fast, AppMotion.reveal, AppMotion.entry]) {
      Future<void>.delayed(wait, () {
        final row = _rows[comment.id];
        if (!mounted || _replyTo?.id != comment.id) return;
        if (row == null || !row.mounted) return;
        Scrollable.ensureVisible(
          row,
          alignment: 1,
          duration: glide,
          curve: AppMotion.standardCurve,
        );
      });
    }
  }

  /// The rows of the list: comments, their shown replies, and the lines
  /// that show or hide replies.
  List<Widget Function(BuildContext)> _items(List<CapsuleComment> thread) {
    final l10n = context.l10n;
    final roots = {
      for (final c in thread)
        if (c.replyTo == null) c.id,
    };
    final replies = <String, int>{};
    for (final c in thread) {
      final to = c.replyTo;
      if (to != null && roots.contains(to)) {
        replies[to] = (replies[to] ?? 0) + 1;
      }
    }
    Widget row(CapsuleComment comment) => Builder(
      key: ValueKey(comment.id),
      builder: (row) {
        _rows[comment.id] = row;
        return _CommentRow(
          comment: comment,
          isMine: comment.authorId == _c.uid,
          isAuthor: comment.authorId == _c.capsule.ownerId,
          pressed: comment.id == _pressedId,
          onReply: () => _startReply(comment),
          // Your own picture leads nowhere: you are on your own capsule.
          onProfile: comment.authorId == _c.uid
              ? null
              : () =>
                    CapsuleCommentsSheet.openProfile(context, comment.authorId),
          onLongPress: () => _options(comment, row),
        );
      },
    );
    final items = <Widget Function(BuildContext)>[];
    for (final comment in thread) {
      final to = comment.replyTo;
      if (to == null) {
        items.add((_) => row(comment));
        final count = replies[comment.id] ?? 0;
        if (count == 0) continue;
        // Its replies unfold under it, and fold back.
        final open = _open.contains(comment.id);
        items.add(
          (_) => _Replies(
            key: ValueKey('replies ${comment.id}'),
            open: open,
            label: open
                ? l10n.capsulesHideReplies
                : l10n.capsulesSeeReplies(count),
            onToggle: () => setState(
              () => open ? _open.remove(comment.id) : _open.add(comment.id),
            ),
            rows: [
              for (final reply in thread)
                if (reply.replyTo == comment.id) row(reply),
            ],
          ),
        );
      } else if (!roots.contains(to)) {
        // A reply whose comment is gone stays visible.
        items.add((_) => row(comment));
      }
    }
    return items;
  }

  /// The small menu by a long-pressed comment ([row] is its context; Figma
  /// "Comment menu"): reply, copy, then delete (yours, or any on your
  /// capsule) or report.
  Future<void> _options(CapsuleComment comment, BuildContext row) async {
    final l10n = context.l10n;
    final canDelete = _c.canDelete(comment);
    setState(() => _pressedId = comment.id);
    final choice = await showAnchoredMenu<String>(
      row,
      width: 200,
      offset: const Offset(120, 40),
      items: [
        AnchoredMenuItem(value: 'reply', label: l10n.capsulesReply),
        AnchoredMenuItem(value: 'copy', label: l10n.capsulesCopyText),
        if (canDelete)
          AnchoredMenuItem(
            value: 'delete',
            label: l10n.capsulesCommentDelete,
            danger: true,
          )
        else
          AnchoredMenuItem(
            value: 'report',
            label: l10n.capsulesReport,
            danger: true,
          ),
      ],
    );
    if (!mounted) return;
    setState(() => _pressedId = null);
    switch (choice) {
      case 'reply':
        _startReply(comment);
      case 'copy':
        await Clipboard.setData(ClipboardData(text: comment.text));
        if (mounted) {
          PopupNotificationService.showSuccess(
            context: context,
            message: l10n.capsulesCopied,
          );
        }
      case 'delete':
        await ConfirmDialog.show(
          context: context,
          title: l10n.capsulesCommentDeleteConfirm,
          confirmText: l10n.commonDelete,
          onConfirm: () async {
            final failure = await _c.deleteComment(comment);
            if (failure != null && mounted) _showError(failure.message);
          },
        );
      case 'report':
        await reportFlow(
          context,
          _c,
          target: ReportTarget.comment,
          targetPath: 'capsules/${_c.capsule.id}/comments/${comment.id}',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final palette = context.palette;
    final l10n = context.l10n;
    final directory = context.watch<UserDirectory>();
    final replyName = _replyTo == null
        ? null
        : (directory.profile(_replyTo!.authorId)?.name ?? '');
    final owner = CapsuleAuthorRow.ownerFirstNameOf(context, _c.capsule);
    final title = TextStyle(
      fontFamily: kAppFontFamily,
      fontSize: 18,
      height: 1.2,
      fontWeight: FontWeight.bold,
      color: palette.textPrimary,
    );

    // 650 of 800 dp in the design. The sheet stays put while the keyboard
    // opens: the composer rides on the keyboard and the list gets shorter
    // (the whole sheet jumping up to the top looked broken). Only a keyboard
    // that would leave the list too little room lifts the sheet, never under
    // the status bar.
    final keyboard = media.viewInsets.bottom;
    final ceiling = media.size.height - media.viewPadding.top - 12;
    final height = math.min(
      ceiling,
      math.max(media.size.height * 650 / 800, keyboard + 260),
    );
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Padding(
        // One gap that follows the keyboard down to the system bar and
        // stops there (it dropped under the bar, then jumped back).
        padding: EdgeInsets.only(
          bottom: math.max(keyboard, media.viewPadding.bottom),
        ),
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Column(
                      children: [
                        const SheetHandle.v2(),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                          child: Row(
                            children: [
                              Text(l10n.capsulesComments, style: title),
                              ListenableBuilder(
                                listenable: _c,
                                builder: (context, _) => _c.commentCount == 0
                                    ? const SizedBox.shrink()
                                    : Padding(
                                        padding: const EdgeInsets.only(left: 8),
                                        child: Text(
                                          '${_c.commentCount}',
                                          style: title.copyWith(
                                            color: palette.textMuted,
                                          ),
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: ListenableBuilder(
                            listenable: _c,
                            builder: (context, _) {
                              if (!_c.commentsLoaded) {
                                // Comment rows in their shape (Figma "Loading states").
                                return const CommentsSkeleton();
                              }
                              final thread = _c.thread;
                              if (thread.isEmpty) {
                                return _Empty(
                                  hint: owner == null
                                      ? l10n.capsulesCommentsEmptyHint
                                      : l10n.capsulesCommentsEmptyHintFor(
                                          owner,
                                        ),
                                );
                              }
                              // The first row offers older comments when there are.
                              final more = _c.canLoadMoreComments ? 1 : 0;
                              final items = _items(thread);
                              final list = SheetList(
                                list: ListView.builder(
                                  shrinkWrap: true,
                                  padding: const EdgeInsets.only(bottom: 12),
                                  itemCount: items.length + more,
                                  itemBuilder: (context, index) {
                                    if (index < more) {
                                      return Center(
                                        child: _c.isLoadingMoreComments
                                            ? const Padding(
                                                padding: EdgeInsets.all(12),
                                                child: LaterLoader(
                                                  size: LaterLoaderSize.refresh,
                                                ),
                                              )
                                            : TextButton(
                                                onPressed: _c.loadMoreComments,
                                                child: Text(
                                                  l10n.capsulesCommentsEarlier,
                                                ),
                                              ),
                                      );
                                    }
                                    return items[index - more](context);
                                  },
                                ),
                              );
                              return Align(
                                alignment: Alignment.topCenter,
                                child: list,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  // While replying, all of the sheet above the field is
                  // dimmed, its title too (only the list was; owner,
                  // 13 Dec); a tap there calls the reply off.
                  Positioned.fill(
                    child: IgnorePointer(
                      ignoring: _replyTo == null,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _cancelReply,
                        child: AnimatedOpacity(
                          opacity: _replyTo == null ? 0 : 1,
                          duration: AppMotion.of(context, AppMotion.fast),
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(28),
                            ),
                            child: ColoredBox(
                              color: AppColors.mediaBlack.withValues(
                                alpha: 0.2,
                              ),
                              child: const SizedBox.expand(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              decoration: BoxDecoration(
                color: palette.surface,
                border: Border(top: BorderSide(color: palette.divider)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(child: _field(context, replyName)),
                      const SizedBox(width: 8),
                      // Pale until there is something to send.
                      ListenableBuilder(
                        listenable: _text,
                        builder: (context, _) => SendCircle(
                          tooltip: l10n.messagesSend,
                          enabled: _text.text.trim().isNotEmpty,
                          onTap: _sending ? null : _send,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The white field with the user's picture inside: a hairline round it,
  /// dark while it answers someone ([replyName]), whom it then names.
  Widget _field(BuildContext context, String? replyName) {
    final palette = context.palette;
    final replying = replyName != null;
    return AnimatedContainer(
      duration: AppMotion.of(context, AppMotion.fast),
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.fromLTRB(6, 0, 14, 0),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: replying ? palette.textPrimary : palette.divider,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          UserRoundAvatar(userId: _c.uid, radius: 16),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _text,
              focusNode: _focus,
              minLines: 1,
              maxLines: 4,
              maxLength: CapsuleComment.maxLength,
              textCapitalization: TextCapitalization.sentences,
              style: TextStyle(
                fontFamily: kAppFontFamily,
                fontSize: 16,
                height: 1.25,
                color: palette.textPrimary,
              ),
              decoration: InputDecoration(
                counterText: '',
                isDense: true,
                hintText: replying
                    ? context.l10n.capsulesReplyingTo(replyName)
                    : context.l10n.capsulesCommentHint,
                hintStyle: TextStyle(
                  fontFamily: kAppFontFamily,
                  fontSize: 16,
                  height: 1.25,
                  color: palette.textMuted,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: InputBorder.none,
              ),
              onSubmitted: (_) => _send(),
            ),
          ),
        ],
      ),
    );
  }
}

/// The 44 dp green send button with the white arrow (Figma "Send").
class SendCircle extends StatelessWidget {
  const SendCircle({
    super.key,
    required this.tooltip,
    required this.onTap,
    this.enabled = true,
  });

  final String tooltip;
  final VoidCallback? onTap;

  /// False: pale, nothing to send yet.
  final bool enabled;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: tooltip,
    child: AppPressable(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppMotion.of(context, AppMotion.fast),
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.brandGreen.withValues(alpha: enabled ? 1 : 0.35),
            shape: BoxShape.circle,
          ),
          // The camera's white back arrow, turned to point ahead.
          child: RotatedBox(
            quarterTurns: 2,
            child: Image.asset(AppIcons.cameraBack, width: 22),
          ),
        ),
      ),
    ),
  );
}

/// No comments yet: the "write" drawing, the words, who will read them.
class _Empty extends StatelessWidget {
  const _Empty({required this.hint});

  final String hint;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;
    return Align(
      alignment: const Alignment(0, -0.2),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(AppIcons.profileWriteNewMessage, width: 64),
            const SizedBox(height: 6),
            Text(
              l10n.capsulesCommentsEmpty,
              textAlign: TextAlign.center,
              style: AppTextStyles.sectionTitle.copyWith(
                color: palette.textPrimary,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              hint,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: kAppFontFamily,
                fontSize: 13,
                height: 1.25,
                color: palette.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The replies of a comment, folded away until asked for: they unfold
/// under it and fold back (they used to appear and vanish at once; owner,
/// 13 Dec), with the line that shows or hides them under them.
class _Replies extends StatefulWidget {
  const _Replies({
    super.key,
    required this.open,
    required this.label,
    required this.onToggle,
    required this.rows,
  });

  final bool open;
  final String label;
  final VoidCallback onToggle;
  final List<Widget> rows;

  @override
  State<_Replies> createState() => _RepliesState();
}

class _RepliesState extends State<_Replies>
    with SingleTickerProviderStateMixin {
  late final _unfold = AnimationController(
    vsync: this,
    value: widget.open ? 1 : 0,
  )..addStatusListener((_) => setState(() {}));

  @override
  void didUpdateWidget(_Replies old) {
    super.didUpdateWidget(old);
    if (widget.open == old.open) return;
    _unfold.duration = AppMotion.of(context, AppMotion.standard);
    widget.open ? _unfold.forward() : _unfold.reverse();
  }

  @override
  void dispose() {
    _unfold.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curve = CurvedAnimation(
      parent: _unfold,
      curve: AppMotion.standardCurve,
      reverseCurve: AppMotion.standardCurve.flipped,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Folded away, the replies are not there at all.
        if (!_unfold.isDismissed)
          ClipRect(
            child: SizeTransition(
              sizeFactor: curve,
              axisAlignment: -1,
              child: FadeTransition(
                opacity: curve,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: widget.rows,
                ),
              ),
            ),
          ),
        _RepliesLine(
          label: widget.label,
          open: widget.open,
          onTap: widget.onToggle,
        ),
      ],
    );
  }
}

/// "See 2 replies" under a comment, "Hide" under its shown replies: a
/// short line and grey words, under the words of the comment.
class _RepliesLine extends StatelessWidget {
  const _RepliesLine({
    required this.label,
    required this.open,
    required this.onTap,
  });

  final String label;

  /// The replies are shown (the line hides them).
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(58, 4, 16, 10),
          child: Row(
            children: [
              Container(width: 24, height: 1, color: palette.textTertiary),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontFamily: kAppFontFamily,
                  fontSize: 12,
                  height: 1.25,
                  fontWeight: FontWeight.bold,
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(width: 4),
              AnimatedRotation(
                turns: open ? 0.5 : 0,
                duration: AppMotion.of(context, AppMotion.standard),
                curve: AppMotion.standardCurve,
                child: Chevron(color: palette.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CommentRow extends StatelessWidget {
  const _CommentRow({
    required this.comment,
    required this.isMine,
    required this.isAuthor,
    required this.pressed,
    required this.onReply,
    required this.onProfile,
    required this.onLongPress,
  });

  final CapsuleComment comment;
  final bool isMine;

  /// Written by whoever left the capsule: "· Author" by the name.
  final bool isAuthor;

  /// Its menu is open: tinted grey.
  final bool pressed;

  /// An answer to a reply joins the same thread (one level only).
  final VoidCallback? onReply;

  /// A tap on the writer's picture or name: their profile.
  final VoidCallback? onProfile;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;
    final name = isMine
        ? l10n.capsulesYou
        : context.select<UserDirectory, String>(
            (d) => d.profile(comment.authorId)?.name ?? '',
          );
    final to = comment.replyToAuthorId;
    final toName = to == null
        ? null
        : to == context.read<SessionController>().uid
        ? l10n.capsulesYou
        : context.select<UserDirectory, String>(
            (d) => d.profile(to)?.name ?? '',
          );
    final at = comment.createdAt;
    final reply = comment.replyTo != null;
    TextStyle small(Color color, {bool bold = false, double size = 13}) =>
        TextStyle(
          fontFamily: kAppFontFamily,
          fontSize: size,
          height: 1.25,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          color: color,
        );
    final row = Padding(
      padding: EdgeInsets.fromLTRB(reply ? 58 : 16, 8, 16, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onProfile,
            child: UserRoundAvatar(
              userId: comment.authorId,
              radius: reply ? 13 : 16,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onProfile,
                      child: Text(
                        name,
                        style: small(palette.textPrimary, bold: true),
                      ),
                    ),
                    // An answer to a reply: whose.
                    if (toName != null && toName.isNotEmpty) ...[
                      RotatedBox(
                        quarterTurns: 3,
                        child: Chevron(color: palette.textTertiary),
                      ),
                      Text(
                        toName,
                        style: small(palette.textSecondary, bold: true),
                      ),
                    ],
                    // The author: a word in green, no pill.
                    if (isAuthor)
                      Text(
                        '· ${l10n.capsulesAuthorChip}',
                        style: small(palette.accentText, bold: true, size: 12),
                      ),
                    if (at != null)
                      Text(
                        NotificationTexts.time(at, DateTime.now(), l10n: l10n),
                        style: small(palette.textMuted, size: 12),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  comment.text,
                  style: TextStyle(
                    fontFamily: kAppFontFamily,
                    fontSize: 14,
                    height: 1.3,
                    color: palette.textPrimary,
                  ),
                ),
                if (onReply != null)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onReply,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        l10n.capsulesReply,
                        style: small(palette.textPrimary, bold: true),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    return Material(
      color: pressed ? palette.pill : Colors.transparent,
      child: InkWell(
        onLongPress: onLongPress,
        // A reply hangs on a thread line under its comment's picture.
        child: reply
            ? Stack(
                children: [
                  Positioned(
                    left: 31,
                    top: 0,
                    bottom: 8,
                    child: Container(
                      width: 2,
                      decoration: BoxDecoration(
                        color: palette.divider,
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ),
                  row,
                ],
              )
            : row,
      ),
    );
  }
}
