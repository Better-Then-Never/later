import '../../app/router/icon_reveal_route.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:provider/provider.dart';

import '../../app/router/app_page_route.dart';
import '../../app/router/app_routes.dart';
import '../../app/session/session_controller.dart';
import '../../app/shell/selected_page.dart';
import '../../core/assets/app_assets.dart';
import '../../core/config/feature_flags.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/capsule.dart';
import '../../data/models/geo_position.dart';
import '../../data/models/user_profile.dart';
import '../../shared/widgets/v2/card_v2.dart';
import '../map/current_location.dart';
import 'history_actions.dart';
import 'history_controller.dart';
import 'history_index.dart';
import 'history_scaffold.dart';
import 'near_you.dart';
import 'on_this_day.dart';
import 'pages/month_page.dart';
import 'pages/other_years_page.dart';
import 'pages/places_page.dart';
import 'pages/waiting_page.dart';
import 'pages/year_page.dart';
import 'sheets/month_picker_sheet.dart';
import 'sheets/take_again_sheet.dart';
import 'widgets/history_sections.dart';
import 'widgets/place_chips.dart';
import 'widgets/today_strip.dart';

/// The "My capsules" tab (Figma page 22). Its pages (a month, a year, the
/// waiting ones, other years) open inside the tab, so the navbar stays;
/// the system Back closes them one by one while the tab is shown.
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  /// A search to show (a town's capsules, from the Passport): the first
  /// page puts it in its search field when it shows.
  static final searchRequest = ValueNotifier<String?>(null);

  /// The tab's icon in the navbar was tapped: the pages opened inside the
  /// tab close, the first page shows (owner, 11 Dec).
  static void showHome() => _home.value++;
  static final _home = ValueNotifier<int>(0);

  /// How many rows a block shows before "See all" and "Show all".
  static const waitingShown = 3;
  static const monthShown = 5;

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final _navigator = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    HistoryPage.searchRequest.addListener(_onSearchRequest);
    HistoryPage._home.addListener(_toFirst);
  }

  @override
  void dispose() {
    HistoryPage.searchRequest.removeListener(_onSearchRequest);
    HistoryPage._home.removeListener(_toFirst);
    super.dispose();
  }

  /// The search is the first page's: the pages over it close.
  void _onSearchRequest() {
    if (HistoryPage.searchRequest.value == null) return;
    _toFirst();
  }

  void _toFirst() =>
      _navigator.currentState?.popUntil((route) => route.isFirst);

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: selectedPageNotifier,
    builder: (context, tab, child) => NavigatorPopHandler(
      // Another tab's Back is not this one's.
      enabled: tab == AppTabs.history,
      onPopWithResult: (_) => _navigator.currentState?.maybePop(),
      child: child!,
    ),
    child: Navigator(
      key: _navigator,
      onGenerateInitialRoutes: (_, _) => [appRoute<void>(const HistoryHome())],
    ),
  );
}

/// The first page of "My capsules": what there is to do today, the waiting
/// ones, the newest month as a short list with its towns on a
/// thread, then the year's other months as a grid, the whole year and the
/// other years. A search, a chip, a filter or a sort turns it into one
/// flat list.
class HistoryHome extends StatefulWidget {
  const HistoryHome({super.key});

  @override
  State<HistoryHome> createState() => _HistoryHomeState();
}

class _HistoryHomeState extends State<HistoryHome> {
  bool _monthsOpen = false;

  BuildContext get _over => Navigator.of(context, rootNavigator: true).context;

  /// A "Near you" card: the place's years, then the way there, a capsule
  /// of it, or the camera with the first photo as a guide.
  Future<void> _takeAgain(HistoryView view, NearSpot spot) async {
    final choice = await TakeAgainSheet.show(_over, view: view, spot: spot);
    if (choice == null || !mounted) return;
    final actions = HistoryActions(context);
    switch (choice.action) {
      case TakeAgainAction.showWay:
        actions.showOnMap(choice.capsule);
      case TakeAgainAction.open:
        unawaited(actions.open(choice.capsule));
      case TakeAgainAction.takePhoto:
        unawaited(
          AppRoutes.toCamera(_over, guideUrl: view.shown(spot.first).imageUrl),
        );
    }
  }

