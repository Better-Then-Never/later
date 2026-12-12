import 'package:flutter/material.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/capsule.dart';
import '../../../shared/widgets/v2/card_v2.dart';
import '../history_index.dart';
import '../history_scaffold.dart';
import '../places/history_places.dart';
import '../widgets/capsule_rows_sliver.dart';
import '../widgets/history_sections.dart';
import 'month_page.dart';

/// One town of "My capsules" (Figma page 24, B): every capsule left there,
/// month after month. Its header has the app's tabs (they swipe, the green
/// pill goes with the finger; owner, 12 Dec): "All", one place, and with
/// more than two places "Other places", a list of the rest; a place tapped
/// there takes the middle tab. A row names its place where the other pages
/// name the town.
class TownPage extends StatefulWidget {
  const TownPage({super.key, required this.town, this.place});

  final String town;

  /// The place the tabs start on (its name); null: all of them.
  final String? place;

  @override
  State<TownPage> createState() => _TownPageState();
}

class _TownPageState extends State<TownPage> {
  /// The place of the middle tab (null: the one with the most capsules).
  late String? _place = widget.place;
  late int _tab = widget.place == null ? 0 : 1;

  /// The town's named places, the one with the most capsules first.
  List<HistoryPlace> _named(HistoryView? view) => [
    for (final p
        in view?.places.town(widget.town)?.places ?? const <HistoryPlace>[])
      if (p.name != null) p,
  ];

  /// The places that have a tab of their own: both of two, else the chosen
  /// one (or the biggest).
  List<HistoryPlace> _tabbed(List<HistoryPlace> named) {
    if (named.length <= 2) return named;
    return [named.where((p) => p.name == _place).firstOrNull ?? named.first];
  }

  /// What a tab is about: null for "All", a place, or the other places.
  ({HistoryPlace? place, List<HistoryPlace>? others}) _at(
    HistoryView view,
    int tab,
  ) {
    final named = _named(view);
    if (named.length < 2 || tab == 0) return (place: null, others: null);
    final tabbed = _tabbed(named);
    if (tab <= tabbed.length) return (place: tabbed[tab - 1], others: null);
    return (
      place: null,
      others: [
        for (final p in named)
          if (!tabbed.contains(p)) p,
      ],
    );
  }

  List<Capsule> _of(HistoryView view, int tab) {
    final at = _at(view, tab);
    if (at.place case final place?) return place.capsules;
    if (at.others case final others?) {
      return [for (final p in others) ...p.capsules];
    }
    return view.places.town(widget.town)?.capsules ?? const [];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return HistoryScaffold(
      title: widget.town,
      subtitle: (view) {
        final town = view.places.town(widget.town);
        if (town == null) return null;
        final waiting = town.capsules.where((c) => !view.mayOpen(c)).length;
        return [
          l10n.historyCapsulesCount(town.count),
          if (town.places.length > 1)
            l10n.historyPlacesCount(town.places.length),
          if (waiting > 0) l10n.historyWaitingCount(waiting),
        ].join(' · ');
      },
      scope: (view) => _of(view, _tab),
      // One place, or none named yet: nothing to choose, no tabs.
      tabs: (view) {
        final named = _named(view);
        if (named.length < 2) return null;
        final tabbed = _tabbed(named);
        final labels = [
          l10n.historyChipAll,
          for (final p in tabbed) l10n.historyChipCount(p.name!, p.count),
          if (named.length > tabbed.length)
            l10n.historyOtherPlaces(named.length - tabbed.length),
        ];
        return HistoryTabs(
          labels: labels,
          selected: _tab.clamp(0, labels.length - 1),
          onChanged: (i) => setState(() => _tab = i),
        );
      },
      tabScope: _of,
      tabBody: (context, view, tab) => _list(context, view, tab),
      body: (context, view) => _list(context, view, 0),
    );
  }

  Widget _list(BuildContext context, HistoryView view, int tab) {
    final l10n = context.l10n;
    final at = _at(view, tab);
    if (at.others case final others?) {
      return _OtherPlaces(
        view: view,
        places: others,
        onPlace: (place) => setState(() {
          _place = place.name;
          _tab = 1;
        }),
      );
    }
    final capsules = _of(view, tab);
    if (capsules.isEmpty) {
      return tab == 0 ? const GoneFromHistory() : const SizedBox.expand();
    }
    final locale = l10n.localeName;
    // By the month they were made in, as the list has them.
    final months = HistoryIndex.of(
      capsules,
      now: view.now,
      mayOpen: view.mayOpen,
    ).months;
    final sides = EdgeInsets.only(
      left: view.padding.left,
      right: view.padding.right,
    );
    return CustomScrollView(
      clipBehavior: Clip.none,
      slivers: [
        for (final m in months) ...[
          SliverPadding(
            padding: sides,
            sliver: SliverToBoxAdapter(
              child: HistoryLabel(
                '${HistoryWords.month(m, locale)} · ${m.count}',
              ),
            ),
          ),
          SliverPadding(
            padding: sides,
            sliver: CapsuleRowsSliver(
              count: m.capsules.length,
              rowBuilder: (context, i) {
                final capsule = m.capsules[i];
                return view.row(
                  capsule,
                  where: view.places.placeOf(capsule)?.name,
                );
              },
            ),
          ),
        ],
        SliverToBoxAdapter(child: SizedBox(height: view.padding.bottom)),
      ],
    );
  }
}

/// The tab "Other places": the town's places that have no tab, the one
/// with the most capsules first. A tap gives the place the middle tab.
class _OtherPlaces extends StatelessWidget {
  const _OtherPlaces({
    required this.view,
    required this.places,
    required this.onPlace,
  });

  final HistoryView view;
  final List<HistoryPlace> places;
  final void Function(HistoryPlace place) onPlace;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    return ListView(
      clipBehavior: Clip.none,
      padding: view.padding,
      children: [
        HistoryLabel(
          l10n.historyPlacesCount(places.length),
          note: l10n.historyMostFirst,
        ),
        CardV2(
          child: Column(
            children: [
              for (final (i, place) in places.indexed) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    indent: 70,
                    color: palette.divider,
                  ),
                Semantics(
                  button: true,
                  child: InkWell(
                    onTap: () => onPlace(place),
                    child: SizedBox(
                      height: 60,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            PinCircle(color: place.capsules.first.color),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    place.name!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.body.copyWith(
                                      fontSize: 16,
                                      height: 1.2,
                                      fontWeight: FontWeight.bold,
                                      color: palette.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    [
                                      l10n.historyCapsulesCount(place.count),
                                      if (place.capsules
                                              .where((c) => !view.mayOpen(c))
                                              .length
                                          case final n when n > 0)
                                        l10n.historyWaitingCount(n),
                                    ].join(' · '),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.body.copyWith(
                                      fontSize: 12,
                                      height: 1.2,
                                      color: palette.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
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
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
