import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/router/app_page_route.dart';
import '../../app/router/app_routes.dart';
import '../../app/session/session_controller.dart';
import '../../app/shell/navbar_widget.dart';
import '../../core/assets/app_assets.dart';
import '../../core/config/feature_flags.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/capsule.dart';
import '../../data/models/geo_position.dart';
import '../../shared/widgets/app_segmented_tabs.dart';
import '../../shared/widgets/app_sheets.dart';
import '../../shared/widgets/confirm_dialog.dart';
import '../../shared/widgets/default_search_bar.dart';
import '../../shared/widgets/page_header.dart';
import '../../shared/widgets/pill_v2.dart';
import '../../shared/widgets/popup/popup_notification_service.dart';
import '../../shared/widgets/v2/card_v2.dart';
import '../../shared/widgets/v2/empty_state_v2.dart';
import '../capsules/opening/capsule_locks.dart';
import '../capsules/opening/capsule_openings.dart';
import '../map/current_location.dart';
import 'capsule_labels.dart';
import 'favorites_store.dart';
import 'history_actions.dart';
import 'history_controller.dart';
import 'history_index.dart';
import 'on_this_day.dart';
import 'own_capsules_store.dart';
import 'pages/history_list_page.dart';
import 'widgets/capsule_rows_sliver.dart';
import 'widgets/history_capsule_row.dart';
import 'widgets/history_sections.dart';
import 'widgets/history_skeleton.dart';
import 'widgets/menu_item_node.dart';
import 'widgets/nested_menu.dart';
import 'widgets/today_strip.dart';

