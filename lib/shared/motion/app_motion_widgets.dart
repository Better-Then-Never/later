import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_motion.dart';
import '../../core/theme/app_palette.dart';
import 'tint_painter.dart';

/// Press feedback for buttons and tappable cards: scales down slightly while
/// pressed. The child keeps handling the tap; this only listens to pointers.
class AppPressable extends StatefulWidget {
  const AppPressable({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  @override
  State<AppPressable> createState() => _AppPressableState();
}

class _AppPressableState extends State<AppPressable> {
  bool _pressed = false;

  void _set(bool pressed) {
    if (_pressed != pressed && mounted) setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || AppMotion.reduced(context)) return widget.child;
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _pressed ? AppMotion.pressedScale : 1,
        duration: AppMotion.quick,
        curve: _pressed ? AppMotion.exit : AppMotion.enter,
        child: widget.child,
      ),
    );
  }
}

/// Cross-fades between states (loading → content → empty/error). Give each
/// state's widget a distinct key.
class AppFadeSwitcher extends StatelessWidget {
  const AppFadeSwitcher({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppMotion.of(context, AppMotion.fast),
      switchInCurve: AppMotion.enter,
      switchOutCurve: AppMotion.exit,
      // Keep the outgoing state under the incoming one without resizing.
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topCenter,
        children: [...previous, ?current],
      ),
      child: child,
    );
  }
}

/// [child] growing or shrinking to its new size, from [alignment]; at once
/// when motion is reduced (AnimatedSize cannot run for no time).
class AppSize extends StatelessWidget {
  const AppSize({
    super.key,
    required this.child,
    this.alignment = Alignment.topCenter,
  });

  final Widget child;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.of(context, AppMotion.emphasized);
    if (duration == Duration.zero) return child;
    return AnimatedSize(
      duration: duration,
      curve: AppMotion.emphasizedCurve,
      alignment: alignment,
      child: child,
    );
  }
}

/// Cross-fades [child] when its key changes, the new one growing in a
/// little (a dot becoming a check, a word becoming another).
class AppSwap extends StatelessWidget {
  const AppSwap({
    super.key,
    required this.child,
    this.alignment = Alignment.center,
  });

  final Widget child;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppMotion.of(context, AppMotion.emphasized),
      switchInCurve: AppMotion.emphasizedCurve,
      switchOutCurve: AppMotion.emphasizedCurve,
      layoutBuilder: (current, previous) =>
          Stack(alignment: alignment, children: [...previous, ?current]),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween(begin: 0.85, end: 1.0).animate(animation),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// The page under [AppSegmentedTabs] (owner, 3 Dec: the same on every page
/// with those tabs): the new tab's content slides in from the side of the
/// tab that was chosen and fades in over the old one, which slides and
/// fades out the other way. [index] is the chosen tab; the content changes
/// when it does.
class AppTabSwitcher extends StatefulWidget {
  const AppTabSwitcher({
    super.key,
    required this.index,
    required this.child,
    this.lean,
    this.count = 2,
    this.opacityFade = false,
  });

  final int index;
  final Widget child;

  /// Fade with opacity instead of covers: for short content inside a page
  /// that scrolls (Add friends), where a cover can miss part of a taller
  /// old tab (owner, 3 Dec: its cards' shadows were cut). Long lists keep
  /// the covers (cheap).
  final bool opacityFade;

  /// A swipe's progress (from `TabSwipe.progress`): the content leans with
  /// it when the swipe area itself does not.
  final ValueListenable<double>? lean;

  /// How many tabs (no full lean past the ends).
  final int count;

  /// How far (a share of the width) the content travels.
  static const travel = 0.08;

