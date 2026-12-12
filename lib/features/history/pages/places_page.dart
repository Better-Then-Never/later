import '../../../app/router/icon_reveal_route.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/capsule.dart';
import '../../../data/models/geo_position.dart';
import '../../../data/services/geocoding_service.dart';
import '../../../data/services/location_service.dart';
import '../../../shared/widgets/pill_v2.dart';
import '../../../shared/widgets/v2/card_v2.dart';
import '../../../shared/widgets/v2/empty_state_v2.dart';
import '../../map/current_location.dart';
import '../history_scaffold.dart';
import '../places/history_places.dart';
import '../widgets/history_capsule_row.dart';
import '../widgets/history_sections.dart';
import 'town_page.dart';

enum _Chip { all, near, waiting, favourites }

/// "My places" (Figma page 22, "My places (the pin button)"): the capsules
/// by where they were left. The nearest towns first as cards (photos, the
/// places inside, how far), then the rest as a list. Without the phone's
/// location the towns with the most capsules come first, and a card offers
/// to turn it on.
class PlacesPage extends StatefulWidget {
  const PlacesPage({super.key});

  /// Towns shown as cards, and rows of the list before "Show all".
  static const cards = 3;
  static const rows = 3;

  /// "Near me": capsules this close, in metres.
  static const near = 5000.0;

  /// "18 km", "350 m": how far a town is.
  static String distance(double metres, AppLocalizations l10n) {
    if (metres < 1000) {
      return l10n.historyDistanceMetres(((metres / 10).round() * 10).toInt());
    }
    final km = metres / 1000;
    return l10n.historyDistanceKm(
      NumberFormat(km < 10 ? '#,##0.0' : '#,##0', l10n.localeName).format(km),
    );
  }

  @override
  State<PlacesPage> createState() => _PlacesPageState();
}

class _PlacesPageState extends State<PlacesPage> {
  _Chip _chip = _Chip.all;
  bool _allTowns = false;

  /// The town the phone is in, by the geocoder, and where it was asked.
  String? _hereTown;
  String? _askedFor;

  /// Asks which town [here] is in, once per ~1 km.
  void _findTown(GeoPosition here) {
    final key =
        '${here.latitude.toStringAsFixed(2)},'
        '${here.longitude.toStringAsFixed(2)}';
    if (key == _askedFor) return;
    _askedFor = key;
    final GeocodingService geocoding;
    try {
      geocoding = context.read<GeocodingService>();
    } on ProviderNotFoundException {
      return;
    }
    unawaited(
      geocoding.placeName(here).then((name) {
        if (mounted && name != _hereTown) setState(() => _hereTown = name);
      }),
    );
  }

  List<Capsule> _kept(HistoryView view, GeoPosition? here, _Chip chip) => [
    for (final c in view.index.capsules)
      if (switch (chip) {
        _Chip.all => true,
        _Chip.near =>
          here != null &&
              c.location != null &&
              here.distanceTo(c.location!) <= PlacesPage.near,
        _Chip.waiting => !view.mayOpen(c),
        _Chip.favourites => view.favorites.isFavorite(c.id),
      })
        c,
  ];

  GeoPosition? _here(BuildContext context) {
    try {
      return Provider.of<CurrentLocation>(context, listen: false).position;
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return HistoryScaffold(
      title: l10n.historyPlacesTitle,
      canGoBack: false,
      leading: (context, _) => HistoryHeaderIcon(
        label: l10n.historyByTime,
        onTap: () => Navigator.of(context).maybePop(),
        child: RevealIconMorph(
          from: Image.asset(AppIcons.capsuleLocation, width: 24, height: 24),
          to: Image.asset(AppIcons.capsuleTimer, width: 24, height: 24),
        ),
      ),
      scope: (view) => _kept(view, _here(context), _chip),
      tabScope: (view, tab) => _kept(view, _here(context), _Chip.values[tab]),
      tabBody: (context, view, tab) => _body(context, view, _Chip.values[tab]),
      tabs: (view) => HistoryTabs(
        labels: [
          l10n.historyChipAll,
          l10n.historyChipNearMe,
          l10n.historyWaitingTitle,
          l10n.historyChipFavourites,
        ],
        selected: _chip.index,
        onChanged: (i) => setState(() => _chip = _Chip.values[i]),
      ),
      body: (context, view) => _body(context, view, _chip),
    );
  }

  Widget _body(BuildContext context, HistoryView view, _Chip chip) {
    final l10n = context.l10n;
    GeoPosition? here;
    try {
      here = context.select<CurrentLocation, GeoPosition?>((l) => l.position);
    } on ProviderNotFoundException {
      here = null;
    }
    if (here != null) {
      final at = here;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _findTown(at);
      });
    }
    final places = chip == _Chip.all
        ? view.places
        : PlacesIndex.of(
            _kept(view, here, chip),
            nameOf: view.placeNames?.nameOf,
          );
    final only = switch (chip) {
      _Chip.waiting => TownOnly.waiting,
      _Chip.favourites => TownOnly.favourites,
      _Chip.all || _Chip.near => null,
    };
    final towns = [...places.towns];
    final far = <HistoryTownPlaces, double>{};
    if (here != null) {
      for (final town in towns) {
        far[town] = town.distanceFrom(here) ?? double.infinity;
      }
      towns.sort((a, b) => far[a]!.compareTo(far[b]!));
    }
    final cards = towns.take(PlacesPage.cards).toList();
    final rest = towns.skip(PlacesPage.cards).toList();
    final listed = _allTowns ? rest : rest.take(PlacesPage.rows).toList();

