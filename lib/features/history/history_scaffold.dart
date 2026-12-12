import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/router/app_page_route.dart';
import '../../app/router/app_routes.dart';
import '../../app/session/session_controller.dart';
import '../../app/shell/navbar_widget.dart';
import '../../core/assets/app_assets.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/capsule.dart';
import '../../data/models/geo_position.dart';
import '../../shared/motion/app_motion_widgets.dart';
import '../../shared/motion/app_tab_pager.dart';
import '../../shared/widgets/app_segmented_tabs.dart';
import '../../shared/widgets/confirm_dialog.dart';
import '../../shared/widgets/default_search_bar.dart';
import '../../shared/widgets/page_header.dart';
import '../../shared/widgets/pill_v2.dart';
import '../../shared/widgets/popup/popup_notification_service.dart';
import '../../shared/widgets/v2/empty_state_v2.dart';
import '../capsules/opening/capsule_locks.dart';
import '../capsules/opening/capsule_openings.dart';
import '../map/current_location.dart';
import '../notifications/widgets/notification_unread_indicator.dart';
import '../profile/share/sharing_service.dart';
import 'capsule_labels.dart';
import 'favorites_store.dart';
import 'history_actions.dart';
import 'history_controller.dart';
import 'history_index.dart';
import 'own_capsules_store.dart';
import 'places/history_places.dart';
import 'places/place_names.dart';
import 'sheets/capsule_menu_sheet.dart';
import 'sheets/sort_filter_sheet.dart';
import 'widgets/capsule_rows_sliver.dart';
import 'widgets/capsule_square.dart';
import 'widgets/history_capsule_row.dart';
import 'widgets/history_sections.dart';
import 'widgets/history_skeleton.dart';

/// What a page under "My capsules" builds its body from: the capsules laid
/// out, the time, and the rows and squares that already know what a tap
/// and a hold do.
class HistoryView {
  HistoryView({
    required this.index,
    required this.now,
    required this.store,
    required this.favorites,
    required this.controller,
    required this.mayOpen,
    required this.shown,
    required this.standing,
    required this.row,
    required this.tile,
    required this.push,
    required this.padding,
    this.placeNames,
  });

  final HistoryIndex index;
  final DateTime now;
  final OwnCapsulesStore store;
  final FavoritesStore favorites;
  final HistoryController controller;

  /// Whether a capsule may be opened now.
  final bool Function(Capsule capsule) mayOpen;

  /// The capsule as it may be shown now (a waiting one without its photo).
  final Capsule Function(Capsule capsule) shown;
  final CapsuleStanding Function(Capsule capsule) standing;

  /// The capsule's row of a list; [where] in place of its town.
  final Widget Function(Capsule capsule, {String? where}) row;

  /// The names the phone has for places (none in tests).
  final PlaceNames? placeNames;

  /// The capsules by town and place; the phone is asked for the names of
  /// the places it has not named yet.
  late final PlacesIndex places = () {
    final names = placeNames;
    final built = PlacesIndex.of(index.capsules, nameOf: names?.nameOf);
    if (names != null) scheduleMicrotask(() => names.want(built.centers));
    return built;
  }();

  /// The capsule's square of a grid, [size] dp wide.
  final Widget Function(Capsule capsule, double size, {double radius}) tile;

  /// Opens a page over this one, inside the tab.
  final Future<void> Function(Widget page) push;

  /// Around a page's list: 16 dp at the sides, clear of the navbar below.
  final EdgeInsets padding;

  /// The capsule a month shows on its square and how it stands: a photo
  /// from it; wrapped when every capsule of the month still waits.
  ({Capsule capsule, CapsuleStanding standing}) cover(HistoryMonth month) {
    final capsule = month.capsules.firstWhere(
      mayOpen,
      orElse: () => month.capsules.first,
    );
    final stands = standing(capsule);
    return (
      capsule: shown(capsule),
      standing: stands == CapsuleStanding.yours ? CapsuleStanding.open : stands,
    );
  }
}

