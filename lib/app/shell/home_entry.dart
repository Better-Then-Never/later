import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/assets/app_assets.dart';
import '../../shared/widgets/splash_logo.dart';

/// Whether the map has drawn everything it has for this start: its streets
/// and every pin. Set by the map; watched by [HomeEntry].
abstract final class HomeReady {
  static final mapDrawn = ValueNotifier<bool>(false);
}

/// The way into the app after signing in (owner, 4 Dec): the home screen
/// is not shown half made, its map blank and its pins still coming. It
/// loads under a curtain that looks like the launch screen (same colour,
/// the globe in the same place, now with its hand going round), and when
/// the map has drawn (or after [atLatest], so a slow network never keeps
/// anyone out) the curtain opens from the middle.
///
/// [atLatest] covers a first start on a phone: up to five seconds for the
/// first location fix (MapController.start), then the map's first tiles.
/// Usually the map is drawn well before it.
///
/// Only with [curtain]: the first entry after a sign-in. An ordinary start
/// of a signed-in app has its own, faster path (docs/map/COLD_START.md)
/// and shows [child] at once.
class HomeEntry extends StatefulWidget {
  const HomeEntry({
    super.key,
    required this.child,
    required this.curtain,
    this.atLeast = const Duration(milliseconds: 700),
    this.atLatest = const Duration(seconds: 8),
  });

  final Widget child;
  final bool curtain;

  /// The curtain stays at least this long, so it is never a flash.
  final Duration atLeast;

  /// It opens at the latest after this long, loaded or not.
  final Duration atLatest;

  @override
  State<HomeEntry> createState() => _HomeEntryState();
}

class _HomeEntryState extends State<HomeEntry>
    with SingleTickerProviderStateMixin {
  /// 0 closed, 1 fully open.
  late final AnimationController _open;
  late bool _shown = widget.curtain;
  Timer? _least;
  Timer? _latest;
  bool _leastPassed = false;
  bool _opening = false;

  @override
  void initState() {
    super.initState();
    _open = AnimationController(vsync: this);
    if (!_shown) return;
    HomeReady.mapDrawn
      ..value = false
      ..addListener(_maybeOpen);
    _least = Timer(widget.atLeast, () {
      _leastPassed = true;
      _maybeOpen();
    });
    _latest = Timer(widget.atLatest, _openNow);
  }

  @override
  void dispose() {
    HomeReady.mapDrawn.removeListener(_maybeOpen);
    _least?.cancel();
    _latest?.cancel();
    _open.dispose();
    super.dispose();
  }

  void _maybeOpen() {
    if (_leastPassed && HomeReady.mapDrawn.value) _openNow();
  }

  Future<void> _openNow() async {
    if (_opening || !mounted) return;
    _opening = true;
    _least?.cancel();
    _latest?.cancel();
    final duration = AppMotion.of(context, AppMotion.entry);
    if (duration == Duration.zero) {
      _open.value = 1;
    } else {
      await _open.animateTo(
        1,
        duration: duration,
        curve: AppMotion.emphasizedCurve,
      );
    }
    if (mounted) setState(() => _shown = false);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final ground = Theme.of(context).brightness == Brightness.dark
        ? AppColors.mapGroundDark
        : AppColors.mapGroundLight;
    // Always the same shape, with or without the curtain: the home screen
    // keeps its place in the tree (and its map) when the curtain goes.
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        // Nothing under the curtain takes a tap.
        if (_shown)
          AbsorbPointer(
            child: AnimatedBuilder(
              animation: _open,
              builder: (context, child) =>
                  ClipPath(clipper: _Opening(_open.value), child: child),
              child: ColoredBox(
                color: ground,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Where the launch picture's globe is, and its size: the
                    // still one at once, the moving one over it once decoded,
                    // so nothing jumps or blinks coming from the splash.
                    Image.asset(
                      AppAnimations.laterLogoStill,
                      width: SplashLogo.width,
                      gaplessPlayback: true,
                    ),
                    Semantics(
                      label: context.l10n.commonLoading,
                      child: Image.asset(
                        AppAnimations.laterLogoLoading,
                        width: SplashLogo.width,
                        gaplessPlayback: true,
                      ),
                    ),
                    Align(
                      alignment: const Alignment(0, 0.32),
                      child: Text(
                        context.l10n.authEntering,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.body.copyWith(
                          fontSize: 16,
                          height: 1.25,
                          decoration: TextDecoration.none,
                          color: palette.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// The curtain with a round hole growing from its middle: at 0 whole, at
/// 1 gone. Clipped, not faded: no see-through layer over the map.
class _Opening extends CustomClipper<Path> {
  const _Opening(this.open);

  final double open;

  @override
  Path getClip(Size size) {
    final whole = Path()..addRect(Offset.zero & size);
    if (open <= 0) return whole;
    final reach = math.sqrt(
      size.width * size.width + size.height * size.height,
    );
    final hole = Path()
      ..addOval(
        Rect.fromCircle(
          center: size.center(Offset.zero),
          radius: reach / 2 * open,
        ),
      );
    return Path.combine(PathOperation.difference, whole, hole);
  }

  @override
  bool shouldReclip(_Opening oldClipper) => oldClipper.open != open;
}
