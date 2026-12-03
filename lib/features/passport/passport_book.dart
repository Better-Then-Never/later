import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/router/app_routes.dart';
import '../../core/l10n/l10n.dart';
import '../../core/logging/app_logger.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/user_profile.dart';
import '../../data/models/world.dart';
import '../../data/services/country_names.dart';
import '../../shared/widgets/popup/popup_notification_service.dart';
import '../users/user_directory.dart';
import 'passport_cover.dart';
import 'passport_data.dart';
import 'passport_photo_page.dart';
import 'passport_sheets.dart';
import 'passport_stamps_page.dart';
import 'passport_together_page.dart';
import 'passport_visas_page.dart';
import 'passport_year_page.dart';

/// The Passport booklet (Figma page 19, direction A, E2): the cover and the
/// pages of [PassportData.book], each the same size, turned like paper
/// around the spine on the left under the finger. Page dots and a hint
/// under it. [viewerWorld] (a friend's Passport) adds You and a friend;
/// your own Passport ends with your year when it has one.
class PassportBook extends StatefulWidget {
  const PassportBook({
    super.key,
    required this.uid,
    required this.world,
    this.viewerUid,
    this.viewerWorld,
    this.focusTown,
    this.now,
  });

  final String uid;
  final WorldSummary world;

  /// The signed-in user, when this is a friend's Passport.
  final String? viewerUid;
  final WorldSummary? viewerWorld;
  final String? focusTown;

  /// Today, for the year page (tests).
  final DateTime? now;

  /// Every page's size: the book is drawn at it and scaled to the screen.
  static const pageSize = Size(328, 596);

  @override
  State<PassportBook> createState() => PassportBookState();
}

