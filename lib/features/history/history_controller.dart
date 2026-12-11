import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../../core/l10n/l10n.dart';
import '../../data/models/capsule.dart';
import '../../data/models/geo_position.dart';
import 'capsule_labels.dart';
import 'history_index.dart';

enum HistorySort {
  /// Repository order: newest first.
  none,
  oldest,
  newest,
  closest,
  farthest;

  /// Menu and button label in the app's language ([AppL10n.current] when
  /// [l10n] is null); null for [none].
  String? label([AppLocalizations? l10n]) {
    final strings = l10n ?? AppL10n.current;
    return switch (this) {
      HistorySort.none => null,
      HistorySort.oldest => strings.historySortOldest,
      HistorySort.newest => strings.historySortNewest,
      HistorySort.closest => strings.historySortClosest,
      HistorySort.farthest => strings.historySortFarthest,
    };
  }

  /// One word for the sort and filter sheet ("Newest").
  String? shortLabel(AppLocalizations l10n) => switch (this) {
    HistorySort.none => null,
    HistorySort.oldest => l10n.historySortShortOldest,
    HistorySort.newest => l10n.historySortShortNewest,
    HistorySort.closest => l10n.historySortShortNearest,
    HistorySort.farthest => l10n.historySortShortFarthest,
  };
}

/// The chips under the header of "My capsules".
enum HistoryChip { all, waiting, opened, favourites }

/// The "State" choice of the sort and filter sheet.
enum HistoryStateFilter { waiting, opened }

/// The "Made" choice of the sort and filter sheet.
enum HistoryMadeFilter {
  /// By the user alone.
  alone,

  /// With friends as co-authors.
  withFriends,
}

/// Search, sort, filter and selection state of the History page. The list
/// itself lives in OwnCapsulesStore; [apply] derives what is shown.
class HistoryController extends ChangeNotifier {
  String _query = '';
  HistorySort _sort = HistorySort.none;
  CapsuleColor? _colorFilter;
  CapsulePrivacy? _privacyFilter;
  bool _favoritesOnly = false;
  HistoryChip _chip = HistoryChip.all;
  HistoryStateFilter? _stateFilter;
  CapsuleLockKind? _lockFilter;
  HistoryMadeFilter? _madeFilter;
  final Set<String> _selected = {};

  String get searchQuery => _query;
  HistorySort get sort => _sort;
  CapsuleColor? get colorFilter => _colorFilter;
  CapsulePrivacy? get privacyFilter => _privacyFilter;
  bool get favoritesOnly => _favoritesOnly;
  HistoryChip get chip => _chip;
  HistoryStateFilter? get stateFilter => _stateFilter;
  CapsuleLockKind? get lockFilter => _lockFilter;
  HistoryMadeFilter? get madeFilter => _madeFilter;

  /// How many choices of the sort and filter sheet narrow the list (its
  /// dot on the header, and its chips).
  int get filterCount =>
      (_colorFilter != null ? 1 : 0) +
      (_privacyFilter != null ? 1 : 0) +
      (_favoritesOnly ? 1 : 0) +
      (_stateFilter != null ? 1 : 0) +
      (_lockFilter != null ? 1 : 0) +
      (_madeFilter != null ? 1 : 0);

  /// The page shows a flat list of matches instead of its months: a
  /// search, a chip other than "All", a filter or a sort is on.
  bool get isFlat => isFlatWith(_chip);

  /// The same for a tab that is not the chosen one (the tabs lie side by
  /// side, each with its own list).
  bool isFlatWith(HistoryChip chip) =>
      _query.isNotEmpty ||
      chip != HistoryChip.all ||
      filterCount > 0 ||
      _sort != HistorySort.none;

  /// The sort and filter sheet changed something (the dot on its icon).
  bool get hasChoices => filterCount > 0 || _sort != HistorySort.none;

  bool get isSelectionMode => _selected.isNotEmpty;

