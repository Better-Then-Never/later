import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/assets/app_assets.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_palette.dart';
import '../../data/models/world.dart';
import '../../data/repositories/repositories.dart';
import '../passport/passport_book.dart';
import '../users/user_directory.dart';

/// The Passport (docs/passport/SPEC.md): a booklet of the places where
/// [uid] left capsules, from the summary the functions keep (one read;
/// with [viewerUid], the viewer's too). No header: the booklet on the
/// app's grey, a round back and share button floating over it. Opened
/// with [route], the closed passport grows out of what was tapped; going
/// back, it closes and shrinks into it again.
class WorldPage extends StatefulWidget {
  const WorldPage({
    super.key,
    required this.uid,
    this.viewerUid,
    this.focusTown,
    this.heroTag,
  });

  final String uid;

  /// The signed-in user when [uid] is a friend: the cover then opens at
  /// "You and" the friend.
  final String? viewerUid;

  /// A town just stamped (the new-stamp moment): the Passport opens at the
  /// page of its stamp, and the stamp lands.
  final String? focusTown;

  /// The [Hero] the passport grows out of and flies back into.
  final Object? heroTag;

  /// The Passport's own way in: no slide; the passport grows out of the
  /// [Hero] tagged [heroTag] on the page it is opened from (when given).
  static Route<void> route({
    required String uid,
    String? viewerUid,
    String? focusTown,
    Object? heroTag,
  }) => PassportRoute<void>(
    builder: (_) => WorldPage(
      uid: uid,
      viewerUid: viewerUid,
      focusTown: focusTown,
      heroTag: heroTag,
    ),
  );

  @override
  State<WorldPage> createState() => _WorldPageState();
}

class _WorldPageState extends State<WorldPage> {
  final _book = GlobalKey<PassportBookState>();
  late final Stream<WorldSummary> _world;
  Stream<WorldSummary>? _mine;
  bool _leaving = false;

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

  /// Back: the book closes first, then the page leaves.
  Future<void> _leave() async {
    if (_leaving) return;
    setState(() => _leaving = true);
    await _book.currentState?.close();
    if (mounted) Navigator.of(context).pop();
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
    Widget book(WorldSummary? world, WorldSummary? mine) => PassportBook(
      key: _book,
      uid: widget.uid,
      world: world,
      viewerUid: viewer,
      viewerWorld: mine,
      focusTown: widget.focusTown,
      heroTag: widget.heroTag,
    );
    // The buttons come once the passport has landed, and go before it
    // flies back.
    final arriving = ModalRoute.of(context)?.animation;
    Widget buttons = Row(
      children: [
        _FloatingButton(
          asset: AppIcons.goBack,
          label: l10n.commonBack,
          onTap: _leave,
        ),
        const Spacer(),
        _FloatingButton(
          asset: AppIcons.shareBlack,
          label: l10n.passportShare,
          onTap: () => unawaited(_book.currentState?.share()),
        ),
      ],
    );
    if (arriving != null && !AppMotion.reduced(context)) {
      buttons = FadeTransition(
        opacity: CurvedAnimation(
          parent: arriving,
          curve: const Interval(0.7, 1, curve: Curves.easeOut),
        ),
        child: buttons,
      );
    }
    return PopScope(
      canPop: _leaving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_leave());
      },
      child: Scaffold(
        backgroundColor: palette.backgroundAlt,
        body: Semantics(
          label: title,
          container: true,
          explicitChildNodes: true,
          child: Stack(
            children: [
              Positioned.fill(
                // The book 16 dp under the buttons.
                top: top + 8 + 44 + 16,
                child: StreamBuilder<WorldSummary>(
                  stream: _world,
                  builder: (context, snap) {
                    final world = snap.data;
                    final mine = _mine;
                    // Until it loads the book is its closed cover.
                    if (mine == null) return book(world, null);
                    return StreamBuilder<WorldSummary>(
                      stream: mine,
                      builder: (context, snap) => book(world, snap.data),
                    );
                  },
                ),
              ),
              // Over the book: a page rises past them as it turns.
              Positioned(left: 16, right: 16, top: top + 8, child: buttons),
            ],
          ),
        ),
      ),
    );
  }
}

/// A round white button floating over the page: 44 dp, a soft shadow.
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
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: palette.surface.withValues(alpha: 0.92),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: palette.shadowCard,
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Image.asset(asset, width: 24, height: 24, color: palette.icon),
        ),
      ),
    );
  }
}
