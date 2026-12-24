import 'package:flutter/widgets.dart';

/// Whether the page around [context] is shown: its tab is chosen and no other
/// page covers it.
bool isPageShown(BuildContext context) =>
    // Its replacement, `valuesOf`, is not in the Flutter that CI builds with.
    // ignore: deprecated_member_use
    TickerMode.of(context);
