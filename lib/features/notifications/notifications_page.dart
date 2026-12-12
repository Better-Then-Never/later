import 'dart:async';

import 'package:flutter/material.dart';
import 'package:later/core/l10n/l10n.dart';
import 'package:later/core/theme/app_palette.dart';
import 'package:later/features/notifications/notifications_selection_controller.dart';
import 'package:later/shared/widgets/popup/popup_notification_service.dart';
import 'package:later/core/errors/app_failure.dart';
import 'package:later/features/notifications/notifications_store.dart';
import 'package:later/data/models/social.dart';
import 'package:later/data/repositories/repositories.dart';
import 'package:later/shared/widgets/confirm_dialog.dart';
import 'package:later/shared/widgets/page_header.dart';
import 'package:later/shared/widgets/app_segmented_tabs.dart';
import 'package:later/features/notifications/widgets/notification_selection_action_bar.dart';
import 'package:later/features/notifications/widgets/notifications_list.dart';
import 'package:provider/provider.dart';
import 'package:later/core/theme/app_colors.dart';
import 'package:later/core/theme/app_motion.dart';
import 'package:later/shared/motion/app_motion_widgets.dart';
import 'package:later/shared/motion/app_tab_pager.dart';

/// The notifications (Profile v4, reached from the bell): the v2 header with
/// the filter tabs inside its card (All / Friends / Capsules / Places, the
/// one switch of the app, P-05), then the list. A long press selects rows to
/// mark read or delete together.
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  late NotificationsSelectionController _controller;
  NotificationFilter _filter = NotificationFilter.all;

  /// Rows stagger in only when the page opens, not on every tab.
  bool _switched = false;

  /// The team's announcements, listened to once for every tab.
  final _news = ValueNotifier<List<Announcement>>(const []);
  StreamSubscription<List<Announcement>>? _newsSub;

  /// Where the tabs' pages are, in tabs: their pill follows.
  final _position = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    _controller = NotificationsSelectionController();
    _newsSub = context
        .read<SocialRepository>()
        .watchAnnouncements(limit: 10)
        .listen((news) => _news.value = news, onError: (Object _) {});
  }

  @override
  void dispose() {
    unawaited(_newsSub?.cancel());
    _news.dispose();
    _position.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, child) => PopScope(
        canPop: !_controller.isSelectionMode,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _controller.clearSelection();
        },
        child: child!,
      ),
      child: Scaffold(
        backgroundColor: context.palette.background,
        body: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) {
            final selecting = _controller.isSelectionMode;
            final bottom = MediaQuery.viewPaddingOf(context).bottom;
            return Stack(
              children: [
                Column(
                  children: [
                    // Selecting: the count instead of the title, Cancel on
                    // the right (owner, 3 Dec).
                    PageHeaderV2(
                      title: selecting
                          ? l10n.notificationsSelectedCount(
                              _controller.selectedCount,
                            )
                          : l10n.notificationsTitle,
                      backLabel: l10n.commonBack,
                      onBack: () => Navigator.maybePop(context),
                      trailing: AppSwap(
                        alignment: Alignment.centerRight,
                        child: selecting
                            ? PageHeaderTextButton(
                                key: const ValueKey('cancel'),
                                label: l10n.commonCancel,
                                onTap: _controller.clearSelection,
                              )
                            : const SizedBox.shrink(key: ValueKey('none')),
                      ),
                      bottom: AppSegmentedTabs(
                        position: _position,
                        labels: [
                          for (final filter in NotificationFilter.values)
                            filter.label(l10n),
                        ],
                        selected: _filter.index,
                        onChanged: (i) => setState(() {
                          _filter = NotificationFilter.values[i];
                          _switched = true;
                        }),
                      ),
                    ),
                    ExpandedUnderHeader(
                      // The tabs side by side: the next one comes with
                      // the finger (owner, 11 Dec).
                      child: AppTabPager(
                        position: _position,
                        index: _filter.index,
                        count: NotificationFilter.values.length,
                        onChanged: (i) => setState(() {
                          _filter = NotificationFilter.values[i];
                          _switched = true;
                        }),
                        builder: (context, i) => NotificationsList(
                          key: ValueKey(NotificationFilter.values[i]),
                          filter: NotificationFilter.values[i],
                          selection: _controller,
                          bottomInset: selecting ? 80 : 0,
                          news: _news,
                          stagger: !_switched && i == _filter.index,
                        ),
                      ),
                    ),
                  ],
                ),
                // Mark as read / Delete float at the bottom while selecting.
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 16 + bottom,
                  child: IgnorePointer(
                    ignoring: !selecting,
                    child: AnimatedSlide(
                      offset: selecting ? Offset.zero : const Offset(0, 2.5),
                      duration: AppMotion.of(context, AppMotion.emphasized),
                      curve: AppMotion.emphasizedCurve,
                      child: AnimatedOpacity(
                        opacity: selecting ? 1 : 0,
                        duration: AppMotion.of(context, AppMotion.emphasized),
                        child: NotificationSelectionActionBar(
                          onMarkAsRead: _handleMarkAsRead,
                          onDelete: _handleDelete,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _handleMarkAsRead() async {
    final ids = _controller.selectedIds.toList();
    final count = ids.length;
    try {
      await context.read<NotificationsStore>().markRead(ids);
    } catch (e) {
      if (!mounted) return;
      PopupNotificationService.showError(
        context: context,
        message: AppFailure.from(e).message,
      );
      return;
    }
    if (!mounted) return;
    PopupNotificationService.showInfo(
      context: context,
      message: context.l10n.notificationsMarkedRead(count),
    );
    _controller.clearSelection();
  }

  void _handleDelete() {
    final l10n = context.l10n;
    ConfirmDialog.show(
      context: context,
      title: l10n.notificationsDeleteConfirm(_controller.selectedCount),
      confirmText: l10n.commonDelete,
      cancelText: l10n.commonCancel,
      confirmButtonColor: AppColors.materialRed,
      onConfirm: _performDelete,
    );
  }

  Future<void> _performDelete() async {
    final ids = _controller.selectedIds.toList();
    try {
      await context.read<NotificationsStore>().delete(ids);
    } catch (e) {
      if (!mounted) return;
      PopupNotificationService.showError(
        context: context,
        message: AppFailure.from(e).message,
      );
      return;
    }
    if (!mounted) return;
    PopupNotificationService.showInfo(
      context: context,
      message: context.l10n.notificationsDeleted(ids.length),
    );
    _controller.clearSelection();
  }
}