    /// The user is in [town]: the phone says so, or a capsule is close.
    bool isHere(HistoryTownPlaces town) =>
        here != null &&
        (town.name == _hereTown || (far[town] ?? double.infinity) <= 1500);

    /// "18 km"; null when the phone's place or the town's is unknown.
    String? away(HistoryTownPlaces town) {
      final metres = far[town];
      return metres == null || !metres.isFinite
          ? null
          : PlacesPage.distance(metres, l10n);
    }

    return ListView(
      clipBehavior: Clip.none,
      padding: view.padding,
      children: [
        if (here == null) ...[
          const SizedBox(height: 12),
          const _LocationOffCard(),
        ],
        if (towns.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: EmptyStateV2(
              iconPath: AppIcons.capsuleLocation,
              title: l10n.historyNothingNear,
            ),
          )
        else
          // No "Nearest first" before it (owner, 12 Dec): the distances on
          // the cards say the order.
          HistoryLabel(
            '${l10n.historyPlacesCount(places.placeCount)} '
            '${l10n.historyInTowns(towns.length)}',
          ),
        for (final town in cards) ...[
          _TownCard(
            town: town,
            view: view,
            badge: isHere(town) ? l10n.historyYouAreHere : away(town),
            here: isHere(town),
            only: only,
          ),
          const SizedBox(height: 12),
        ],
        if (rest.isNotEmpty) ...[
          HistoryLabel(
            '${here == null ? l10n.historyOtherTowns : l10n.historyFartherAway}'
            ' · ${l10n.historyTownsCount(rest.length)}',
          ),
          CardV2(
            child: Column(
              children: [
                for (final (i, town) in listed.indexed) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      thickness: 1,
                      indent: 92,
                      color: context.palette.divider,
                    ),
                  _TownRow(
                    town: town,
                    view: view,
                    distance: away(town),
                    only: only,
                  ),
                ],
                if (rest.length > listed.length) ...[
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: context.palette.divider,
                  ),
                  MoreRow(
                    l10n.historyShowAllTowns(towns.length),
                    onTap: () => setState(() => _allTowns = true),
                    arrow: false,
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// "Location is off": what turning it on gives, and the way there.
class _LocationOffCard extends StatelessWidget {
  const _LocationOffCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    return CardV2(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.historyLocationOff,
                  style: AppTextStyles.body.copyWith(
                    fontSize: 16,
                    height: 1.2,
                    fontWeight: FontWeight.bold,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  l10n.historyLocationOffHint,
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
          PillV2(
            label: l10n.historyTurnOn,
            kind: PillV2Kind.soft,
            size: PillV2Size.small,
            onTap: () => context.read<LocationService>().openSettings(),
          ),
        ],
      ),
    );
  }
}

/// How many capsules, places and waiting ones a town has (or how far it
/// is), from the longest wording to the shortest.
List<String> _townLines(
  HistoryTownPlaces town,
  HistoryView view,
  AppLocalizations l10n, {
  String? distance,
}) {
  final waiting = town.capsules.where((c) => !view.mayOpen(c)).length;
  final capsules = l10n.historyCapsulesCount(town.count);
  final places = town.places.length > 1
      ? l10n.historyPlacesCount(town.places.length)
      : null;
  final last =
      distance ?? (waiting > 0 ? l10n.historyWaitingCount(waiting) : null);
  return [
    [capsules, ?places, ?last].join(' · '),
    [capsules, ?places].join(' · '),
    capsules,
  ];
}

/// A near town as a card: its pin and counts, how far it is, four photos,
/// its places as chips, and the way to all of it.
class _TownCard extends StatelessWidget {
  const _TownCard({
    required this.town,
    required this.view,
    required this.badge,
    required this.here,
    required this.only,
  });

  /// The kind the tab keeps to: the town's page keeps to it too.
  final TownOnly? only;

  final HistoryTownPlaces town;
  final HistoryView view;

  /// "You are here" or the distance; null when unknown.
  final String? badge;
  final bool here;

  static const _chips = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final named = [
      for (final p in town.places)
        if (p.name != null) p,
    ];
    void open({String? place}) =>
        view.push(TownPage(town: town.name, place: place, only: only));
    return CardV2(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: Row(
              children: [
                PinCircle(shade: view.places.townShade(town.name)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        town.name,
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
                      FitLine(
                        _townLines(town, view, l10n),
                        style: AppTextStyles.body.copyWith(
                          fontSize: 12,
                          height: 1.2,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (badge case final words?) ...[
                  const SizedBox(width: 8),
                  Container(
                    height: 24,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: here ? AppColors.brandGreen : palette.background,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      words,
                      style: AppTextStyles.body.copyWith(
                        fontSize: 12,
                        height: 1.2,
                        fontWeight: FontWeight.bold,
                        color: here ? AppColors.onAccent : palette.textPrimary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: LayoutBuilder(
              builder: (context, box) {
                const gap = 8.0;
                final side = (box.maxWidth - gap * 3) / 4;
                return Row(
                  children: [
                    for (final (i, c) in town.capsules.take(4).indexed) ...[
                      if (i > 0) const SizedBox(width: gap),
                      view.tile(c, side, radius: 12),
                    ],
                  ],
                );
              },
            ),
          ),
          if (named.length > 1)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              child: Row(
                children: [
                  for (final place in named.take(_chips)) ...[
                    _PlaceChip(
                      label: place.name!,
                      count: '${place.count}',
                      onTap: () => open(place: place.name),
                    ),
                    const SizedBox(width: 6),
                  ],
                  if (town.places.length > _chips)
                    _PlaceChip(
                      label: '+${town.places.length - _chips}',
                      onTap: open,
                    ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          Divider(height: 1, thickness: 1, color: palette.divider),
          MoreRow(l10n.historyShowAllIn(town.count, town.name), onTap: open),
        ],
      ),
    );
  }
}

/// "Stare Miasto 64": a place of a town, on a grey pill.
class _PlaceChip extends StatelessWidget {
  const _PlaceChip({required this.label, required this.onTap, this.count});

  final String label;
  final String? count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 28,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: palette.background,
            borderRadius: BorderRadius.circular(AppRadii.header),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppTextStyles.body.copyWith(
                  fontSize: 12,
                  height: 1.2,
                  fontWeight: FontWeight.bold,
                  color: palette.textPrimary,
                ),
              ),
              if (count case final number?) ...[
                const SizedBox(width: 5),
                Text(
                  number,
                  style: AppTextStyles.body.copyWith(
                    fontSize: 12,
                    height: 1.2,
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A town farther away as a row: three of its photos, its counts and how
/// far it is.
class _TownRow extends StatelessWidget {
  const _TownRow({
    required this.town,
    required this.view,
    required this.distance,
    required this.only,
  });

  final TownOnly? only;

  final HistoryTownPlaces town;
  final HistoryView view;
  final String? distance;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    // The newest on top, the older ones behind it to the left.
    final photos = town.capsules.take(3).toList().reversed.toList();
    return Semantics(
      button: true,
      child: InkWell(
        onTap: () => view.push(TownPage(town: town.name, only: only)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
          child: Row(
            children: [
              SizedBox(
                width: 68,
                height: 44,
                child: IgnorePointer(
                  child: Stack(
                    children: [
                      for (final (i, c) in photos.indexed)
                        Positioned(
                          left: i * 12.0,
                          child: view.tile(c, 44, radius: 8),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      town.name,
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
                    FitLine(
                      _townLines(town, view, l10n, distance: distance),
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
    );
  }
}
