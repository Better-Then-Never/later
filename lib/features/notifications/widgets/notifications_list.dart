import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/app_notification.dart';
import '../../../data/models/social.dart';
import '../../../data/repositories/repositories.dart';
import '../../../data/services/push_messaging_service.dart';
import '../../../shared/motion/app_motion_widgets.dart';
import '../../../shared/widgets/v2/card_v2.dart';
import '../../../shared/widgets/v2/empty_state_v2.dart';
import '../../settings/settings_store.dart';
import '../notification_groups.dart';
import '../notification_router.dart';
import '../notifications_selection_controller.dart';
import '../notifications_store.dart';
import 'friend_requests_card.dart';
import '../../../shared/loading/later_loading.dart';
import 'notification_item.dart';
import 'notification_leading.dart';
import 'notification_timestamp.dart';

export '../notification_groups.dart' show NotificationFilter;

/// One row of a card: a notification or a word from the team.
sealed class _Entry {
  const _Entry();
}

class _Note extends _Entry {
  const _Note(this.notification);
  final AppNotification notification;
}

class _News extends _Entry {
  const _News(this.announcement);
  final Announcement announcement;
}

/// The notifications of [filter] (Profile v4): the waiting friend requests
/// in one card on top (All and Friends), then Today and Earlier, each a
/// card of rows, newest first. On "All" the Later team's announcements join
/// them (unless the user turned News off). A swipe right marks one read,
/// left deletes it; a long press starts selecting.
class NotificationsList extends StatefulWidget {
  const NotificationsList({
    super.key,
    required this.filter,
    required this.selection,
    this.onOpenRequests,
    this.bottomInset = 0,
    this.news,
    this.stagger = true,
  });

  final NotificationFilter filter;
  final NotificationsSelectionController selection;

  /// Instead of opening the friend requests page (tests).
  final VoidCallback? onOpenRequests;

  /// Room under the last row (the selection bar floats there).
  final double bottomInset;

  /// The team's announcements, kept by the page so that switching tabs
  /// neither listens again nor builds the list twice; listened to here
  /// when null.
  final ValueListenable<List<Announcement>>? news;

  /// Rows come in one after another (the first time the page shows).
  final bool stagger;

  @override
  State<NotificationsList> createState() => _NotificationsListState();
}

class _NotificationsListState extends State<NotificationsList> {
  NotificationFilter get filter => widget.filter;
  NotificationsSelectionController get selection => widget.selection;

  late final Stream<List<Announcement>> _news = context
      .read<SocialRepository>()
      .watchAnnouncements(limit: 10);

  static final _noNews = ValueNotifier<List<Announcement>>(const []);

  /// [notes] and [news] in their day's group, newest first.
  static Map<NotificationDay, List<_Entry>> _groups(
    List<AppNotification> notes,
    List<Announcement> news,
    DateTime now,
  ) {
    final timed = <(DateTime?, _Entry)>[
      for (final n in notes) (n.timestamp, _Note(n)),
      for (final a in news) (a.createdAt, _News(a)),
    ]..sort((a, b) => (b.$1 ?? now).compareTo(a.$1 ?? now));
    final out = <NotificationDay, List<_Entry>>{};
    for (final (time, entry) in timed) {
      (out[NotificationDay.of(time, now)] ??= []).add(entry);
    }
    return out;
  }

