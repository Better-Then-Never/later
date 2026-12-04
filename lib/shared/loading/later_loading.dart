import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/assets/app_assets.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text_styles.dart';
import '../widgets/pill_v2.dart';
import '../widgets/v2/card_v2.dart';

// The app's loading states (Figma "7 · Loading states", the owner's rules,
// 3 Dec 2026). When to show what:
//
// 1. Under 300 ms: nothing (a flash of a loader feels slower than a wait).
// 2. Content with a known shape (profile, lists, chats): skeletons in that
//    shape ([Skeleton] inside a [SkeletonShimmer]), never a loader in the
//    middle of the page.
// 3. Unknown shape, or the app starting: the Later loader at 96 dp, centred
//    ([LaterPageLoader]).
// 4. Inside a button: [LoaderDots] in the button's text colour; the button
//    keeps its size and stays disabled.
// 5. Pull to refresh: the loader at 28 dp in a white disc ([LaterRefresh]).
// 6. Photos: the card's shape in surface-muted with a faint camera, a
//    shimmer; fade the photo in over 150 ms; failed: Tap to retry
//    ([LaterPhoto]).
// 7. After 8 s: one line saying what is slow and a Try again pill
//    ([LaterPageLoader.onRetry]).

/// How long nothing is shown before a loader appears.
const kLoaderDelay = Duration(milliseconds: 300);

/// After this long, a loader says the connection looks slow.
const kLoaderSlowAfter = Duration(seconds: 8);

/// The Later loader's sizes: a whole screen, a section, pull to refresh.
enum LaterLoaderSize {
  screen(96),
  section(48),
  refresh(28);

  const LaterLoaderSize(this.dp);
  final double dp;
}

/// Shows [child] only after [delay] (rule 1); until then an empty box of
/// the same size, so nothing moves when it appears.
class LoadingDelay extends StatefulWidget {
  const LoadingDelay({
    super.key,
    required this.child,
    this.delay = kLoaderDelay,
  });

  final Widget child;
  final Duration delay;

  @override
  State<LoadingDelay> createState() => _LoadingDelayState();
}

class _LoadingDelayState extends State<LoadingDelay> {
  Timer? _timer;
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      _shown = true;
    } else {
      _timer = Timer(widget.delay, () {
        if (mounted) setState(() => _shown = true);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    opacity: _shown ? 1 : 0,
    duration: AppMotion.of(context, AppMotion.fast),
    child: widget.child,
  );
}

/// The Later loader: the globe whose hand goes round (rule 3, 5).
class LaterLoader extends StatelessWidget {
  const LaterLoader({
    super.key,
    this.size = LaterLoaderSize.screen,
    this.delay = kLoaderDelay,
  });

  final LaterLoaderSize size;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final dp = size.dp;
    return Semantics(
      label: context.l10n.commonLoading,
      child: LoadingDelay(
        delay: delay,
        child: Image.asset(
          AppAnimations.laterLogoLoading,
          width: dp,
          height: dp,
          gaplessPlayback: true,
        ),
      ),
    );
  }
}

/// A whole page whose content has no known shape is loading: the loader at
/// 96 dp in the middle; after 8 s, [slowMessage] (or "Still loading. The
/// connection looks slow.") and, with [onRetry], a Try again pill.
class LaterPageLoader extends StatefulWidget {
  const LaterPageLoader({super.key, this.onRetry, this.slowMessage});

  final VoidCallback? onRetry;
  final String? slowMessage;

  @override
  State<LaterPageLoader> createState() => _LaterPageLoaderState();
}

