import 'package:flutter/material.dart';

import '../../core/assets/app_assets.dart';

/// One of the app's drawn icons (`AppIcons.drawn…`), used like [Icon]. At
/// the same [size] it is as big as the Material icon it replaced.
///
/// A black drawing takes [color] (the icon theme's when null). A drawing in
/// colour ([AppIcons.drawnInColour]) shows as drawn and ignores [color],
/// but for the flame: it is white inside a black line, and [color] fills
/// it. [greyed] takes the colour out (locked, not started).
class DrawnIcon extends StatelessWidget {
  const DrawnIcon(
    this.asset, {
    super.key,
    this.size = 24,
    this.color,
    this.greyed = false,
  });

  final String asset;
  final double size;
  final Color? color;
  final bool greyed;

  /// The luminance of each colour, paler; alpha kept.
  static const _grey = ColorFilter.matrix([
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 0.55, 0, //
  ]);

  @override
  Widget build(BuildContext context) {
    if (!AppIcons.drawnInColour.contains(asset)) {
      return Image.asset(
        asset,
        width: size,
        height: size,
        color: color ?? IconTheme.of(context).color,
        colorBlendMode: BlendMode.srcIn,
        filterQuality: FilterQuality.medium,
        excludeFromSemantics: true,
      );
    }
    // The whole square of the sheet: the drawing may reach past the middle
    // the black ones are cut to, so it is laid over the box's edges.
    final whole = size * 512 / 400;
    final fill = asset == AppIcons.drawnFlame ? color : null;
    Widget picture = Image.asset(
      asset,
      width: whole,
      height: whole,
      color: fill,
      colorBlendMode: fill == null ? null : BlendMode.modulate,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    );
    if (greyed) picture = ColorFiltered(colorFilter: _grey, child: picture);
    return SizedBox.square(
      dimension: size,
      // Its own size whatever the box is made to be (a parent may stretch
      // it), centred.
      child: OverflowBox(
        minWidth: 0,
        minHeight: 0,
        maxWidth: whole,
        maxHeight: whole,
        child: picture,
      ),
    );
  }
}
