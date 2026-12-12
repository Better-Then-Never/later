import 'package:flutter/material.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/capsule.dart';

/// The colours a capsule not opened yet is shown in.
abstract final class CapsuleWrap {
  /// A capsule's pin colour.
  static Color pinColorOf(CapsuleColor color) => switch (color) {
    CapsuleColor.red => AppColors.capsuleRed,
    CapsuleColor.blue => AppColors.capsuleBlue,
    CapsuleColor.green => AppColors.capsuleGreen,
    CapsuleColor.yellow => AppColors.capsuleYellow,
    CapsuleColor.orange => AppColors.capsuleOrange,
    CapsuleColor.purple => AppColors.capsulePurple,
  };

  /// The wrapping's colour: the capsule's, paler in light, deeper in dark.
  static Color coverOf(CapsuleColor color, {required bool dark}) {
    final pin = pinColorOf(color);
    return dark
        ? Color.lerp(pin, AppColors.mediaBlack, 0.7)!
        : Color.lerp(pin, AppColors.onAccent, 0.6)!;
  }
}

/// The cover pattern: the app's line icons scattered on the capsule's
/// colour, as the profile covers are (a 4 × 4 tile of 60 dp cells, every
/// other row shifted). [cell] makes it smaller for a list's square.
class CapsuleWrapPattern extends StatelessWidget {
  const CapsuleWrapPattern({
    super.key,
    required this.cover,
    required this.pin,
    required this.dark,
    this.cell = 60,
  });

  final Color cover;
  final String pin;
  final bool dark;

  /// The side of one cell of the pattern; the icons are 0.4 of it.
  final double cell;

  double get _cell => cell;
  double get _icon => cell * 0.4;

  @override
  Widget build(BuildContext context) {
    final marks = [
      AppIcons.capsuleTimer,
      AppIcons.capsuleLocation,
      AppIcons.cameraFull,
      AppIcons.friendsBook,
      AppIcons.messagesNew,
      AppIcons.capsulePrivacy,
      pin,
    ];
    return RepaintBoundary(
      child: ColoredBox(
        color: cover,
        child: LayoutBuilder(
          builder: (context, box) {
            final rows = (box.maxHeight / _cell).ceil() + 1;
            final cols = (box.maxWidth / _cell).ceil() + 1;
            return ClipRect(
              child: Stack(
                children: [
                  for (var row = 0; row < rows; row++)
                    for (var col = 0; col < cols; col++) _mark(marks, row, col),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _mark(List<String> marks, int row, int col) {
    final r = row % 4;
    final c = col % 4;
    final name = marks[((r * 4 + c) * 3 + r) % marks.length];
    final isPin = name == pin;
    final alpha = (isPin ? 0.24 : 0.17) * (dark ? 1.2 : 1);
    return Positioned(
      left: col * _cell + (row.isOdd ? _cell / 2 : 0) + _cell * 8 / 60,
      top: row * _cell + _cell * 12 / 60,
      width: _icon,
      child: Transform.rotate(
        angle: ((r * 7 + c * 13) % 9 - 4) * 0.06,
        child: Image.asset(
          name,
          width: _icon,
          opacity: AlwaysStoppedAnimation(alpha),
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}
