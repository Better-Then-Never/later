import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../app/session/session_controller.dart';
import '../../data/repositories/repositories.dart';
import '../../data/services/preferences_store.dart';
import 'auth_controller.dart';

/// Gives a sign-in page its [AuthController], wired to the session: a new
/// account goes straight to the profile step.
class AuthScope extends StatelessWidget {
  const AuthScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => AuthController(
      auth: context.read<AuthRepository>(),
      users: context.read<UserRepository>(),
      preferences: context.read<PreferencesStore>(),
      onNewAccount: context.read<SessionController>().expectNoProfile,
    ),
    child: child,
  );
}
