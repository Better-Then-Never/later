import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:provider/provider.dart';

import '../../../app/session/session_controller.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/capsule.dart';
import '../../../data/services/geocoding_service.dart';
import '../../../shared/widgets/app_network_image.dart';
import '../../../shared/widgets/app_sheets.dart';
import '../../../shared/widgets/capsule/capsule_author_row.dart';
import '../../../shared/widgets/capsule/cropped_photo.dart';
import 'capsule_wrap.dart';

/// An opened capsule's sheet under its time capsule until that is opened: the
/// sheet is laid out underneath and shows when the capsule fades away.
/// [onOpened] runs the moment it is open.
class CapsuleUnsealHost extends StatefulWidget {
  const CapsuleUnsealHost({
    super.key,
    required this.capsule,
    required this.radius,
    required this.onOpened,
    required this.child,
  });

  final Capsule capsule;

  /// The sheet's top corners.
  final double radius;
  final VoidCallback onOpened;
  final Widget child;

  @override
  State<CapsuleUnsealHost> createState() => _CapsuleUnsealHostState();
}

class _CapsuleUnsealHostState extends State<CapsuleUnsealHost> {
  bool _sealed = true;

  @override
  Widget build(BuildContext context) => HeroMode(
    // The photo flies nowhere from under the capsule.
    enabled: !_sealed,
    child: Stack(
      children: [
        ExcludeSemantics(excluding: _sealed, child: widget.child),
        if (_sealed)
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(widget.radius),
              ),
              child: CapsuleUnseal(
                capsule: widget.capsule,
                onOpen: widget.onOpened,
                onDone: () => setState(() => _sealed = false),
              ),
            ),
          ),
      ],
    ),
  );
}

enum _Phase { sealed, turning, opening, unroll, done }

/// A capsule opened for the first time (Figma page 23, D2 and D3): a steel
/// time capsule with a screw cap and a brass plate. A tap on the cap tips the
/// view down onto it; the cap is unscrewed by drawing circles on it, and turns
/// exactly as far as the finger goes, with a click you can feel on the way.
/// Then it comes off, a rolled scroll rises out and lies across, and the
/// scroll is pulled down to unroll the photo. Reduced motion: the cap and the
/// scroll change places without the flight. A screen reader's double tap
/// opens it at once.
class CapsuleUnseal extends StatefulWidget {
  const CapsuleUnseal({
    super.key,
    required this.capsule,
    required this.onOpen,
    required this.onDone,
  });

  final Capsule capsule;

  /// The moment it is open (the scroll is unrolled).
  final VoidCallback onOpen;

  /// The capsule is gone: the sheet under it shows.
  final VoidCallback onDone;

  @override
  State<CapsuleUnseal> createState() => _CapsuleUnsealState();
}

