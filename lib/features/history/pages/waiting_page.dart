import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n.dart';
import '../../../data/models/capsule.dart';
import '../../../data/models/geo_position.dart';
import '../../../shared/widgets/app_segmented_tabs.dart';
import '../../../shared/widgets/v2/empty_state_v2.dart';
import '../../map/current_location.dart';
import '../capsule_labels.dart';
import '../history_controller.dart';
import '../history_index.dart';
import '../history_scaffold.dart';
import '../widgets/history_sections.dart';
import 'month_page.dart';

/// Every waiting capsule (Figma page 22, "All waiting"): by how soon it
/// opens (this week, this month, later), then those that only wait for the
/// user to be there, the nearest first. Chips keep one kind of lock. A
/// group shows two and offers the rest.
class WaitingPage extends StatefulWidget {
  const WaitingPage({super.key});

  /// How many rows a group shows before "Show all".
  static const shown = 2;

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
  final _open = <WaitingGroup>{};

  List<Capsule> _of(HistoryView view) => [
    for (final c in view.index.waiting)
      if (_kind == null || CapsuleLockKind.of(c) == _kind) c,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return HistoryScaffold(
      title: l10n.historyWaitingTitle,
      scope: _of,
      chips: (context, view) {
        final waiting = view?.index.waiting ?? const <Capsule>[];
        int count(CapsuleLockKind? kind) => kind == null
            ? waiting.length
            : waiting.where((c) => CapsuleLockKind.of(c) == kind).length;
        // "All", and the kinds of lock that some capsule has.
        final kinds = [
          for (final kind in _kinds)
            if (kind == null || kind == _kind || count(kind) > 0) kind,
        ];
        return AppSegmentedTabs(
          labels: [
            for (final kind in kinds)
              l10n.historyChipCount(
                kind?.label(l10n) ?? l10n.historyChipAll,
                count(kind),
              ),
          ],
          selected: kinds.indexOf(_kind),
          onChanged: (i) => setState(() => _kind = kinds[i]),
        );
      },
      body: (context, view) {
        if (view.index.waiting.isEmpty) return const GoneFromHistory();
        final here = context.select<CurrentLocation, GeoPosition?>(
          (l) => l.position,
        );
        final waiting = _of(view);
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

        return ListView(
          padding: view.padding,
          children: [
            if (waiting.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: EmptyStateV2(
                  iconPath: AppIcons.profileFriendSearch,
                  title: l10n.historyNoMatches,
                  hint: l10n.historyNoMatchesSubtitle,
                ),
              ),
            for (final (kind, label) in [
              (WaitingGroup.thisWeek, l10n.historyWaitingThisWeek),
              (WaitingGroup.thisMonth, l10n.historyWaitingThisMonth),
              (WaitingGroup.later, l10n.historyWaitingLater),
              (WaitingGroup.whenThere, l10n.historyWaitingWhenThere),
            ])
              if (group(kind) case final capsules when capsules.isNotEmpty) ...[
                HistoryLabel(
                  '$label · ${capsules.length}',
                  note: kind == WaitingGroup.whenThere && here != null
                      ? l10n.historyNearestFirst
                      : null,
                ),
                CapsuleRowsCard(
                  rows: [
                    for (final c
                        in _open.contains(kind)
                            ? capsules
                            : capsules.take(WaitingPage.shown))
                      view.row(c),
                  ],
                  more:
                      capsules.length > WaitingPage.shown &&
                          !_open.contains(kind)
                      ? l10n.historyShowAll(capsules.length)
                      : null,
                  onMore: () => setState(() => _open.add(kind)),
                ),
              ],
          ],
        );
      },
    );
  }
}
