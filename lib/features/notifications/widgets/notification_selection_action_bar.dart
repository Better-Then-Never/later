import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_palette.dart';
import '../../../shared/widgets/pill_v2.dart';

/// While notifications are selected (a long press): a floating bar at the
/// bottom with Mark as read and Delete (owner, 3 Dec: the old card pushed
/// the list down and used stock icons). The count and Cancel are in the
/// header.
class NotificationSelectionActionBar extends StatelessWidget {
  final VoidCallback onDelete;
  final VoidCallback onMarkAsRead;

  const NotificationSelectionActionBar({
    super.key,
    required this.onDelete,
    required this.onMarkAsRead,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(28),
        border: palette.isDark ? Border.all(color: palette.cardBorder) : null,
        boxShadow: [
          BoxShadow(
            color: palette.shadowRaised,
            blurRadius: 24,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: PillV2(
              label: l10n.notificationsMarkAsRead,
              kind: PillV2Kind.soft,
              onTap: onMarkAsRead,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: PillV2(
              label: l10n.commonDelete,
              danger: true,
              onTap: onDelete,
            ),
          ),
        ],
      ),
    );
  }
}