  @override
  State<AppTabSwitcher> createState() => _AppTabSwitcherState();
}

class _AppTabSwitcherState extends State<AppTabSwitcher>
    with SingleTickerProviderStateMixin {
  /// 1: a tab to the right was chosen (the content comes from the right).
  double _direction = 1;

  /// How far the content leans under the finger now (dp).
  double _lean = 0;

  /// Where the finger left the old tab when a swipe switched: it fades out
  /// from there instead of sliding back first (owner, 3 Dec: the list went
  /// back to the right while the new one came, and flickered).
  double _carry = 0;

  /// A swipe just switched: the lean drops at once (the old tab keeps it).
  bool _switchedBySwipe = false;

  /// How far the content has faded under the finger now (0 to 1), and how
  /// far the old tab had when a swipe switched: it goes on fading from
  /// there. The tab fades as the finger moves, so letting go finishes a
  /// change that has already begun (owner, 11 Dec: the old tab stayed whole
  /// until the finger left, then was swapped; it read as a jump).
  double _fade = 0;
  double _carryFade = 0;

  /// How much of the tab a swipe of [p] (a share of the width) fades: half
  /// about where letting go switches, never all of it under the finger.
  static double fadeFor(double p) => (p.abs() / 0.3).clamp(0.0, 1.0) * 0.9;

  /// The change from the old tab to the new one, 0 to 1. It is this
  /// widget's own, not an `AnimatedSwitcher`'s, to start it a frame late:
  /// building a long list takes one frame several times longer than the
  /// whole change (200 to 300 ms in a debug build, measured 11 Dec), and a
  /// change started inside that frame has lost that time before anything
  /// is drawn: the new tab came whole, at once, after a pause.
  late final AnimationController _change = AnimationController(
    vsync: this,
    value: 1,
  );
  late final Animation<double> _in = CurvedAnimation(
    parent: _change,
    curve: AppMotion.emphasizedCurve,
  );
  late final Animation<double> _out = ReverseAnimation(_in);

  /// The shown tab's key (a new one for each change), and the tab that is
  /// going out, as it was when it was left.
  GlobalKey _key = GlobalKey();
  ({GlobalKey key, Widget child})? _old;

  @override
  void dispose() {
    _change.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(AppTabSwitcher old) {
    super.didUpdateWidget(old);
    if (widget.index != old.index) {
      final duration = AppMotion.of(context, AppMotion.emphasized);
      if (duration == Duration.zero) {
        _old = null;
        _key = GlobalKey();
        _change.value = 1;
      } else {
        _old = (key: _key, child: old.child);
        final key = _key = GlobalKey();
        _change
          ..duration = duration
          ..value = 0;
        // After this frame, the slow one: the change then starts with the
        // next frame, the new tab built and drawn under its cover.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || _key != key) return;
          _change.forward().then((_) {
            if (mounted && _key == key) setState(() => _old = null);
          });
        });
      }
      _direction = widget.index > old.index ? 1 : -1;
      _carry = _lean;
      _carryFade = _fade;
      _switchedBySwipe = _lean != 0;
      _lean = 0;
      _fade = 0;
    }
  }