  /// A search or filter narrows the list (sorting does not).
  bool get isNarrowed =>
      _query.trim().isNotEmpty || _chip != HistoryChip.all || filterCount > 0;
  int get selectedCount => _selected.length;
  Set<String> get selectedIds => Set.unmodifiable(_selected);
  bool isSelected(String id) => _selected.contains(id);

  /// Text of the sort button: the chosen sort or "Sort By". Widgets pass
  /// `context.l10n`; without it [AppL10n.current] is used.
  String activeSortLabel([AppLocalizations? l10n]) {
    final strings = l10n ?? AppL10n.current;
    return _sort.label(strings) ?? strings.historySortBy;
  }

  /// Text of the filter button: the active filters or "Filter By".
  String activeFilterLabel([AppLocalizations? l10n]) {
    final strings = l10n ?? AppL10n.current;
    final parts = [
      ?_colorFilter?.localizedLabel(strings),
      ?_privacyFilter?.localizedLabel(strings),
      if (_favoritesOnly) strings.historyFilterFavorite,
    ];
    return parts.isEmpty ? strings.historyFilterBy : parts.join(' · ');
  }

  void updateSearchQuery(String query) {
    final next = query.trim().toLowerCase();
    if (next == _query) return;
    _query = next;
    notifyListeners();
  }

  void setSort(HistorySort sort) {
    _sort = sort;
    notifyListeners();
  }

  void setChip(HistoryChip chip) {
    if (chip == _chip) return;
    _chip = chip;
    notifyListeners();
  }

  /// Null clears it (also for the three below).
  void setStateFilter(HistoryStateFilter? state) {
    _stateFilter = state;
    notifyListeners();
  }

  void setLockFilter(CapsuleLockKind? kind) {
    _lockFilter = kind;
    notifyListeners();
  }

  void setMadeFilter(HistoryMadeFilter? made) {
    _madeFilter = made;
    notifyListeners();
  }

  void clearColorFilter() {
    _colorFilter = null;
    notifyListeners();
  }

  void clearPrivacyFilter() {
    _privacyFilter = null;
    notifyListeners();
  }

  void setColorFilter(CapsuleColor? color) {
    _colorFilter = color;
    notifyListeners();
  }

  void setPrivacyFilter(CapsulePrivacy? privacy) {
    _privacyFilter = privacy;
    notifyListeners();
  }

  void setFavoritesOnly(bool value) {
    _favoritesOnly = value;
    notifyListeners();
  }

  void resetSort() => setSort(HistorySort.none);

  /// Takes the sort and the filters of [other] (the sheet's draft, when its
  /// button is pressed); the search, the chip and the selection stay.
  void copyChoices(HistoryController other) {
    _sort = other._sort;
    _colorFilter = other._colorFilter;
    _privacyFilter = other._privacyFilter;
    _favoritesOnly = other._favoritesOnly;
    _stateFilter = other._stateFilter;
    _lockFilter = other._lockFilter;
    _madeFilter = other._madeFilter;
    notifyListeners();
  }

  /// A copy for the sheet to change: the same search, chip and choices.
  HistoryController draft() => HistoryController()
    .._query = _query
    .._chip = _chip
    ..copyChoices(this);

  void resetFilters() {
    _colorFilter = null;
    _privacyFilter = null;
    _favoritesOnly = false;
    _stateFilter = null;
    _lockFilter = null;
    _madeFilter = null;
    notifyListeners();
  }

  /// The sort and the sheet's filters; the chip and the search stay.
  void resetAll() {
    _sort = HistorySort.none;
    resetFilters();
  }

  void toggleSelection(String id) {
    if (!_selected.remove(id)) _selected.add(id);
    notifyListeners();
  }

  void clearSelection() {
    if (_selected.isEmpty) return;
    _selected.clear();
    notifyListeners();
  }