class _CapsuleUnsealState extends State<CapsuleUnseal>
    with TickerProviderStateMixin {
  // Drawn on a board of this size, scaled to the sheet.
  static const _w = 411.0;
  static const _h = 700.0;

  /// The cap seen from above: its middle.
  static const _cap = Offset(205, 384);

  /// The unrolled paper's height, and where its top edge is.
  static const _paper = 284.0;
  static const _paperTop = 204.0;
  static const _paperWidth = 280.0;

  late final _view = AnimationController(
    vsync: this,
    duration: AppMotion.unsealView,
  );
  late final _open =
      AnimationController(vsync: this, duration: AppMotion.unsealOpen)
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed && mounted) {
            setState(() => _phase = _Phase.unroll);
          }
        });
  late final AnimationController _settle =
      AnimationController(vsync: this, duration: AppMotion.unsealSettle)
        ..addListener(() {
          _pull.value =
              _settleFrom +
              (_settleTo - _settleFrom) *
                  Curves.easeOutCubic.transform(_settle.value);
        });
  late final _done =
      AnimationController(vsync: this, duration: AppMotion.unsealDone)
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed) widget.onDone();
        });

  /// How far the cap is unscrewed, in degrees.
  final _turn = ValueNotifier<double>(0);

  /// How far the scroll is unrolled.
  final _pull = ValueNotifier<double>(0);

  _Phase _phase = _Phase.sealed;
  double? _lastAngle;
  int _clicks = 0;

  /// The cap follows the finger through a short ease, so it turns smoothly;
  /// [_target] is where the finger has it.
  late final Ticker _spin = createTicker(_spinTick);
  double _target = 0;
  Duration _spinLast = Duration.zero;
  int _ticks = 0;
  bool _grabbed = false;

  /// Unscrewed all the way: it no longer springs back.
  bool _loose = false;

  /// The string is off the scroll, for good.
  bool _untied = false;
  double _grabY = 0;
  double _pullFrom = 0;
  double _settleFrom = 0;
  double _settleTo = 0;
  bool _settleOpens = false;
  Future<String?>? _place;

  @override
  void initState() {
    super.initState();
    _settle.addStatusListener((status) {
      if (status == AnimationStatus.completed && _settleOpens) _finish();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _place ??= _lookup();
  }

  @override
  void dispose() {
    _spin.dispose();
    _view.dispose();
    _open.dispose();
    _settle.dispose();
    _done.dispose();
    _turn.dispose();
    _pull.dispose();
    super.dispose();
  }

  Future<String?> _lookup() async {
    final known = widget.capsule.placeName;
    if (known != null && known.isNotEmpty) return known;
    final position = widget.capsule.location;
    if (position == null) return null;
    return context.read<GeocodingService>().placeName(position);
  }

  // ---- the cap

  void _toTop() {
    if (_phase != _Phase.sealed) return;
    unawaited(HapticFeedback.selectionClick());
    setState(() => _phase = _Phase.turning);
    unawaited(_view.forward());
  }

  double _angle(Offset at) => math.atan2(at.dy - _cap.dy, at.dx - _cap.dx);

  void _turnStart(DragStartDetails details) {
    _lastAngle = _angle(details.localPosition);
    _grabbed = true;
    _spinOn();
  }

  void _turnUpdate(DragUpdateDetails details) {
    final last = _lastAngle;
    if (last == null || _phase != _Phase.turning || _loose) return;
    final angle = _angle(details.localPosition);
    var delta = angle - last;
    if (delta > math.pi) delta -= 2 * math.pi;
    if (delta < -math.pi) delta += 2 * math.pi;
    _lastAngle = angle;
    // Anticlockwise unscrews; clockwise screws it back on.
    _target = (_target - delta * 180 / math.pi).clamp(
      0.0,
      AppMotion.unsealTurn,
    );
    if (_target >= AppMotion.unsealTurn) _loose = true;
  }

  /// Let go before it is off: the cap screws itself back on.
  void _turnEnd() {
    _lastAngle = null;
    _grabbed = false;
    if (!_loose) _target = 0;
    if (_phase == _Phase.turning) _spinOn();
  }

  void _spinOn() {
    if (_spin.isActive) return;
    _spinLast = Duration.zero;
    unawaited(_spin.start());
  }

  void _spinTick(Duration elapsed) {
    final dt = _spinLast == Duration.zero
        ? 16.0
        : (elapsed - _spinLast).inMicroseconds / 1000;
    _spinLast = elapsed;
    final held = _grabbed || _loose;
    final ease = held ? AppMotion.unsealFollow : AppMotion.unsealReturn;
    var shown =
        _turn.value +
        (_target - _turn.value) * (1 - math.exp(-dt / ease.inMilliseconds));
    if ((_target - shown).abs() < 0.3) shown = _target;
    _turn.value = shown;
    // A fine tick every few degrees, a firmer one at every dot: a safe's dial.
    final ticks = (shown / AppMotion.unsealTick + 0.0001).floor();
    final clicks =
        (shown / AppMotion.unsealTurn * AppMotion.unsealClicks + 0.0001)
            .floor();
    if (held && ticks > _ticks) {
      unawaited(
        clicks > _clicks
            ? HapticFeedback.lightImpact()
            : HapticFeedback.selectionClick(),
      );
    }
    _ticks = ticks;
    if (clicks != _clicks) setState(() => _clicks = clicks);
    if (_loose && shown >= AppMotion.unsealTurn) {
      _spin.stop();
      _capOff();
    } else if (!_grabbed && shown == _target) {
      _spin.stop();
    }
  }

  void _capOff() {
    if (_phase != _Phase.turning) return;
    _lastAngle = null;
    _grabbed = false;
    unawaited(HapticFeedback.heavyImpact());
    if (AppMotion.reduced(context)) {
      _open.value = 1;
      setState(() => _phase = _Phase.unroll);
      return;
    }
    setState(() => _phase = _Phase.opening);
    unawaited(_open.forward());
  }

  // ---- the scroll

  void _pullStart(DragStartDetails details) {
    _settle.stop();
    _grabY = details.localPosition.dy;
    _pullFrom = _pull.value;
  }

  void _pullUpdate(DragUpdateDetails details) {
    if (_phase != _Phase.unroll) return;
    final before = _pull.value;
    final next = (_pullFrom + details.localPosition.dy - _grabY).clamp(
      0.0,
      _paper,
    );
    _pull.value = next;
    if (!_untied && next >= 26) setState(() => _untied = true);
    if ((next / 24).floor() != (before / 24).floor()) {
      unawaited(HapticFeedback.selectionClick());
    }
    if (next >= _paper) _finish();
  }

  void _pullEnd() {
    if (_phase != _Phase.unroll) return;
    // Nearly open: it opens. Let go early: it rolls itself up again.
    final opens = _pull.value >= _paper * 0.86;
    _settleFrom = _pull.value;
    _settleTo = opens ? _paper : 0;
    _settleOpens = opens;
    unawaited(_settle.forward(from: 0));
  }

  void _finish() {
    if (_phase == _Phase.done) return;
    _settle.stop();
    _pull.value = _paper;
    unawaited(HapticFeedback.mediumImpact());
    setState(() => _phase = _Phase.done);
    widget.onOpen();
    unawaited(_done.forward());
  }

  /// A screen reader's double tap: open, no gestures.
  void _skip() {
    if (_phase == _Phase.done) return;
    _spin.stop();
    _view.value = 1;
    _open.value = 1;
    _settle.stop();
    _pull.value = _paper;
    setState(() => _phase = _Phase.done);
    widget.onOpen();
    unawaited(_done.forward(from: 0.72));
  }

  // ---- the picture

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      container: true,
      button: true,
      label: l10n.capsulesWrapOpen,
      onTap: _phase == _Phase.done ? null : _skip,
      child: AnimatedBuilder(
        animation: _done,
        builder: (context, child) => Opacity(
          opacity: 1 - const Interval(0.72, 1).transform(_done.value),
          child: child,
        ),
        child: Stack(
          children: [
            Positioned.fill(child: _page(context)),
            // The sheet's grabber: a drag from here closes it at any step.
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 44,
              child: _Grabber(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _page(BuildContext context) => ColoredBox(
    color: context.palette.surface,
    // Clear of the phone's own buttons at the bottom.
    child: Container(
      constraints: const BoxConstraints.expand(),
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: FittedBox(
        child: SizedBox(
          width: _w,
          height: _h,
          child: _gestures(
            FutureBuilder<String?>(
              future: _place,
              builder: (context, place) => AnimatedBuilder(
                animation: Listenable.merge([
                  _view,
                  _open,
                  _turn,
                  _pull,
                  _done,
                ]),
                builder: (context, _) => _board(context, place.data),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _gestures(Widget child) => switch (_phase) {
    _Phase.sealed => GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _toTop,
      child: child,
    ),
    // The whole drag is the cap's or the scroll's: it never closes the sheet.
    _Phase.turning => _EagerPan(
      onStart: _turnStart,
      onUpdate: _turnUpdate,
      onEnd: _turnEnd,
      child: child,
    ),
    _Phase.unroll => _EagerPan(
      onStart: _pullStart,
      onUpdate: _pullUpdate,
      onEnd: _pullEnd,
      child: child,
    ),
    _Phase.opening || _Phase.done => AbsorbPointer(child: child),
  };

  Widget _board(BuildContext context, String? place) {
    final l10n = context.l10n;
    final capsule = widget.capsule;
    final v = _view.value;
    final o = _open.value;
    final turned = _turn.value / AppMotion.unsealTurn;
    final later = _phase == _Phase.unroll || _phase == _Phase.done;
    final opening = _phase == _Phase.opening;
    double at(double from, double to, [Curve curve = Curves.linear]) =>
        Interval(from, to, curve: curve).transform(o);

    // The capsule from the side.
    final sink = later ? 1.0 : at(0.76, 1, Curves.easeInOut);
    final sideOpacity = switch (_phase) {
      _Phase.sealed || _Phase.turning => 1 - v,
      // Its work done, the capsule sinks away and leaves the scroll alone.
      _Phase.opening => at(0.14, 0.26) * (1 - sink),
      _Phase.unroll || _Phase.done => 0.0,
    };
    final date = DateFormat('dd·MM·yyyy');
    final left = capsule.createdAt?.toLocal();
    final openAt = capsule.openAt?.toLocal();
    final side = Opacity(
      opacity: sideOpacity.clamp(0.0, 1.0),
      child: Transform.translate(
        offset: Offset(0, (opening || later ? 56 : 0) + 170 * sink),
        child: Transform.scale(
          scale: (opening || later ? 1 : 1 + 0.5 * v) * (1 - 0.36 * sink),
          child: CustomPaint(
            size: const Size(_w, _h),
            painter: _SidePainter(
              band: CapsuleWrap.pinColorOf(capsule.color),
              capOff: later ? 1 : at(0.16, 0.5, Curves.easeOut),
              beam: later ? 0 : at(0.16, 0.3) * (1 - at(0.76, 0.9)),
              rise: later ? 1 : at(0.36, 0.72, Curves.easeOutBack),
              // The scroll that lies down is another picture of the same roll.
              scroll: later || o >= 0.76 ? 0 : 1,
              plate: l10n.capsulesUnsealPlate,
              title: capsule.title,
              sealed: left == null
                  ? null
                  : l10n.capsulesUnsealSealed(date.format(left)),
              place: place?.toUpperCase(),
              open: openAt == null || left == null || !openAt.isAfter(left)
                  ? null
                  : l10n.capsulesUnsealOpen(date.format(openAt)),
            ),
          ),
        ),
      ),
    );

    // The cap from above.
    final pop = opening ? at(0, 0.14, Curves.easeIn) : 0.0;
    final topOpacity = switch (_phase) {
      _Phase.sealed || _Phase.turning => v,
      _Phase.opening => 1 - pop,
      _Phase.unroll || _Phase.done => 0.0,
    };
    final top = Opacity(
      opacity: topOpacity.clamp(0.0, 1.0),
      child: CustomPaint(
        size: const Size(_w, _h),
        painter: _CapPainter(
          centre: _cap,
          band: CapsuleWrap.pinColorOf(capsule.color),
          degrees: _turn.value,
          turned: turned,
          clicks: _clicks,
          dot: context.palette.divider,
          pop: pop,
        ),
      ),
    );

    // The scroll: it tips over from where it rose (the same roll, the same
    // place and size) and lies across; then its paper.
    final lay = later ? 1.0 : at(0.76, 1, Curves.easeInOutCubic);
    final pulled = _pull.value;
    final k = pulled / _paper;
    final length = 160 + (_paperWidth + 16 - 160) * lay;
    final thick = later ? 60 - 40 * k : 49.6 + (60 - 49.6) * lay;
    final middle = 208.8 + (_paperTop - 208.8) * lay + pulled;
    final palette = context.palette;
    final stage = Offstage(
      offstage: !later && o < 0.76,
      child: Stack(
        // Keyed: the paper coming and going must not restart the others.
        children: [
          if (pulled > 0)
            Positioned(
              key: const ValueKey('paper'),
              left: (_w - _paperWidth) / 2,
              top: _paperTop,
              child: _Paper(
                width: _paperWidth,
                shown: pulled,
                height: _paper,
                photo: _photo(capsule),
              ),
            ),
          if (pulled > 4)
            const Positioned(
              key: ValueKey('rod'),
              left: (_w - _paperWidth - 12) / 2,
              top: _paperTop - 11,
              child: _Roll(width: _paperWidth + 12, thick: 22),
            ),
          Positioned(
            key: const ValueKey('roll'),
            left: (_w - length) / 2,
            top: middle - thick / 2,
            child: Transform.rotate(
              angle: -math.pi / 2 * (1 - lay),
              child: _Roll(width: length, thick: thick, twine: !_untied),
            ),
          ),
          // The arrow fades as the scroll is pulled and comes back as it
          // rolls up, with it: never switched on and off.
          if (_phase == _Phase.unroll)
            Positioned(
              key: const ValueKey('arrow'),
              left: (_w - 24) / 2,
              top: _paperTop + 52,
              child: _FadeIn(
                child: Opacity(
                  opacity: (1 - pulled / 40).clamp(0.0, 1.0),
                  child: CustomPaint(
                    size: const Size(24, 96),
                    painter: _ArrowPainter(palette.textFaint),
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    final days = left == null ? 0 : DateTime.now().difference(left).inDays;
    final waited = l10n.capsulesWrapWaited(days);
    final me = context.read<SessionController>().uid;
    final owner = capsule.ownerId == me
        ? l10n.capsulesWrapFromYou
        : switch (CapsuleAuthorRow.ownerNameOf(context, capsule)) {
            final name? => l10n.capsulesWrapFrom(name),
            null => null,
          };
    final (String title, String? sub, String? pill) = switch (_phase) {
      _Phase.sealed => (capsule.title, owner, l10n.capsulesUnsealTouch),
      _Phase.turning => (
        _clicks == 0
            ? l10n.capsulesUnsealTurn
            : _clicks > AppMotion.unsealClicks * 0.75
            ? l10n.capsulesUnsealAlmost
            : l10n.capsulesUnsealKeep,
        _clicks == 0 ? l10n.capsulesUnsealTurnHint : waited,
        null,
      ),
      _Phase.opening => (l10n.capsulesUnsealInside, null, null),
      _Phase.unroll => (
        l10n.capsulesUnsealUnroll,
        l10n.capsulesUnsealUnrollHint,
        waited,
      ),
      _Phase.done => (capsule.title, waited, null),
    };
    final doneAt = _phase == _Phase.done;
    return Stack(
      children: [
        // The light the capsule stands in; warm once it is open.
        Positioned.fill(
          child: CustomPaint(
            painter: _GlowPainter(
              warm: later ? 1 : (opening ? at(0, 0.2) : turned * turned * 0.5),
              y: later ? 330 : 400,
            ),
          ),
        ),
        side,
        top,
        stage,
        if (doneAt)
          Positioned.fill(
            child: CustomPaint(painter: _ConfettiPainter(_done.value)),
          ),
        Positioned(
          left: 20,
          right: 20,
          top: doneAt ? _paperTop + _paper + 28 : 56,
          // The words of a step come in softly; the first are there at once.
          child: _FadeIn(
            key: ValueKey(_phase),
            still: _phase == _Phase.sealed,
            child: _Words(
              over: _phase == _Phase.sealed ? waited : null,
              title: title,
              sub: sub,
            ),
          ),
        ),
        if (pill != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: 36,
            child: Center(
              child: _FadeIn(
                key: ValueKey(pill),
                still: _phase == _Phase.sealed,
                child: _Pill(pill),
              ),
            ),
          ),
      ],
    );
  }

  /// The author's square, as everywhere.
  Widget _photo(Capsule capsule) {
    final url = capsule.imageUrl;
    if (url == null || url.isEmpty) {
      return const ColoredBox(color: AppColors.unsealPaperMid);
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        AppNetworkImage(url: capsule.thumbUrl ?? url),
        CroppedPhoto(
          crop: capsule.crop,
          image: (fit) => AppNetworkImage(
            url: url,
            fit: fit,
            placeholder: const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }
}

/// The grabber at the top, as on every sheet. It keeps its strip to itself,
/// so a drag there reaches the sheet and closes it.
class _Grabber extends StatelessWidget {
  const _Grabber();

  @override
  Widget build(BuildContext context) => const Listener(
    behavior: HitTestBehavior.opaque,
    child: Align(alignment: Alignment.topCenter, child: SheetHandle.v2()),
  );
}

/// A drag that is taken at once, before a sheet under it can claim it.
class _EagerPan extends StatelessWidget {
  const _EagerPan({
    required this.onStart,
    required this.onUpdate,
    required this.onEnd,
    required this.child,
  });

  final GestureDragStartCallback onStart;
  final GestureDragUpdateCallback onUpdate;
  final VoidCallback onEnd;
  final Widget child;

  @override
  Widget build(BuildContext context) => RawGestureDetector(
    behavior: HitTestBehavior.opaque,
    gestures: {
      _EagerPanRecognizer:
          GestureRecognizerFactoryWithHandlers<_EagerPanRecognizer>(
            _EagerPanRecognizer.new,
            (recognizer) => recognizer
              ..dragStartBehavior = DragStartBehavior.down
              ..onStart = onStart
              ..onUpdate = onUpdate
              ..onEnd = ((_) => onEnd())
              ..onCancel = onEnd,
          ),
    },
    child: child,
  );
}

class _EagerPanRecognizer extends PanGestureRecognizer {
  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

/// Comes in softly, rising a little; [still]: there at once.
class _FadeIn extends StatelessWidget {
  const _FadeIn({super.key, required this.child, this.still = false});

  final Widget child;
  final bool still;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: still ? 1 : 0, end: 1),
    duration: AppMotion.of(context, AppMotion.entry),
    curve: Curves.easeOut,
    builder: (context, t, child) => Opacity(
      opacity: t,
      child: Transform.translate(offset: Offset(0, 8 * (1 - t)), child: child),
    ),
    child: child,
  );
}

/// The words over the capsule.
class _Words extends StatelessWidget {
  const _Words({required this.title, this.over, this.sub});

  final String? over;
  final String title;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    TextStyle style(double size, {bool bold = false, bool soft = false}) =>
        AppTextStyles.body.copyWith(
          fontSize: size,
          height: 1.2,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          color: soft ? palette.textSecondary : palette.textPrimary,
        );
    return Column(
      children: [
        if (over case final words?)
          Text(words, style: style(15, bold: true, soft: true)),
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: style(28, bold: true),
        ),
        if (sub case final words?) ...[
          const SizedBox(height: 4),
          Text(
            words,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: style(15, soft: true),
          ),
        ],
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.palette.textPrimary,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      child: Text(
        text,
        style: AppTextStyles.body.copyWith(
          fontSize: 15,
          height: 1.2,
          fontWeight: FontWeight.bold,
          color: context.palette.surface,
        ),
      ),
    ),
  );
}

/// The paper coming out of the roll: its top [shown] pixels, the photo on it.
class _Paper extends StatelessWidget {
  const _Paper({
    required this.width,
    required this.shown,
    required this.height,
    required this.photo,
  });

  final double width;
  final double shown;
  final double height;
  final Widget photo;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.unsealPaper,
      border: Border.all(color: AppColors.unsealPaperShade),
      boxShadow: [
        BoxShadow(
          color: AppColors.mediaBlack.withValues(alpha: 0.2),
          blurRadius: 26,
          offset: const Offset(0, 10),
        ),
      ],
    ),
    child: ClipRect(
      child: SizedBox(
        width: width,
        height: shown,
        child: OverflowBox(
          alignment: Alignment.topCenter,
          minHeight: height,
          maxHeight: height,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: photo,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Rolled paper lying across, tied with a string while it is [twine].
class _Roll extends StatelessWidget {
  const _Roll({required this.width, required this.thick, this.twine = false});

  final double width;
  final double thick;
  final bool twine;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: thick,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0, 0.3, 0.7, 1],
          colors: [
            AppColors.unsealPaperShade,
            AppColors.unsealPaper,
            AppColors.unsealPaperMid,
            AppColors.unsealPaperShade,
          ],
        ),
        border: Border.all(color: AppColors.unsealPaperEdge, width: 2.5),
        borderRadius: BorderRadius.circular(thick / 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.mediaBlack.withValues(alpha: 0.2),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: AnimatedOpacity(
        opacity: twine ? 1 : 0,
        duration: AppMotion.of(context, AppMotion.slow),
        child: AnimatedSlide(
          offset: twine ? Offset.zero : const Offset(0, 1.4),
          duration: AppMotion.of(context, AppMotion.slow),
          curve: AppMotion.exit,
          child: const CustomPaint(painter: _TwinePainter()),
        ),
      ),
    ),
  );
}

class _TwinePainter extends CustomPainter {
  const _TwinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = AppColors.unsealTwine
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final x = size.width / 2;
    canvas
      ..drawLine(Offset(x - 6, -2), Offset(x - 6, size.height + 2), line)
      ..drawLine(Offset(x + 6, -2), Offset(x + 6, size.height + 2), line)
      ..drawCircle(
        Offset(x, size.height / 2),
        6,
        Paint()..color = AppColors.unsealTwine,
      )
      ..drawLine(
        Offset(x, size.height / 2),
        Offset(x - 9, size.height / 2 + 14),
        line,
      )
      ..drawLine(
        Offset(x, size.height / 2),
        Offset(x + 8, size.height / 2 + 15),
        line,
      );
  }

  @override
  bool shouldRepaint(_TwinePainter old) => false;
}

/// "Pull down": a dotted line and an arrow head.
class _ArrowPainter extends CustomPainter {
  const _ArrowPainter(this.colour);

  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = colour
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    final x = size.width / 2;
    for (var y = 3.0; y < size.height - 18; y += 14) {
      canvas.drawLine(Offset(x, y), Offset(x, y + 1), line);
    }
    final tip = Offset(x, size.height - 3);
    canvas
      ..drawLine(tip, tip + const Offset(-8, -10), line)
      ..drawLine(tip, tip + const Offset(8, -10), line);
  }

  @override
  bool shouldRepaint(_ArrowPainter old) => old.colour != colour;
}

class _GlowPainter extends CustomPainter {
  const _GlowPainter({required this.warm, required this.y});

  final double warm;
  final double y;

  @override
  void paint(Canvas canvas, Size size) {
    final colour = Color.lerp(
      AppColors.unsealSteel,
      AppColors.unsealLight,
      warm.clamp(0.0, 1.0),
    )!;
    final centre = Offset(size.width / 2, y);
    canvas.drawCircle(
      centre,
      250,
      Paint()
        ..shader = RadialGradient(
          colors: [
            colour.withValues(alpha: 0.3 + 0.12 * warm),
            colour.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: centre, radius: 250)),
    );
  }

  @override
  bool shouldRepaint(_GlowPainter old) => old.warm != warm || old.y != y;
}

const _steel = [
  AppColors.unsealSteelMid,
  AppColors.unsealSteelPale,
  AppColors.unsealSteelLight,
  AppColors.unsealSteel,
  AppColors.unsealSteelMid,
  AppColors.unsealSteelDark,
];
const _steelStops = [0.0, 0.18, 0.34, 0.6, 0.86, 1.0];

Paint _steelOn(Rect rect) => Paint()
  ..shader = const LinearGradient(
    colors: _steel,
    stops: _steelStops,
  ).createShader(rect);

Paint _outline([double width = 4]) => Paint()
  ..color = AppColors.unsealInk
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeJoin = StrokeJoin.round;

/// The capsule from the side: a steel tube with a rounded end, a band in the
/// capsule's colour, a brass plate and a screw cap with a ring; the cap
/// flying off, the light and the scroll rising out of the neck.
class _SidePainter extends CustomPainter {
  _SidePainter({
    required this.band,
    required this.capOff,
    required this.beam,
    required this.rise,
    required this.scroll,
    required this.plate,
    required this.title,
    this.sealed,
    this.place,
    this.open,
  });

  final Color band;
  final double capOff;
  final double beam;
  final double rise;
  final double scroll;
  final String plate;
  final String title;
  final String? sealed;
  final String? place;
  final String? open;

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn on its own grid (the neck's top at y 372), 0.8 of it here.
    canvas
      ..save()
      ..translate(205, 176)
      ..scale(0.8)
      ..translate(-205, -309);

    if (beam > 0) {
      const from = Rect.fromLTRB(70, -60, 340, 372);
      canvas.drawPath(
        Path()
          ..moveTo(164, 372)
          ..lineTo(70, -60)
          ..lineTo(340, -60)
          ..lineTo(246, 372)
          ..close(),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              AppColors.unsealLight.withValues(alpha: 0.95 * beam),
              AppColors.unsealLight.withValues(alpha: 0),
            ],
          ).createShader(from),
      );
    }

    // The scroll, behind the tube: it rises out of the neck.
    if (scroll > 0 && rise > 0) {
      canvas
        ..save()
        ..translate(0, 210 * (1 - rise));
      const roll = Rect.fromLTWH(174, 180, 62, 200);
      final paper = Paint()
        ..color = AppColors.unsealPaper.withValues(alpha: scroll)
        ..shader = LinearGradient(
          stops: const [0, 0.3, 0.7, 1],
          colors: [
            for (final c in const [
              AppColors.unsealPaperShade,
              AppColors.unsealPaper,
              AppColors.unsealPaperMid,
              AppColors.unsealPaperShade,
            ])
              c.withValues(alpha: scroll),
          ],
        ).createShader(roll);
      final edge = Paint()
        ..color = AppColors.unsealPaperEdge.withValues(alpha: scroll)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5;
      final shape = RRect.fromRectAndRadius(roll, const Radius.circular(14));
      final twine = Paint()
        ..color = AppColors.unsealTwine.withValues(alpha: scroll)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;
      canvas
        ..drawRRect(shape, paper)
        ..drawRRect(shape, edge)
        ..drawOval(
          const Rect.fromLTWH(178, 175, 54, 18),
          Paint()..color = AppColors.unsealPaperMid.withValues(alpha: scroll),
        )
        ..drawOval(const Rect.fromLTWH(178, 175, 54, 18), edge)
        ..drawLine(const Offset(175, 268), const Offset(235, 270), twine)
        ..drawLine(const Offset(175, 277), const Offset(235, 279), twine)
        ..drawCircle(
          const Offset(205, 276),
          5,
          Paint()..color = AppColors.unsealTwine.withValues(alpha: scroll),
        )
        ..restore();
    }

    // The neck and its thread.
    const neck = Rect.fromLTWH(158, 372, 94, 60);
    canvas
      ..drawRect(neck, _steelOn(neck))
      ..drawRect(neck, _outline());
    final thread = Paint()
      ..color = AppColors.unsealInk.withValues(alpha: 0.55)
      ..strokeWidth = 3;
    for (var i = 0; i < 5; i++) {
      canvas.drawLine(
        Offset(158, 378.0 + i * 11),
        Offset(252, 384.0 + i * 11),
        thread,
      );
    }

    // The tube.
    final tube = Path()
      ..moveTo(130, 456)
      ..arcToPoint(const Offset(156, 430), radius: const Radius.circular(26))
      ..lineTo(254, 430)
      ..arcToPoint(const Offset(280, 456), radius: const Radius.circular(26))
      ..lineTo(280, 730)
      ..arcToPoint(const Offset(130, 730), radius: const Radius.circular(75))
      ..close();
    const body = Rect.fromLTRB(130, 430, 280, 805);
    canvas
      ..drawPath(tube, _steelOn(body))
      ..drawPath(tube, _outline());
    const ring = Rect.fromLTWH(130, 482, 150, 16);
    canvas
      ..drawRect(ring, Paint()..color = band)
      ..drawRect(ring, _outline(3))
      ..drawRect(
        const Rect.fromLTWH(132, 698, 146, 6),
        Paint()..color = AppColors.unsealInk.withValues(alpha: 0.28),
      );

    // The brass plate.
    const brass = Rect.fromLTWH(150, 530, 110, 128);
    final card = RRect.fromRectAndRadius(brass, const Radius.circular(6));
    canvas
      ..drawRRect(
        card,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.unsealBrassLight,
              AppColors.unsealBrass,
              AppColors.unsealBrassLight,
            ],
          ).createShader(brass),
      )
      ..drawRRect(
        card,
        Paint()
          ..color = AppColors.unsealBrassInk
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    final rivet = Paint()..color = AppColors.unsealBrassInk;
    for (final at in const [
      Offset(158, 538),
      Offset(252, 538),
      Offset(158, 650),
      Offset(252, 650),
    ]) {
      canvas.drawCircle(at, 2.6, rivet);
    }
    _line(canvas, plate, 541, 9, spacing: 1.4);
    _line(canvas, title, 558, 13, lines: 2);
    if (sealed case final words?) _line(canvas, words, 598, 8, spacing: 0.5);
    if (place case final words?) _line(canvas, words, 612, 8, spacing: 1.1);
    if (open case final words?) {
      _line(
        canvas,
        words,
        632,
        8,
        spacing: 0.5,
        colour: AppColors.passportCover,
      );
    }

    // A little earth: it was dug up.
    final earth = Paint()
      ..color = AppColors.unsealEarth.withValues(alpha: 0.55);
    canvas
      ..drawOval(const Rect.fromLTWH(138, 754, 24, 12), earth)
      ..drawOval(const Rect.fromLTWH(220, 780, 32, 12), earth)
      ..drawOval(const Rect.fromLTWH(261, 670, 14, 20), earth);

    // The cap: on, lifting, flying off.
    final lift = Curves.easeOut.transform((capOff / 0.25).clamp(0.0, 1.0));
    final fly = ((capOff - 0.25) / 0.75).clamp(0.0, 1.0);
    if (fly >= 1) {
      canvas.restore();
      return;
    }
    canvas
      ..saveLayer(
        null,
        Paint()
          ..color = AppColors.onAccent.withValues(
            alpha: 1 - const Interval(0.55, 1).transform(fly),
          ),
      )
      ..translate(205 + 128 * fly, 380 - 46 * lift - 204 * fly)
      ..rotate((-4 * lift * (1 - fly) + 34 * fly) * math.pi / 180)
      ..translate(-205, -380);
    final loop = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..color = AppColors.unsealInk;
    canvas
      ..drawCircle(const Offset(205, 324), 15, loop)
      ..drawCircle(
        const Offset(205, 324),
        15,
        loop
          ..strokeWidth = 4
          ..color = AppColors.unsealSteelPale,
      );
    final nut = Path()
      ..moveTo(171, 338)
      ..lineTo(239, 338)
      ..lineTo(245, 358)
      ..lineTo(165, 358)
      ..close();
    const lid = Rect.fromLTWH(119, 358, 172, 70);
    final lidShape = RRect.fromRectAndRadius(lid, const Radius.circular(12));
    canvas
      ..drawPath(nut, _steelOn(lid))
      ..drawPath(nut, _outline())
      ..drawRRect(lidShape, _steelOn(lid))
      ..drawRRect(lidShape, _outline());
    final knurl = Paint()
      ..color = AppColors.unsealInk.withValues(alpha: 0.42)
      ..strokeWidth = 3;
    for (var i = 0; i < 13; i++) {
      canvas.drawLine(
        Offset(125.0 + i * 13, 368),
        Offset(125.0 + i * 13, 420),
        knurl,
      );
    }
    canvas
      ..restore()
      ..restore();
  }

  /// A line engraved on the plate, centred.
  void _line(
    Canvas canvas,
    String text,
    double y,
    double size, {
    double spacing = 0,
    int lines = 1,
    Color colour = AppColors.unsealBrassInk,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: AppTextStyles.body.copyWith(
          fontSize: size,
          height: 1.15,
          letterSpacing: spacing,
          fontWeight: FontWeight.bold,
          color: colour,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      maxLines: lines,
      ellipsis: '…',
    )..layout(minWidth: 100, maxWidth: 100);
    painter
      ..paint(canvas, Offset(155, y))
      ..dispose();
  }

  @override
  bool shouldRepaint(_SidePainter old) =>
      old.capOff != capOff ||
      old.beam != beam ||
      old.rise != rise ||
      old.scroll != scroll ||
      old.band != band ||
      old.title != title ||
      old.place != place;
}

/// The cap from above: a knurled rim, an arrow engraved on its face, a mark
/// in the capsule's colour that goes round with it, and a dot for every
/// click around it.
class _CapPainter extends CustomPainter {
  const _CapPainter({
    required this.centre,
    required this.band,
    required this.degrees,
    required this.turned,
    required this.clicks,
    required this.dot,
    required this.pop,
  });

  final Offset centre;
  final Color band;
  final double degrees;

  /// 0 to 1 of the way off.
  final double turned;
  final int clicks;

  /// A dot not reached yet.
  final Color dot;

  /// It jumps at the eye as it comes off, 0 to 1.
  final double pop;

  static const _rim = 136.0;

  @override
  void paint(Canvas canvas, Size size) {
    // The light under the cap as it comes loose.
    final glow = ((turned - 0.55) / 0.45).clamp(0.0, 1.0);
    if (glow > 0) {
      canvas.drawCircle(
        centre,
        _rim + 22,
        Paint()
          ..color = AppColors.unsealLight.withValues(alpha: 0.9 * glow)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
      );
    }
    for (var i = 0; i < AppMotion.unsealClicks; i++) {
      final a = -math.pi / 2 - i / AppMotion.unsealClicks * 2 * math.pi;
      canvas.drawCircle(
        centre + Offset(math.cos(a), math.sin(a)) * (_rim + 24),
        6,
        Paint()..color = i < clicks ? AppColors.brandGreen : dot,
      );
    }
    final lift = 1 + 0.07 * turned * turned + 0.5 * pop;
    canvas
      ..drawCircle(
        centre + Offset(0, 10 + 10 * turned),
        _rim,
        Paint()
          ..color = AppColors.mediaBlack.withValues(alpha: 0.35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      )
      ..save()
      ..translate(centre.dx, centre.dy)
      ..scale(lift)
      ..rotate(-degrees * math.pi / 180);

    final rim = Rect.fromCircle(center: Offset.zero, radius: _rim);
    canvas
      ..drawCircle(Offset.zero, _rim, _steelOn(rim))
      ..drawCircle(Offset.zero, _rim, _outline());
    final knurl = Paint()
      ..color = AppColors.unsealInk.withValues(alpha: 0.5)
      ..strokeWidth = 4;
    for (var i = 0; i < 60; i++) {
      final a = i / 60 * 2 * math.pi;
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(d * (_rim - 16), d * (_rim - 2), knurl);
    }
    const face = _rim - 20;
    canvas
      ..drawCircle(
        Offset.zero,
        face,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-0.24, -0.36),
            radius: 0.8,
            colors: [
              AppColors.unsealSteelLight,
              AppColors.unsealSteel,
              AppColors.unsealSteelMid,
            ],
            stops: [0, 0.55, 1],
          ).createShader(Rect.fromCircle(center: Offset.zero, radius: face)),
      )
      ..drawCircle(Offset.zero, face, _outline(3))
      ..drawCircle(
        Offset.zero,
        face - 30,
        Paint()
          ..color = AppColors.unsealInk.withValues(alpha: 0.25)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    // "This way": an arrow engraved anticlockwise.
    final engraved = Paint()
      ..color = AppColors.unsealInk.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    const r = face - 30;
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: r),
      -math.pi * 0.72,
      -math.pi * 0.28,
      false,
      engraved,
    );
    const tip = Offset(-r, 0);
    canvas
      ..drawLine(tip, tip + const Offset(-11, -15), engraved)
      ..drawLine(tip, tip + const Offset(15, -10), engraved);
    // The mark that shows it turning.
    final mark = Path()
      ..moveTo(0, -face)
      ..lineTo(-9, -face + 20)
      ..lineTo(9, -face + 20)
      ..close();
    canvas
      ..drawPath(mark, Paint()..color = band)
      ..drawPath(mark, _outline(2.5));
    final hex = Path();
    for (var i = 0; i < 6; i++) {
      final a = i / 6 * 2 * math.pi;
      final at = Offset(math.cos(a), math.sin(a)) * 36;
      i == 0 ? hex.moveTo(at.dx, at.dy) : hex.lineTo(at.dx, at.dy);
    }
    hex.close();
    final loop = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..color = AppColors.unsealInk;
    canvas
      ..drawPath(
        hex,
        _steelOn(Rect.fromCircle(center: Offset.zero, radius: 36)),
      )
      ..drawPath(hex, _outline())
      ..drawCircle(Offset.zero, 14, loop)
      ..drawCircle(
        Offset.zero,
        14,
        loop
          ..strokeWidth = 3.5
          ..color = AppColors.unsealSteelPale,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_CapPainter old) =>
      old.degrees != degrees ||
      old.clicks != clicks ||
      old.pop != pop ||
      old.band != band;
}

/// Paper bits thrown from the photo as it opens; [t] is the whole ending.
class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter(this.t);

  final double t;

  static const _colours = [
    AppColors.capsuleGreen,
    AppColors.capsuleYellow,
    AppColors.capsuleOrange,
    AppColors.capsuleBlue,
    AppColors.capsulePurple,
    AppColors.capsuleRed,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final fly = const Interval(0, 0.6, curve: Curves.easeOutCubic).transform(t);
    final fade = 1 - const Interval(0.4, 0.66).transform(t);
    if (fade <= 0) return;
    final random = math.Random(7);
    for (var i = 0; i < 40; i++) {
      final a = random.nextDouble() * 2 * math.pi;
      final far = 110 + random.nextDouble() * 180;
      final turn = random.nextDouble() * 6 - 3;
      final at =
          Offset(size.width / 2, 330) +
          Offset(math.cos(a) * far, math.sin(a) * far * 1.1 + 80 * fly) * fly;
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..rotate(turn * fly)
        ..drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-5, -2.5, 10, 5),
            const Radius.circular(1.5),
          ),
          Paint()..color = _colours[i % 6].withValues(alpha: fade),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
