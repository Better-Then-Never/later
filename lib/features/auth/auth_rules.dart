/// What the app asks of an email and a password before it sends them.
/// The server has the last word (Firebase's own password policy); these
/// only save a round trip and explain themselves on the page.
abstract final class AuthRules {
  /// Shortest password the app takes (NIST 800-63B: length over symbols).
  static const minPassword = 8;

  /// Firebase's own limit.
  static const maxPassword = 128;

  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  /// Looks like an email: something@something.tld, no spaces.
  static bool isEmail(String input) => _email.hasMatch(input.trim());

  /// Email accounts made from here on (v0.0.40, the first version that
  /// sends the link) must confirm their email before they get in. Older
  /// accounts were never sent a link and are not asked.
  static final confirmEmailFrom = DateTime.utc(2026, 12, 4, 16);

  /// Whether the account has to confirm its email before using the app.
  static bool mustConfirmEmail({
    required bool hasPassword,
    required bool verified,
    required DateTime? createdAt,
  }) =>
      hasPassword &&
      !verified &&
      createdAt != null &&
      createdAt.isAfter(confirmEmailFrom);

  /// The passwords everyone tries first.
  static const _tooCommon = {
    'password',
    'password1',
    'passw0rd',
    '12345678',
    '123456789',
    '1234567890',
    '87654321',
    'qwertyui',
    'qwerty123',
    'qwertyuiop',
    'iloveyou',
    'letmein123',
    'abc12345',
  };

  /// Too easy to guess whatever its length: a well-known password, or one
  /// character repeated.
  static bool isCommon(String password) {
    final lower = password.toLowerCase();
    if (_tooCommon.contains(lower)) return true;
    return lower.isNotEmpty && lower.split('').toSet().length == 1;
  }

  /// 0 (nothing typed) to 4 (strong): 1 is too short or too common, 2 is
  /// the least the app takes. Length counts most (12 is good, 16 strong);
  /// three kinds of characters make a short one good too.
  static int strength(String password) {
    if (password.isEmpty) return 0;
    if (password.length < minPassword || isCommon(password)) return 1;
    var kinds = 0;
    if (password.contains(RegExp('[a-z]'))) kinds++;
    if (password.contains(RegExp('[A-Z]'))) kinds++;
    if (password.contains(RegExp('[0-9]'))) kinds++;
    if (password.contains(RegExp('[^A-Za-z0-9]'))) kinds++;
    if (password.length >= 16) return 4;
    return password.length >= 12 || kinds >= 3 ? 3 : 2;
  }

  /// Whether the app takes this password for a new account.
  static bool acceptsPassword(String password) => strength(password) >= 2;
}