class PassportBookState extends State<PassportBook>
    with SingleTickerProviderStateMixin {
  /// Where the book is open: 2.3 is page 2 turned a third of the way.
  late final AnimationController _turn;
  int _landed = 0;
  double _dragFrom = 0;
  double _pageWidth = PassportBook.pageSize.width;
  final Map<int, GlobalKey> _shots = {};
  Map<String, String> _names = const {};
  String? _asked;
  int _count = 1;

  bool get _friend => widget.viewerUid != null && widget.viewerWorld != null;

  int get page => _turn.value.round().clamp(0, _count - 1);

  @override
  void initState() {
    super.initState();
    final world = widget.world;
    final leaves = PassportData.book(
      world,
      together: _friend,
      year: !_friend && _yearOf(world) != null,
    );
    _count = leaves.length;
    // A friend's Passport starts closed: its cover opens at You and them
    // (owner, 3 Dec); a new stamp opens at its page.
    _landed = PassportData.openAt(
      leaves,
      PassportData.towns(world),
      focusTown: widget.focusTown,
      together: false,
    );
    _turn = AnimationController.unbounded(
      vsync: this,
      value: _landed.toDouble(),
    )..addListener(_onTurn);
  }

  PassportYear? _yearOf(WorldSummary world) =>
      PassportData.year(world, (widget.now ?? DateTime.now()).year);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _askNames();
  }

  @override
  void didUpdateWidget(PassportBook oldWidget) {
    super.didUpdateWidget(oldWidget);
    _askNames();
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  void _onTurn() {
    // A page lies flat: a light tick, a firmer one when the cover opens.
    final now = _turn.value;
    if ((now - now.round()).abs() < 0.001 && now.round() != _landed) {
      final from = _landed;
      _landed = now.round();
      if (from == 0 && _landed == 1) {
        unawaited(HapticFeedback.mediumImpact());
      } else {
        unawaited(HapticFeedback.selectionClick());
      }
    }
    setState(() {});
  }

  void _askNames() {
    final language = context.l10n.localeName;
    final codes = {
      for (final c in widget.world.countries) c.code,
      for (final c in widget.viewerWorld?.countries ?? const <CountryVisit>[])
        c.code,
    }.toList()..sort();
    final key = '$language:${codes.join(',')}';
    if (key == _asked) return;
    _asked = key;
    context.read<CountryNames>().of(codes, language).then((names) {
      if (mounted && _asked == key) setState(() => _names = names);
    });
  }

  String _country(String code) => _names[code] ?? code;

  GlobalKey _shot(int page) => _shots.putIfAbsent(page, GlobalKey.new);

  /// Turns to [target]: one turn per page, quicker when several riffle.
  void turnTo(int target) {
    final to = target.clamp(0, _count - 1).toDouble();
    final pages = (to - _turn.value).abs();
    if (pages < 0.001) {
      _turn.value = to;
      return;
    }
    if (AppMotion.reduced(context)) {
      _turn.value = to;
      return;
    }
    // One page in AppMotion.slow-ish 480 ms; each more riffles in 60.
    final ms = pages <= 1 ? 480 * pages : 480 + 60 * (pages - 1);
    final time = Duration(milliseconds: ms.round().clamp(160, 1400));
    unawaited(
      _turn.animateTo(to, duration: time, curve: AppMotion.emphasizedCurve),
    );
  }

  void _dragStart(DragStartDetails d) {
    _turn.stop();
    _dragFrom = _turn.value.roundToDouble();
  }

  void _dragUpdate(DragUpdateDetails d) {
    // A page's width under the finger is one whole turn.
    final next = _turn.value - d.delta.dx / _pageWidth;
    // Past the first or the last page it gives a little, then stops.
    _turn.value = next.clamp(-0.08, _count - 1 + 0.08);
  }

  void _dragEnd(DragEndDetails d) {
    final v = d.primaryVelocity ?? 0;
    final moved = _turn.value - _dragFrom;
    var target = _dragFrom;
    if (v < -350 || moved > 0.3) target = _dragFrom + 1;
    if (v > 350 || moved < -0.3) target = _dragFrom - 1;
    turnTo(target.round());
  }

  /// Sends the open page as a picture (Figma 7192:1508).
  Future<void> share() async {
    final l10n = context.l10n;
    final boundary = _shots[page]?.currentContext?.findRenderObject();
    if (boundary is! RenderRepaintBoundary || !boundary.hasSize) return;
    try {
      final image = await boundary.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (data == null) throw StateError('no png');
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              data.buffer.asUint8List(),
              mimeType: 'image/png',
              name: 'later_passport.png',
            ),
          ],
          fileNameOverrides: const ['later_passport.png'],
          text: l10n.passportShareText,
        ),
      );
    } catch (e) {
      AppLogger.debug('Passport share failed: $e');
      if (mounted) {
        PopupNotificationService.showError(
          context: context,
          message: l10n.profileErrorShare,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final world = widget.world;
    final profile = context.select<UserDirectory, UserProfile?>(
      (d) => d.profile(widget.uid),
    );
    final name = (profile?.name ?? '').trim();
    final firstName = name.split(' ').first;
    final towns = PassportData.towns(world);
    final year = _friend ? null : _yearOf(world);
    final leaves = PassportData.book(
      world,
      together: _friend,
      year: year != null,
    );
    _count = leaves.length;
    final comparison = _friend
        ? PassportData.compare(widget.viewerWorld!, world)
        : null;

    void openTown(PassportTown town, int index) => PassportStampSheet.show(
      context,
      town: town,
      style: PassportData.styleOf(
        _friend && leaves[page].kind == PassportLeafKind.together
            ? widget.viewerWorld!
            : world,
        town.countryCode,
      ),
      countryName: _country(town.countryCode),
      // Your own Passport: your capsules there are at hand.
      ownerId: _friend ? null : widget.uid,
    );

    Widget leaf(int i) {
      final leaf = leaves[i];
      return switch (leaf.kind) {
        PassportLeafKind.cover => GestureDetector(
          onTap: () => turnTo(i + 1),
          child: Semantics(
            button: true,
            label: '${l10n.passportCoverTitle}. $name',
            hint: l10n.passportTapToOpen,
            excludeSemantics: true,
            child: PassportCover(
              holder: name,
              totals: [
                l10n.profileCountries(world.countryCount),
                l10n.profileTowns(world.cityCount),
              ].join(' · '),
            ),
          ),
        ),
        PassportLeafKind.together => PassportTogetherPage(
          myUid: widget.viewerUid!,
          friendUid: widget.uid,
          friendName: firstName,
          comparison: comparison!,
          mine: widget.viewerWorld!,
          theirs: world,
          countryName: _country,
          onTapTown: openTown,
        ),
        PassportLeafKind.photo => PassportPhotoPage(
          uid: widget.uid,
          profile: profile,
          world: world,
          countryName: _country,
        ),
        PassportLeafKind.empty => PassportEmptyPage(
          number: leaf.number,
          text: _friend
              ? l10n.passportEmptyFriend(firstName)
              : l10n.passportEmptyBody,
          onMake: _friend ? null : () => AppRoutes.toCamera(context),
        ),
        PassportLeafKind.stamps => PassportStampsPage(
          towns: towns.sublist(leaf.start, leaf.start + leaf.count),
          world: world,
          number: leaf.number,
          countryName: _country,
          onTap: openTown,
        ),
        PassportLeafKind.visas => PassportVisasPage(
          countries: world.countries.sublist(
            leaf.start,
            leaf.start + leaf.count,
          ),
          world: world,
          number: leaf.number,
          countryName: _country,
          onTap: (country) => PassportVisaSheet.show(
            context,
            country: country,
            style: PassportData.styleOf(world, country.code),
            name: _country(country.code),
          ),
        ),
        PassportLeafKind.year => PassportYearPage(
          year: year!,
          world: world,
          number: leaf.number,
          countryName: _country,
        ),
      };
    }

    final open = page;
    final kind = leaves[open].kind;
    final hint = switch (kind) {
      PassportLeafKind.cover => l10n.passportTapToOpen,
      PassportLeafKind.together when firstName.isNotEmpty =>
        l10n.passportFriendHint(firstName),
      PassportLeafKind.stamps => l10n.passportStampsHint,
      PassportLeafKind.visas => l10n.passportVisasHint,
      _ => l10n.passportSwipeHint,
    };
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              const size = PassportBook.pageSize;
              // The page as wide as the screen allows (16 dp each side),
              // never taller than the room.
              final scale = math.min(
                (box.maxWidth - 32) / (size.width + _Edges.depth),
                (box.maxHeight - 8) / (size.height + _Edges.depth),
              );
              _pageWidth = size.width * scale;
              return Semantics(
                // Screen readers turn the pages with the scroll actions.
                onScrollLeft: open < _count - 1 ? () => turnTo(open + 1) : null,
                onScrollRight: open > 0 ? () => turnTo(open - 1) : null,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragStart: _dragStart,
                  onHorizontalDragUpdate: _dragUpdate,
                  onHorizontalDragEnd: _dragEnd,
                  // A drag the system took over: the page settles.
                  onHorizontalDragCancel: () => turnTo(_turn.value.round()),
                  child: Center(
                    child: SizedBox(
                      width: (size.width + _Edges.depth) * scale,
                      height: (size.height + _Edges.depth) * scale,
                      child: FittedBox(
                        child: SizedBox(
                          width: size.width + _Edges.depth,
                          height: size.height + _Edges.depth,
                          child: _Spread(
                            position: _turn.value,
                            count: leaves.length,
                            leaf: (i) => RepaintBoundary(
                              key: _shot(i),
                              child: SizedBox.fromSize(
                                size: size,
                                child: leaf(i),
                              ),
                            ),
                            coverFirst:
                                leaves.first.kind == PassportLeafKind.cover,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 4),
        _Dots(count: leaves.length, current: open),
        Padding(
          padding: EdgeInsets.fromLTRB(24, 8, 24, 16 + bottom),
          child: Text(
            hint,
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(
              fontSize: 13,
              color: palette.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

/// The open book at [position]: the page under the turning one flat, the
/// turning one around the spine (its back once past the middle), the page
/// edges behind.
class _Spread extends StatelessWidget {
  const _Spread({
    required this.position,
    required this.count,
    required this.leaf,
    required this.coverFirst,
  });

  final double position;
  final int count;
  final Widget Function(int i) leaf;
  final bool coverFirst;

  @override
  Widget build(BuildContext context) {
    final p = position.clamp(0.0, count - 1.0);
    final k = p.floor().clamp(0, count - 1);
    final f = p - k;
    // Past the ends it leans a little instead.
    final lean = position < 0
        ? position
        : position > count - 1
        ? position - (count - 1)
        : 0.0;
    final angle = (f + lean.abs() * 0.6) * math.pi;
    final turning = k;
    final under = f > 0 && k + 1 < count ? k + 1 : null;
    final showBack = angle > math.pi / 2;
    // Light: the turning page darkens as it rises, the page under it is in
    // its shadow by the spine.
    final rise = math.sin(angle.clamp(0, math.pi));
    final isCover = coverFirst && turning == 0;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // The block of pages behind (the cover's is thicker).
        Positioned.fill(child: _Edges(thick: coverFirst && k == 0 && f == 0)),
        if (under != null)
          Positioned(
            left: 0,
            top: 0,
            width: PassportBook.pageSize.width,
            height: PassportBook.pageSize.height,
            child: Stack(
              children: [
                Positioned.fill(child: _shadowed(leaf(under))),
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.mediaBlack.withValues(
                              alpha: 0.18 * (1 - f),
                            ),
                            AppColors.mediaBlack.withValues(alpha: 0),
                          ],
                          stops: const [0, 0.6],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        Positioned(
          left: 0,
          top: 0,
          width: PassportBook.pageSize.width,
          height: PassportBook.pageSize.height,
          child: Transform(
            alignment: Alignment.centerLeft,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0011)
              ..rotateY(-angle),
            child: showBack
                ? Transform(
                    // The back, seen from the other side.
                    alignment: Alignment.center,
                    transform: Matrix4.rotationY(math.pi),
                    child: isCover
                        ? const PassportCoverInside()
                        : const _PageBack(),
                  )
                : IgnorePointer(
                    ignoring: f > 0.02,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: isCover
                              ? leaf(turning)
                              : _shadowed(leaf(turning)),
                        ),
                        if (rise > 0)
                          Positioned.fill(
                            child: IgnorePointer(
                              child: ColoredBox(
                                color: AppColors.mediaBlack.withValues(
                                  alpha: 0.22 * rise,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _shadowed(Widget child) => DecoratedBox(
    decoration: const BoxDecoration(
      borderRadius: BorderRadius.horizontal(
        left: Radius.circular(3),
        right: Radius.circular(12),
      ),
      boxShadow: [
        BoxShadow(
          color: AppColors.passportShadow,
          offset: Offset(0, 4),
          blurRadius: 14,
        ),
      ],
    ),
    child: child,
  );
}

/// The back of a page as it turns over: plain paper.
class _PageBack extends StatelessWidget {
  const _PageBack();

  @override
  Widget build(BuildContext context) => const ClipRRect(
    borderRadius: BorderRadius.horizontal(
      left: Radius.circular(12),
      right: Radius.circular(3),
    ),
    child: ColoredBox(color: AppColors.passportEdge),
  );
}

/// The pages' edges showing at the right and the bottom of the book.
class _Edges extends StatelessWidget {
  const _Edges({required this.thick});

  /// Under the closed cover: the whole block of pages.
  final bool thick;

  /// How far the edges show beyond the page.
  static const depth = 6.5;

  @override
  Widget build(BuildContext context) {
    final steps = thick ? const [6.5] : const [3.0, 1.5];
    return Stack(
      children: [
        for (final d in steps)
          Positioned(
            left: d,
            top: d,
            width: PassportBook.pageSize.width,
            height: PassportBook.pageSize.height,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.passportEdge,
                borderRadius: BorderRadius.circular(thick ? 18 : 10),
                border: Border.all(
                  color: AppColors.passportHairline,
                  width: 0.5,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// The page dots: the open page a dark dot, the others faint.
class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    // A long book: the page and the count instead of a row of dots.
    if (count > 14) {
      return Text(
        '${current + 1} / $count',
        style: AppTextStyles.body.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: palette.textSecondary,
        ),
      );
    }
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: AppMotion.standard,
              curve: AppMotion.standardCurve,
              width: 6,
              height: 6,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: i == current
                    ? palette.textPrimary
                    : AppColors.passportHairline,
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }
}
