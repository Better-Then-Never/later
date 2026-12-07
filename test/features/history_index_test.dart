import 'package:flutter_test/flutter_test.dart';
import 'package:later/data/models/capsule.dart';
import 'package:later/features/history/history_controller.dart';
import 'package:later/features/history/history_index.dart';

Capsule _c(
  String id, {
  DateTime? at,
  DateTime? openAt,
  bool here = false,
  String? town,
  bool pending = false,
  List<String> coAuthors = const [],
}) => Capsule(
  id: id,
  ownerId: 'me',
  title: id,
  privacy: CapsulePrivacy.private,
  color: CapsuleColor.red,
  createdAt: at,
  openAt: openAt,
  openWhere: here ? OpenWhere.here : OpenWhere.anywhere,
  placeName: town,
  pending: pending,
  coAuthors: coAuthors,
);

List<String> _ids(Iterable<Capsule> l) => [for (final c in l) c.id];

void main() {
  final now = DateTime(2026, 12, 7, 12);

  group('CapsuleLockKind', () {
    test('reads the day and the place', () {
      final made = DateTime(2026, 11, 1);
      expect(CapsuleLockKind.of(_c('a', at: made)), CapsuleLockKind.none);
      expect(
        CapsuleLockKind.of(_c('a', at: made, openAt: made)),
        CapsuleLockKind.none,
        reason: 'a date that is the making itself is no wait',
      );
      expect(
        CapsuleLockKind.of(_c('a', at: made, openAt: DateTime(2027))),
        CapsuleLockKind.day,
      );
      expect(
        CapsuleLockKind.of(_c('a', at: made, here: true)),
        CapsuleLockKind.place,
      );
      expect(
        CapsuleLockKind.of(
          _c('a', at: made, openAt: DateTime(2027), here: true),
        ),
        CapsuleLockKind.both,
      );
    });
  });

  group('WaitingGroup', () {
    test('sorts by how far the day is', () {
      WaitingGroup of(DateTime? openAt, {bool here = false}) => WaitingGroup.of(
        _c('a', at: DateTime(2026), openAt: openAt, here: here),
        now,
      );
      expect(of(DateTime(2026, 12, 10)), WaitingGroup.thisWeek);
      expect(of(DateTime(2026, 12, 14, 12)), WaitingGroup.thisWeek);
      expect(of(DateTime(2026, 12, 25)), WaitingGroup.thisMonth);
      expect(of(DateTime(2027, 1, 2)), WaitingGroup.later);
      expect(of(null, here: true), WaitingGroup.whenThere);
      expect(of(DateTime(2026, 12, 1), here: true), WaitingGroup.whenThere);
    });
  });

  group('HistoryIndex', () {
    final list = [
      _c('up', pending: true),
      _c('dec2', at: DateTime(2026, 12, 5, 18), town: 'Warsaw'),
      _c('dec1', at: DateTime(2026, 12, 5, 9), town: 'Kraków'),
      _c(
        'wait-far',
        at: DateTime(2026, 12, 1),
        openAt: DateTime(2027, 6, 1),
        town: 'Warsaw',
      ),
      _c('nov', at: DateTime(2026, 11, 20), town: 'Gdańsk'),
      _c('wait-soon', at: DateTime(2026, 11, 2), openAt: DateTime(2026, 12, 9)),
      _c('there', at: DateTime(2026, 11, 1), here: true, town: 'Gdańsk'),
      _c('old', at: DateTime(2024, 3, 3), town: 'Warsaw'),
    ];
    // Out of order on purpose: the index sorts.
    final index = HistoryIndex.of(list.reversed, now: now);

    test('keeps uploading capsules apart', () {
      expect(_ids(index.uploading), ['up']);
      expect(index.capsules.any((c) => c.pending), isFalse);
      expect(index.isEmpty, isFalse);
      expect(HistoryIndex.of(const [], now: now).isEmpty, isTrue);
    });

    test('splits waiting from opened, the soonest day first', () {
      expect(_ids(index.waiting), ['wait-soon', 'wait-far', 'there']);
      expect(_ids(index.opened), ['dec2', 'dec1', 'nov', 'old']);
      expect(_ids(index.waitingIn(WaitingGroup.thisWeek, now)), ['wait-soon']);
      expect(_ids(index.waitingIn(WaitingGroup.whenThere, now)), ['there']);
    });

    test('a place capsule opened there is opened', () {
      final opened = HistoryIndex.of(
        list,
        now: now,
        mayOpen: (c) => c.isOpen(now),
      );
      expect(_ids(opened.waiting), ['wait-soon', 'wait-far']);
    });

    test('groups by month and year, newest first', () {
      expect(
        [for (final m in index.months) '${m.year}-${m.month}:${m.count}'],
        ['2026-12:3', '2026-11:3', '2024-3:1'],
      );
      expect(
        [for (final y in index.years) '${y.year}:${y.count}'],
        ['2026:6', '2024:1'],
      );
      expect(index.monthOf(2026, 11)!.capsules.first.id, 'nov');
      expect(index.monthOf(2026, 10), isNull);
      expect(index.yearOf(2025), isNull);
      expect(index.townCount, 3);
    });

    test('a month names its towns in the order of the visits', () {
      final december = index.monthOf(2026, 12)!;
      expect(
        [for (final t in december.towns) '${t.name}:${t.count}'],
        ['Warsaw:2', 'Kraków:1'],
      );
      expect(_ids(december.towns.first.capsules), ['dec2', 'wait-far']);
      expect(
        [for (final t in index.monthOf(2026, 11)!.towns) t.name],
        ['Gdańsk'],
        reason: 'a capsule without a town is in no stop',
      );
    });

    test('a month groups its capsules by day', () {
      final days = index.monthOf(2026, 12)!.days;
      expect([for (final d in days) d.date!.day], [5, 1]);
      expect(_ids(days.first.capsules), ['dec2', 'dec1']);
    });

    test('a capsule without a time yet is in this month, first', () {
      final fresh = HistoryIndex.of([..._slice(list), _c('new')], now: now);
      expect(fresh.capsules.first.id, 'new');
      expect(fresh.months.first.capsules.first.id, 'new');
      expect(fresh.months.first.days.first.date, isNull);
    });
  });

  group('HistoryController chips and filters', () {
    final list = [
      _c('open', at: DateTime(2026, 1, 1)),
      _c('wait', at: DateTime(2026, 1, 2), openAt: DateTime(2027)),
      _c('there', at: DateTime(2026, 1, 3), here: true),
      _c('team', at: DateTime(2026, 1, 4), coAuthors: ['friend']),
      _c('up', pending: true),
    ];
    List<String> shown(HistoryController c, {Set<String> fav = const {}}) =>
        _ids(c.apply(list, favorites: fav, now: now));

    test('the chips narrow by state and favourites', () {
      final c = HistoryController();
      expect(c.isFlat, isFalse);
      c.setChip(HistoryChip.waiting);
      expect(shown(c), ['wait', 'there']);
      expect(c.isFlat, isTrue);
      expect(c.isNarrowed, isTrue);
      c.setChip(HistoryChip.opened);
      expect(shown(c), ['open', 'team']);
      c.setChip(HistoryChip.favourites);
      expect(shown(c, fav: {'wait'}), ['wait']);
      c.setChip(HistoryChip.all);
      expect(shown(c), ['open', 'wait', 'there', 'team', 'up']);
    });

    test('the sheet filters by state, lock and who made it', () {
      final c = HistoryController()..setStateFilter(HistoryStateFilter.waiting);
      expect(shown(c), ['wait', 'there']);
      expect(c.filterCount, 1);
      c.setLockFilter(CapsuleLockKind.place);
      expect(shown(c), ['there']);
      expect(c.filterCount, 2);
      c
        ..resetAll()
        ..setMadeFilter(HistoryMadeFilter.withFriends);
      expect(shown(c), ['team']);
      c.setMadeFilter(HistoryMadeFilter.alone);
      expect(shown(c), ['open', 'wait', 'there', 'up']);
      c.resetAll();
      expect(c.filterCount, 0);
      expect(c.isFlat, isFalse);
    });

    test('a chip and a filter that disagree show nothing', () {
      final c = HistoryController()
        ..setChip(HistoryChip.opened)
        ..setStateFilter(HistoryStateFilter.waiting);
      expect(shown(c), isEmpty);
      c.setStateFilter(HistoryStateFilter.opened);
      expect(shown(c), ['open', 'team']);
    });

    test('resetting keeps the chip and the search', () {
      final c = HistoryController()
        ..setChip(HistoryChip.waiting)
        ..setLockFilter(CapsuleLockKind.day)
        ..resetAll();
      expect(c.chip, HistoryChip.waiting);
      expect(c.lockFilter, isNull);
    });
  });
  group('outings', () {
    test('days in a row are one group, a gap starts another', () {
      final index = HistoryIndex.of([
        _c('a', at: DateTime(2026, 11, 30, 9), town: 'Zegrze'),
        _c('b', at: DateTime(2026, 11, 29, 9), town: 'Warszawa'),
        _c('c', at: DateTime(2026, 11, 28, 20), town: 'Zegrze'),
        _c('d', at: DateTime(2026, 11, 16, 9), town: 'Zakopane'),
        _c('e', at: DateTime(2026, 11, 3, 9)),
      ], now: now);
      final outings = index.monthOf(2026, 11)!.outings;
      expect(
        [for (final o in outings) _ids(o.capsules)],
        [
          ['a', 'b', 'c'],
          ['d'],
          ['e'],
        ],
      );
      expect(outings.first.from, DateTime(2026, 11, 28));
      expect(outings.first.to, DateTime(2026, 11, 30));
      expect(outings.first.towns, ['Zegrze', 'Warszawa']);
      expect(outings[1].from, outings[1].to);
      expect(outings.last.towns, isEmpty);
    });

    test('a year counts its towns once', () {
      final index = HistoryIndex.of([
        _c('a', at: DateTime(2026, 11, 30), town: 'Zegrze'),
        _c('b', at: DateTime(2026, 5, 2), town: 'Zegrze'),
        _c('c', at: DateTime(2026, 5, 1), town: 'Sopot'),
      ], now: now);
      expect(index.yearOf(2026)!.townCount, 2);
    });
  });

  group('the draft of the sheet', () {
    test('changes nothing until it is copied back', () {
      final page = HistoryController()..setChip(HistoryChip.opened);
      final draft = page.draft()
        ..setSort(HistorySort.closest)
        ..setLockFilter(CapsuleLockKind.day)
        ..setFavoritesOnly(true);
      expect(draft.chip, HistoryChip.opened, reason: 'it counts as the page');
      expect(page.hasChoices, isFalse);
      page.copyChoices(draft);
      expect(page.sort, HistorySort.closest);
      expect(page.lockFilter, CapsuleLockKind.day);
      expect(page.filterCount, 2);
      expect(page.hasChoices, isTrue);
      page.resetAll();
      expect(page.hasChoices, isFalse);
      expect(page.chip, HistoryChip.opened);
    });
  });
}

List<Capsule> _slice(List<Capsule> list) =>
    list.where((c) => !c.pending).toList();
