import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/session/session_controller.dart';
import '../../core/assets/app_assets.dart';
import '../../core/l10n/l10n.dart';
import '../../core/logging/app_logger.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../data/models/user_profile.dart';
import '../../data/repositories/repositories.dart';
import '../../shared/motion/app_motion_widgets.dart';
import '../../shared/widgets/popup/popup_notification_service.dart';
import '../settings/account_settings.dart';
import 'widgets/auth_art.dart';
import 'widgets/auth_ui.dart';

/// "Almost there" (Figma "Sign in / Your profile"): the name and the
/// username of an account that has no profile yet. Step 2 of creating an
/// account, the first page after a first Google sign-in, and where an
/// app closed between the two steps opens again.
///
/// Google's name is filled in and a free username is suggested from the
/// email, so most people only press Continue. While typing, the page says
/// whether the username is free.
class ProfileSetupPage extends StatefulWidget {
  const ProfileSetupPage({super.key});

  @override
  State<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends State<ProfileSetupPage> {
  final _name = TextEditingController();
  final _username = TextEditingController();
  final _usernameFocus = FocusNode();
  bool _saving = false;
  Timer? _lookUp;

  /// The username last looked up and whether someone has it; null while
  /// typing or when it breaks the rules.
  String? _checked;
  bool _taken = false;

  /// The user typed a username themselves: no suggestion replaces it.
  bool _typed = false;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthRepository>();
    final name = auth.currentDisplayName ?? '';
    _name.text = name.characters.take(UserProfile.maxName).toString();
    unawaited(_suggest(auth.currentEmail));
  }

  @override
  void dispose() {
    _lookUp?.cancel();
    _name.dispose();
    _username.dispose();
    _usernameFocus.dispose();
    super.dispose();
  }

  /// A free username from the email's first part: "alice", else
  /// "alice27", a few tries.
  Future<void> _suggest(String? email) async {
    final seed = email?.split('@').first ?? '';
    if (seed.isEmpty) return;
    final users = context.read<UserRepository>();
    final base = Usernames.sanitize(seed);
    try {
      for (var i = 0; i < 4; i++) {
        final candidate = i == 0
            ? base
            : '$base${(DateTime.now().microsecond + i * 37) % 90 + 10}';
        final taken = await users.isUsernameTaken(candidate);
        if (!mounted || _typed) return;
        if (taken) continue;
        setState(() {
          _username.text = candidate;
          _checked = candidate;
          _taken = false;
        });
        return;
      }
    } catch (e) {
      AppLogger.warning('Could not suggest a username', error: e);
    }
  }

  /// Looks the typed username up half a second after the last keystroke.
  void _onUsernameChanged(String input) {
    _typed = true;
    _lookUp?.cancel();
    setState(() => _checked = null);
    final username = Usernames.normalize(input);
    if (Usernames.validate(username) != null) return;
    _lookUp = Timer(const Duration(milliseconds: 500), () => _check(username));
  }

  Future<void> _check(String username) async {
    final bool taken;
    try {
      taken = await context.read<UserRepository>().isUsernameTaken(username);
    } catch (e) {
      AppLogger.warning('Could not check the username', error: e);
      return;
    }
    // Typed on meanwhile: the answer is about an older name.
    if (!mounted || Usernames.normalize(_username.text) != username) return;
    setState(() {
      _checked = username;
      _taken = taken;
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    final uid = context.read<SessionController>().uid;
    if (uid == null) return;
    setState(() => _saving = true);
    final failure = await AccountSettings.completeProfile(
      context.read<UserRepository>(),
      context.read<AuthRepository>(),
      uid,
      name: _name.text,
      username: _username.text,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    // On success the profile arrives and the app moves on by itself.
    if (failure != null) {
      PopupNotificationService.showError(
        context: context,
        message: failure.message,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final session = context.read<SessionController>();
    final hasPassword = context.read<AuthRepository>().hasPassword;
    final checked = _checked;
    final free = checked != null && !_taken;
    return AuthPage(
      title: l10n.authProfileTitle,
      subtitle: l10n.authProfileSubtitle,
      leading: l10n.settingsLogOut,
      onLeading: session.signOut,
      step: hasPassword ? 2 : null,
      children: [
        Center(
          child: ListenableBuilder(
            listenable: _name,
            builder: (context, _) {
              final name = _name.text.trim();
              return InitialStamp(
                initial: name.isEmpty
                    ? '?'
                    : name.characters.first.toUpperCase(),
              );
            },
          ),
        ),
        const SizedBox(height: 18),
        AuthFieldCard(
          error: checked != null && _taken,
          children: [
            AuthField(
              controller: _name,
              label: l10n.settingsName,
              // Nothing to suggest (no Google name): start typing here.
              autofocus: _name.text.isEmpty,
              maxLength: UserProfile.maxName,
              keyboardType: TextInputType.name,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              enabled: !_saving,
            ),
            AuthField(
              controller: _username,
              focusNode: _usernameFocus,
              label: l10n.settingsUsername,
              prefix: '@',
              maxLength: Usernames.maxLength,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.newUsername],
              enabled: !_saving,
              trailing: AppSwap(
                child: free
                    ? Image.asset(
                        AppIcons.profileDone,
                        key: const ValueKey('free'),
                        width: 22,
                        height: 22,
                        color: AppColors.brandGreen,
                      )
                    : const SizedBox.shrink(key: ValueKey('none')),
              ),
              onChanged: _onUsernameChanged,
              onSubmitted: (_) => _save(),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(32, 12, 32, 0),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    checked == null
                        ? ''
                        : _taken
                        ? l10n.settingsUsernameTaken('@$checked')
                        : l10n.settingsUsernameAvailable('@$checked'),
                    style: AuthStyle.caption(context).copyWith(
                      fontWeight: FontWeight.bold,
                      color: _taken ? AppColors.danger : palette.accentText,
                    ),
                  ),
                ),
              ),
              ListenableBuilder(
                listenable: _username,
                builder: (context, _) => Text(
                  l10n.commonCharCounter(
                    _username.text.characters.length,
                    Usernames.maxLength,
                  ),
                  style: AuthStyle.caption(context),
                ),
              ),
            ],
          ),
        ),
        AuthNote('${l10n.commonUsernameRules}. ${l10n.authProfileChangeLater}'),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AuthStyle.textSide),
          child: AuthButton(
            label: l10n.commonContinue,
            busy: _saving,
            onPressed: checked != null && _taken ? null : _save,
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
