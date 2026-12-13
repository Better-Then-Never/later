import 'package:flutter/material.dart';

/// One of the owner's drawn icons (`AppIcons.drawn…`), used like [Icon]:
/// the drawing is black and takes [color] (the icon theme's when null). It
/// is as big, at the same [size], as the Material icon it replaced.
class DrawnIcon extends StatelessWidget {
  const DrawnIcon(this.asset, {super.key, this.size = 24, this.color});

  final String asset;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => Image.asset(
    asset,
    width: size,
    height: size,
    color: color ?? IconTheme.of(context).color,
    colorBlendMode: BlendMode.srcIn,
    filterQuality: FilterQuality.medium,
    excludeFromSemantics: true,
  );
}