  Future<void> _pickMonth(HistoryView view, int year) async {
    final pick = await MonthPickerSheet.show(_over, view: view, year: year);
    if (mounted) YearPage.openPick(view, pick);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return HistoryScaffold(
      title: l10n.historyTitle,
      canGoBack: false,
      skeletonToday: true,
      searchRequest: HistoryPage.searchRequest,
      // My places is another view of the same capsules: it grows out of
      // the pin (owner, 12 Dec), and closes back into its place.
      leading: (context, view) => Builder(
        builder: (context) => HistoryHeaderIcon(
          label: l10n.historyPlacesTitle,
          onTap: view == null
              ? null
              : () => Navigator.of(context).push(
                  iconRevealRoute<void>(
                    const PlacesPage(),
                    origin: revealOrigin(context),
                  ),
                ),
          child: Image.asset(AppIcons.capsuleLocation, width: 24, height: 24),
        ),
      ),
      scope: (view) => view.store.capsules,
      tabs: (view) {
        final controller = view?.controller;
        return HistoryTabs(
          labels: [
            l10n.historyChipAll,
            l10n.historyWaitingTitle,
            l10n.historyChipOpened,
            l10n.historyChipFavourites,
          ],
          selected: controller?.chip.index ?? 0,
          onChanged: (i) => controller?.setChip(HistoryChip.values[i]),
          chipAt: (i) => HistoryChip.values[i],
        );
      },
      body: _sections,
    );
  }