class _LaterPageLoaderState extends State<LaterPageLoader> {
  Timer? _timer;
  bool _slow = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(kLoaderSlowAfter, () {
      if (mounted) setState(() => _slow = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const LaterLoader(),
          // Its room is kept, so the loader never moves when it shows.
          AnimatedOpacity(
            opacity: _slow ? 1 : 0,
            duration: AppMotion.of(context, AppMotion.slow),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(44, 20, 44, 0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.slowMessage ?? l10n.commonSlowLoading,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body.copyWith(
                      fontSize: 15,
                      color: palette.textSecondary,
                    ),
                  ),
                  if (widget.onRetry case final retry?) ...[
                    const SizedBox(height: 12),
                    PillV2(
                      label: l10n.commonRetry,
                      kind: PillV2Kind.soft,
                      onTap: _slow ? retry : null,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A picture while it is being changed (owner, 4 Dec: no grey box, no
/// globe over a photo): the picture itself, the new one as soon as it is
/// picked, under a soft veil with the skeletons' light sweeping over it,
/// and a small white pill with the three dots (and [label]) in the middle.
class PhotoUpdating extends StatelessWidget {
  const PhotoUpdating({super.key, required this.child, this.label});

  /// The picture (or what stands in its place).
  final Widget child;

  /// "Updating…" beside the dots; only the dots without it.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final label = this.label;
    return Stack(
      fit: StackFit.expand,
      children: [
        SkeletonShimmer(
          delay: Duration.zero,
          child: Stack(
            fit: StackFit.expand,
            children: [
              child,
              ColoredBox(color: palette.surface.withValues(alpha: 0.35)),
            ],
          ),
        ),
        Center(child: UpdatingPill(label: label)),
      ],
    );
  }
}

/// The white pill of [PhotoUpdating]: the three dots, and a word.
class UpdatingPill extends StatelessWidget {
  const UpdatingPill({super.key, this.label});

  final String? label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final label = this.label;
    return Semantics(
      liveRegion: true,
      label: label,
      child: Container(
        height: 30,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: palette.surface.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: palette.shadowCard,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const LoaderDots(dot: 5),
            if (label != null) ...[
              const SizedBox(width: 8),
              ExcludeSemantics(
                child: Text(
                  label,
                  style: AppTextStyles.body.copyWith(
                    fontSize: 13,
                    height: 1.2,
                    fontWeight: FontWeight.bold,
                    color: palette.textPrimary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The three Later dots inside a busy button (rule 4): blue, yellow and
/// green, or all in [color] (the button's text colour), going up one after
/// another.
class LoaderDots extends StatefulWidget {
  const LoaderDots({super.key, this.color, this.dot = 6});

  /// One colour for all three; the brand's three colours when null.
  final Color? color;

  /// A dot's size.
  final double dot;

  @override
  State<LoaderDots> createState() => _LoaderDotsState();
}

class _LoaderDotsState extends State<LoaderDots>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: AppMotion.loaderBeat,
  );

  static const _brand = [
    AppColors.capsuleBlue,
    AppColors.placeYellow,
    AppColors.brandGreen,
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      unawaited(_controller.repeat());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.dot;
    return Semantics(
      label: context.l10n.commonLoading,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: d * 0.35),
                child: Transform.translate(
                  offset: Offset(0, -d * 0.6 * _lift(_controller.value, i)),
                  child: Container(
                    width: d,
                    height: d,
                    decoration: BoxDecoration(
                      color: widget.color ?? _brand[i],
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Dot [i]'s lift at [t]: a short hop, each a third of a beat later.
  static double _lift(double t, int i) {
    final x = (t - i * 0.18) % 1.0;
    return x < 0.36 ? math.sin(x / 0.36 * math.pi) : 0;
  }
}

/// A grey block where content will be (rule 2): put several inside one
/// [SkeletonShimmer], in the shape of what is coming.
class Skeleton extends StatelessWidget {
  const Skeleton({
    super.key,
    this.width,
    this.height = 12,
    this.radius = 6,
    this.circle = false,
  });

  final double? width;
  final double height;
  final double radius;
  final bool circle;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: context.palette.skeleton,
      shape: circle ? BoxShape.circle : BoxShape.rectangle,
      borderRadius: circle ? null : BorderRadius.circular(radius),
    ),
  );
}

/// The light that sweeps over skeletons, left to right every 1.2 s (rule 2,
/// 6); shown after the 300 ms delay, still when motion is reduced. Wrap a
/// whole skeleton (a card, a page): one sweep for all of it.
class SkeletonShimmer extends StatefulWidget {
  const SkeletonShimmer({
    super.key,
    required this.child,
    this.delay = kLoaderDelay,
  });

  final Widget child;
  final Duration delay;

  @override
  State<SkeletonShimmer> createState() => _SkeletonShimmerState();
}

class _SkeletonShimmerState extends State<SkeletonShimmer>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: AppMotion.shimmer,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      unawaited(_controller.repeat());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // A light band over whatever is opaque underneath: grey blocks get
    // lighter as it passes, everything keeps its own colour.
    final light = context.palette.surface.withValues(alpha: 0.6);
    final clear = light.withValues(alpha: 0);
    return ExcludeSemantics(
      child: LoadingDelay(
        delay: widget.delay,
        child: AnimatedBuilder(
          animation: _controller,
          child: widget.child,
          builder: (context, child) => ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (bounds) {
              // A band a third of the width, from off the left edge to off
              // the right one.
              final t = _controller.value * 1.6 - 0.3;
              return LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [clear, light, clear],
                stops: [
                  (t - 0.18).clamp(0.0, 1.0),
                  t.clamp(0.0, 1.0),
                  (t + 0.18).clamp(0.0, 1.0),
                ],
              ).createShader(bounds);
            },
            child: child,
          ),
        ),
      ),
    );
  }
}

/// A photo that loads (rule 6): until it is in, its shape in surface-muted
/// with a faint camera and the shimmer; if it fails, the same with "Tap to
/// retry"; once in, it fades in over 150 ms.
class LaterPhoto extends StatefulWidget {
  const LaterPhoto({
    super.key,
    required this.image,
    this.fit = BoxFit.cover,
    this.radius = 0,
    this.width,
    this.height,
    this.camera = true,
    this.placeholder,
  });

  final ImageProvider image;

  /// Shown while it loads instead of the grey card (a smaller copy already
  /// on screen under it, say).
  final Widget? placeholder;
  final BoxFit fit;
  final double radius;
  final double? width;
  final double? height;

  /// The faint camera in the middle (off for small thumbnails).
  final bool camera;

  @override
  State<LaterPhoto> createState() => _LaterPhotoState();
}

class _LaterPhotoState extends State<LaterPhoto> {
  /// Changes on Tap to retry: a fresh load.
  int _attempt = 0;

  Future<void> _retry() async {
    await widget.image.evict();
    if (mounted) setState(() => _attempt++);
  }

  @override
  Widget build(BuildContext context) {
    final photo = Image(
      key: ValueKey(_attempt),
      image: widget.image,
      fit: widget.fit,
      width: widget.width,
      height: widget.height,
      gaplessPlayback: true,
      frameBuilder: (context, child, frame, sync) {
        if (sync) return child;
        return Stack(
          fit: StackFit.passthrough,
          children: [
            if (frame == null)
              Positioned.fill(
                child:
                    widget.placeholder ?? PhotoWaiting(camera: widget.camera),
              ),
            AnimatedOpacity(
              opacity: frame == null ? 0 : 1,
              duration: AppMotion.of(context, AppMotion.fast),
              curve: AppMotion.enter,
              child: child,
            ),
          ],
        );
      },
      errorBuilder: (context, error, stack) =>
          PhotoFailed(camera: widget.camera, onRetry: _retry),
    );
    final sized = SizedBox(
      width: widget.width,
      height: widget.height,
      child: photo,
    );
    if (widget.radius == 0) return sized;
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.radius),
      child: sized,
    );
  }
}

/// A photo's place while it loads: surface-muted, a faint camera (where
/// there is room for one) and the shimmer.
class PhotoWaiting extends StatelessWidget {
  const PhotoWaiting({super.key, this.camera = true});

  final bool camera;

  @override
  Widget build(BuildContext context) => SkeletonShimmer(
    delay: Duration.zero,
    child: Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: context.palette.surfaceMuted),
        if (camera) const _RoomyCamera(),
      ],
    ),
  );
}

/// A photo that could not be loaded: its place with the faint camera and,
/// where there is room, "Tap to retry".
class PhotoFailed extends StatelessWidget {
  const PhotoFailed({super.key, this.camera = true, required this.onRetry});

  final bool camera;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      label: context.l10n.commonTapToRetry,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onRetry,
        child: ColoredBox(
          color: palette.surfaceMuted,
          child: Center(
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Words only where they fit (not on a small thumbnail).
                final roomy =
                    constraints.maxWidth >= 96 && constraints.maxHeight >= 96;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (camera && constraints.maxWidth >= 48)
                      const _FaintCamera(),
                    if (roomy) ...[
                      const SizedBox(height: 10),
                      Text(
                        context.l10n.commonTapToRetry,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.body.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: palette.accentText,
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// The faint camera in the middle, only where it fits (not on a 40 dp
/// thumbnail).
class _RoomyCamera extends StatelessWidget {
  const _RoomyCamera();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) => c.maxWidth >= 48 && c.maxHeight >= 48
        ? const Center(child: _FaintCamera())
        : const SizedBox.shrink(),
  );
}

class _FaintCamera extends StatelessWidget {
  const _FaintCamera();

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: 0.25,
    child: Image.asset(AppIcons.cameraFull, width: 34, height: 28),
  );
}

/// Pull to refresh (rule 5; owner, 3 Dec): pulling moves the list down and
/// the Later loader, 28 dp in a white disc, grows in the gap above it. Let
/// go far enough and the list rests a little lower while [onRefresh] runs;
/// when it is done the loader turns into a green check, then the disc
/// shrinks away and the list goes back up. Not far enough: it springs back.
/// [child] is the scrollable (it scrolls with clamping on every platform, so
/// the pull is the same everywhere).
class LaterRefresh extends StatefulWidget {
  const LaterRefresh({super.key, required this.onRefresh, required this.child});

  final Future<void> Function() onRefresh;
  final Widget child;

  /// How far the list must come down for a let go to refresh.
  static const trigger = 56.0;

  /// Where it rests while refreshing.
  static const rest = 64.0;

  /// The most it comes down.
  static const maxPull = 140.0;

  @override
  State<LaterRefresh> createState() => _LaterRefreshState();
}

enum _RefreshPhase { idle, pulling, loading, done }

class _LaterRefreshState extends State<LaterRefresh>
    with TickerProviderStateMixin {
  /// How far the list is down (dp): follows the finger, then animated.
  late final _offset = AnimationController.unbounded(vsync: this);

  /// The check popping in.
  late final _done = AnimationController(vsync: this, duration: AppMotion.slow);

  _RefreshPhase _phase = _RefreshPhase.idle;
  double _pulled = 0;

  @override
  void dispose() {
    _offset.dispose();
    _done.dispose();
    super.dispose();
  }

  Duration _d(Duration d) => AppMotion.of(context, d);

  /// The finger's travel to the list's: harder the further it goes.
  static double _resist(double pulled) =>
      LaterRefresh.maxPull * (1 - math.exp(-pulled / LaterRefresh.maxPull));

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0) return false;
    if (_phase == _RefreshPhase.loading || _phase == _RefreshPhase.done) {
      return false;
    }
    if (n is OverscrollNotification &&
        n.overscroll < 0 &&
        n.dragDetails != null) {
      _phase = _RefreshPhase.pulling;
      _pulled -= n.overscroll;
      _offset.value = _resist(_pulled);
    } else if (n is ScrollUpdateNotification &&
        n.dragDetails != null &&
        _phase == _RefreshPhase.pulling &&
        (n.scrollDelta ?? 0) > 0) {
      // Pushing back up: the list rises first.
      _pulled = math.max(0, _pulled - n.scrollDelta!);
      _offset.value = _resist(_pulled);
    } else if (n is ScrollEndNotification) {
      unawaited(_release());
    }
    return false;
  }

  Future<void> _release() async {
    if (_phase != _RefreshPhase.pulling) return;
    _pulled = 0;
    if (_offset.value < LaterRefresh.trigger) {
      _phase = _RefreshPhase.idle;
      await _offset.animateTo(
        0,
        duration: _d(AppMotion.emphasized),
        curve: AppMotion.emphasizedCurve,
      );
      return;
    }
    setState(() => _phase = _RefreshPhase.loading);
    // One thing at a time (owner, 3 Dec: after a long pull the list jumped
    // up as the check came): the list glides to its resting gap while the
    // clock goes round, for at least a moment, whatever the load takes.
    final settled = _offset.animateTo(
      LaterRefresh.rest,
      duration: _d(AppMotion.reveal),
      curve: Curves.easeOutCubic,
    );
    final shown = Future<void>.delayed(_d(const Duration(milliseconds: 700)));
    try {
      await widget.onRefresh();
    } catch (_) {
      // The page says what went wrong; the disc just goes.
    }
    await settled.orCancel.catchError((_) {});
    await shown;
    if (!mounted) return;
    // Done: the clock gives way to a green check that draws itself.
    setState(() => _phase = _RefreshPhase.done);
    await _done.animateTo(1, duration: _d(const Duration(milliseconds: 650)));
    await Future<void>.delayed(_d(const Duration(milliseconds: 450)));
    if (!mounted) return;
    // Then the disc shrinks away as the list goes back up.
    await _offset.animateTo(
      0,
      duration: _d(AppMotion.reveal),
      curve: AppMotion.emphasizedCurve,
    );
    if (!mounted) return;
    _done.value = 0;
    setState(() => _phase = _RefreshPhase.idle);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ScrollConfiguration(
      behavior: const _ClampingBehavior(),
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: Listener(
          // A let go that ended no scroll.
          onPointerUp: (_) => Future<void>.delayed(Duration.zero, _release),
          child: ClipRect(
            child: AnimatedBuilder(
              animation: _offset,
              child: widget.child,
              builder: (context, child) {
                final offset = math.max(0.0, _offset.value);
                final grown = (offset / LaterRefresh.trigger).clamp(0.0, 1.0);
                return Stack(
                  children: [
                    Transform.translate(
                      offset: Offset(0, offset),
                      child: child,
                    ),
                    if (offset > 0.5)
                      Positioned(
                        // In the middle of the gap above the list.
                        top: (offset - 44) / 2,
                        left: 0,
                        right: 0,
                        child: IgnorePointer(
                          child: Center(
                            child: Transform.scale(
                              scale: 0.5 + 0.5 * grown,
                              child: Opacity(
                                opacity: grown,
                                child: _RefreshDisc(
                                  phase: _phase,
                                  done: _done,
                                  palette: palette,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// The white disc: the loader while pulling and loading, a green check
/// popping in once done.
class _RefreshDisc extends StatelessWidget {
  const _RefreshDisc({
    required this.phase,
    required this.done,
    required this.palette,
  });

  final _RefreshPhase phase;

  /// 0 to 1 over the change to the check (linear; the parts ease on their
  /// own).
  final Animation<double> done;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    // Still while pulling (owner, 3 Dec: nothing turns); the clock goes
    // round only once it is loading.
    final globe = phase == _RefreshPhase.pulling || phase == _RefreshPhase.idle
        ? Image.asset(
            AppAnimations.laterLogoStill,
            width: LaterLoaderSize.refresh.dp,
            height: LaterLoaderSize.refresh.dp,
          )
        : const LaterLoader(
            size: LaterLoaderSize.refresh,
            delay: Duration.zero,
          );
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: palette.surface,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: palette.shadowRaised,
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(8),
      child: AnimatedBuilder(
        animation: done,
        builder: (context, _) {
          final t = done.value;
          // The globe shrinks away, the green disc grows in with a little
          // overshoot, then the tick draws itself.
          final out = Curves.easeIn.transform(_part(t, 0, 0.35));
          final grow = Curves.easeOutBack.transform(_part(t, 0.2, 0.7));
          final tick = Curves.easeOut.transform(_part(t, 0.5, 1));
          return Stack(
            alignment: Alignment.center,
            children: [
              if (out < 1)
                Opacity(
                  opacity: 1 - out,
                  child: Transform.scale(scale: 1 - 0.6 * out, child: globe),
                ),
              if (t > 0.2)
                Transform.scale(
                  scale: grow,
                  child: CustomPaint(
                    size: Size.square(LaterLoaderSize.refresh.dp),
                    painter: _CheckPainter(tick),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  static double _part(double t, double from, double to) =>
      ((t - from) / (to - from)).clamp(0.0, 1.0);
}

/// A green disc with a white tick drawn up to [progress] (0 to 1).
class _CheckPainter extends CustomPainter {
  const _CheckPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    final c = size.center(Offset.zero);
    canvas.drawCircle(c, r, Paint()..color = AppColors.brandGreen);
    if (progress <= 0) return;
    final w = size.width;
    final tick = Path()
      ..moveTo(w * 0.28, w * 0.52)
      ..lineTo(w * 0.44, w * 0.67)
      ..lineTo(w * 0.73, w * 0.36);
    final paint = Paint()
      ..color = AppColors.onAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.11
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final metric in tick.computeMetrics()) {
      canvas.drawPath(metric.extractPath(0, metric.length * progress), paint);
    }
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.progress != progress;
}

/// Clamping scroll everywhere under a [LaterRefresh]: the pull moves the
/// list itself (no iOS bounce on top of it).
class _ClampingBehavior extends ScrollBehavior {
  const _ClampingBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const ClampingScrollPhysics();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}

/// A card of [rows] skeleton rows (an icon or a stamp, a line and a shorter
/// one under it), for any list of rows while it loads.
class SkeletonRowsCard extends StatelessWidget {
  const SkeletonRowsCard({super.key, this.rows = 4, this.leading = 28});

  final int rows;

  /// The icon's (or stamp's) size at the row's start.
  final double leading;

  @override
  Widget build(BuildContext context) => CardV2(
    child: SkeletonShimmer(
      child: Column(
        children: [
          for (var i = 0; i < rows; i++)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Row(
                children: [
                  Skeleton(width: leading, height: leading, radius: 8),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FractionallySizedBox(
                          widthFactor: i.isEven ? 0.6 : 0.45,
                          child: const Skeleton(height: 12),
                        ),
                        const SizedBox(height: 8),
                        FractionallySizedBox(
                          widthFactor: i.isEven ? 0.35 : 0.5,
                          child: const Skeleton(height: 10),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}

/// My Capsules while it loads (Figma "Loading / My Capsules"): capsule cards
/// in their shape, a tall photo, the title, a line, three icon rows and two
/// pills.
class CapsuleListSkeleton extends StatelessWidget {
  const CapsuleListSkeleton({super.key, this.cards = 4});

  final int cards;

  @override
  Widget build(BuildContext context) => ListView(
    physics: const NeverScrollableScrollPhysics(),
    padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
    children: [
      for (var i = 0; i < cards; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: CardV2(
            child: SkeletonShimmer(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Skeleton(width: 72, height: 120, radius: 10),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          const Skeleton(width: 120, height: 12),
                          const SizedBox(height: 8),
                          const Skeleton(height: 1, radius: 0),
                          const SizedBox(height: 12),
                          for (final w in const [90.0, 80.0, 70.0]) ...[
                            Row(
                              children: [
                                const Skeleton(
                                  width: 16,
                                  height: 16,
                                  radius: 4,
                                ),
                                const SizedBox(width: 6),
                                Skeleton(width: w, height: 10),
                              ],
                            ),
                            const SizedBox(height: 8),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

/// A chat while its messages load: bubbles on both sides, in turn.
class ChatSkeleton extends StatelessWidget {
  const ChatSkeleton({super.key});

  static const _bubbles = [
    (false, 0.55, 38.0),
    (false, 0.4, 38.0),
    (true, 0.6, 56.0),
    (false, 0.5, 38.0),
    (true, 0.35, 38.0),
    (true, 0.5, 38.0),
  ];

  @override
  Widget build(BuildContext context) => SkeletonShimmer(
    child: LayoutBuilder(
      builder: (context, constraints) => Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          for (final (mine, share, height) in _bubbles)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: Align(
                alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                child: Skeleton(
                  width: constraints.maxWidth * share,
                  height: height,
                  radius: 18,
                ),
              ),
            ),
          const SizedBox(height: 12),
        ],
      ),
    ),
  );
}

/// Comments while they load: a round face, a name and a line or two.
class CommentsSkeleton extends StatelessWidget {
  const CommentsSkeleton({super.key, this.rows = 4});

  final int rows;

  @override
  Widget build(BuildContext context) => SkeletonShimmer(
    child: Column(
      children: [
        for (var i = 0; i < rows; i++)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Skeleton(width: 32, height: 32, circle: true),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Skeleton(width: 90, height: 11),
                      const SizedBox(height: 8),
                      FractionallySizedBox(
                        widthFactor: i.isEven ? 0.85 : 0.6,
                        child: const Skeleton(height: 10),
                      ),
                      if (i.isEven) ...[
                        const SizedBox(height: 6),
                        const FractionallySizedBox(
                          widthFactor: 0.45,
                          child: Skeleton(height: 10),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
