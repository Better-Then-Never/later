import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n.dart';
import '../../../data/models/capsule.dart';
import '../../../data/models/geo_position.dart';
import '../../../shared/widgets/v2/empty_state_v2.dart';
import '../../map/current_location.dart';
import '../capsule_labels.dart';
import '../history_controller.dart';
import '../history_index.dart';
import '../history_scaffold.dart';
import '../widgets/capsule_rows_sliver.dart';
import '../widgets/history_sections.dart';
import 'month_page.dart';

/// Every waiting capsule (Figma page 22, "All waiting"): by how soon it
/// opens (this week, this month, later), then those that only wait for the
/// user to be there, the nearest first. The tabs keep one kind of lock and
/// swipe as on My capsules. Every capsule of a group is listed (owner,
/// 11 Dec: no "Show all" inside a page that is already all of them).
class WaitingPage extends StatefulWidget {
  const WaitingPage({super.key});

  @override
  State<WaitingPage> createState() => _WaitingPageState();
}

class _WaitingPageState extends State<WaitingPage> {
  static const _kinds = [
    null,
    CapsuleLockKind.day,
    CapsuleLockKind.place,
    CapsuleLockKind.both,
  ];

  CapsuleLockKind? _kind;

  List<Capsule> _of(HistoryView view, CapsuleLockKind? kind) => [
    for (final c in view.index.waiting)
      if (kind == null || CapsuleLockKind.of(c) == kind) c,
  ];

  /// The tabs: "All", and the kinds of lock that some capsule has.
  List<CapsuleLockKind?> _tabs(HistoryView? view) {
    final waiting = view?.index.waiting ?? const <Capsule>[];
    return [
      for (final kind in _kinds)
        if (kind == null ||
            kind == _kind ||
            waiting.any((c) => CapsuleLockKind.of(c) == kind))
          kind,
    ];
  }

  CapsuleLockKind? _kindAt(HistoryView view, int tab) {
    final kinds = _tabs(view);
    return tab < kinds.length ? kinds[tab] : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return HistoryScaffold(
      title: l10n.historyWaitingTitle,
      scope: (view) => _of(view, _kind),
      tabScope: (view, tab) => _of(view, _kindAt(view, tab)),
      tabBody: (context, view, tab) => _page(context, view, _kindAt(view, tab)),
      tabs: (view) {
        final kinds = _tabs(view);
        // One kind only: "All" and it would be the same list.
        if (kinds.length < 3) return null;
        return HistoryTabs(
          labels: [
            for (final kind in kinds) kind?.label(l10n) ?? l10n.historyChipAll,
          ],
          selected: kinds.indexOf(_kind),
          onChanged: (i) => setState(() => _kind = kinds[i]),
        );
      },
      body: (context, view) => _page(context, view, _kind),
    );
  }

  Widget _page(BuildContext context, HistoryView view, CapsuleLockKind? lock) {
    final l10n = context.l10n;
    if (view.index.waiting.isEmpty) return const GoneFromHistory();
    final here = context.select<CurrentLocation, GeoPosition?>(
      (l) => l.position,
    );
    final waiting = _of(view, lock);
    List<Capsule> group(WaitingGroup group) {
      final capsules = [
        for (final c in waiting)
          if (WaitingGroup.of(c, view.now) == group) c,
      ];
      if (group == WaitingGroup.whenThere && here != null) {
        double far(Capsule c) =>
            HistoryController.distanceMeters(here, c.location) ??
            double.infinity;
        capsules.sort((a, b) => far(a).compareTo(far(b)));
      }
      return capsules;
    }

    final sides = EdgeInsets.only(
      left: view.padding.left,
      right: view.padding.right,
    );
    return CustomScrollView(
      clipBehavior: Clip.none,
      slivers: [
        SliverToBoxAdapter(child: SizedBox(height: view.padding.top)),
        if (waiting.isEmpty)
          SliverPadding(
            padding: sides.copyWith(top: 12),
            sliver: SliverToBoxAdapter(
              child: EmptyStateV2(
                iconPath: AppIcons.profileFriendSearch,
                title: l10n.historyNoMatches,
                hint: l10n.historyNoMatchesSubtitle,
              ),
            ),
          ),
        for (final (kind, label) in [
          (WaitingGroup.thisWeek, l10n.historyWaitingThisWeek),
          (WaitingGroup.thisMonth, l10n.historyWaitingThisMonth),
          (WaitingGroup.later, l10n.historyWaitingLater),
          (WaitingGroup.whenThere, l10n.historyWaitingWhenThere),
        ])
          if (group(kind) case final capsules when capsules.isNotEmpty) ...[
            SliverPadding(
              padding: sides,
              sliver: SliverToBoxAdapter(
                child: HistoryLabel(
                  '$label · ${capsules.length}',
                  note: kind == WaitingGroup.whenThere && here != null
                      ? l10n.historyNearestFirst
                      : null,
                ),
              ),
            ),
            SliverPadding(
              padding: sides,
              sliver: CapsuleRowsSliver(
                count: capsules.length,
                rowBuilder: (context, i) => view.row(capsules[i]),
              ),
            ),
          ],
        SliverToBoxAdapter(child: SizedBox(height: view.padding.bottom)),
      ],
    );
  }
}
