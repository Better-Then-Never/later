import 'package:flutter/widgets.dart';

import '../engine/snow_weather.dart';
import '../painting/snow_pictures.dart';

/// What the `SnowHost` hands down to the ledges and pauses under it.
class SnowScope extends InheritedWidget {
  const SnowScope({
    super.key,
    required this.weather,
    required this.barPictures,
    required super.child,
  });

  final SnowWeather weather;

  /// What to draw the snow on the bars with; null while they stay bare.
  final SnowPictures? barPictures;

  static SnowScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SnowScope>();

  @override
  bool updateShouldNotify(SnowScope old) =>
      old.weather != weather || old.barPictures != barPictures;
}