  Widget _leaning(
    ValueListenable<double> progress,
    Widget child,
    Color background,
  ) => LayoutBuilder(
    builder: (context, constraints) => ValueListenableBuilder<double>(
      valueListenable: progress,
      child: child,
      builder: (context, p, child) {
        final dx = p * constraints.maxWidth;
        final edge =
            (dx > 0 && widget.index == 0) ||
            (dx < 0 && widget.index == widget.count - 1);
        if (p != 0) {
          _switchedBySwipe = false;
          _lean = leanFor(dx, edge: edge);
          // Past the first or last tab nothing comes: no fade.
          _fade = edge ? 0 : fadeFor(p);
        } else if (!_switchedBySwipe) {
          _lean = 0;
          _fade = 0;
        }
        // Under the finger at once; a cancelled swipe eases back; a
        // swipe that switched drops the lean and the fade at once (the
        // old tab keeps them).
        final duration = p == 0 && !_switchedBySwipe
            ? AppMotion.of(context, AppMotion.standard)
            : Duration.zero;
        return AnimatedContainer(
          duration: duration,
          curve: AppMotion.emphasizedCurve,
          transform: Matrix4.translationValues(p == 0 ? 0 : _lean, 0, 0),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: p == 0 ? 0 : _fade),
            duration: duration,
            curve: AppMotion.emphasizedCurve,
            child: child,
            builder: (context, fade, child) => widget.opacityFade
                ? Opacity(opacity: 1 - fade, child: child)
                : CustomPaint(
                    foregroundPainter: TintPainter(
                      AlwaysStoppedAnimation(fade),
                      background,
                      outset: const EdgeInsets.fromLTRB(40, 0, 40, 40),
                    ),
                    child: RepaintBoundary(child: child),
                  ),
          ),
        );
      },
    ),
  );

  /// One tab with its part of the change: [animation] runs 0 to 1 for the
  /// one coming in, 1 to 0 for the one going out.
  Widget _tab(
    GlobalKey key,
    Widget tab,
    Animation<double> animation,
    Color background, {
    required bool incoming,
  }) {
    final child = KeyedSubtree(key: key, child: tab);
    // Out: the animation runs backwards, so it starts at the far side.
    final from = Offset(
      (incoming ? 1 : -1) * _direction * AppTabSwitcher.travel,
      0,
    );
    final position = Tween(begin: from, end: Offset.zero).animate(animation);
    if (widget.opacityFade) {
      // Through nothing: the old one fades out over the first half, the
      // new one in over the second. A tab a swipe sent away goes on from
      // the fade it had.
      return SlideTransition(
        position: position,
        child: FadeTransition(
          opacity: animation
              .drive(CurveTween(curve: const Interval(0.5, 1)))
              .drive(Tween(begin: 0.0, end: incoming ? 1.0 : 1 - _carryFade)),
          child: Transform.translate(
            offset: Offset(incoming ? 0 : _carry, 0),
            child: child,
          ),
        ),
      );
    }
    // Fade through the page's colour, cheaply (owner, 3 Dec: switching
    // lagged): the old tab is covered by the background over the first
    // half, the new one appears from under its own cover over the second.
    // Covers, not opacity: no offscreen pass for two whole lists every
    // frame. A tab a swipe sent away goes on from the fade it had.
    final cover = animation.drive(
      Tween(begin: 2.0, end: incoming ? 0.0 : _carryFade),
    );
    return SlideTransition(
      position: position,
      child: AnimatedBuilder(
        animation: animation,
        child: Transform.translate(
          offset: Offset(incoming ? 0 : _carry, 0),
          child: CustomPaint(
            // Wider and longer than the tab, so the cards' shadows go
            // with them (owner, 3 Dec), but never above it: that is the
            // header's tabs (owner, 3 Dec: they flickered).
            foregroundPainter: TintPainter(
              cover,
              background,
              outset: const EdgeInsets.fromLTRB(40, 0, 40, 40),
            ),
            // Its own layer: the cover changes every frame, the list
            // under it is not drawn again each time.
            child: RepaintBoundary(child: child),
          ),
        ),
        // 0 or 1: no layer either way. The old tab goes once it is all
        // covered; the new one is under it, drawn from the first frame.
        builder: (context, child) => Opacity(
          opacity: !incoming && animation.value < 0.5 ? 0 : 1,
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final background = context.palette.background;
    // The new tab under the old one; only the new one gives the place its
    // height, so the page never jumps when the old one goes (owner, 3 Dec:
    // the list shattered while switching).
    final switcher = LayoutBuilder(
      builder: (context, constraints) {
        final old = _old;
        final going = old == null
            ? null
            : IgnorePointer(
                child: _tab(
                  old.key,
                  old.child,
                  _out,
                  background,
                  incoming: false,
                ),
              );
        return Stack(
          fit: StackFit.passthrough,
          alignment: Alignment.topCenter,
          clipBehavior: Clip.none,
          children: [
            KeyedSubtree(
              key: ValueKey(_key),
              // The same widgets around a tab coming and going: it is not
              // built again when it starts to go.
              child: IgnorePointer(
                ignoring: false,
                child: _tab(
                  _key,
                  widget.child,
                  _in,
                  background,
                  incoming: true,
                ),
              ),
            ),
            // A page of fixed height (a list that scrolls by itself)
            // gives both the same room; in a page that scrolls, the old
            // one floats and takes none.
            if (going != null)
              constraints.hasBoundedHeight
                  ? KeyedSubtree(key: ValueKey(old!.key), child: going)
                  : Positioned(
                      key: ValueKey(old!.key),
                      top: 0,
                      left: 0,
                      right: 0,
                      child: going,
                    ),
          ],
        );
      },
    );
    final lean = widget.lean;
    return lean == null ? switcher : _leaning(lean, switcher, background);
  }
}

/// Switches tabs with a sideways swipe anywhere on [child] (owner, 3 Dec):
/// the page leans a little with the finger, and a swipe far or fast enough
/// asks for the next tab ([index] + 1 when swiping left) through
/// [onChanged]. Rows that swipe on their own (a notification) keep their
/// swipes: the gesture is only theirs where they are.
class TabSwipe extends StatefulWidget {
  const TabSwipe({
    super.key,
    required this.index,
    required this.count,
    required this.onChanged,
    required this.child,
    this.progress,
    this.lean = true,
  });

  final int index;
  final int count;
  final ValueChanged<int> onChanged;
  final Widget child;

  /// Whether all of [child] leans with the finger; false when only a part
  /// switches (it leans through `AppTabSwitcher.lean`).
  final bool lean;

  /// Told how far the swipe has gone (a share of the width, negative
  /// towards the next tab; 0 when let go), for the tabs' pill to follow.
  final ValueNotifier<double>? progress;

  @override
  State<TabSwipe> createState() => _TabSwipeState();
}

/// How far a page leans for a swipe of [dx]: less past the first or last
/// tab ([edge]).
double leanFor(double dx, {required bool edge}) => dx * (edge ? 0.12 : 0.3);

class _TabSwipeState extends State<TabSwipe> {
  double _dx = 0;

  void _end(DragEndDetails details) {
    final v = details.primaryVelocity ?? 0;
    final dx = _dx;
    setState(() => _dx = 0);
    widget.progress?.value = 0;
    final width = context.size?.width ?? 400;
    final far = dx.abs() > width * 0.18;
    final fast = v.abs() > 450;
    if (!far && !fast) return;
    // Left (negative) goes to the next tab.
    final step = (fast ? v : dx) < 0 ? 1 : -1;
    final next = widget.index + step;
    if (next >= 0 && next < widget.count) widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    // Past the first or last tab it leans less: nothing is there.
    final edge =
        (_dx > 0 && widget.index == 0) ||
        (_dx < 0 && widget.index == widget.count - 1);
    final lean = widget.lean ? leanFor(_dx, edge: edge) : 0.0;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragUpdate: (d) {
        setState(() => _dx += d.delta.dx);
        final width = context.size?.width ?? 400;
        widget.progress?.value = _dx / width;
      },
      onHorizontalDragEnd: _end,
      onHorizontalDragCancel: () {
        setState(() => _dx = 0);
        widget.progress?.value = 0;
      },
      child: AnimatedContainer(
        duration: _dx == 0
            ? AppMotion.of(context, AppMotion.standard)
            : Duration.zero,
        curve: AppMotion.emphasizedCurve,
        transform: Matrix4.translationValues(lean, 0, 0),
        child: widget.child,
      ),
    );
  }
}

/// Fades and lifts a widget in the first time it is built (a message that
/// just arrived, an item added to a list). Set [animate] to false for items
/// that were already there.
///
/// The fade is a cover in the page's [background] colour that thins out
/// over the child, not opacity: on a plain background it looks the same,
/// but opacity on Impeller draws every row offscreen on every frame (a
/// staggered list of ten rows cost 9–13 ms of raster per frame,
/// docs/feel/PERFORMANCE.md).
class AppEnter extends StatefulWidget {
  const AppEnter({
    super.key,
    required this.child,
    this.animate = true,
    this.delay = Duration.zero,
    this.background,
  });

  final Widget child;
  final bool animate;

  /// What is behind the widget; the page background by default.
  final Color? background;

  /// Waits this long before coming in (rows of a list, one after another).
  final Duration delay;

  @override
  State<AppEnter> createState() => _AppEnterState();
}

class _AppEnterState extends State<AppEnter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.standard,
    value: widget.animate ? 0 : 1,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.enter,
  );

  Timer? _wait;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _wait?.cancel();
      _controller.value = 1;
    } else if (_controller.value == 0 &&
        !_controller.isAnimating &&
        _wait == null) {
      if (widget.delay == Duration.zero) {
        _controller.forward();
      } else {
        _wait = Timer(widget.delay, () {
          if (mounted) _controller.forward();
        });
      }
    }
  }

  @override
  void dispose() {
    _wait?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: Tween(
        begin: const Offset(0, 0.15),
        end: Offset.zero,
      ).animate(_curve),
      child: CustomPaint(
        foregroundPainter: TintPainter(
          ReverseAnimation(_curve),
          widget.background ?? context.palette.background,
        ),
        child: widget.child,
      ),
    );
  }
}

