import 'package:flutter/material.dart';

import '../../../core/theme/app_palette.dart';
import 'user_stamp.dart';

/// Placeholder of a user row while it loads (a grey stamp-sized square and
/// two text bars).
class UserRowSkeleton extends StatelessWidget {
  final double screenWidth;

  const UserRowSkeleton({super.key, required this.screenWidth});

  @override
  Widget build(BuildContext context) {
    final color = context.palette.skeleton;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.02,
        vertical: 10,
      ),
      child: Row(
        children: [
          Container(
            width: UserStamp.listSize,
            height: UserStamp.listSize,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(width: screenWidth * 0.3, height: 14, color: color),
              const SizedBox(height: 6),
              Container(width: screenWidth * 0.2, height: 11, color: color),
            ],
          ),
        ],
      ),
    );
  }
}
