import '../../core/l10n/l10n.dart';
import '../../data/models/capsule.dart';
import 'history_index.dart';

/// Colour names in the app's language (the model's `label` stays English).
extension CapsuleColorL10n on CapsuleColor {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
    CapsuleColor.red => l10n.historyColorRed,
    CapsuleColor.blue => l10n.historyColorBlue,
    CapsuleColor.green => l10n.historyColorGreen,
    CapsuleColor.yellow => l10n.historyColorYellow,
    CapsuleColor.orange => l10n.historyColorOrange,
    CapsuleColor.purple => l10n.historyColorPurple,
  };
}

/// Visibility names in the app's language (the model's `label` stays
/// English).
extension CapsulePrivacyL10n on CapsulePrivacy {
  /// "Public", "Private", "Friends": the filter menu and button.
  String localizedLabel(AppLocalizations l10n) => switch (this) {
    CapsulePrivacy.public => l10n.historyPrivacyPublic,
    CapsulePrivacy.private => l10n.historyPrivacyPrivate,
    CapsulePrivacy.friends => l10n.historyPrivacyFriends,
  };

  /// "Only me", "Friends", "Everyone": who can see it, in a capsule's row.
  String whoLabel(AppLocalizations l10n) => switch (this) {
    CapsulePrivacy.public => l10n.capsulesWhoEveryone,
    CapsulePrivacy.private => l10n.capsulesWhoOnlyMe,
    CapsulePrivacy.friends => l10n.capsulesWhoFriends,
  };

  /// "Public visibility" etc.: the info row of a capsule in the list.
  String visibilityLabel(AppLocalizations l10n) => switch (this) {
    CapsulePrivacy.public => l10n.historyVisibilityPublic,
    CapsulePrivacy.private => l10n.historyVisibilityPrivate,
    CapsulePrivacy.friends => l10n.historyVisibilityFriends,
  };
}

/// What keeps a capsule closed, as the sort and filter sheet and the
/// Waiting page say it.
extension CapsuleLockKindL10n on CapsuleLockKind {
  String label(AppLocalizations l10n) => switch (this) {
    CapsuleLockKind.none => l10n.historyOpensAtOnce,
    CapsuleLockKind.day => l10n.historyOpensOnDay,
    CapsuleLockKind.place => l10n.historyOpensAtPlace,
    CapsuleLockKind.both => l10n.historyOpensBoth,
  };
}
