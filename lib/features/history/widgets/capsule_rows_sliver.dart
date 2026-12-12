import 'package:flutter/material.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_palette.dart';
import 'history_capsule_row.dart';

/// A card of capsule rows that builds only the rows on screen (a year can
/// hold hundreds): the card's surface, corners and shadow are painted
/// behind the whole list, the rows and their hairlines come as they scroll
/// in.
class CapsuleRowsSliver extends StatelessWidget {
  const CapsuleRowsSliver({
    super.key,
    required this.count,
    required this.rowBuilder,
  });

  final int count;
  final Widget Function(BuildContext context, int index) rowBuilder;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    const corner = Radius.circular(AppRadii.m);
    return DecoratedSliver(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: const BorderRadius.all(corner),
        boxShadow: AppShadows.card(context),
      ),
      sliver: SliverList.builder(
        itemCount: count,
        itemBuilder: (context, i) {
          final row = Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (i > 0)
                Divider(
                  height: 1,
                  thickness: 1,
                  indent: HistoryCapsuleRow.dividerIndent,
                  color: palette.divider,
                ),
              rowBuilder(context, i),
            ],
          );
          // The first and the last row keep inside the card's corners.
          if (i > 0 && i < count - 1) return row;
          return ClipRRect(
            borderRadius: BorderRadius.vertical(
              top: i == 0 ? corner : Radius.zero,
              bottom: i == count - 1 ? corner : Radius.zero,
            ),
            child: row,
          );
        },
      ),
    );
  }
}
