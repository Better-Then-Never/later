import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../../core/theme/app_motion.dart';
import '../engine/snow_quality.dart';
import '../engine/snow_weather.dart';
import '../painting/particle_painters.dart';
import '../painting/snow_pictures.dart';
import '../snow_settings.dart';
import 'snow_grip.dart';
import 'snow_layer.dart';
import 'snow_scope.dart';

/// Lets it snow over [child], which has to fill the screen.
///
/// It snows in winter, while [settings] say so and motion is not reduced, and
/// stops while the app is in the background or a `SnowPause` is shown. The
/// widgets are the same in summer, only without anything to draw: [child]
/// keeps its place and its state whatever the weather does.
class SnowHost extends StatefulWidget {
  const SnowHost({super.key, required this.settings, required this.child});

  final SnowSettings settings;
  final Widget child;

  /// Whether the phone asks for less motion, so that no snow falls whatever
  /// the settings say. iPhones report it apart from the media query, so a change
  /// there does not rebuild [context].
  static bool isMotionReduced(BuildContext context) =>
      AppMotion.reduced(context) ||
      WidgetsBinding.instance.accessibilityFeatures.reduceMotion;

  @override
  State<SnowHost> createState() => _SnowHostState();
}

class _SnowHostState extends State<SnowHost> with WidgetsBindingObserver {
  // The frames of a debug build are always late: they say nothing about the
  // phone.
  final _weather = SnowWeather(quality: kDebugMode ? null : SnowQuality());

  /// Drawn when it first snows, so never in summer.
  SnowPictures? _pictures;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.settings.addListener(_onChanged);
  }

  @override
  void didUpdateWidget(SnowHost old) {
    super.didUpdateWidget(old);
    if (old.settings == widget.settings) return;
    old.settings.removeListener(_onChanged);
    widget.settings.addListener(_onChanged);
    _update();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _update();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _onChanged();

  @override
  void didChangeAccessibilityFeatures() => _onChanged();

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.settings.removeListener(_onChanged);
    _weather.dispose();
    _pictures?.dispose();
    super.dispose();
  }

  void _onChanged() => setState(_update);

  void _update() {
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    _weather.update(
      widget.settings,
      motionReduced: SnowHost.isMotionReduced(context),
      isHidden: switch (WidgetsBinding.instance.lifecycleState) {
        null ||
        AppLifecycleState.resumed ||
        AppLifecycleState.inactive => false,
        AppLifecycleState.hidden ||
        AppLifecycleState.paused ||
        AppLifecycleState.detached => true,
      },
      screen: MediaQuery.sizeOf(context),
      pixelRatio: pixelRatio,
    );
    final pictures = _pictures;
    if (pictures == null
        ? _weather.isSnowing
        : pictures.pixelRatio != pixelRatio) {
      pictures?.dispose();
      _pictures = SnowPictures(pixelRatio);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pictures = _pictures;
    final coversBars = _weather.isSnowing && widget.settings.drifts;
    return SnowScope(
      weather: _weather,
      barPictures: coversBars ? pictures : null,
      child: Stack(
        alignment: Alignment.topLeft,
        fit: StackFit.passthrough,
        children: [
          widget.child,
          SnowLayer(
            painter: pictures == null
                ? null
                : FlakePainter(_weather.flakes, pictures),
          ),
          Positioned.fill(child: SnowGrip(weather: _weather)),
        ],
      ),
    );
  }
}
