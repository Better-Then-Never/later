import 'package:flutter/widgets.dart';

import '../engine/snow_weather.dart';
import 'page_shown.dart';
import 'snow_scope.dart';

/// No snow in the whole app while [child] is on screen, such as the camera.
class SnowPause extends StatefulWidget {
  const SnowPause({super.key, required this.child});

  final Widget child;

  @override
  State<SnowPause> createState() => _SnowPauseState();
}

class _SnowPauseState extends State<SnowPause> {
  SnowWeather? _weather;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final weather = SnowScope.maybeOf(context)?.weather;
    if (weather != _weather) _weather?.resume(this);
    _weather = weather;
    if (isPageShown(context)) {
      weather?.pause(this);
    } else {
      weather?.resume(this);
    }
  }

  @override
  void dispose() {
    _weather?.resume(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
