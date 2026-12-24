import 'package:flutter/widgets.dart';

import '../../../core/theme/app_motion.dart';
import '../engine/snow_bank.dart';
import '../engine/snow_drift.dart';
import '../engine/snow_weather.dart';
import '../painting/drift_painter.dart';
import '../painting/particle_painters.dart';
import 'page_shown.dart';
import 'snow_layer.dart';
import 'snow_scope.dart';

/// Lets snow pile up on the top edge of [child], a bar, where a finger sweeps
/// it off.
///
/// [child] is laid out, painted and touched as if this was not there: the
/// drift lies in front of it, the crumbs that break off fall behind it. Of the
/// page behind the drift, `SnowGrip` keeps sideways drags.
/// Without a `SnowHost` above, this is just [child].
class SnowLedge extends StatefulWidget {
  const SnowLedge({
    super.key,
    required this.radius,
    this.limit,
    required this.child,
  });

  /// Of the bar's top corners: the snow bends round them.
  final double radius;

  /// How high the snow may lie (dp), when something close above the bar has to
  /// stay readable. As soon as this changes the snow sinks to it, or has room
  /// to grow back.
  final double? limit;
  final Widget child;

  @override
  State<SnowLedge> createState() => _SnowLedgeState();
}

class _SnowLedgeState extends State<SnowLedge> {
  /// Both null while the bar stays bare.
  SnowWeather? _weather;
  SnowBank? _bank;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = SnowScope.maybeOf(context);
    final weather = scope?.barPictures == null ? null : scope?.weather;
    if (weather != _weather) {
      _clear();
      _weather = weather;
      _bank = weather?.addBank(_toBar);
    }
    // Under a sheet or a dialog the page is still shown, but not touched.
    _bank?.isCovered =
        !isPageShown(context) || !(ModalRoute.isCurrentOf(context) ?? true);
    weather?.clock.wake();
  }

  @override
  void dispose() {
    _clear();
    super.dispose();
  }

  void _clear() {
    if (_bank case final bank?) _weather?.removeBank(bank);
    _bank = null;
  }

  Offset? _toBar(Offset onScreen) {
    final bar = context.findRenderObject();
    if (bar is! RenderBox || !bar.attached || !bar.hasSize) return null;
    return bar.globalToLocal(onScreen);
  }

  @override
  Widget build(BuildContext context) {
    final scope = SnowScope.maybeOf(context);
    if (scope == null) return widget.child;
    final pictures = scope.barPictures;
    final bank = _bank;
    final isBare = pictures == null || bank == null;
    return Stack(
      alignment: Alignment.topLeft,
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        SnowLayer(painter: isBare ? null : CrumbPainter(bank.crumbs, pictures)),
        widget.child,
        TweenAnimationBuilder(
          tween: Tween(end: widget.limit ?? SnowDrift.highest),
          duration: AppMotion.of(context, AppMotion.standard),
          curve: AppMotion.emphasizedCurve,
          builder: (context, limit, _) => SnowLayer(
            painter: isBare
                ? null
                : DriftPainter(
                    bank.drift,
                    pictures,
                    radius: widget.radius,
                    limit: limit,
                    onResized: scope.weather.clock.wake,
                  ),
          ),
        ),
      ],
    );
  }
}
