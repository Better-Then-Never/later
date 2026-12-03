// The profile's pop-ups (Figma page 18, option 2A): what was tapped on top,
// the actions as large tiles two by two, anything else under them.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/features/profile/sheets/profile_sheet.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('tiles two by two under the preview; a tap answers', (
    tester,
  ) async {
    String? tapped;
    var pinned = false;
    await tester.pumpWidget(
      testApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Builder(
              builder: (context) => ProfileSheet(
                preview: const ProfileSheetPreview(
                  title: 'Anna Rossi',
                  lines: ['@anna · Kraków'],
                ),
                tiles: [
                  for (final label in ['Message', 'Capsule', 'Photo', 'Page'])
                    ProfileSheetTile(
                      icon: const SizedBox(),
                      label: label,
                      onTap: () => tapped = label,
                    ),
                ],
                below: [
                  ProfileSheetSwitch(
                    icon: const SizedBox(),
                    label: 'Pin to my profile',
                    value: pinned,
                    onChanged: (v) => pinned = v,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    final message = tester.getTopLeft(find.text('Message'));
    final capsule = tester.getTopLeft(find.text('Capsule'));
    final photo = tester.getTopLeft(find.text('Photo'));
    expect(capsule.dy, message.dy, reason: 'side by side');
    expect(capsule.dx, greaterThan(message.dx));
    expect(photo.dy, greaterThan(message.dy), reason: 'next row');
    expect(
      tester.getTopLeft(find.text('Anna Rossi')).dy,
      lessThan(message.dy),
      reason: 'the preview on top',
    );
    await tester.tap(find.text('Photo'));
    expect(tapped, 'Photo');
    await tester.tap(find.text('Pin to my profile'));
    expect(pinned, isTrue);
  });
}
