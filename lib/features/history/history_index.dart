import '../../data/models/capsule.dart';

/// What keeps a capsule closed after it is made.
enum CapsuleLockKind {
  /// Nothing: it could be opened at once.
  none,

  /// A day to wait for.
  day,

  /// A place to be at.
  place,

  /// A day, and then the place.
  both;

  static CapsuleLockKind of(Capsule capsule) {
    final made = capsule.createdAt;
    final openAt = capsule.openAt;
    // The same rule as CapsuleOpenings: a date not after its making is none.
    final day = openAt != null && (made == null || openAt.isAfter(made));
    if (capsule.opensHere) return day ? both : place;
    return day ? CapsuleLockKind.day : none;
  }
}

/// How a capsule stands for the user right now: what its row's square and
/// state line show.
enum CapsuleStanding {
  /// Saved on this phone, not sent yet.
  uploading,

  /// It waits for its day.
  waitsDay,

  /// It waits for its day, and then must be opened at its place.
  waitsDayThere,

  /// Nothing but its place keeps it closed (its day came, or it had none).
  waitsThere,

  /// It may be opened and has not been unwrapped yet.
  yours,

  /// Open.
  open;

  /// [mayOpen]: CapsuleLocks' answer (its date came and, for a place
  /// capsule, it was opened there). [wrapped]: CapsuleOpenings' answer.
  static CapsuleStanding of(
    Capsule capsule,
    DateTime now, {
    required bool mayOpen,
    bool wrapped = false,
  }) {
    if (capsule.pending) return uploading;
    if (mayOpen) return wrapped ? yours : open;
    if (!capsule.isOpen(now)) {
      return capsule.opensHere ? waitsDayThere : waitsDay;
    }
    return waitsThere;
  }

  bool get isWaiting =>
      this == waitsDay || this == waitsDayThere || this == waitsThere;
}

/// Where a waiting capsule stands on the "All waiting" page.
enum WaitingGroup {
  /// Its day is within seven days.
  thisWeek,

  /// Its day is before this calendar month ends.
  thisMonth,

  /// Its day is further away.
  later,

  /// Its day has come (or it had none): it opens when the user is there.
  whenThere;

  static WaitingGroup of(Capsule capsule, DateTime now) {
    final openAt = capsule.openAt;
    if (openAt == null || !openAt.isAfter(now)) return whenThere;
    if (openAt.difference(now) <= const Duration(days: 7)) return thisWeek;
    final local = openAt.toLocal();
    final today = now.toLocal();
    if (local.year == today.year && local.month == today.month) {
      return thisMonth;
    }
    return later;
  }
}

/// A town inside a month: one stop of the month's thread.
class HistoryTown {
  const HistoryTown(this.name, this.capsules);

  final String name;

  /// Newest first.
  final List<Capsule> capsules;

  int get count => capsules.length;
}

/// The capsules made in one calendar month.
class HistoryMonth {
  HistoryMonth(this.year, this.month, this.capsules);

  final int year;

  /// 1 to 12.
  final int month;

  /// Newest first.
  final List<Capsule> capsules;

  int get count => capsules.length;

  /// The first day of the month, for date formatting.
  DateTime get date => DateTime(year, month);

  /// The towns of the month in the order the user came to them (a town
  /// they came back to is one stop, at its first visit). Capsules without a
  /// town are in no stop.
  late final List<HistoryTown> towns = _towns();

  List<HistoryTown> _towns() {
    final byName = <String, List<Capsule>>{};
    // Oldest first, so the map keeps the order of the first visits.
    for (final capsule in capsules.reversed) {
      final name = capsule.placeName?.trim();
      if (name == null || name.isEmpty) continue;
      byName.putIfAbsent(name, () => []).insert(0, capsule);
    }
    return [for (final e in byName.entries) HistoryTown(e.key, e.value)];
  }

  /// The capsules by calendar day, the newest day first.
  late final List<HistoryDay> days = _days();

  List<HistoryDay> _days() {
    final days = <HistoryDay>[];
    for (final capsule in capsules) {
      final at = HistoryIndex.momentOf(capsule);
      final day = at == null ? null : DateTime(at.year, at.month, at.day);
      if (days.isEmpty || days.last.date != day) {
        days.add(HistoryDay(day, []));
      }
      days.last.capsules.add(capsule);
    }
    return days;
  }

  /// The days joined into outings, the newest first.
  late final List<HistoryOuting> outings = _outings();

  List<HistoryOuting> _outings() {
    final outings = <HistoryOuting>[];
    for (final day in days) {
      final last = outings.isEmpty ? null : outings.last;
      final date = day.date;
      final from = last?.from;
      // The day before the outing's first day (or the same) carries it on.
      final next =
          date != null &&
          from != null &&
          DateTime.utc(from.year, from.month, from.day)
                  .difference(DateTime.utc(date.year, date.month, date.day))
                  .inDays <=
              1;
      if (last != null && next) {
        last
          ..from = date
          ..capsules.addAll(day.capsules);
      } else {
        outings.add(HistoryOuting(date, date, [...day.capsules]));
      }
    }
    return outings;
  }
}

/// Days in a row with capsules (a trip, a weekend): one group of a month's
/// page. Days without a capsule between them start a new one.
class HistoryOuting {
  HistoryOuting(this.from, this.to, this.capsules);

  /// The first and the last day (the same for one day; null: just made).
  DateTime? from;
  final DateTime? to;