  bool get _showsRequests =>
      filter == NotificationFilter.all || filter == NotificationFilter.friends;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<NotificationsStore>();
    final showNews =
        filter == NotificationFilter.all &&
        context.select<SettingsStore, bool>((s) => s.notifications.news);
    if (widget.news case final news?) {
      return ValueListenableBuilder<List<Announcement>>(
        valueListenable: showNews ? news : _noNews,
        builder: (context, items, _) => _list(context, store, items),
      );
    }
    return StreamBuilder<List<Announcement>>(
      stream: _news,
      builder: (context, snapshot) => _list(
        context,
        store,
        showNews ? snapshot.data ?? const [] : const [],
      ),
    );
  }

  Widget _list(
    BuildContext context,
    NotificationsStore store,
    List<Announcement> news,
  ) {
    final items = store.notifications.where(filter.accepts).toList();
    final requests = _showsRequests
        ? FriendRequestsCard(onTap: widget.onOpenRequests)
        : null;
    final padding = EdgeInsets.fromLTRB(16, 8, 16, 24 + widget.bottomInset);

    // The list is live; pulling listens again from scratch (a fresh read,
    // and the way out of a failed stream).
    // The Later loader in a white disc (Figma "Loading states", rule 5).
    Widget refreshable(Widget child) => LaterRefresh(
      onRefresh: () => context.read<NotificationsStore>().refresh(),
      child: child,
    );

    if (items.isEmpty && news.isEmpty) {
      // Pullable too: an empty list is when a fresh look helps most.
      // Placeholder rows until the first answer: never "empty" early.
      return refreshable(
        ListView(
          clipBehavior: Clip.none,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: padding,
          children: [
            ?requests,
            const SizedBox(height: 16),
            if (store.isLoaded)
              _EmptyState(filter: filter)
            else
              const SkeletonCardV2(rows: 5),
          ],
        ),
      );
    }

    final groups = _groups(items, news, DateTime.now());
    return ListenableBuilder(
      listenable: selection,
      builder: (context, _) => refreshable(
        AppStaggerScope(
          enabled: widget.stagger,
          child: ListView(
            clipBehavior: Clip.none,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: padding,
            children: [
              if (requests != null) AppStaggerItem(index: 0, child: requests),
              for (final day in NotificationDay.values)
                if (groups[day] case final entries?)
                  AppStaggerItem(
                    key: ValueKey('group-${day.name}'),
                    index: day.index + 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: GroupLabelV2(day.label(context.l10n)),
                        ),
                        CardV2Rows(
                          indent: NotificationItem.hairlineIndent,
                          children: [
                            for (var i = 0; i < entries.length; i++)
                              _row(context, entries[i], i),
                          ],
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, _Entry entry, int index) => switch (entry) {
    _News(:final announcement) => _NewsItem(
      key: ValueKey('news-${announcement.id}'),
      announcement: announcement,
    ),
    // No swipe of its own: a sideways swipe changes the tab, anywhere on
    // the page (owner, 11 Dec). Reading and deleting are behind a hold.
    _Note(notification: final n) => NotificationItem(
      key: ValueKey(n.id),
      notification: n,
      index: index,
      isSelected: selection.isSelected(n.id),
      selectionMode: selection.isSelectionMode,
      onTap: () {
        if (selection.isSelectionMode) {
          selection.toggleSelection(n.id);
        } else {
          _open(context, n);
        }
      },
      onLongPress: () => selection.toggleSelection(n.id),
    ),
  };

  void _open(BuildContext context, AppNotification n) {
    context.read<NotificationsStore>().markRead([n.id]);
    context.read<NotificationRouter>().handle(
      NotificationTap.fromNotification(n),
    );
  }
}

/// A word from the Later team, in the app's language (English otherwise).
class _NewsItem extends StatelessWidget {
  const _NewsItem({super.key, required this.announcement});

  final Announcement announcement;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;
    final lang = l10n.localeName;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 28, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipOval(
            child: Image.asset(
              AppImages.laterLogo,
              width: NotificationLeading.size,
              height: NotificationLeading.size,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.notificationsFromLater,
                  style: AppTextStyles.body.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: palette.accentText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  announcement.titleIn(lang),
                  style: AppTextStyles.body.copyWith(
                    fontSize: 15,
                    height: 1.3,
                    fontWeight: FontWeight.bold,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  announcement.bodyIn(lang),
                  style: AppTextStyles.body.copyWith(
                    fontSize: 15,
                    height: 1.3,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                NotificationTimestamp(
                  timestamp: announcement.createdAt ?? DateTime.now(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Nothing here yet: what will appear under this filter, on a card.
class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.filter});

  final NotificationFilter filter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (title, subtitle, icon) = switch (filter) {
      NotificationFilter.all => (
        l10n.notificationsEmptyTitle,
        l10n.notificationsEmptyAll,
        AppIcons.notificationsBlack,
      ),
      NotificationFilter.friends => (
        l10n.notificationsFilterFriends,
        l10n.notificationsEmptyFriends,
        AppIcons.profileMyFriends,
      ),
      NotificationFilter.capsules => (
        l10n.notificationsFilterCapsules,
        l10n.notificationsEmptyCapsules,
        AppIcons.profileMyCapsules,
      ),
      NotificationFilter.places => (
        l10n.notificationsFilterPlaces,
        l10n.notificationsEmptyPlaces,
        AppIcons.capsuleLocation,
      ),
    };
    return EmptyStateV2(iconPath: icon, title: title, hint: subtitle);
  }
}
