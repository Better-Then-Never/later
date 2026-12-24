import 'package:flutter/rendering.dart';

import '../engine/flake_field.dart';
import '../engine/snow_crumbs.dart';
import 'snow_pictures.dart';

/// The falling flakes, over the whole screen.
class FlakePainter extends CustomPainter {
  FlakePainter(this.flakes, this.pictures) : super(repaint: flakes);

  final FlakeField flakes;
  final SnowPictures pictures;

  @override
  void paint(Canvas canvas, Size size) {
    if (flakes.isGone) return;
    flakes.sprites.draw(canvas, pictures.flakes);
  }

  @override
  bool shouldRepaint(FlakePainter old) =>
      old.flakes != flakes || old.pictures != pictures;
}

/// The crumbs of a broken drift, behind the bar they fall from.
class CrumbPainter extends CustomPainter {
  CrumbPainter(this.crumbs, this.pictures) : super(repaint: crumbs);

  final SnowCrumbs crumbs;
  final SnowPictures pictures;

  @override
  void paint(Canvas canvas, Size size) {
    // Nobody else is told how high the bar is.
    crumbs.resize(size.height, pixelRatio: pictures.pixelRatio);
    if (crumbs.areFlying) crumbs.sprites.draw(canvas, pictures.crumbs);
  }

  @override
  bool shouldRepaint(CrumbPainter old) =>
      old.crumbs != crumbs || old.pictures != pictures;
}