/// Marks a list whose first rows come in one after another
/// ([AppStaggerItem]). Only rows built in the list's first moments animate:
/// rows that scroll in later, or change, simply appear.
class AppStaggerScope extends StatefulWidget {
  const AppStaggerScope({super.key, required this.child, this.enabled = true});

  final Widget child;

  /// False: every row is simply there (a list shown again, a tab switched
  /// to, where the tab's own slide is enough).
  final bool enabled;

  @override
  State<AppStaggerScope> createState() => _AppStaggerScopeState();
}

class _AppStaggerScopeState extends State<AppStaggerScope> {
  final _shownAt = DateTime.now();

  @override
  Widget build(BuildContext context) => widget.enabled
      ? _StaggerStart(shownAt: _shownAt, child: widget.child)
      : widget.child;
}

class _StaggerStart extends InheritedWidget {
  const _StaggerStart({required this.shownAt, required super.child});

  final DateTime shownAt;

  @override
  bool updateShouldNotify(_StaggerStart old) => old.shownAt != shownAt;
}

/// Row [index] of an [AppStaggerScope] list.
class AppStaggerItem extends StatelessWidget {
  const AppStaggerItem({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  /// Rows after this many come in with the last one.
  static const maxStaggered = 10;
  static const step = Duration(milliseconds: 35);
  static const _window = Duration(milliseconds: 600);

  @override
  Widget build(BuildContext context) {
    final start = context
        .dependOnInheritedWidgetOfExactType<_StaggerStart>()
        ?.shownAt;
    final fresh = start != null && DateTime.now().difference(start) < _window;
    return AppEnter(
      animate: fresh,
      delay: step * (index < maxStaggered ? index : maxStaggered),
      child: child,
    );
  }
}