/// "My capsules" (Figma page 22): the signed-in user's capsules from
/// [OwnCapsulesStore]. What there is to do today, the waiting ones, the two
/// newest months as short lists with their towns on a thread, then the
/// year's other months as a grid, the whole year and the other years. A
/// search, a chip, a filter or a sort turns it into one flat list.
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  /// A search to show (a town's capsules, from the Passport): the page puts
  /// it in its search field when it shows.
  static final searchRequest = ValueNotifier<String?>(null);

  /// How many rows a block shows before "See all" and "Show all".
  static const waitingShown = 3;
  static const monthShown = 5;

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  final _controller = HistoryController();
  bool _searchOpen = false;
  bool _monthsOpen = false;

  /// The time the rows count from; it moves twice a minute while shown.
  DateTime _now = DateTime.now();
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(
      () => _controller.updateSearchQuery(_searchController.text),
    );
    HistoryPage.searchRequest.addListener(_onSearchRequest);
    _onSearchRequest();
    _clock = Timer.periodic(const Duration(seconds: 30), (_) {
      // Hidden tabs keep their time until they show again.
      if (mounted && TickerMode.of(context)) {
        setState(() => _now = DateTime.now());
      }
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    HistoryPage.searchRequest.removeListener(_onSearchRequest);
    _searchController.dispose();
    _searchFocusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onSearchRequest() {
    final query = HistoryPage.searchRequest.value;
    if (query == null) return;
    HistoryPage.searchRequest.value = null;
    _searchController.text = query;
    if (mounted) setState(() => _searchOpen = true);
  }

  void _openSearch() {
    setState(() => _searchOpen = true);
    _searchFocusNode.requestFocus();
  }

  void _closeSearch() {
    _searchController.clear();
    _searchFocusNode.unfocus();
    setState(() => _searchOpen = false);
  }

  void _confirmDelete() {
    final count = _controller.selectedCount;
    final ids = _controller.selectedIds;
    final store = context.read<OwnCapsulesStore>();
    ConfirmDialog.show(
      context: context,
      title: context.l10n.historyDeleteConfirm(count),
      onConfirm: () async {
        final failure = await store.delete(ids);
        if (!mounted) return;
        if (failure != null) {
          PopupNotificationService.showError(
            context: context,
            message: failure.message,
          );
          return;
        }
        PopupNotificationService.showInfo(
          context: context,
          message: context.l10n.historyDeleted(count),
        );
        _controller.clearSelection();
      },
    );
  }

  void _onTap(Capsule capsule) {
    if (_controller.isSelectionMode) {
      _controller.toggleSelection(capsule.id);
    } else {
      HistoryActions(context).showOnMap(capsule);
    }
  }

  /// A wrapped capsule was held open on its Today card: it is unwrapped,
  /// and opens.
  void _unwrap(Capsule capsule) {
    final uid = context.read<SessionController>().uid;
    if (uid != null) {
      unawaited(context.read<CapsuleOpenings>().markOpened(uid, capsule.id));
    }
    unawaited(HistoryActions(context).open(capsule));
  }

  Future<void> _push(Widget page) =>
      Navigator.of(context).push(appRoute<void>(page));

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) {
      final store = context.watch<OwnCapsulesStore>();
      // Listens: a capsule opened at its place, or one whose day came.
      final locks = CapsuleLocks.maybeOf(context);
      final now = _now;
      bool mayOpen(Capsule c) =>
          locks?.mayOpen(c, now) ?? (c.isOpen(now) && !c.opensHere);
      final index = store.isLoaded
          ? HistoryIndex.of(store.capsules, now: now, mayOpen: mayOpen)
          : null;
      return PopScope(
        canPop: !_controller.isSelectionMode && !_searchOpen,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          if (_controller.isSelectionMode) {
            _controller.clearSelection();
          } else {
            _closeSearch();
          }
        },
        child: Column(
          children: [
            _header(context, index),
            Expanded(
              child: index == null
                  // The page in its own shape, in grey.
                  ? const HistorySkeleton()
                  : _body(context, store, index, mayOpen),
            ),
          ],
        ),
      );
    },
  );

  Widget _header(BuildContext context, HistoryIndex? index) {
    final l10n = context.l10n;
    final palette = context.palette;
    final selecting = _controller.isSelectionMode;
    final duration = AppMotion.of(context, AppMotion.standard);
    return PageHeaderV2(
      title: selecting
          ? l10n.historySelectedCount(_controller.selectedCount)
          : l10n.historyTitle,
      onBack: null,
      backLabel: l10n.commonBack,
      sideInset: PageHeaderV2.edgeInset + 88,
      leading: selecting
          ? PageHeaderTextButton(
              label: l10n.commonCancel,
              onTap: _controller.clearSelection,
            )
          : null,
      trailing: AnimatedSwitcher(
        duration: duration,
        child: selecting
            ? _HeaderWord(
                key: const ValueKey('delete'),
                label: l10n.historyDeleteSelected(_controller.selectedCount),
                color: AppColors.danger,
                onTap: _confirmDelete,
              )
            : _searchOpen
            ? PageHeaderTextButton(
                key: const ValueKey('cancel'),
                label: l10n.commonCancel,
                onTap: _closeSearch,
              )
            : Row(
                key: const ValueKey('icons'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  _HeaderIcon(
                    assetPath: AppIcons.friendsLookFor,
                    label: l10n.historySearchHint,
                    onTap: _openSearch,
                  ),
                  _HeaderIcon(
                    assetPath: AppIcons.historyFilter,
                    label: l10n.historyFilterButton,
                    onTap: () => _openFilterMenu(context),
                    // A filter or a sort is on.
                    dot:
                        _controller.filterCount > 0 ||
                            _controller.sort != HistorySort.none
                        ? palette.accentText
                        : null,
                  ),
                ],
              ),
      ),
      // The search drops in where the chips were; one height for both, so
      // opening it moves nothing.
      bottom: SizedBox(
        height: 44,
        child: AnimatedSwitcher(
          duration: AppMotion.of(context, AppMotion.emphasized),
          switchInCurve: AppMotion.emphasizedCurve,
          switchOutCurve: AppMotion.emphasizedCurve,
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.topCenter,
            children: [...previous, ?current],
          ),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, -0.25),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: _searchOpen
              ? DefaultSearchBar(
                  key: const ValueKey('search'),
                  bottomGap: 0,
                  controller: _searchController,
                  searchFocusNode: _searchFocusNode,
                  hintText: l10n.historySearchHint,
                )
              : AppSegmentedTabs(
                  key: const ValueKey('chips'),
                  labels: [
                    l10n.historyChipAll,
                    l10n.historyChipWaiting(index?.waiting.length ?? 0),
                    l10n.historyChipOpened,
                    l10n.historyChipFavourites,
                  ],
                  selected: _controller.chip.index,
                  onChanged: (i) => _controller.setChip(HistoryChip.values[i]),
                ),
        ),
      ),
    );
  }

  EdgeInsets _listPadding(BuildContext context) => EdgeInsets.fromLTRB(
    16,
    4,
    16,
    // Clear of the floating navbar.
    NavbarWidget.coveredHeight(context) + 16,
  );

  Widget _state(BuildContext context, Widget card) => ListView(
    padding: _listPadding(context).copyWith(top: 16),
    children: [card],
  );

  Widget _body(
    BuildContext context,
    OwnCapsulesStore store,
    HistoryIndex index,
    bool Function(Capsule) mayOpen,
  ) {
    final l10n = context.l10n;
    final favorites = context.watch<FavoritesStore>();
    final all = store.capsules;
    final error = store.error;
    if (error != null && all.isEmpty) {
      return _state(
        context,
        EmptyStateV2(
          iconPath: AppIcons.navbarHistory,
          title: l10n.historyLoadError,
          hint: error.message,
          action: PillV2(
            label: l10n.commonRetry,
            kind: PillV2Kind.outline,
            onTap: store.retry,
          ),
        ),
      );
    }
    // Capsules deleted elsewhere cannot stay selected.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.retainSelection(all.map((c) => c.id));
    });
    if (index.isEmpty) {
      // Nothing yet: say what a capsule is and offer to make one.
      return _state(
        context,
        EmptyStateV2(
          iconPath: AppIcons.navbarAdd,
          title: l10n.historyEmpty,
          hint: l10n.historyEmptySubtitle,
          action: PillV2(
            label: l10n.historyCreateFirst,
            kind: PillV2Kind.soft,
            onTap: () => AppRoutes.toCamera(context),
          ),
        ),
      );
    }
    return _controller.isFlat
        ? _flat(context, store, index, favorites, mayOpen)
        : _sections(context, store, index, favorites, mayOpen);
  }

  HistoryCapsuleRow _row(
    Capsule capsule,
    OwnCapsulesStore store,
    FavoritesStore favorites,
  ) => HistoryCapsuleRow(
    key: ValueKey(capsule.id),
    capsule: capsule,
    now: _now,
    isSelected: _controller.isSelected(capsule.id),
    isFavorite: favorites.isFavorite(capsule.id),
    onFavoriteTap: () => HistoryActions(context).toggleFavorite(capsule),
    onTap: () => _onTap(capsule),
    onLongPress: () => _controller.toggleSelection(capsule.id),
    waitingForWifi: store.waitingForWifi,
  );

  /// What a search, a chip, a filter or a sort found: one list.
  Widget _flat(
    BuildContext context,
    OwnCapsulesStore store,
    HistoryIndex index,
    FavoritesStore favorites,
    bool Function(Capsule) mayOpen,
  ) {
    final l10n = context.l10n;
    final here = context.select<CurrentLocation, GeoPosition?>(
      (l) => l.position,
    );
    var shown = _controller.apply(
      store.capsules,
      favorites: favorites.favorites,
      from: here,
      mayOpen: mayOpen,
      now: _now,
    );
    if (_controller.chip == HistoryChip.waiting &&
        _controller.sort == HistorySort.none) {
      // The soonest first, as the Waiting block has them.
      final found = {for (final c in shown) c.id};
      shown = [
        for (final c in index.waiting)
          if (found.contains(c.id)) c,
      ];
    }
    if (shown.isEmpty) {
      // Nothing left after a search or a filter: one tap gets them back.
      return _state(
        context,
        EmptyStateV2(
          iconPath: AppIcons.profileFriendSearch,
          title: l10n.historyNoMatches,
          hint: l10n.historyNoMatchesSubtitle,
          action: PillV2(
            label: l10n.historyReset,
            kind: PillV2Kind.soft,
            onTap: () {
              _closeSearch();
              _controller
                ..setChip(HistoryChip.all)
                ..resetAll();
            },
          ),
        ),
      );
    }
    final padding = _listPadding(context);
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(padding.left, 4, padding.right, 0),
          sliver: SliverToBoxAdapter(
            child: HistoryLabel(l10n.historyMatches(shown.length)),
          ),
        ),
        SliverPadding(
          padding: padding.copyWith(top: 0),
          sliver: CapsuleRowsSliver(
            count: shown.length,
            rowBuilder: (context, i) => _row(shown[i], store, favorites),
          ),
        ),
      ],
    );
  }

  /// The page as it opens: today, waiting, the newest months, the rest.
  Widget _sections(
    BuildContext context,
    OwnCapsulesStore store,
    HistoryIndex index,
    FavoritesStore favorites,
    bool Function(Capsule) mayOpen,
  ) {
    final l10n = context.l10n;
    final locale = l10n.localeName;
    final palette = context.palette;
    final now = _now;
    final locks = CapsuleLocks.maybeOf(context);
    Capsule shown(Capsule c) => locks?.resolve(c, now) ?? c;
    CapsuleStanding standing(Capsule c) => capsuleStandingAt(context, c, now);
    HistoryCapsuleRow row(Capsule c) => _row(c, store, favorites);

    final yours = [
      for (final c in index.opened)
        if (standing(c) == CapsuleStanding.yours) c,
    ];
    final memories = FeatureFlags.memories
        ? OnThisDay.from(index.capsules, now, open: mayOpen)
        : const <Capsule>[];
    final year = index.years.isEmpty ? null : index.years.first;
    // The two newest months of the newest year; older years have a page.
    final months = year == null
        ? const <HistoryMonth>[]
        : year.months.take(2).toList();
    // The year's months that are not laid out above.
    final others = year == null
        ? const <HistoryMonth>[]
        : [
            for (final m in year.months)
              if (!months.contains(m)) m,
          ];
    final otherYears = index.years.skip(1).toList();

    return ListView(
      padding: _listPadding(context),
      children: [
        if (index.uploading.isNotEmpty) ...[
          HistoryLabel(l10n.historyUploadingLabel),
          CapsuleRowsCard(rows: [for (final c in index.uploading) row(c)]),
        ],
        if (yours.isNotEmpty || memories.isNotEmpty) ...[
          HistoryLabel(l10n.historyTodayLabel),
          TodayStrip(
            yours: yours,
            memories: memories,
            now: now,
            shown: shown,
            onUnwrap: _unwrap,
            onOpen: (c) => HistoryActions(context).open(c),
          ),
        ],
        if (index.waiting.isNotEmpty) ...[
          HistoryLabel(
            l10n.historyWaitingLabel(index.waiting.length),
            note: l10n.historySoonestFirst,
          ),
          CapsuleRowsCard(
            rows: [
              for (final c in index.waiting.take(HistoryPage.waitingShown))
                row(c),
            ],
            more: index.waiting.length > HistoryPage.waitingShown
                ? l10n.historySeeAllWaiting(index.waiting.length)
                : null,
            onMore: () => _push(const HistoryListPage.waiting()),
          ),
        ],
        for (final month in months) ...[
          HistoryLabel(
            '${HistoryWords.month(month, locale)} · '
            '${HistoryWords.monthCounts(month, l10n)}',
          ),
          if (month.towns.length > 1) ...[
            MonthThread(towns: month.towns),
            const SizedBox(height: 8),
          ],
          CapsuleRowsCard(
            rows: [
              for (final c in month.capsules.take(HistoryPage.monthShown))
                row(c),
            ],
            more: month.count > HistoryPage.monthShown
                ? l10n.historyShowAllFrom(
                    month.count,
                    HistoryWords.monthName(month.month, locale),
                  )
                : null,
            onMore: () => _push(
              HistoryListPage.month(year: month.year, month: month.month),
            ),
          ),
        ],
        if (year != null && others.isNotEmpty) ...[
          const SizedBox(height: 18),
          CardV2(
            child: Column(
              children: [
                HistoryLinkRow(
                  title: l10n.historyOtherMonths('${year.year}'),
                  hint: [
                    others.length == 1
                        ? HistoryWords.monthName(others.first.month, locale)
                        : l10n.historyMonthRange(
                            HistoryWords.monthName(others.last.month, locale),
                            HistoryWords.monthName(others.first.month, locale),
                          ),
                    l10n.historyCapsulesCount(
                      others.fold(0, (sum, m) => sum + m.count),
                    ),
                  ].join(' · '),
                  open: _monthsOpen,
                  onTap: () => setState(() => _monthsOpen = !_monthsOpen),
                ),
                AnimatedSize(
                  duration: AppMotion.of(context, AppMotion.emphasized),
                  curve: AppMotion.emphasizedCurve,
                  alignment: Alignment.topCenter,
                  child: !_monthsOpen
                      ? const SizedBox(width: double.infinity)
                      : Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 2, 12, 8),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      l10n.historyTapMonth,
                                      style: AppTextStyles.body.copyWith(
                                        fontSize: 12,
                                        height: 1.2,
                                        color: palette.textSecondary,
                                      ),
                                    ),
                                  ),
                                  YearPill(
                                    year: year.year,
                                    onTap: otherYears.isEmpty
                                        ? null
                                        : () => _push(
                                            const HistoryListPage.years(),
                                          ),
                                  ),
                                ],
                              ),
                            ),
                            MonthGrid(
                              year: year,
                              now: now,
                              cover: (month) {
                                // A photo from it; wrapped when every
                                // capsule of the month still waits.
                                final capsule = month.capsules.firstWhere(
                                  mayOpen,
                                  orElse: () => month.capsules.first,
                                );
                                final stands = standing(capsule);
                                return (
                                  capsule: shown(capsule),
                                  standing: stands == CapsuleStanding.yours
                                      ? CapsuleStanding.open
                                      : stands,
                                );
                              },
                              onMonth: (month) => _push(
                                HistoryListPage.month(
                                  year: month.year,
                                  month: month.month,
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
                Divider(
                  height: 1,
                  thickness: 1,
                  indent: 16,
                  color: palette.divider,
                ),
                HistoryLinkRow(
                  title: l10n.historyWholeYear('${year.year}'),
                  hint: l10n.historyWholeYearHint(
                    HistoryWords.number(year.count, locale),
                  ),
                  onTap: () => _push(HistoryListPage.year(year: year.year)),
                ),
              ],
            ),
          ),
        ],
        if (otherYears.isNotEmpty) ...[
          const SizedBox(height: 16),
          Center(
            child: _OtherYearsButton(
              years: [for (final y in otherYears.take(3)) '${y.year}'],
              more: otherYears.length > 3,
              onTap: () => _push(const HistoryListPage.years()),
            ),
          ),
        ],
        const SizedBox(height: 24),
        Text(
          [
            l10n.historyCapsulesCount(index.capsules.length),
            if (index.townCount > 0) l10n.historyInTowns(index.townCount),
          ].join(' '),
          textAlign: TextAlign.center,
          style: AppTextStyles.body.copyWith(
            fontSize: 13,
            height: 1.2,
            color: palette.textSecondary,
          ),
        ),
      ],
    );
  }

  /// Sort and filter in one menu (the designed sheet replaces it).
  void _openFilterMenu(BuildContext context) {
    final controller = _controller;
    final l10n = context.l10n;
    _searchFocusNode.unfocus();
    MenuItemNode sort(HistorySort sort) => MenuItemNode(
      label: sort.label(l10n)!,
      onTap: () => controller.setSort(sort),
      selected: controller.sort == sort,
    );
    showCenteredSheet<void>(
      context,
      NestedMenu(
        title: l10n.historyFilterButton,
        rootItems: [
          MenuItemNode(label: l10n.historyReset, onTap: controller.resetAll),
          MenuItemNode(
            label: l10n.historySortBy,
            children: [
              sort(HistorySort.newest),
              sort(HistorySort.oldest),
              sort(HistorySort.closest),
              sort(HistorySort.farthest),
            ],
          ),
          MenuItemNode(
            label: l10n.historyFilterColor,
            children: [
              for (final color in CapsuleColor.values)
                MenuItemNode(
                  label: color.localizedLabel(l10n),
                  onTap: () => controller.setColorFilter(color),
                  selected: controller.colorFilter == color,
                ),
            ],
          ),
          MenuItemNode(
            label: l10n.historyFilterVisibility,
            children: [
              for (final privacy in CapsulePrivacy.values)
                MenuItemNode(
                  label: privacy.whoLabel(l10n),
                  onTap: () => controller.setPrivacyFilter(privacy),
                  selected: controller.privacyFilter == privacy,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// An icon of the header: 24 dp in a 44 dp target, with an optional dot at
/// its corner (something is on).
class _HeaderIcon extends StatelessWidget {
  const _HeaderIcon({
    required this.assetPath,
    required this.label,
    required this.onTap,
    this.dot,
  });

  final String assetPath;
  final String label;
  final VoidCallback onTap;
  final Color? dot;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: InkResponse(
      onTap: onTap,
      radius: 24,
      child: SizedBox.square(
        dimension: 44,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Image.asset(assetPath, width: 24, height: 24),
            if (dot case final color?)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: context.palette.surface,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// A coloured word on the right of the header ("Delete").
class _HeaderWord extends StatelessWidget {
  const _HeaderWord({
    super.key,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: InkResponse(
      onTap: onTap,
      radius: 28,
      child: SizedBox(
        height: PageHeaderV2.buttonHeight,
        child: Center(
          widthFactor: 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: PageHeaderV2.contentInset,
            ),
            child: Text(
              label,
              maxLines: 1,
              style: AppTextStyles.body.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// "Other years  2025, 2024 →": the small white button at the bottom.
class _OtherYearsButton extends StatelessWidget {
  const _OtherYearsButton({
    required this.years,
    required this.more,
    required this.onTap,
  });

  final List<String> years;
  final bool more;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      child: Material(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AppRadii.m),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 9, 14, 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.l10n.historyOtherYears,
                  style: AppTextStyles.body.copyWith(
                    fontSize: 13,
                    height: 1.2,
                    fontWeight: FontWeight.bold,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '${years.join(', ')}${more ? '…' : ''}',
                  style: AppTextStyles.body.copyWith(
                    fontSize: 12,
                    height: 1.2,
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(width: 6),
                Image.asset(
                  AppIcons.goHere,
                  width: 16,
                  height: 16,
                  excludeFromSemantics: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
