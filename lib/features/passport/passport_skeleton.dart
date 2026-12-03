import 'package:flutter/material.dart';

import '../../shared/loading/later_loading.dart';

import '../../core/theme/app_palette.dart';

/// The Passport while its summary loads: the closed booklet's outline where
/// the cover will be, the page dots and a line for the hint; never a blank
/// page (Figma "Passport / Loading").
class PassportSkeleton extends StatelessWidget {
  const PassportSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final skeleton = context.palette.skeleton;
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    return SkeletonShimmer(
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(40, 24, 40, 8),
              child: Center(
                child: AspectRatio(
                  aspectRatio: 0.7,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: skeleton,
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(6),
                        right: Radius.circular(18),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < 3; i++)
                Container(
                  width: i == 0 ? 16 : 6,
                  height: 6,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: skeleton,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
            ],
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(24, 12, 24, 20 + bottom),
            child: Container(width: 120, height: 12, color: skeleton),
          ),
        ],
      ),
    );
  }
}
