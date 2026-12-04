import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/session/session_controller.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/capsule.dart';
import '../../../features/friends/friends_store.dart';
import '../../../features/users/user_directory.dart';
import '../user/user_round_avatar.dart';

/// Who left a capsule (and with whom), under its title (Figma "Author"):
/// everyone's 24 dp picture side by side, the first name in bold and
/// "with …" after it; a tap on a picture opens that person's profile.
/// Others see it unless the author chose not to be shown (`showAuthor`);
/// the owner and the co-authors always see everyone who made it, themselves
/// too ("You with Carol").
class CapsuleAuthorRow extends StatelessWidget {
  const CapsuleAuthorRow({super.key, required this.capsule, this.top = 0});

  final Capsule capsule;

  /// Space above it, only when it shows.
  final double top;

  /// Whether [capsule] shows its author to [viewer].
  static bool shows(Capsule capsule, String? viewer) =>
      capsule.ownerId.isNotEmpty &&
      capsule.ownerId != viewer &&
      (capsule.showAuthor || capsule.coAuthors.contains(viewer));

  /// The co-authors [viewer] sees named on [capsule] (never themselves).
  static List<String> coAuthorsShown(Capsule capsule, String? viewer) {
    final insider =
        capsule.ownerId == viewer || capsule.coAuthors.contains(viewer);
    if (!capsule.showAuthor && !insider) return const [];
    return [
      for (final id in capsule.coAuthors)
        if (id != viewer) id,
    ];
  }

  /// The names [capsule] shows to the viewer ("Bob Stone", "Bob Stone with
  /// Carol", "With Carol"), or null when it shows nobody or the names are
  /// still loading. It listens to [UserDirectory]: call it from a build.
  static String? namesOf(BuildContext context, Capsule capsule) {
    final me = context.read<SessionController>().uid;
    final showOwner = shows(capsule, me);
    final others = coAuthorsShown(capsule, me);
    if (!showOwner && others.isEmpty) return null;
    final (name, withNames) = _names(context, capsule, showOwner, others);
    final l10n = context.l10n;
    if (showOwner) {
      if (name.isEmpty) return null;
      return withNames.isEmpty ? name : l10n.capsulesByWith(name, withNames);
    }
    return withNames.isEmpty ? null : l10n.capsulesWith(withNames);
  }

  /// The author's name when [capsule] shows it to the viewer, else null (also
  /// while it is loading). It listens to [UserDirectory]: call it from a
  /// build.
  static String? ownerNameOf(BuildContext context, Capsule capsule) {
    final me = context.read<SessionController>().uid;
    if (!shows(capsule, me)) return null;
    final name = context.select<UserDirectory, String>(
      (d) => d.profile(capsule.ownerId)?.name ?? '',
    );
    return name.isEmpty ? null : name;
  }

  /// The first word of [ownerNameOf], for short buttons ("Reply to Jonas").
  static String? ownerFirstNameOf(BuildContext context, Capsule capsule) =>
      ownerNameOf(context, capsule)?.split(' ').first;

  static (String, String) _names(
    BuildContext context,
    Capsule capsule,
    bool showOwner,
    List<String> others,
  ) => context.select<UserDirectory, (String, String)>(
    (d) => (
      showOwner ? d.profile(capsule.ownerId)?.name ?? '' : '',
      [
        for (final id in others) d.profile(id)?.name ?? '',
      ].where((n) => n.isNotEmpty).join(', '),
    ),
  );

  /// Everyone [viewer] sees on [capsule], for the row of pictures: the
  /// viewer first when they made it (shown as "You"), then the author, then
  /// the co-authors. Empty when nobody is shown: a stranger's capsule
  /// whose author hid, or your own capsule made alone.
  static List<String> peopleShown(Capsule capsule, String? viewer) {
    if (capsule.ownerId.isEmpty) return const [];
    final insider =
        capsule.ownerId == viewer || capsule.coAuthors.contains(viewer);
    if (!capsule.showAuthor && !insider) return const [];
    final people = <String>{
      if (insider && viewer != null) viewer,
      capsule.ownerId,
      ...capsule.coAuthors,
    }.toList();
    // Yours alone: nothing to say.
    return people.length == 1 && people.single == viewer ? const [] : people;
  }

  /// Pictures shown side by side; more people are only named.
  static const maxPictures = 4;

  @override
  Widget build(BuildContext context) {
    final me = context.read<SessionController>().uid;
    final people = peopleShown(capsule, me);
    if (people.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    // Everyone's name ("You" for the viewer); empty while one is loading.
    final names = context.select<UserDirectory, List<String>>(
      (d) => [
        for (final id in people)
          id == me ? l10n.capsulesYou : d.profile(id)?.name ?? '',
      ],
      // A new list each time: compare what is in it.
    );
    final known = [
      for (final n in names)
        if (n.isNotEmpty) n,
    ];
    if (names.first.isEmpty || known.isEmpty) {
      return SizedBox(height: 24 + top);
    }
    final first = known.first;
    final others = known.skip(1).join(', ');
    // Owner, 4 Dec: everyone who made it is seen, in pictures and by name
    // ("You with Carol", "Bob Stone with you"): only "me" showed before.
    final text = others.isEmpty ? first : l10n.capsulesByWith(first, others);
    final label = others.isEmpty && people.first != me
        ? l10n.capsulesBy(first)
        : text;
    final palette = context.palette;
    final regular = TextStyle(
      fontFamily: kAppFontFamily,
      fontSize: 14,
      height: 1.3,
      color: palette.textSecondary,
    );
    final bold = regular.copyWith(
      fontWeight: FontWeight.bold,
      color: palette.textPrimary,
    );
    // The first name in bold, the rest ("with Carol") regular and grey.
    final at = text.indexOf(first);
    final words = at < 0
        ? TextSpan(text: text, style: regular)
        : TextSpan(
            children: [
              TextSpan(text: text.substring(0, at), style: regular),
              TextSpan(text: first, style: bold),
              TextSpan(text: text.substring(at + first.length), style: regular),
            ],
          );
    final pictured = people.take(maxPictures).toList();
    // A tap opens the first person who is not you.
    final open = people.where((id) => id != me).firstOrNull;
    void openProfile(String uid) {
      final isFriend = context.read<FriendsStore>().friendIds.contains(uid);
      isFriend
          ? AppRoutes.toFriendProfile(context, uid)
          : AppRoutes.toAddFriendProfile(context, uid);
    }

    const step = 17.0;
    return Padding(
      padding: EdgeInsets.only(top: top),
      child: Semantics(
        button: open != null,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: open == null ? null : () => openProfile(open),
          child: ExcludeSemantics(
            child: Row(
              children: [
                // The pictures, each a little over the one before.
                SizedBox(
                  width: 24 + step * (pictured.length - 1),
                  height: 24,
                  child: Stack(
                    children: [
                      for (final (i, id) in pictured.indexed.toList().reversed)
                        Positioned(
                          left: i * step,
                          child: GestureDetector(
                            onTap: id == me ? null : () => openProfile(id),
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: palette.surface,
                                  width: 1.5,
                                  strokeAlign: BorderSide.strokeAlignOutside,
                                ),
                              ),
                              child: UserRoundAvatar(userId: id, radius: 12),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text.rich(
                    words,
                    // Names of friends who made it too get a second line.
                    maxLines: others.isEmpty ? 1 : 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
