import '../../passport/passport_book.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart' as ml;
import 'package:provider/provider.dart';

import '../../../app/session/session_controller.dart';
import '../../../app/shell/selected_page.dart';
import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/v2/card_v2.dart';
import '../../history/own_capsules_store.dart';
import '../../world/world_page.dart';

/// Places on the profile (Profile v4, Figma 7182:4354): a small still map
/// of where the user's capsules are (a tap opens the map), and the
/// Passport row (countries and towns; a tap opens the Passport).
class ProfilePlacesCard extends StatelessWidget {
  const ProfilePlacesCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final session = context.read<SessionController>();
    final (countries, towns) = context.select<SessionController, (int, int)>(
      (s) => (s.profile?.stats.countries ?? 0, s.profile?.stats.cities ?? 0),
    );
    // Where the user's own capsules are, newest first (a string: selected
    // values are compared by what they hold).
    final uid = session.uid;
    final own = context.select<OwnCapsulesStore, String>(
      (s) => [
        for (final c in s.capsules)
          if (c.ownerId == uid && c.location != null)
            '${c.location!.latitude},${c.location!.longitude},${c.color.name}',
      ].join(';'),
    );
    final spots = [
      for (final part in own.split(';'))
        if (part.split(',') case [final lat, final lng, final colour])
          (double.parse(lat), double.parse(lng), colour),
    ];
    // "Warszawa · 19 capsules" when they are all in one town.
    final townNames = context.select<OwnCapsulesStore, String>(
      (s) => {
        for (final c in s.capsules)
          if (c.ownerId == uid && c.location != null) c.placeName?.trim() ?? '',
      }.join('\n'),
    );
    final count = l10n.profileCapsulesCount(spots.length);
    final label = townNames.isEmpty || townNames.contains('\n')
        ? count
        : '$townNames · $count';
    // The Passport grows out of this card (docs/passport/SPEC.md).
    const passport = 'passport-places';
    return PassportSource(
      tag: passport,
      child: CardV2(
        child: Column(
          children: [
            Semantics(
              button: true,
              label: l10n.profileOpenMap,
              child: GestureDetector(
                onTap: () => selectedPageNotifier.value = AppTabs.map,
                child: SizedBox(
                  height: 132,
                  width: double.infinity,
                  child: spots.isEmpty
                      ? const _DrawnMap(colours: [])
                      : _PlacesMap(spots: spots, label: label),
                ),
              ),
            ),
            RowV2(
              // Green like the other rows' icons (owner, 3 Dec).
              leading: Image.asset(
                AppIcons.capsuleLocation,
                width: 28,
                height: 28,
                color: AppColors.brandGreen,
              ),
              title: l10n.worldTitle,
              subtitle: countries == 0
                  ? l10n.profileStampsHint
                  : l10n.profileCountriesTowns(
                      l10n.profileCountries(countries),
                      l10n.profileTowns(towns),
                    ),
              onTap: () {
                final uid = session.uid;
                if (uid == null) return;
                Navigator.of(
                  context,
                ).push(WorldPage.route(uid: uid, heroTag: passport));
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// The user's own places (the owner chose it from mock-ups, 13 Dec,
/// variant B): the app's map, still, framed to hold all of the user's
/// capsules, with a pin where they really are. Capsules that would stand
/// on top of each other at this size share one pin with their number on it
/// (a town's worth of them, or a whole country's when the map holds two
/// continents). It takes no touch: a tap on the card opens the big map.
class _PlacesMap extends StatelessWidget {
  const _PlacesMap({required this.spots, required this.label});

  /// Latitude, longitude and colour of each capsule, newest first.
  final List<(double, double, String)> spots;

  /// "Warszawa · 19 capsules".
  final String label;

  static const _pin = 30.0;

  /// Pins nearer than this (dp) become one.
  static const _together = 26.0;

  /// The pins for [spots] (where each is on the card, newest first): the
  /// newest capsule of each group gives the place and the colour.
  @visibleForTesting
  static List<({Offset at, String colour, int count})> pinsFor(
    List<Offset> spots,
    List<String> colours,
  ) {
    final groups = <({Offset at, String colour, int count})>[];
    for (var i = 0; i < spots.length; i++) {
      final near = groups.indexWhere(
        (g) => (g.at - spots[i]).distance < _together,
      );
      if (near < 0) {
        groups.add((at: spots[i], colour: colours[i], count: 1));
      } else {
        final g = groups[near];
        groups[near] = (at: g.at, colour: g.colour, count: g.count + 1);
      }
    }
    return groups;
  }

  /// MapLibre's world is 512 dp wide at zoom 0.
  static const _world = 512.0;

  static Offset _mercator(double latitude, double longitude) {
    final lat = latitude.clamp(-85.0, 85.0) * math.pi / 180;
    return Offset(
      (longitude + 180) / 360,
      (1 - math.log(math.tan(lat) + 1 / math.cos(lat)) / math.pi) / 2,
    );
  }

  /// The camera that holds [points] (in the world's own 0..1) inside
  /// [size], with room for a pin above each: its centre and its zoom.
  @visibleForTesting
  static (Offset, double) frame(List<Offset> points, Size size) {
    var box = Rect.fromPoints(points.first, points.first);
    for (final p in points) {
      box = box.expandToInclude(Rect.fromPoints(p, p));
    }
    // A pin stands above its spot; the label lies along the bottom.
    const side = _pin / 2 + 8, top = _pin + 6, bottom = 30.0;
    final wide = math.max(40.0, size.width - 2 * side);
    final high = math.max(30.0, size.height - top - bottom);
    final zoom = math
        .min(
          box.width <= 0 ? 99.0 : _log2(wide / (box.width * _world)),
          box.height <= 0 ? 99.0 : _log2(high / (box.height * _world)),
        )
        // One spot, or a few doors apart: the town round it, not a wall.
        // Out to the whole world when the capsules are oceans apart.
        .clamp(0.0, 12.5);
    final scale = _world * math.pow(2, zoom);
    return (box.center.translate(0, -(top - bottom) / 2 / scale), zoom);
  }

  static double _log2(double x) => math.log(x) / math.ln2;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final ground = palette.isDark
        ? AppColors.mapGroundDark
        : AppColors.mapGroundLight;
    return LayoutBuilder(
      builder: (context, c) {
        final size = Size(c.maxWidth, c.maxHeight);
        final points = [for (final s in spots) _mercator(s.$1, s.$2)];
        final (centre, zoom) = frame(points, size);
        final scale = _world * math.pow(2, zoom);
        Offset at(Offset p) =>
            (p - centre) * scale.toDouble() + size.center(Offset.zero);
        // Latitude of the centre back from the world's 0..1.
        final latitude =
            math.atan(_sinh(math.pi * (1 - 2 * centre.dy))) * 180 / math.pi;
        final longitude = centre.dx * 360 - 180;
        // The pins from north to south: a nearer one over a farther one.
        final pins = pinsFor(
          [for (final p in points) at(p)],
          [for (final s in spots) s.$3],
        )..sort((a, b) => a.at.dy.compareTo(b.at.dy));
        return Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned.fill(child: ColoredBox(color: ground)),
            // The map itself: one still view, rebuilt only when the frame
            // changes. It never takes a touch.
            Positioned.fill(
              child: IgnorePointer(
                child: ml.MapLibreMap(
                  key: ValueKey(
                    '${latitude.toStringAsFixed(4)} '
                    '${longitude.toStringAsFixed(4)} '
                    '${zoom.toStringAsFixed(2)} ${palette.isDark}',
                  ),
                  styleString: palette.isDark
                      ? AppMapStyles.dark
                      : AppMapStyles.light,
                  foregroundLoadColor: ground,
                  initialCameraPosition: ml.CameraPosition(
                    target: ml.LatLng(latitude, longitude),
                    zoom: zoom,
                  ),
                  compassEnabled: false,
                  rotateGesturesEnabled: false,
                  scrollGesturesEnabled: false,
                  zoomGesturesEnabled: false,
                  tiltGesturesEnabled: false,
                  doubleClickZoomEnabled: false,
                  dragEnabled: false,
                  annotationOrder: const [],
                  // MapLibre's own (i) is moved off the map, as on the big
                  // one; the credit is written below.
                  attributionButtonPosition:
                      ml.AttributionButtonPosition.bottomLeft,
                  attributionButtonMargins: const math.Point(-400, -400),
                ),
              ),
            ),
            for (final pin in pins)
              Positioned(
                left: pin.at.dx - _pin / 2,
                top: pin.at.dy - _pin * 0.88,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Image.asset(
                      AppIcons.mapPin(pin.colour),
                      width: _pin,
                      height: _pin,
                    ),
                    // How many capsules stand here.
                    if (pin.count > 1)
                      Positioned(
                        right: -7,
                        top: -6,
                        child: Container(
                          constraints: const BoxConstraints(minWidth: 18),
                          height: 18,
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: palette.textPrimary,
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: palette.surface,
                              width: 1.5,
                            ),
                          ),
                          child: Text(
                            '${pin.count}',
                            style: AppTextStyles.body.copyWith(
                              fontSize: 11,
                              height: 1,
                              fontWeight: FontWeight.bold,
                              color: palette.surface,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            Positioned(
              left: 10,
              bottom: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: palette.shadowCard,
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  label,
                  style: AppTextStyles.body.copyWith(
                    fontSize: 12,
                    height: 1.25,
                    fontWeight: FontWeight.bold,
                    color: palette.textPrimary,
                  ),
                ),
              ),
            ),
            // The map's credit, seen without a touch
            // (docs/map/ATTRIBUTION.md).
            Positioned(
              right: 8,
              bottom: 6,
              child: Text(
                '© OpenStreetMap',
                style: AppTextStyles.body.copyWith(
                  fontSize: 9,
                  height: 1.2,
                  color: palette.textSecondary,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  static double _sinh(double x) => (math.exp(x) - math.exp(-x)) / 2;
}

/// A drawn map (ground, a few streets, a park) for someone with no capsule
/// on the map yet.
class _DrawnMap extends StatelessWidget {
  const _DrawnMap({required this.colours});

  final List<String> colours;

  /// Where the pins stand, as fractions of the map (from the design).
  static const _spots = [
    Offset(0.16, 0.38),
    Offset(0.41, 0.63),
    Offset(0.56, 0.24),
    Offset(0.76, 0.71),
    Offset(0.93, 0.31),
  ];

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return LayoutBuilder(
      builder: (context, c) => Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _StreetsPainter(
                ground: palette.isDark
                    ? AppColors.mapGroundDark
                    : AppColors.mapGroundLight,
                street: palette.surface,
              ),
            ),
          ),
          for (final (i, colour) in colours.indexed)
            Positioned(
              left: _spots[i].dx * c.maxWidth - 14,
              top: _spots[i].dy * c.maxHeight - 14,
              child: Image.asset(
                AppIcons.mapPin(colour),
                width: 28,
                height: 28,
              ),
            ),
        ],
      ),
    );
  }
}

class _StreetsPainter extends CustomPainter {
  _StreetsPainter({required this.ground, required this.street});

  final Color ground;
  final Color street;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = ground);
    final park = Paint()..color = AppColors.brandGreen.withValues(alpha: 0.3);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.64, h * 0.42, w * 0.21, h * 0.38),
        const Radius.circular(12),
      ),
      park,
    );
    final road = Paint()..color = street;
    canvas
      ..drawRect(Rect.fromLTWH(0, h * 0.33, w, 7), road)
      ..drawRect(Rect.fromLTWH(0, h * 0.81, w, 9), road)
      ..drawRect(Rect.fromLTWH(w * 0.21, 0, 7, h), road)
      ..drawRect(Rect.fromLTWH(w * 0.6, 0, 9, h), road)
      ..drawRect(Rect.fromLTWH(w * 0.82, 0, 6, h), road);
  }

  @override
  bool shouldRepaint(_StreetsPainter old) =>
      old.ground != ground || old.street != street;
}
