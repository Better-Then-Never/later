import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/data/models/capsule.dart';
import 'package:later/features/history/history_index.dart';
import 'package:later/features/history/widgets/capsule_square.dart';
import 'package:later/features/history/widgets/history_capsule_row.dart';

import '../helpers/test_app.dart';

final _now = DateTime(2026, 12, 7, 12);

Capsule _c({
  DateTime? openAt,
  bool here = false,
  bool pending = false,
  CapsulePrivacy privacy = CapsulePrivacy.friends,
  String title = 'Summer, do not peek',
}) => Capsule(
  id: 'a',
  ownerId: 'me',
  title: title,
  privacy: privacy,
  color: CapsuleColor.green,
  createdAt: DateTime(2026, 11, 12, 9),
  openAt: openAt,
  openWhere: here ? OpenWhere.here : OpenWhere.anywhere,
  placeName: 'Kraków',
  pending: pending,
);

Future<void> _pump(WidgetTester tester, Capsule capsule, {double width = 411}) {
  tester.view.physicalSize = Size(width, 400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return tester.pumpWidget(
    testApp(
      home: Scaffold(
        body: HistoryCapsuleRow(
          capsule: capsule,
          now: _now,
          isFavorite: false,
          onFavoriteTap: () {},
        ),
      ),
    ),
  );
}

CapsuleStanding _standing(WidgetTester tester) =>
    tester.widget<CapsuleSquare>(find.byType(CapsuleSquare)).standing;

void main() {
  test('CapsuleStanding reads the locks', () {
    CapsuleStanding of(
      Capsule c, {
      bool mayOpen = false,
      bool wrapped = false,
    }) => CapsuleStanding.of(c, _now, mayOpen: mayOpen, wrapped: wrapped);
    expect(of(_c(pending: true), mayOpen: true), CapsuleStanding.uploading);
    expect(of(_c(), mayOpen: true), CapsuleStanding.open);
    expect(of(_c(), mayOpen: true, wrapped: true), CapsuleStanding.yours);
    expect(of(_c(openAt: DateTime(2027))), CapsuleStanding.waitsDay);
    expect(
      of(_c(openAt: DateTime(2027), here: true)),
      CapsuleStanding.waitsDayThere,
    );
    expect(of(_c(here: true)), CapsuleStanding.waitsThere);
    expect(
      of(_c(openAt: DateTime(2026, 12), here: true)),
      CapsuleStanding.waitsThere,
    );
    expect(CapsuleStanding.waitsThere.isWaiting, isTrue);
    expect(CapsuleStanding.yours.isWaiting, isFalse);
  });

  testWidgets('a capsule that waits for a day is wrapped and says when', (
    tester,
  ) async {
    await _pump(tester, _c(openAt: DateTime(2026, 12, 19, 16)));
    expect(_standing(tester), CapsuleStanding.waitsDay);
    expect(find.text('Kraków · left 12 Nov 2026 · Friends'), findsOneWidget);
    expect(find.text('Opens in 12d 4h · on 19 Dec 2026'), findsOneWidget);
    expect(tester.getSize(find.byType(HistoryCapsuleRow)).height, 92);
  });

  testWidgets('a place capsule shows a piece of map', (tester) async {
    await _pump(tester, _c(here: true, privacy: CapsulePrivacy.private));
    expect(_standing(tester), CapsuleStanding.waitsThere);
    expect(find.byType(MapPiece), findsOneWidget);
    expect(find.text('Be there to open'), findsOneWidget);
    expect(find.text('Kraków · left 12 Nov 2026 · Only me'), findsOneWidget);
  });

  testWidgets('a day and a place: wrapped, with the small map', (tester) async {
    await _pump(tester, _c(openAt: DateTime(2027, 1, 1), here: true));
    expect(_standing(tester), CapsuleStanding.waitsDayThere);
    expect(find.byType(MapPiece), findsOneWidget);
    expect(find.text('Opens on 1 Jan 2027, here'), findsOneWidget);
  });

  testWidgets('an open capsule: its day and who sees it', (tester) async {
    await _pump(tester, _c(privacy: CapsulePrivacy.public));
    expect(_standing(tester), CapsuleStanding.open);
    expect(find.text('Kraków · 12 Nov 2026'), findsOneWidget);
    expect(find.text('Open · Everyone'), findsOneWidget);
  });

  testWidgets('one that opened yesterday says so', (tester) async {
    await _pump(tester, _c(openAt: DateTime(2026, 12, 6, 8)));
    expect(find.text('Kraków · left 12 Nov · opened 6 Dec'), findsOneWidget);
    expect(find.text('Opened yesterday · Friends'), findsOneWidget);
  });

  testWidgets('uploading, and nothing overflows on a 320 dp phone', (
    tester,
  ) async {
    await _pump(
      tester,
      _c(pending: true, title: 'A very long title that cannot fit anywhere'),
      width: 320,
    );
    expect(_standing(tester), CapsuleStanding.uploading);
    expect(find.text('Waiting for connection'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
