import 'package:flutter/widgets.dart';

/// Snow in a [Stack], in front of or behind the rest of it. It takes no touch
/// and no room, and it repaints alone.
class SnowLayer extends StatelessWidget {
  const SnowLayer({super.key, required this.painter});

  final CustomPainter? painter;

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: IgnorePointer(
      child: RepaintBoundary(child: CustomPaint(painter: painter)),
    ),
  );
}