  /// Newest first.
  final List<Capsule> capsules;

  /// The towns of its capsules, in the order of the rows.
  List<String> get towns {
    final names = <String>[];
    for (final capsule in capsules) {
      final name = capsule.placeName?.trim();
      if (name != null && name.isNotEmpty && !names.contains(name)) {
        names.add(name);
      }
    }
    return names;
  }
}

/// The capsules of one calendar day (a null date: just made, no time yet).
class HistoryDay {
  const HistoryDay(this.date, this.capsules);

  final DateTime? date;
  final List<Capsule> capsules;
}

/// The capsules made in one calendar year.
class HistoryYear {
  const HistoryYear(this.year, this.months);

  final int year;

  /// The months that have capsules, newest first.
  final List<HistoryMonth> months;

  int get count => months.fold(0, (sum, m) => sum + m.count);

  /// Month [month] (1 to 12); null when nothing was made in it.
  HistoryMonth? monthOf(int month) {
    for (final m in months) {
      if (m.month == month) return m;
    }
    return null;
  }

  /// Every capsule of the year, newest first.
  Iterable<Capsule> get capsules => months.expand((m) => m.capsules);

  /// How many different towns its capsules name.
  int get townCount => {
    for (final m in months)
      for (final t in m.towns) t.name,
  }.length;
}

/// The user's capsules laid out for the "My capsules" page: by month and
/// year of the day they were made, and the waiting ones apart. Built from
/// the live list on every change; holds no state of its own.
class HistoryIndex {
  HistoryIndex._({
    required this.uploading,
    required this.capsules,
    required this.waiting,
    required this.opened,
    required this.months,
    required this.years,
    required this.townCount,
  });

  /// [mayOpen] says whether a capsule may be opened now (the app passes
  /// CapsuleLocks, which knows place capsules; by its date alone without).
  factory HistoryIndex.of(
    Iterable<Capsule> all, {
    required DateTime now,
    bool Function(Capsule capsule)? mayOpen,
  }) {
    final open = mayOpen ?? (Capsule c) => c.isOpen(now) && !c.opensHere;
    final uploading = <Capsule>[];
    final stored = <Capsule>[];
    for (final capsule in all) {
      (capsule.pending ? uploading : stored).add(capsule);
    }
    stored.sort(_newestFirst);

    final waiting = <Capsule>[];
    final opened = <Capsule>[];
    final months = <HistoryMonth>[];
    final towns = <String>{};
    for (final capsule in stored) {
      (open(capsule) ? opened : waiting).add(capsule);
      final name = capsule.placeName?.trim();
      if (name != null && name.isNotEmpty) towns.add(name);
      // A capsule whose time the server has not set yet was made now.
      final at = momentOf(capsule) ?? now.toLocal();
      if (months.isEmpty ||
          months.last.year != at.year ||
          months.last.month != at.month) {
        months.add(HistoryMonth(at.year, at.month, []));
      }
      months.last.capsules.add(capsule);
    }
    waiting.sort((a, b) => _soonestFirst(a, b, now));

    final years = <HistoryYear>[];
    for (final month in months) {
      if (years.isEmpty || years.last.year != month.year) {
        years.add(HistoryYear(month.year, []));
      }
      years.last.months.add(month);
    }

    return HistoryIndex._(
      uploading: uploading,
      capsules: stored,
      waiting: waiting,
      opened: opened,
      months: months,
      years: years,
      townCount: towns.length,
    );
  }

  /// Saved on this phone and not sent yet, in the store's order.
  final List<Capsule> uploading;

  /// Every stored capsule, newest first.
  final List<Capsule> capsules;

  /// Those that may not be opened yet: the soonest day first, then those
  /// that wait only for the user to be there.
  final List<Capsule> waiting;

  /// Those that may be opened, newest first.
  final List<Capsule> opened;

  /// Newest first; only months that have capsules.
  final List<HistoryMonth> months;

  /// Newest first; only years that have capsules.
  final List<HistoryYear> years;

  /// How many different towns the capsules name.
  final int townCount;

  bool get isEmpty => capsules.isEmpty && uploading.isEmpty;

  HistoryYear? yearOf(int year) {
    for (final y in years) {
      if (y.year == year) return y;
    }
    return null;
  }

  HistoryMonth? monthOf(int year, int month) => yearOf(year)?.monthOf(month);

  /// The waiting capsules of [group], in [waiting]'s order.
  List<Capsule> waitingIn(WaitingGroup group, DateTime now) => [
    for (final c in waiting)
      if (WaitingGroup.of(c, now) == group) c,
  ];

  /// When the moment happened, in the phone's time (null: not set yet).
  static DateTime? momentOf(Capsule capsule) => capsule.takenAt?.toLocal();

  static int _newestFirst(Capsule a, Capsule b) {
    final ta = a.takenAt, tb = b.takenAt;
    if (ta == null || tb == null) {
      return ta == null ? (tb == null ? 0 : -1) : 1;
    }
    return tb.compareTo(ta);
  }

  static int _soonestFirst(Capsule a, Capsule b, DateTime now) {
    final da = a.isOpen(now) ? null : a.openAt;
    final db = b.isOpen(now) ? null : b.openAt;
    if (da == null || db == null) {
      return da == null ? (db == null ? _newestFirst(a, b) : 1) : -1;
    }
    return da.compareTo(db);
  }
}
