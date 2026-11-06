import 'package:flutter/material.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import 'user_stamp.dart';
import 'verified_name.dart';

/// A person in a list: their stamp, the name in bold (with the verified
/// badge) and "@username" under it, then [trailing]. At least 64 dp tall.
class UserListTile extends StatelessWidget {
  final String uid;
  final String name;
  final String username;
  final double screenWidth;
  final VoidCallback? onTap;
  final Widget? trailing;

  const UserListTile({
    super.key,
    required this.uid,
    required this.name,
    required this.username,
    required this.screenWidth,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: onTap != null,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.04,
              vertical: 6,
            ),
            child: Row(
              children: [
                UserStamp(userId: uid, size: UserStamp.listSize),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      VerifiedName(
                        uid: uid,
                        name: name,
                        style: AppTextStyles.body.copyWith(
                          fontSize: 16,
                          height: 1.25,
                          fontWeight: FontWeight.bold,
                          color: palette.textPrimary,
                        ),
                        maxLines: 2,
                      ),
                      Text(
                        '@$username',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.body.copyWith(
                          height: 1.25,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: 10), trailing!],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
