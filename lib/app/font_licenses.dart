import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../core/assets/app_assets.dart';

/// The bundled fonts' licenses (SIL Open Font License) for the app's open
/// source licenses page. Registered once at start; read from the assets.
abstract final class FontLicenses {
  static bool _registered = false;

  static void register() {
    if (_registered) return;
    _registered = true;
    LicenseRegistry.addLicense(() async* {
      for (final (name, path) in AppFontLicenses.all) {
        yield LicenseEntryWithLineBreaks([
          name,
        ], await rootBundle.loadString(path));
      }
    });
  }
}