  /// The page as it opens: today, waiting, the newest months, the rest.
  Widget _sections(BuildContext context, HistoryView view) {
    final l10n = context.l10n;
    final locale = l10n.localeName;
    final palette = context.palette;
    final index = view.index;
    final now = view.now;
    final mayOpen = view.mayOpen;
    final shown = view.shown;
    final standing = view.standing;
    final row = view.row;
    Future<void> push(Widget page) => view.push(page);

    final yours = [
      for (final c in index.opened)
        if (standing(c) == CapsuleStanding.yours) c,
    ];
    // Their day came today, after a wait, and they are unwrapped.
    final openedToday = [
      for (final c in index.opened)
        if (standing(c) != CapsuleStanding.yours)
          if ((c.openAt?.toLocal(), c.createdAt) case (
            final openAt?,
            final left?,
          ) when DateUtils.isSameDay(openAt, now) && openAt.isAfter(left))
            c,
    ];
    final memories = FeatureFlags.memories
        ? OnThisDay.from(index.capsules, now, open: mayOpen)
        : const <Capsule>[];
    GeoPosition? here;
    String? uid;
    try {
      here = context.select<CurrentLocation, GeoPosition?>((l) => l.position);
      uid = context.select<SessionController, String?>((s) => s.uid);
    } on ProviderNotFoundException {
      here = null;
    }
    final near = here == null
        ? const <NearSpot>[]
        : NearYou.from(
            view.places,
            here,
            now,
            open: mayOpen,
            mine: (c) => uid == null || c.ownerId == uid,
          );
    UserStats? stats;
    if (FeatureFlags.streaks) {
      try {
        stats = context.select<SessionController, UserStats?>(
          (s) => s.profile?.stats,
        );
      } on ProviderNotFoundException {
        stats = null;
      }
    }
    // The newest capsule the user left today, and the next one to open.
    final leftToday = [
      for (final c in [...index.uploading, ...index.capsules])
        if ((uid == null || c.ownerId == uid) &&
            c.createdAt != null &&
            DateUtils.isSameDay(c.createdAt, now))
          c,
    ].firstOrNull;
    final next = [
      for (final c in index.waiting)
        if (c.openAt != null) c,
    ].firstOrNull;
    final year = index.years.isEmpty ? null : index.years.first;
    // Only the newest month is laid out (owner, 12 Dec: the current month,
    // five at most); the year's other months and older years have pages.
    final months = year == null
        ? const <HistoryMonth>[]
        : year.months.take(1).toList();
    // The year's months that are not laid out above.
    final others = year == null
        ? const <HistoryMonth>[]
        : [
            for (final m in year.months)
              if (!months.contains(m)) m,
          ];
    final otherYears = index.years.skip(1).toList();

    return ListView(
      clipBehavior: Clip.none,
      padding: view.padding,
      children: [
        if (index.uploading.isNotEmpty) ...[
          HistoryLabel(l10n.historyUploadingLabel),
          CapsuleRowsCard(rows: [for (final c in index.uploading) row(c)]),
        ],
        // Never empty: there is always today's capsule to leave or see.
        ...[
          HistoryLabel(l10n.historyTodayLabel),
          TodayStrip(
            yours: yours,
            memories: memories,
            now: now,
            shown: shown,
            onYours: (c) => c.location == null
                ? unawaited(HistoryActions(context).open(c))
                : HistoryActions(context).showOnMap(c),
            opened: openedToday,
            onOpen: (c) => HistoryActions(context).open(c),
            near: near,
            onNear: (spot) => _takeAgain(view, spot),
            distance: (metres) => PlacesPage.distance(metres, l10n),
            streak: stats?.streakAt(now) ?? 0,
            streakAtRisk: stats?.atRisk(now) ?? false,
            leftToday: leftToday == null ? null : shown(leftToday),
            leftTodayStanding: leftToday == null
                ? CapsuleStanding.open
                : standing(leftToday),
            onLeave: () => AppRoutes.toCamera(_over),
            next: next,
            nextStanding: next == null
                ? CapsuleStanding.waitsDay
                : standing(next),
            onNext: (_) => push(const WaitingPage()),
          ),
        ],
        if (index.waiting.isNotEmpty) ...[
          HistoryLabel(l10n.historyWaitingLabel(index.waiting.length)),
          CapsuleRowsCard(
            rows: [
              for (final c in index.waiting.take(HistoryPage.waitingShown))
                row(c),
            ],
            more: index.waiting.length > HistoryPage.waitingShown
                ? l10n.historySeeAllWaiting(index.waiting.length)
                : null,
            onMore: () => push(const WaitingPage()),
          ),
        ],
        for (final month in months) ...[
          HistoryLabel(
            '${HistoryWords.month(month, locale)} · '
            '${HistoryWords.monthCounts(month, l10n)}',
          ),
          if (MonthPage.placeChips(context, view, month) case final chips
              when chips.isNotEmpty) ...[
            // To the screen's edges: the row swipes under them.
            OverflowBox(
              fit: OverflowBoxFit.deferToChild,
              maxWidth: MediaQuery.sizeOf(context).width,
              child: PlaceChips(chips: chips),
            ),
            const SizedBox(height: 10),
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
            onMore: () => push(MonthPage(year: month.year, month: month.month)),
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
                                    onTap: () => _pickMonth(view, year.year),
                                  ),
                                ],
                              ),
                            ),
                            MonthGrid(
                              year: year,
                              now: now,
                              cover: view.cover,
                              onMonth: (month) => push(
                                MonthPage(year: month.year, month: month.month),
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
                  onTap: () => push(YearPage(year: year.year)),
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
              onTap: () => push(const OtherYearsPage()),
            ),
          ),
        ],
        const SizedBox(height: 24),
        Text(
          [
            l10n.historyCapsulesCount(index.capsules.length),
            // "in 212 places in 34 towns" once a town has several places.
            if (view.places.placeCount > index.townCount)
              '· ${l10n.historyPlacesCount(view.places.placeCount)}',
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
