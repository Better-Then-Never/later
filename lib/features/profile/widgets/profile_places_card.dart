import '../../passport/passport_book.dart';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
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

/// Places on the profile (Profile v4, Figma 7182:4354): the world in dots,
/// green where the user has left capsules (a tap opens the map), and the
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
    // Where the user's own capsules are, as cells of the world's dots
    // (a string: selected values are compared by what they hold).
    final uid = session.uid;
    final cells = context.select<OwnCapsulesStore, String>(
      (s) => ({
        for (final c in s.capsules)
          if (c.ownerId == uid && c.location != null)
            ?WorldDots.cellOf(c.location!.latitude, c.location!.longitude),
      }.toList()..sort()).join(','),
    );
    final visited = {
      for (final cell in cells.split(','))
        if (cell.isNotEmpty) int.parse(cell),
    };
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
                  child: _WorldMap(visited: visited, countries: countries),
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

/// The world in dots; the dots where the user has left capsules are green
/// (Figma-free: the owner chose it from mock-ups, 13 Dec, variant D "the
/// scratch map"). It grows with every new place, like the Passport under
/// it.
class _WorldMap extends StatelessWidget {
  const _WorldMap({required this.visited, required this.countries});

  /// The cells with a capsule in them ([WorldDots.cellOf]).
  final Set<int> visited;
  final int countries;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Stack(
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _WorldPainter(
                visited: visited,
                ground: palette.isDark
                    ? AppColors.mapGroundDark
                    : AppColors.mapGroundLight,
                land: palette.textTertiary.withValues(alpha: 0.55),
                been: AppColors.brandGreen,
              ),
            ),
          ),
        ),
        if (countries > 0)
          Positioned(
            left: 10,
            bottom: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
                context.l10n.profileCountriesOfWorld(countries),
                style: AppTextStyles.body.copyWith(
                  fontSize: 12,
                  height: 1.25,
                  fontWeight: FontWeight.bold,
                  color: palette.textPrimary,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// The land of the world as a grid of dots: 72 columns of 5° from 180° W,
/// 28 rows of 5° from 85° N down to 55° S. Drawn by hand, coarse on
/// purpose: it is a picture of the world, not a map to read.
abstract final class WorldDots {
  static const columns = 72;
  static const rows = 28;
  static const _step = 5.0;

  static const land = [
    '..................#############.........................................',
    '............#########.##########......####.....###.....###..............',
    '...####....##########...########........##....##.#################......',
    '..######################.#######......##################################',
    '..###############...###...##...##....###################################',
    '...###..#########...####..........##.###########################...##...',
    '..........###############.........##.###########################...#....',
    '...........##############..........##############################.......',
    '...........#############..........########..##.################.#.......',
    '...........##########.............#####.######.###############.#........',
    '............#########.............##########################..#.........',
    '.............####..#.............###########################............',
    '....#.........###.###............##########.####..#########.............',
    '...............####..#...........##############...###..###..#...........',
    '..................#..###.........#############.....#....##..#...........',
    '...................#######.......#############.....#....#..##...........',
    '....................######............#######..........##.####..........',
    '....................#########.........######............#.#.#.####......',
    '....................#########.........######.............####..###......',
    '....................#########.........######.................##.#.......',
    '.....................#######..........######.#..............#####.......',
    '......................######...........####..#.............#######......',
    '......................####.............####................########.....',
    '......................####.............###.................########.....',
    '.....................####......................................###.....#',
    '.....................##..........................................#....#.',
    '.....................##..............................................#..',
    '.....................##.................................................',
  ];

  /// The cell [latitude], [longitude] falls in (row * columns + column);
  /// null beyond the rows (the poles).
  static int? cellOf(double latitude, double longitude) {
    final row = ((85 - latitude) / _step).floor();
    if (row < 0 || row >= rows) return null;
    final column = (((longitude + 180) % 360) / _step).floor() % columns;
    return row * columns + column;
  }

  static bool isLand(int row, int column) =>
      row >= 0 &&
      row < rows &&
      land[row].codeUnitAt((column + columns) % columns) == 0x23;
}

class _WorldPainter extends CustomPainter {
  _WorldPainter({
    required this.visited,
    required this.ground,
    required this.land,
    required this.been,
  });

  final Set<int> visited;
  final Color ground;
  final Color land;
  final Color been;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = ground);
    // The whole world in view, with a little air round it.
    const pad = 10.0;
    final cell = math.min(
      (size.width - 2 * pad) / WorldDots.columns,
      (size.height - 2 * pad) / WorldDots.rows,
    );
    final left = (size.width - cell * WorldDots.columns) / 2;
    final top = (size.height - cell * WorldDots.rows) / 2;
    Offset centre(int row, int column) =>
        Offset(left + (column + 0.5) * cell, top + (row + 0.5) * cell);

    // Around a place the user has been, the land is green too, softly.
    final near = <int>{};
    for (final v in visited) {
      final row = v ~/ WorldDots.columns, column = v % WorldDots.columns;
      for (var dr = -1; dr <= 1; dr++) {
        for (var dc = -1; dc <= 1; dc++) {
          final r = row + dr;
          final c = (column + dc + WorldDots.columns) % WorldDots.columns;
          if (WorldDots.isLand(r, c)) near.add(r * WorldDots.columns + c);
        }
      }
    }
    final grey = Paint()..color = land;
    final soft = Paint()..color = been.withValues(alpha: 0.55);
    final green = Paint()..color = been;
    for (var row = 0; row < WorldDots.rows; row++) {
      for (var column = 0; column < WorldDots.columns; column++) {
        final id = row * WorldDots.columns + column;
        if (visited.contains(id)) continue;
        if (!WorldDots.isLand(row, column)) continue;
        canvas.drawCircle(
          centre(row, column),
          cell * 0.33,
          near.contains(id) ? soft : grey,
        );
      }
    }
    // The places themselves on top, a little bigger (an island too small
    // for the grid still shows).
    for (final v in visited) {
      canvas.drawCircle(
        centre(v ~/ WorldDots.columns, v % WorldDots.columns),
        cell * 0.5,
        green,
      );
    }
  }

  @override
  bool shouldRepaint(_WorldPainter old) =>
      old.ground != ground ||
      old.land != land ||
      old.been != been ||
      !setEquals(old.visited, visited);
}
