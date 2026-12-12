import 'package:flutter/material.dart';

import '../../../app/shell/navbar_widget.dart';
import '../../../core/theme/app_palette.dart';
import '../../../shared/loading/later_loading.dart';
import '../../../shared/widgets/v2/card_v2.dart';
import 'history_capsule_row.dart';

/// "My capsules" while its capsules load (Figma page 22, "Loading"): the
/// page in its own shape, in grey. Never a spinner.
class HistorySkeleton extends StatelessWidget {
  const HistorySkeleton({super.key, this.today = true, this.rows = 4});

  /// The two "Today" cards above the list.
  final bool today;
  final int rows;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SkeletonShimmer(
      child: ListView(
        clipBehavior: Clip.none,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          16,
          18,
          16,
          NavbarWidget.coveredHeight(context) + 16,
        ),
        children: [
          if (today) ...[
            const _Label(),
            const SizedBox(height: 12),
            const Row(children: [_Card(), SizedBox(width: 12), _Card()]),
            const SizedBox(height: 22),
          ],
          const _Label(),
          const SizedBox(height: 12),
          CardV2(
            child: Column(
              children: [
                for (var i = 0; i < rows; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      thickness: 1,
                      indent: HistoryCapsuleRow.dividerIndent,
                      color: context.palette.divider,
                    ),
                  const _Row(),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _Label extends StatelessWidget {
  const _Label();

  @override
  Widget build(BuildContext context) => const Align(
    alignment: AlignmentDirectional.centerStart,
    child: Skeleton(width: 96, height: 10, radius: 5),
  );
}

class _Card extends StatelessWidget {
  const _Card();

  @override
  Widget build(BuildContext context) => const SizedBox(
    width: 168,
    child: CardV2(
      padding: EdgeInsets.fromLTRB(8, 8, 8, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Skeleton(width: 152, height: 152, radius: 14),
          SizedBox(height: 8),
          Skeleton(width: 110, height: 10, radius: 5),
          SizedBox(height: 8),
          Skeleton(width: 130, height: 14, radius: 7),
          SizedBox(height: 8),
          Skeleton(width: 84, height: 10, radius: 5),
        ],
      ),
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    child: Row(
      children: [
        Skeleton(width: 68, height: 68, radius: 12),
        SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Skeleton(width: 150, height: 14, radius: 7),
            SizedBox(height: 8),
            Skeleton(width: 110, height: 10, radius: 5),
            SizedBox(height: 8),
            Skeleton(width: 76, height: 10, radius: 5),
          ],
        ),
      ],
    ),
  );
}
