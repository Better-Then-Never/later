import 'package:flutter/material.dart';

import '../../loading/later_loading.dart';
import 'user_stamp.dart';

/// Placeholder of a user row while it loads: a stamp-sized block and two
/// lines, with the shimmer (Figma "Loading states"). In a card of several,
/// pass [shimmer] false and wrap the card's rows in one [SkeletonShimmer].
class UserRowSkeleton extends StatelessWidget {
  final double screenWidth;
  final bool shimmer;

  const UserRowSkeleton({
    super.key,
    required this.screenWidth,
    this.shimmer = true,
  });

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.02,
        vertical: 10,
      ),
      child: Row(
        children: [
          const Skeleton(
            width: UserStamp.listSize,
            height: UserStamp.listSize,
            radius: 6,
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Skeleton(width: screenWidth * 0.3, height: 14),
              const SizedBox(height: 6),
              Skeleton(width: screenWidth * 0.2, height: 11),
            ],
          ),
        ],
      ),
    );
    return shimmer ? SkeletonShimmer(child: row) : row;
  }
}