/// The tabs of a page under "My capsules" ([HistoryScaffold.tabs]).
class HistoryTabs {
  const HistoryTabs({
    required this.labels,
    required this.selected,
    required this.onChanged,
    this.chipAt,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  /// On "My capsules" a tab is a chip of the list (waiting, opened,
  /// favourites): which one each tab is.
  final HistoryChip Function(int tab)? chipAt;
}

/// The frame of every page under "My capsules" (Figma page 22): the white
/// header with its title, a grey line and chips, the search that drops in
/// where the chips are, the sort and filter sheet, the menu of a held
/// capsule and choosing several. A search, a filter or a sort turns the
/// page's capsules ([scope]) into one flat list; otherwise [body] shows.
class HistoryScaffold extends StatefulWidget {
  const HistoryScaffold({
    super.key,
    required this.title,
    required this.scope,
    required this.body,
    this.subtitle,
    this.chips,
    this.tabs,
    this.tabScope,
    this.tabBody,
    this.canGoBack = true,
    this.searchRequest,
    this.skeletonToday = false,
    this.leading,
    this.searchAlways = false,
    this.onTitleTap,
  });

  /// A tap on the title (a year: the list of years); the title then has a
  /// small chevron after it. Null from it: nothing to open.
  final VoidCallback? Function(BuildContext context, HistoryView view)?
  onTitleTap;

  final String title;

  /// The search field is always under the title, in place of the search
  /// button (a page without chips or tabs: a month; owner, 12 Dec).
  final bool searchAlways;

  /// The capsules the page is about: what its search and filters look in.
  final List<Capsule> Function(HistoryView view) scope;
  final Widget Function(BuildContext context, HistoryView view) body;

  /// The grey line under the title ("31 capsules · 6 towns").
  final String? Function(HistoryView view)? subtitle;

  /// The chips under the title, 44 dp tall.
  final Widget Function(BuildContext context, HistoryView? view)? chips;

  /// Tabs under the title in place of [chips], as on Notifications: the
  /// tabs lie side by side, the next one comes with the finger and their
  /// pill goes with it (`AppTabPager`).
  final HistoryTabs? Function(HistoryView? view)? tabs;

  /// [scope] and [body] of one tab, when the tabs differ in them: every
  /// tab is built, not only the chosen one.
  final List<Capsule> Function(HistoryView view, int tab)? tabScope;
  final Widget Function(BuildContext context, HistoryView view, int tab)?
  tabBody;

  /// False on the tab's first page.
  final bool canGoBack;

  /// On the left of the header of a page one cannot go back from (the
  /// places pin, the clock).
  final Widget Function(BuildContext context, HistoryView? view)? leading;

  /// A search to show when it is set (a town's capsules, from the
  /// Passport).
  final ValueNotifier<String?>? searchRequest;

  /// The loading shape has the two Today cards.
  final bool skeletonToday;

  @override
  State<HistoryScaffold> createState() => _HistoryScaffoldState();
}

class _HistoryScaffoldState extends State<HistoryScaffold> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  final _controller = HistoryController();
  bool _searchOpen = false;

  /// Capsules whose heart was just taken off in a list of favourites:
  /// their rows stay while they fold away.
  final _leaving = <String>{};

  /// Those that folded away: back in the list (an undo), they unfold.
  final _gone = <String>{};
  final _returning = <String>{};

  /// Where the tabs' pages are, in tabs: their pill follows.
  final _position = ValueNotifier<double>(0);

  /// The time the rows count from; it moves twice a minute while shown.
  DateTime _now = DateTime.now();
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(
      () => _controller.updateSearchQuery(_searchController.text),
    );
    widget.searchRequest?.addListener(_onSearchRequest);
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
    widget.searchRequest?.removeListener(_onSearchRequest);
    _searchController.dispose();
    _searchFocusNode.dispose();
    _position.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// Sheets, dialogs and toasts go over the navbar, not inside the tab.
  BuildContext get _over => Navigator.of(context, rootNavigator: true).context;

  void _onSearchRequest() {
    final query = widget.searchRequest?.value;
    if (query == null) return;
    widget.searchRequest!.value = null;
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

  /// A search is on: its field is open, or (always shown) has words in it.
  bool get _searching =>
      _searchOpen ||
      (widget.searchAlways && _searchController.text.trim().isNotEmpty);

  void _resetEverything() {
    _closeSearch();
    _controller
      ..setChip(HistoryChip.all)
      ..resetAll();
  }

  void _confirmDelete(Set<String> ids) {
    final count = ids.length;
    final store = context.read<OwnCapsulesStore>();
    final over = _over;
    ConfirmDialog.show(
      context: over,
      title: context.l10n.historyDeleteConfirm(count),
      onConfirm: () async {
        final failure = await store.delete(ids);
        if (!over.mounted) return;
        if (failure != null) {
          PopupNotificationService.showError(
            context: over,
            message: failure.message,
          );
          return;
        }
        PopupNotificationService.showInfo(
          context: over,
          message: over.l10n.historyDeleted(count),
        );
        if (mounted) _controller.clearSelection();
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

  /// A held capsule: its menu (while choosing several, it is chosen).
  Future<void> _onHold(Capsule capsule, HistoryView view) async {
    if (_controller.isSelectionMode) {
      _controller.toggleSelection(capsule.id);
      return;
    }
    _searchFocusNode.unfocus();
    String? uid;
    try {
      uid = Provider.of<SessionController>(context, listen: false).uid;
    } on ProviderNotFoundException {
      uid = null;
    }
    final over = _over;
    final choice = await CapsuleMenuSheet.show(
      over,
      capsule: capsule,
      standing: view.standing(capsule),
      isFavorite: view.favorites.isFavorite(capsule.id),
      mine: uid == null || capsule.ownerId == uid,
    );
    if (choice == null || !mounted || !over.mounted) return;
    final actions = HistoryActions(context);
    switch (choice) {
      case CapsuleMenuChoice.showOnMap:
        actions.showOnMap(capsule);
      case CapsuleMenuChoice.favourite:
        await actions.toggleFavorite(capsule);
      case CapsuleMenuChoice.share:
        await SharingService.shareCapsule(context: over, capsule: capsule);
      case CapsuleMenuChoice.chooseSeveral:
        _controller.toggleSelection(capsule.id);
      case CapsuleMenuChoice.delete:
        _confirmDelete({capsule.id});
      case CapsuleMenuChoice.leave:
        final failure = await view.store.leave(capsule.id);
        if (!over.mounted) return;
        if (failure != null) {
          PopupNotificationService.showError(
            context: over,
            message: failure.message,
          );
        } else {
          PopupNotificationService.showSuccess(
            context: over,
            message: over.l10n.capsulesLeftCoAuthors,
          );
        }
    }
  }

  Future<void> _openSortFilter(HistoryView view) async {
    _searchFocusNode.unfocus();
    GeoPosition? here;
    try {
      here = context.read<CurrentLocation>().position;
    } on ProviderNotFoundException {
      here = null;
    }
    final scope = widget.scope(view);
    await SortFilterSheet.show(
      _over,
      controller: _controller,
      count: (draft) => draft
          .apply(
            scope,
            favorites: view.favorites.favorites,
            from: here,
            mayOpen: view.mayOpen,
            now: view.now,
          )
          .length,
    );
  }

  /// The heart of a row. Taken off in a list of favourites, the row folds
  /// away before it goes.
  void _onHeart(Capsule capsule, HistoryView view) {
    final id = capsule.id;
    final onlyFavourites =
        _controller.chip == HistoryChip.favourites || _controller.favoritesOnly;
    if (onlyFavourites && _controller.isFlat && view.favorites.isFavorite(id)) {
      setState(() => _leaving.add(id));
      Timer(_Folding.time + const Duration(milliseconds: 40), () {
        if (!mounted) return;
        setState(() {
          _leaving.remove(id);
          _gone.add(id);
        });
      });
    }
    unawaited(HistoryActions(context).toggleFavorite(capsule));
  }

  Widget _row(Capsule capsule, HistoryView Function() view, String? where) {
    final live = view();
    return HistoryCapsuleRow(
      key: ValueKey(capsule.id),
      capsule: capsule,
      now: _now,
      isSelected: _controller.isSelected(capsule.id),
      selecting: _controller.isSelectionMode,
      isFavorite: live.favorites.isFavorite(capsule.id),
      onFavoriteTap: () => _onHeart(capsule, live),
      onTap: () => _onTap(capsule),
      onLongPress: () => _onHold(capsule, live),
      waitingForWifi: live.store.waitingForWifi,
      where: where,
      placeShade: where != null
          ? live.places.placeOf(capsule)?.shade
          : switch (capsule.placeName?.trim()) {
              final town? when town.isNotEmpty => live.places.townShade(town),
              _ => null,
            },
    );
  }

  Widget _tile(
    Capsule capsule,
    double size,
    double radius,
    HistoryView Function() view,
  ) {
    final live = view();
    final selected = _controller.isSelected(capsule.id);
    return Semantics(
      button: true,
      label: capsule.title,
      selected: selected,
      child: GestureDetector(
        onTap: () => _onTap(capsule),
        onLongPress: () => _onHold(capsule, live),
        child: Stack(
          children: [
            CapsuleSquare(
              capsule: live.shown(capsule),
              standing: live.standing(capsule),
              now: _now,
              size: size,
              radius: radius,
            ),
            // While choosing: a round check on the corner, as the rows.
            Positioned(
              right: 4,
              bottom: 4,
              child: AppSwap(
                child: _controller.isSelectionMode
                    ? NotificationSelectCheck(
                        key: const ValueKey('check'),
                        selected: selected,
                      )
                    : const SizedBox.square(
                        key: ValueKey('none'),
                        dimension: 24,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) {
      final store = context.watch<OwnCapsulesStore>();
      final favorites = context.watch<FavoritesStore>();
      // Listens: a capsule opened at its place, or one whose day came.
      final locks = CapsuleLocks.maybeOf(context);
      final now = _now;
      bool mayOpen(Capsule c) =>
          locks?.mayOpen(c, now) ?? (c.isOpen(now) && !c.opensHere);
      // Which capsules are still wrapped (none without them, as in tests).
      CapsuleOpenings? openings;
      String? uid;
      try {
        openings = context.watch<CapsuleOpenings>();
        uid = context.select<SessionController, String?>((s) => s.uid);
      } on ProviderNotFoundException {
        openings = null;
      }
      PlaceNames? placeNames;
      try {
        placeNames = context.watch<PlaceNames>();
      } on ProviderNotFoundException {
        placeNames = null;
      }
      HistoryView? view;
      if (store.isLoaded) {
        late final HistoryView built;
        built = HistoryView(
          index: HistoryIndex.of(store.capsules, now: now, mayOpen: mayOpen),
          now: now,
          store: store,
          favorites: favorites,
          controller: _controller,
          mayOpen: mayOpen,
          shown: (c) => locks?.resolve(c, now) ?? c,
          standing: (c) {
            final open = mayOpen(c);
            return CapsuleStanding.of(
              c,
              now,
              mayOpen: open,
              wrapped:
                  open &&
                  !c.pending &&
                  (openings?.isWrapped(c, uid, now) ?? false),
            );
          },
          row: (c, {where}) => _row(c, () => built, where),
          placeNames: placeNames,
          tile: (c, size, {radius = 14}) => _tile(c, size, radius, () => built),
          push: (page) => Navigator.of(context).push(appRoute<void>(page)),
          padding: EdgeInsets.fromLTRB(
            16,
            4,
            16,
            // Clear of the floating navbar, and of Delete while choosing.
            NavbarWidget.coveredHeight(context) +
                16 +
                (_controller.isSelectionMode ? 72 : 0),
          ),
        );
        view = built;
      }
      final selecting = _controller.isSelectionMode;
      return PopScope(
        canPop: !selecting && !_searching,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          if (_controller.isSelectionMode) {
            _controller.clearSelection();
          } else {
            _closeSearch();
          }
        },
        child: Material(
          color: context.palette.background,
          child: Stack(
            children: [
              Column(
                children: [
                  AnimatedSize(
                    duration: AppMotion.of(context, AppMotion.standard),
                    curve: AppMotion.standardCurve,
                    alignment: Alignment.topCenter,
                    child: _header(context, view),
                  ),
                  ExpandedUnderHeader(
                    child: view == null
                        // The page in its own shape, in grey.
                        ? HistorySkeleton(
                            today: widget.skeletonToday,
                            rows: widget.skeletonToday ? 4 : 6,
                          )
                        : _swiped(context, view),
                  ),
                ],
              ),
              // Delete floats over the navbar's place while choosing, as
              // the bar of Notifications does.
              Positioned(
                left: 16,
                right: 16,
                bottom: NavbarWidget.coveredHeight(context) + 12,
                child: IgnorePointer(
                  ignoring: !selecting,
                  child: AnimatedSlide(
                    offset: selecting ? Offset.zero : const Offset(0, 2.5),
                    duration: AppMotion.of(context, AppMotion.emphasized),
                    curve: AppMotion.emphasizedCurve,
                    child: AnimatedOpacity(
                      opacity: selecting ? 1 : 0,
                      duration: AppMotion.of(context, AppMotion.emphasized),
                      child: _SelectionBar(
                        onDelete: () => _confirmDelete(_controller.selectedIds),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  Widget _header(BuildContext context, HistoryView? view) {
    final l10n = context.l10n;
    final palette = context.palette;
    final selecting = _controller.isSelectionMode;
    final tabs = widget.tabs?.call(view);
    final chips = tabs != null
        ? (BuildContext _, HistoryView? _) => AppSegmentedTabs(
            position: _position,
            labels: tabs.labels,
            selected: tabs.selected,
            onChanged: tabs.onChanged,
          )
        : widget.chips;
    // Choosing several, as on Notifications: the count instead of the
    // title and Cancel on the right; the rest of the header stays.
    return PageHeaderV2(
      title: selecting
          ? l10n.historySelectedCount(_controller.selectedCount)
          : widget.title,
      subtitle: view == null ? null : widget.subtitle?.call(view),
      onTitleTap: selecting || view == null
          ? null
          : widget.onTitleTap?.call(context, view),
      titleMark: Chevron(color: palette.icon),
      onBack: widget.canGoBack ? () => Navigator.of(context).maybePop() : null,
      backLabel: l10n.commonBack,
      sideInset: PageHeaderV2.edgeInset + 88,
      leading: widget.leading?.call(context, view),
      trailing: AppSwap(
        alignment: Alignment.centerRight,
        child: selecting
            ? PageHeaderTextButton(
                key: const ValueKey('cancel-choosing'),
                label: l10n.commonCancel,
                onTap: _controller.clearSelection,
              )
            : _searching
            ? PageHeaderTextButton(
                key: const ValueKey('cancel'),
                label: l10n.commonCancel,
                onTap: _closeSearch,
              )
            : Row(
                key: const ValueKey('icons'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!widget.searchAlways)
                    HistoryHeaderIcon(
                      label: l10n.historySearchHint,
                      onTap: _openSearch,
                      child: Image.asset(
                        AppIcons.friendsLookFor,
                        width: 24,
                        height: 24,
                      ),
                    ),
                  HistoryHeaderIcon(
                    label: l10n.historyFilterButton,
                    onTap: view == null ? null : () => _openSortFilter(view),
                    // A filter or a sort is on.
                    dot: _controller.hasChoices ? palette.accentText : null,
                    child: Image.asset(
                      AppIcons.historyFilter,
                      width: 24,
                      height: 24,
                    ),
                  ),
                ],
              ),
      ),
      // The search drops in where the chips are; one height for both, so
      // opening it moves nothing.
      bottom: widget.searchAlways
          ? SizedBox(
              height: 44,
              child: DefaultSearchBar(
                bottomGap: 0,
                controller: _searchController,
                searchFocusNode: _searchFocusNode,
                hintText: l10n.historySearchHint,
              ),
            )
          : !_searchOpen && chips == null
          ? null
          : SizedBox(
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
                    : KeyedSubtree(
                        key: const ValueKey('chips'),
                        child: chips!(context, view),
                      ),
              ),
            ),
    );
  }

  /// The body under [HistoryScaffold.tabs]: the tabs side by side, each
  /// built on its own. No swipe while searching or choosing.
  Widget _swiped(BuildContext context, HistoryView view) {
    final tabs = widget.tabs?.call(view);
    if (tabs == null) return _body(context, view);
    return AppTabPager(
      position: _position,
      index: tabs.selected,
      count: tabs.labels.length,
      onChanged: tabs.onChanged,
      swipe: !_searchOpen && !_controller.isSelectionMode,
      // Its own context: the lists watch the phone's place.
      builder: (context, tab) => Builder(
        builder: (context) => _body(context, view, tab: tab, tabs: tabs),
      ),
    );
  }

  Widget _state(HistoryView view, Widget card) =>
      ListView(padding: view.padding.copyWith(top: 16), children: [card]);

  Widget _body(
    BuildContext context,
    HistoryView view, {
    int? tab,
    HistoryTabs? tabs,
  }) {
    final l10n = context.l10n;
    final all = view.store.capsules;
    final error = view.store.error;
    if (error != null && all.isEmpty) {
      return _state(
        view,
        EmptyStateV2(
          iconPath: AppIcons.navbarHistory,
          title: l10n.historyLoadError,
          hint: error.message,
          action: PillV2(
            label: l10n.commonRetry,
            kind: PillV2Kind.outline,
            onTap: view.store.retry,
          ),
        ),
      );
    }
    // Capsules deleted elsewhere cannot stay selected.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.retainSelection(all.map((c) => c.id));
    });
    if (view.index.isEmpty) {
      // Nothing yet: say what a capsule is and offer to make one.
      return _state(
        view,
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
    final chip = tab == null
        ? _controller.chip
        : tabs?.chipAt?.call(tab) ?? _controller.chip;
    final tabScope = widget.tabScope;
    final tabBody = widget.tabBody;
    if (_controller.isFlatWith(chip)) {
      return _flat(
        context,
        view,
        chip: chip,
        scope: tab != null && tabScope != null
            ? tabScope(view, tab)
            : widget.scope(view),
      );
    }
    return tab != null && tabBody != null
        ? tabBody(context, view, tab)
        : widget.body(context, view);
  }

  /// The chips of what the sort and filter sheet turned on.
  List<_Choice> _choices(AppLocalizations l10n) {
    final c = _controller;
    return [
      if (c.sort.label(l10n) case final words?) _Choice(words, c.resetSort),
      if (c.stateFilter case final state?)
        _Choice(switch (state) {
          HistoryStateFilter.waiting => l10n.historyWaitingTitle,
          HistoryStateFilter.opened => l10n.historyChipOpened,
        }, () => c.setStateFilter(null)),
      if (c.lockFilter case final kind?)
        _Choice(kind.label(l10n), () => c.setLockFilter(null)),
      if (c.privacyFilter case final privacy?)
        _Choice(privacy.whoLabel(l10n), c.clearPrivacyFilter),
      if (c.madeFilter case final made?)
        _Choice(switch (made) {
          HistoryMadeFilter.alone => l10n.historyMadeAlone,
          HistoryMadeFilter.withFriends => l10n.historyMadeWithFriends,
        }, () => c.setMadeFilter(null)),
      if (c.colorFilter case final color?)
        _Choice(
          color.localizedLabel(l10n),
          c.clearColorFilter,
          pin: AppIcons.capsulePin(color.name),
        ),
      if (c.favoritesOnly)
        _Choice(l10n.historyChipFavourites, () => c.setFavoritesOnly(false)),
    ];
  }

  /// What a search, a chip, a filter or a sort found: one list.
  Widget _flat(
    BuildContext context,
    HistoryView view, {
    required HistoryChip chip,
    required List<Capsule> scope,
  }) {
    final l10n = context.l10n;
    final here = context.select<CurrentLocation, GeoPosition?>(
      (l) => l.position,
    );
    var shown = _controller.apply(
      scope,
      // Those folding away are still in the list.
      favorites: _leaving.isEmpty
          ? view.favorites.favorites
          : {...view.favorites.favorites, ..._leaving},
      from: here,
      mayOpen: view.mayOpen,
      now: _now,
      chip: chip,
    );
    if (_controller.sort == HistorySort.none) {
      final found = {for (final c in shown) c.id};
      shown = chip == HistoryChip.waiting
          // The soonest first, as the Waiting block has them.
          ? [
              for (final c in view.index.waiting)
                if (found.contains(c.id)) c,
            ]
          // Those being sent, then the newest first.
          : [
              for (final c in view.index.uploading)
                if (found.contains(c.id)) c,
              for (final c in view.index.capsules)
                if (found.contains(c.id)) c,
            ];
    }
    final choices = _choices(l10n);
    final chips = choices.isEmpty
        ? null
        : SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              children: [
                for (final choice in choices) ...[
                  _ChoiceChip(choice),
                  const SizedBox(width: 8),
                ],
                Semantics(
                  button: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _controller.resetAll,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Text(
                          l10n.historyClear,
                          style: AppTextStyles.body.copyWith(
                            fontSize: 12,
                            height: 1.2,
                            fontWeight: FontWeight.bold,
                            color: context.palette.accentText,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
    if (shown.isEmpty) {
      // Nothing left after a search or a filter: one tap gets them back.
      return Column(
        children: [
          if (chips != null)
            Padding(padding: const EdgeInsets.only(top: 6), child: chips),
          Expanded(
            child: _state(
              view,
              EmptyStateV2(
                iconPath: AppIcons.profileFriendSearch,
                title: l10n.historyNoMatches,
                hint: l10n.historyNoMatchesSubtitle,
                action: PillV2(
                  label: l10n.historyReset,
                  kind: PillV2Kind.soft,
                  onTap: _resetEverything,
                ),
              ),
            ),
          ),
        ],
      );
    }
    final query = _searchController.text.trim();
    final label = query.isNotEmpty
        ? l10n.historyMatchesFor(shown.length, query)
        : _controller.sort == HistorySort.none
        ? l10n.historyMatches(shown.length)
        : '${l10n.historyCapsulesCount(shown.length)} · '
              '${_controller.sort.label(l10n)}';
    final padding = view.padding;
    return CustomScrollView(
      clipBehavior: Clip.none,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        if (chips != null)
          SliverPadding(
            padding: const EdgeInsets.only(top: 6),
            sliver: SliverToBoxAdapter(child: chips),
          ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            padding.left,
            chips == null ? 4 : 0,
            padding.right,
            0,
          ),
          sliver: SliverToBoxAdapter(child: HistoryLabel(label)),
        ),
        SliverPadding(
          padding: padding.copyWith(top: 0),
          sliver: CapsuleRowsSliver(
            count: shown.length,
            rowBuilder: (context, i) {
              final id = shown[i].id;
              final row = view.row(shown[i]);
              // Rows fold and unfold in a list of favourites only (the
              // other tabs lie beside it and have the same capsules).
              if (chip != HistoryChip.favourites &&
                  !_controller.favoritesOnly) {
                return row;
              }
              if (_leaving.contains(id)) {
                return _Folding(key: ValueKey('fold-$id'), child: row);
              }
              // Its heart is back (an undo): the row unfolds where it was.
              if (_gone.contains(id) && !_returning.contains(id)) {
                _returning.add(id);
                Timer(_Folding.time + const Duration(milliseconds: 40), () {
                  if (!mounted) return;
                  setState(() {
                    _gone.remove(id);
                    _returning.remove(id);
                  });
                });
              }
              if (_returning.contains(id)) {
                return _Folding(
                  key: ValueKey('unfold-$id'),
                  open: true,
                  child: row,
                );
              }
              return row;
            },
          ),
        ),
      ],
    );
  }
}

/// One thing the sort and filter sheet turned on.
class _Choice {
  const _Choice(this.label, this.remove, {this.pin});

  final String label;
  final VoidCallback remove;

  /// A pin before the words (the colour's).
  final String? pin;
}

/// "Nearest first ×": a white pill, 28 dp; a tap takes the choice off.
class _ChoiceChip extends StatelessWidget {
  const _ChoiceChip(this.choice);

  final _Choice choice;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      label: context.l10n.historyRemoveFilter(choice.label),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: choice.remove,
        child: Container(
          height: 28,
          padding: const EdgeInsets.only(left: 12, right: 10),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(AppRadii.header),
            boxShadow: AppShadows.card(context),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (choice.pin case final pin?) ...[
                Image.asset(pin, width: 14, height: 14),
                const SizedBox(width: 4),
              ],
              Text(
                choice.label,
                style: AppTextStyles.body.copyWith(
                  fontSize: 12,
                  height: 1.2,
                  fontWeight: FontWeight.bold,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '×',
                style: AppTextStyles.body.copyWith(
                  fontSize: 14,
                  height: 1,
                  color: palette.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// An icon of the header: 24 dp in a 44 dp target, with an optional dot at
/// its corner (something is on).
class HistoryHeaderIcon extends StatelessWidget {
  const HistoryHeaderIcon({
    super.key,
    required this.child,
    required this.label,
    required this.onTap,
    this.dot,
  });

  final Widget child;
  final String label;
  final VoidCallback? onTap;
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
            child,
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

/// While capsules are chosen: a floating bar at the bottom with Delete
/// (the bar of Notifications; the count and Cancel are in the header).
class _SelectionBar extends StatelessWidget {
  const _SelectionBar({required this.onDelete});

  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(28),
        border: palette.isDark ? Border.all(color: palette.cardBorder) : null,
        boxShadow: [
          BoxShadow(
            color: palette.shadowRaised,
            blurRadius: 24,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: PillV2(
        label: context.l10n.commonDelete,
        danger: true,
        onTap: onDelete,
      ),
    );
  }
}

/// A row on its way out of the list: it fades and folds up to nothing (or,
/// [open], comes back the same way).
class _Folding extends StatelessWidget {
  const _Folding({super.key, required this.child, this.open = false});

  final Widget child;

  /// Coming back instead: it unfolds and fades in.
  final bool open;

  static const time = AppMotion.slow;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: open ? 0 : 1, end: open ? 1 : 0),
    duration: AppMotion.of(context, time),
    curve: AppMotion.emphasizedCurve,
    builder: (context, t, child) => ClipRect(
      child: Align(
        alignment: Alignment.topCenter,
        heightFactor: t,
        child: Opacity(opacity: t, child: child),
      ),
    ),
    child: IgnorePointer(ignoring: !open, child: child),
  );
}
