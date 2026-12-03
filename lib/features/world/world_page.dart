import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/assets/app_assets.dart';
import '../passport/passport_skeleton.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_palette.dart';
import '../../data/models/world.dart';
import '../../data/repositories/repositories.dart';
import '../passport/passport_book.dart';
import '../users/user_directory.dart';

/// The Passport (B7, Profile v4): a booklet of the places where [uid] left
/// capsules, from the summary the functions keep (one read; with
/// [viewerUid], the viewer's too). Country names come from the phone in
/// the app's language. The share button sends the open page as a picture.
class WorldPage extends StatefulWidget {
  const WorldPage({
    super.key,
    required this.uid,
    this.viewerUid,
    this.focusTown,
  });

  final String uid;

  /// The signed-in user when [uid] is a friend: the Passport then opens at
  /// "You and" the friend.
  final String? viewerUid;

  /// A town just stamped (the new-stamp moment): the Passport opens at the
  /// page of its stamp.
  final String? focusTown;

  @override
  State<WorldPage> createState() => _WorldPageState();
}

class _WorldPageState extends State<WorldPage> {
  final _book = GlobalKey<PassportBookState>();
  late final Stream<WorldSummary> _world;
  Stream<WorldSummary>? _mine;

  /// The viewer when this is a friend's Passport.
  String? get _viewer {
    final viewer = widget.viewerUid;
    return viewer == null || viewer == widget.uid ? null : viewer;
  }

  @override
  void initState() {
    super.initState();
    final social = context.read<SocialRepository>();
    _world = social.watchWorld(widget.uid);
    final viewer = _viewer;
    if (viewer != null) _mine = social.watchWorld(viewer);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final viewer = _viewer;
    final first = context.select<UserDirectory, String>(
      (d) => (d.profile(widget.uid)?.name ?? '').trim().split(' ').first,
    );
    final title = viewer == null || first.isEmpty
        ? l10n.worldTitle
        : l10n.profileFriendPassport(first);
    final top = MediaQuery.viewPaddingOf(context).top;
    // Figma page 19 (P2): no header; the booklet on the app's own grey,
    // a round back and share button floating over it (owner, 3 Dec).
    return Scaffold(
      backgroundColor: palette.backgroundAlt,
      body: Semantics(
        label: title,
        container: true,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16, top + 8, 16, 8),
              child: Row(
                children: [
                  _FloatingButton(
                    asset: AppIcons.goBack,
                    label: l10n.commonBack,
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                  const Spacer(),
                  _FloatingButton(
                    asset: AppIcons.shareBlack,
                    label: l10n.passportShare,
                    onTap: () => _book.currentState?.share(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: StreamBuilder<WorldSummary>(
                stream: _world,
                builder: (context, snap) {
                  final world = snap.data;
                  if (world == null) return const PassportSkeleton();
                  final mine = _mine;
                  if (mine == null || viewer == null) {
                    return PassportBook(
                      key: _book,
                      uid: widget.uid,
                      world: world,
                      focusTown: widget.focusTown,
                    );
                  }
                  return StreamBuilder<WorldSummary>(
                    stream: mine,
                    builder: (context, snap) {
                      final myWorld = snap.data;
                      if (myWorld == null) return const PassportSkeleton();
                      return PassportBook(
                        key: _book,
                        uid: widget.uid,
                        world: world,
                        viewerUid: viewer,
                        viewerWorld: myWorld,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A round white button floating over the page, 44 dp, its soft shadow.
class _FloatingButton extends StatelessWidget {
  const _FloatingButton({
    required this.asset,
    required this.label,
    required this.onTap,
  });

  final String asset;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: palette.surface,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: palette.shadowCard,
                blurRadius: 12,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Image.asset(asset, width: 24, height: 24, color: palette.icon),
        ),
      ),
    );
  }
}