  /// Drops selected ids that are no longer in the list (deleted elsewhere).
  void retainSelection(Iterable<String> existingIds) {
    final before = _selected.length;
    _selected.retainAll(existingIds.toSet());
    if (_selected.length != before) notifyListeners();
  }

  /// The capsules to show, given the live list, the favourite ids and the
  /// user's position (needed for the distance sort only). [mayOpen] says
  /// whether a capsule may be opened now (the app passes CapsuleLocks; by
  /// its date alone without), for the waiting and opened choices.
  List<Capsule> apply(
    List<Capsule> capsules, {
    Set<String> favorites = const {},
    GeoPosition? from,
    bool Function(Capsule capsule)? mayOpen,
    DateTime? now,
    HistoryChip? chip,
  }) {
    // Another tab's list when [chip] is given.
    final chosen = chip ?? _chip;
    final at = now ?? DateTime.now();
    final open = mayOpen ?? (Capsule c) => c.isOpen(at) && !c.opensHere;
    final wantOpen = switch ((chosen, _stateFilter)) {
      (HistoryChip.waiting, HistoryStateFilter.opened) ||
      (HistoryChip.opened, HistoryStateFilter.waiting) => null,
      (HistoryChip.waiting, _) || (_, HistoryStateFilter.waiting) => false,
      (HistoryChip.opened, _) || (_, HistoryStateFilter.opened) => true,
      _ => null,
    };
    // The chip and the sheet ask for opposite states: nothing is both.
    final neither =
        wantOpen == null &&
        _stateFilter != null &&
        (chosen == HistoryChip.waiting || chosen == HistoryChip.opened);
    if (neither) return [];
    final result = capsules.where((c) {
      if (wantOpen != null && !c.pending && open(c) != wantOpen) return false;
      if (wantOpen != null && c.pending) return false;
      if (chosen == HistoryChip.favourites && !favorites.contains(c.id)) {
        return false;
      }
      if (_lockFilter != null && CapsuleLockKind.of(c) != _lockFilter) {
        return false;
      }
      if (_madeFilter != null &&
          c.coAuthors.isEmpty != (_madeFilter == HistoryMadeFilter.alone)) {
        return false;
      }
      // The title, or the place (a town's capsules from the Passport).
      if (_query.isNotEmpty &&
          !c.title.toLowerCase().contains(_query) &&
          !(c.placeName?.toLowerCase().contains(_query) ?? false)) {
        return false;
      }
      if (_colorFilter != null && c.color != _colorFilter) return false;
      if (_privacyFilter != null && c.privacy != _privacyFilter) return false;
      if (_favoritesOnly && !favorites.contains(c.id)) return false;
      return true;
    }).toList();

    switch (_sort) {
      case HistorySort.none:
        break;
      case HistorySort.oldest:
        result.sort((a, b) => _createdCompare(a, b));
      case HistorySort.newest:
        result.sort((a, b) => _createdCompare(b, a));
      case HistorySort.closest:
      case HistorySort.farthest:
        if (from != null) {
          final closest = _sort == HistorySort.closest;
          result.sort((a, b) {
            final da = distanceMeters(from, a.location);
            final db = distanceMeters(from, b.location);
            // Capsules without a location always go last.
            if (da == null || db == null) {
              return da == null ? (db == null ? 0 : 1) : -1;
            }
            return closest ? da.compareTo(db) : db.compareTo(da);
          });
        }
    }
    return result;
  }

  /// A pending server timestamp (null) means "just created": newest.
  static int _createdCompare(Capsule a, Capsule b) {
    final ta = a.createdAt, tb = b.createdAt;
    if (ta == null || tb == null) {
      return ta == null ? (tb == null ? 0 : 1) : -1;
    }
    return ta.compareTo(tb);
  }

  static double? distanceMeters(GeoPosition? from, GeoPosition? to) {
    if (from == null || to == null) return null;
    return Geolocator.distanceBetween(
      from.latitude,
      from.longitude,
      to.latitude,
      to.longitude,
    );
  }
}
