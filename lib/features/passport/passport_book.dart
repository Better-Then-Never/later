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
import '../../data/repositories/repositories.dart';
import '../../data/services/app_image_cache.dart';
import '../../data/services/country_names.dart';
import '../../data/services/profile_image_cache.dart';
import '../../shared/widgets/popup/popup_notification_service.dart';
import '../users/user_directory.dart';
import 'passport_cover.dart';
import 'passport_data.dart';
import 'passport_feel.dart';
import 'passport_paper.dart';
import 'passport_photo_page.dart';
import 'passport_sheets.dart';
import 'passport_stamps_page.dart';
import 'passport_together_page.dart';
import 'passport_visas_page.dart';
import 'passport_year_page.dart';

/// The Passport booklet (docs/passport/SPEC.md; Figma page 19, direction A,
/// E2): the cover and the pages of [PassportData.book], all one size,
/// turned like paper around the spine on the left under the finger. The
/// page dots and a hint under it. While [world] is still loading it is
/// the closed cover. [viewerWorld] (a friend's Passport) adds You and a
/// friend; your own Passport ends with your year when it has one.
class PassportBook extends StatefulWidget {
  const PassportBook({
    super.key,
    required this.uid,
    required this.world,
    this.viewerUid,
    this.viewerWorld,
    this.focusTown,
    this.heroTag,
    this.now,
  });

  final String uid;

  /// Null while it loads.
  final WorldSummary? world;

  /// The signed-in user, when this is a friend's Passport.
  final String? viewerUid;
  final WorldSummary? viewerWorld;

  /// A town just stamped: the book opens at its page and the stamp lands.
  final String? focusTown;

  /// What the book grew out of ([PassportRoute]); it flies back into it.
  final Object? heroTag;

  /// Today, for the year page (tests).
  final DateTime? now;

  /// Every page's size: the book is drawn at it and scaled to the screen.
  static const pageSize = Size(328, 596);

  /// How far the pages' edges show beyond the page (right and bottom).
  static const edges = 6.5;

  /// One page turned (the cover takes [coverTurn]).
  static const pageTurn = Duration(milliseconds: 320);
  static const coverTurn = Duration(milliseconds: 480);

  /// The closed cover lifting under a finger.
  static const coverLift = Duration(milliseconds: 120);

  @override
  State<PassportBook> createState() => PassportBookState();
}

class PassportBookState extends State<PassportBook>
    with TickerProviderStateMixin {
  /// Where the book is open: 2.3 is page 2 turned a third of the way.
  late final AnimationController _turn = AnimationController.unbounded(
    vsync: this,
  )..addListener(_onTurn);

  /// The cover under a finger: it lifts.
  late final AnimationController _press = AnimationController(
    vsync: this,
    duration: PassportBook.coverLift,
  );
  final _tilt = PassportTilt();
  final _sounds = PassportSounds();
  int _open = 0;
  int _landed = 0;
  int _count = 1;
  bool _placed = false;
  double _dragFrom = 0;
  double _pageWidth = PassportBook.pageSize.width;

  /// The town whose stamp is still to land ([PassportBook.focusTown]).
  String? _landing;
  final Map<int, GlobalKey> _shots = {};
  Map<String, String> _names = const {};
  String? _asked;

  bool get _friend => widget.viewerUid != null;

  WorldSummary? get _world =>
      _friend && widget.viewerWorld == null ? null : widget.world;

  /// The page that is open (or nearest).
  int get page => _turn.value.round().clamp(0, _count - 1);

  @override
  void initState() {
    super.initState();
    _landing = widget.focusTown;
    _tilt.start();
    if (_landing != null) unawaited(_sounds.prepare());
  }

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
    _press.dispose();
    _tilt.dispose();
    _sounds.dispose();
    super.dispose();
  }

  void _onTurn() {
    final now = _turn.value;
    // A page lies flat: a light tick, a firmer one when the cover opens.
    if ((now - now.round()).abs() < 0.001 && now.round() != _landed) {
      final from = _landed;
      _landed = now.round();
      if (from == 0 && _landed >= 1) {
        unawaited(HapticFeedback.mediumImpact());
      } else {
        unawaited(HapticFeedback.selectionClick());
      }
    }
    final open = page;
    if (open != _open) setState(() => _open = open);
  }

  void _askNames() {
    final language = context.l10n.localeName;
    final codes = {
      for (final c in widget.world?.countries ?? const <CountryVisit>[]) c.code,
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

  /// Turns to [target]. One page takes [PassportBook.pageTurn] (the cover
  /// [PassportBook.coverTurn]); several riffle, [riffle] each.
  Future<void> turnTo(
    int target, {
    Duration riffle = const Duration(milliseconds: 60),
  }) async {
    final to = target.clamp(0, _count - 1).toDouble();
    final from = _turn.value;
    final pages = (to - from).abs();
    if (pages < 0.001 || AppMotion.reduced(context)) {
      _turn.value = to;
      return;
    }
    // The cover is heavier than a page.
    final cover = math.min(from, to) < 1;
    final one = cover ? PassportBook.coverTurn : PassportBook.pageTurn;
    final time = pages <= 1
        ? one * math.max(pages, 0.35)
        : one + riffle * (pages - 1);
    try {
      await _turn
          .animateTo(to, duration: time, curve: AppMotion.emphasizedCurve)
          .orCancel;
    } on TickerCanceled {
      // A finger took the page.
    }
  }

  /// Closes the book (the pages riffle back, the cover shuts) before the
  /// page leaves.
  Future<void> close() => turnTo(0, riffle: const Duration(milliseconds: 40));

  /// The cover was tapped: it lifts, then opens.
  Future<void> _openCover() async {
    unawaited(HapticFeedback.lightImpact());
    if (!AppMotion.reduced(context)) {
      try {
        await _press.forward().orCancel;
      } on TickerCanceled {
        return;
      }
    }
    if (!mounted) return;
    unawaited(_press.reverse());
    await turnTo(1);
  }

  void _dragStart(DragStartDetails d) {
    _turn.stop();
    _dragFrom = _turn.value.roundToDouble();
  }

  void _dragUpdate(DragUpdateDetails d) {
    // A page's width under the finger is one whole turn; one drag never
    // turns further than the next page.
    final next = _turn.value - d.delta.dx / _pageWidth;
    _turn.value = next
        .clamp(_dragFrom - 1, _dragFrom + 1)
        // Past the first or the last page it gives a little, then stops.
        .clamp(-0.06, _count - 1 + 0.06);
  }

  void _dragEnd(DragEndDetails d) {
    final v = d.primaryVelocity ?? 0;
    final moved = _turn.value - _dragFrom;
    var target = _dragFrom;
    // Past 40 % (or flicked) it finishes; earlier it springs back.
    if (v < -350 || moved > 0.4) target = _dragFrom + 1;
    if (v > 350 || moved < -0.4) target = _dragFrom - 1;
    unawaited(turnTo(target.round()));
  }

  /// Sends the open page as a picture.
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

  void _stampLanded() {
    unawaited(_sounds.thud());
    unawaited(HapticFeedback.mediumImpact());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final world = _world;
    final profile = context.select<UserDirectory, UserProfile?>(
      (d) => d.profile(widget.uid),
    );
    final name = (profile?.name ?? '').trim();
    final firstName = name.split(' ').first;
    // The holder's photo is fetched while the cover still shows, so its page
    // opens with the photo on it (owner, 12 Dec: it came a second late).
    for (final small in const [false, true]) {
      final url = context.select<ProfileImageCache, String?>(
        (c) => c.url(widget.uid, ProfileImageKind.profile, small: small),
      );
      if (url != null) {
        unawaited(
          precacheImage(
            AppImageCache.provider(url, width: small ? 120 : 312),
            context,
          ),
        );
      }
    }
    final now = widget.now ?? DateTime.now();
    final towns = world == null
        ? const <PassportTown>[]
        : PassportData.towns(world);
    final year = world == null || _friend
        ? null
        : PassportData.year(world, now.year);
    // Still loading: just the closed cover.
    final leaves = world == null
        ? const [PassportLeaf(PassportLeafKind.cover)]
        : PassportData.book(world, together: _friend, year: year != null);
    _count = leaves.length;
    if (world != null && !_placed) {
      _placed = true;
      // A new stamp opens at its page; anything else starts closed (a
      // friend's cover opens at You and them).
      _landed = _open = PassportData.openAt(
        leaves,
        towns,
        focusTown: widget.focusTown,
        together: false,
      );
      _turn.value = _open.toDouble();
    }
    if (_turn.value > _count - 1) _turn.value = (_count - 1).toDouble();
    final comparison = world != null && _friend
        ? PassportData.compare(widget.viewerWorld!, world)
        : null;
    final totals = [
      l10n.profileCountries(
        world?.countryCount ?? profile?.stats.countries ?? 0,
      ),
      l10n.profileTowns(world?.cityCount ?? profile?.stats.cities ?? 0),
    ].join(' · ');

    Future<void> openTown(PassportTown town, WorldSummary whose) =>
        PassportStampSheet.show(
          context,
          town: town,
          style: PassportData.styleOf(whose, town.countryCode),
          countryName: _country(town.countryCode),
          // Your own Passport: your capsules there are at hand.
          ownerId: _friend ? null : widget.uid,
        );

    Widget leaf(int i) {
      final leaf = leaves[i];
      return switch (leaf.kind) {
        // Opening at a new stamp's page: a bare page until it loads, not
        // the cover (it would flash before the page).
        PassportLeafKind.cover when world == null && _landing != null =>
          const PassportPaper(child: SizedBox.expand()),
        PassportLeafKind.cover => _PressableCover(
          press: _press,
          label: '${l10n.passportCoverTitle}. $name',
          hint: l10n.passportTapToOpen,
          onOpen: world == null ? null : _openCover,
          child: PassportCover(holder: name, totals: totals),
        ),
        PassportLeafKind.together => PassportTogetherPage(
          myUid: widget.viewerUid!,
          friendUid: widget.uid,
          friendName: firstName,
          comparison: comparison!,
          mine: widget.viewerWorld!,
          theirs: world!,
          countryName: _country,
          onTapTown: openTown,
        ),
        PassportLeafKind.photo => PassportPhotoPage(
          uid: widget.uid,
          profile: profile,
          world: world!,
          countryName: _country,
        ),
        PassportLeafKind.empty => PassportEmptyPage(
          number: leaf.number,
          friendName: _friend ? firstName : null,
          onMake: _friend ? null : () => AppRoutes.toCamera(context),
        ),
        PassportLeafKind.stamps => PassportStampsPage(
          towns: towns.sublist(leaf.start, leaf.start + leaf.count),
          world: world!,
          number: leaf.number,
          countryName: _country,
          landing: _landing,
          onLanded: _stampLanded,
          onTap: (town) => openTown(town, world),
        ),
        PassportLeafKind.visas => PassportVisasPage(
          countries: world!.countries.sublist(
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
          world: world!,
          number: leaf.number,
          countryName: _country,
        ),
      };
    }

    // Built once per build, not per frame of a turn: the turn only moves
    // them.
    final pages = [
      for (var i = 0; i < leaves.length; i++)
        RepaintBoundary(
          key: _shot(i),
          child: SizedBox.fromSize(size: PassportBook.pageSize, child: leaf(i)),
        ),
    ];
    final coverFirst =
        leaves.first.kind == PassportLeafKind.cover &&
        !(world == null && _landing != null);

    final kind = leaves[_open.clamp(0, _count - 1)].kind;
    final hint = switch (kind) {
      PassportLeafKind.cover when world == null => '',
      PassportLeafKind.cover => l10n.passportTapToOpen,
      PassportLeafKind.together when firstName.isNotEmpty =>
        l10n.passportFriendHint(firstName),
      PassportLeafKind.photo => l10n.passportTiltHint,
      PassportLeafKind.stamps => l10n.passportStampsHint,
      PassportLeafKind.visas => l10n.passportVisasHint,
      PassportLeafKind.empty => l10n.passportEmptyHint,
      _ => l10n.passportSwipeHint,
    };
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    const size = PassportBook.pageSize;
    const whole = Size(328 + PassportBook.edges, 596 + PassportBook.edges);
    return PassportSheen(
      sheen: _tilt.sheen,
      child: LayoutBuilder(
        builder: (context, box) {
          // The page as wide as the screen allows (16 dp each side), never
          // taller than the room over the dots and the hint.
          final room = box.maxHeight - _Footer.height - 8 - bottom;
          final scale = math.max(
            0.2,
            math.min((box.maxWidth - 32) / size.width, room / whole.height),
          );
          _pageWidth = size.width * scale;
          Widget book = FittedBox(
            child: SizedBox.fromSize(
              size: whole,
              child: AnimatedBuilder(
                animation: Listenable.merge([_turn, _press]),
                builder: (context, _) => _Spread(
                  position: _turn.value,
                  press: _press.value,
                  pages: pages,
                  coverFirst: coverFirst,
                ),
              ),
            ),
          );
          if (widget.heroTag case final tag?) {
            book = Hero(
              tag: tag,
              createRectTween: _EmphasizedRectTween.new,
              flightShuttleBuilder: (_, animation, _, _, _) => _Flight(
                animation: animation,
                cover: _open == 0,
                holder: name,
                totals: totals,
              ),
              child: book,
            );
          }
          return Semantics(
            // Screen readers turn the pages with the scroll actions.
            onScrollLeft: _open < _count - 1 ? () => turnTo(_open + 1) : null,
            onScrollRight: _open > 0 ? () => turnTo(_open - 1) : null,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragStart: _count > 1 ? _dragStart : null,
              onHorizontalDragUpdate: _count > 1 ? _dragUpdate : null,
              onHorizontalDragEnd: _count > 1 ? _dragEnd : null,
              // A drag the system took over: the page settles.
              onHorizontalDragCancel: () =>
                  unawaited(turnTo(_turn.value.round())),
              child: SizedBox(
                width: box.maxWidth,
                height: box.maxHeight,
                child: Column(
                  children: [
                    Padding(
                      // 16 dp from the left, like the right: the edges show
                      // beyond the page on the right only.
                      padding: EdgeInsets.only(
                        left: PassportBook.edges * scale,
                      ),
                      child: SizedBox(
                        width: whole.width * scale,
                        height: whole.height * scale,
                        child: book,
                      ),
                    ),
                    // The dots and the hint right under the book.
                    _Footer(
                      count: leaves.length,
                      current: _open,
                      hint: hint,
                      // The year is made to be shown: a pill sends it.
                      shareLabel: kind == PassportLeafKind.year
                          ? l10n.passportShare
                          : null,
                      onShare: share,
                      hintColor: palette.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The cover as a button: it lifts a little under the finger ([press]).
class _PressableCover extends StatelessWidget {
  const _PressableCover({
    required this.press,
    required this.label,
    required this.hint,
    required this.onOpen,
    required this.child,
  });

  final AnimationController press;
  final String label;
  final String hint;
  final VoidCallback? onOpen;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    hint: hint,
    excludeSemantics: true,
    child: GestureDetector(
      onTapDown: onOpen == null ? null : (_) => press.forward(),
      onTapCancel: press.reverse,
      onTap: onOpen,
      child: child,
    ),
  );
}

/// The open book at [position]: the page under the turning one lies flat;
/// the turning one lifts at its free edge and bends like a sheet of paper
/// as it goes round the spine toward the viewer and away to the left (the
/// cover stays stiff), the pages' edges behind.
///
/// While anything moves, the two pages are pictures taken once
/// ([_Sheet]): a turn redraws no stamp, no line of the paper, no letter.
class _Spread extends StatelessWidget {
  const _Spread({
    required this.position,
    required this.press,
    required this.pages,
    required this.coverFirst,
  });

  final double position;

  /// 0..1: the closed cover lifting under a finger.
  final double press;
  final List<Widget> pages;
  final bool coverFirst;

  /// How strong the perspective is (1 / the eye's distance in dp).
  static const _perspective = 0.00034;

  static const _pageRadius = BorderRadius.horizontal(
    left: Radius.circular(3),
    right: Radius.circular(12),
  );

  @override
  Widget build(BuildContext context) {
    final count = pages.length;
    final p = position.clamp(0.0, count - 1.0);
    final k = p.floor().clamp(0, count - 1);
    final f = p - k;
    // Past the ends the page leans a little instead.
    final lean = position < 0
        ? -position
        : position > count - 1
        ? position - (count - 1)
        : 0.0;
    final turn = (f + lean * 0.5).clamp(0.0, 1.0);
    final under = f > 0 && k + 1 < count ? k + 1 : null;
    final moving = turn > 0;
    final isCover = coverFirst && k == 0;
    final lift = isCover && !moving ? press : 0.0;
    const size = PassportBook.pageSize;
    Widget placed(Widget child) => Positioned(
      left: 0,
      top: 0,
      width: size.width,
      height: size.height,
      child: child,
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // The block of pages behind (thicker under the closed cover).
        Positioned.fill(child: _Edges(thick: isCover && f < 0.5 && lean == 0)),
        if (under != null)
          placed(
            Stack(
              children: [
                Positioned.fill(
                  child: _PageShadow(
                    child: _Sheet(
                      key: ValueKey('sheet-$under'),
                      still: true,
                      child: pages[under],
                    ),
                  ),
                ),
                // The turning page's shadow, long while it is low.
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: _pageRadius,
                        gradient: LinearGradient(
                          colors: [
                            AppColors.mediaBlack.withValues(
                              alpha: 0.26 * (1 - f),
                            ),
                            AppColors.mediaBlack.withValues(alpha: 0),
                          ],
                          stops: [0, 0.35 + 0.65 * (1 - f)],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        placed(
          Transform.translate(
            // Lifted 4 dp under a finger.
            offset: Offset(0, -4 * lift),
            child: IgnorePointer(
              ignoring: moving,
              child: _PageShadow(
                cover: isCover,
                lift: lift,
                // A page in the air casts its shadow on the one under it
                // (above), not a flat one where it lay.
                shown: !moving,
                child: _Sheet(
                  key: ValueKey('sheet-$k'),
                  still: moving,
                  turn: turn,
                  // Leather and board do not bend; paper does.
                  bend: isCover ? 0 : 0.8,
                  dull: isCover ? 0.42 : 0.1,
                  back: isCover
                      ? AppColors.passportEdge
                      : AppColors.passportPaperLight,
                  child: pages[k],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A page that can be shown as a picture of itself. [still]: the picture
/// is taken once and drawn from then on (turned and bent by [turn]); not
/// still, the page is live again (its stamps land, its rows take taps).
class _Sheet extends StatefulWidget {
  const _Sheet({
    super.key,
    required this.still,
    required this.child,
    this.turn = 0,
    this.bend = 0,
    this.dull = 0,
    this.back = AppColors.passportPaperLight,
  });

  final bool still;
  final Widget child;

  /// 0 flat on the right .. 1 turned over to the left.
  final double turn;

  /// How far the free edge runs ahead of the spine, in radians at most
  /// (0: stiff).
  final double bend;

  /// How much light the sheet loses standing upright (0..1).
  final double dull;

  /// The colour of its other side.
  final Color back;

  @override
  State<_Sheet> createState() => _SheetState();
}

class _SheetState extends State<_Sheet> {
  late final _controller = SnapshotController(allowSnapshotting: widget.still);

  @override
  void didUpdateWidget(_Sheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.allowSnapshotting = widget.still;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SnapshotWidget(
    controller: _controller,
    mode: SnapshotMode.permissive,
    painter: _TurnPainter(
      turn: widget.turn,
      bend: widget.bend,
      dull: widget.dull,
      back: widget.back,
    ),
    child: widget.child,
  );
}

/// Draws a sheet's picture turned round its left edge and bent: the
/// picture is cut into upright strips, each standing at its own angle
/// (the spine's part lags, the free edge leads), seen in perspective. A
/// strip past upright shows the sheet's other side.
class _TurnPainter extends SnapshotPainter {
  _TurnPainter({
    required this.turn,
    required this.bend,
    required this.dull,
    required this.back,
  });

  final double turn;
  final double bend;
  final double dull;
  final Color back;

  static const _strips = 28;

  @override
  void paint(
    PaintingContext context,
    Offset offset,
    Size size,
    PaintingContextCallback painter,
  ) => painter(context, offset);

  /// The angle of the sheet at [t] (0 the spine, 1 the free edge).
  double _angleAt(double t) {
    final edge = turn * math.pi;
    // Most bent half-way round; flat again when it lies down.
    final lead = bend * math.sin(edge);
    final spine = math.max(0.0, edge - lead);
    return spine + (edge - spine) * math.pow(t, 1.7);
  }

  @override
  void paintSnapshot(
    PaintingContext context,
    Offset offset,
    Size size,
    ui.Image image,
    Size sourceSize,
    double pixelRatio,
  ) {
    final canvas = context.canvas;
    if (turn <= 0) {
      // Flat: the picture as it is.
      canvas.drawImageRect(
        image,
        Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
        offset & size,
        Paint()..filterQuality = FilterQuality.medium,
      );
      return;
    }
    final w = size.width;
    final h = size.height;
    final cy = h / 2;
    final du = w / _strips;
    final sx = image.width / w;
    final sy = image.height / h;
    // Where each cut of the sheet is on the screen.
    final xs = List<double>.filled(_strips + 1, 0);
    final tops = List<double>.filled(_strips + 1, 0);
    final bottoms = List<double>.filled(_strips + 1, h);
    final angles = List<double>.filled(_strips, 0);
    var x = 0.0;
    var z = 0.0;
    for (var i = 1; i <= _strips; i++) {
      final a = _angleAt((i - 0.5) / _strips);
      angles[i - 1] = a;
      x += du * math.cos(a);
      z += du * math.sin(a);
      // Nearer the eye, larger.
      final near = 1 / (1 - _Spread._perspective * z);
      xs[i] = x * near;
      tops[i] = cy - cy * near;
      bottoms[i] = cy + (h - cy) * near;
    }
    final front = <Offset>[];
    final frontPicture = <Offset>[];
    final frontLight = <Color>[];
    final other = <Offset>[];
    final otherLight = <Color>[];
    for (var i = 0; i < _strips; i++) {
      final a = angles[i];
      final corners = [
        Offset(xs[i], tops[i]),
        Offset(xs[i + 1], tops[i + 1]),
        Offset(xs[i + 1], bottoms[i + 1]),
        Offset(xs[i], tops[i]),
        Offset(xs[i + 1], bottoms[i + 1]),
        Offset(xs[i], bottoms[i]),
      ];
      // Standing up, a sheet takes less light.
      final shade = math.sin(a.clamp(0.0, math.pi));
      if (a <= math.pi / 2) {
        final u0 = i * du * sx;
        final u1 = (i + 1) * du * sx;
        front.addAll(corners);
        frontPicture.addAll([
          Offset(u0, 0),
          Offset(u1, 0),
          Offset(u1, h * sy),
          Offset(u0, 0),
          Offset(u1, h * sy),
          Offset(u0, h * sy),
        ]);
        final light = Color.lerp(
          AppColors.onAccent,
          AppColors.mediaBlack,
          dull * shade,
        )!;
        frontLight.addAll(List.filled(6, light));
      } else {
        other.addAll(corners);
        final light = Color.lerp(back, AppColors.mediaBlack, 0.16 * shade)!;
        otherLight.addAll(List.filled(6, light));
      }
    }
    canvas.save();
    canvas.translate(offset.dx, offset.dy);
    if (front.isNotEmpty) {
      canvas.drawVertices(
        ui.Vertices(
          VertexMode.triangles,
          front,
          textureCoordinates: frontPicture,
          colors: frontLight,
        ),
        BlendMode.modulate,
        Paint()
          ..shader = ImageShader(
            image,
            TileMode.clamp,
            TileMode.clamp,
            Matrix4.identity().storage,
            filterQuality: FilterQuality.medium,
          ),
      );
    }
    if (other.isNotEmpty) {
      canvas.drawVertices(
        ui.Vertices(VertexMode.triangles, other, colors: otherLight),
        BlendMode.dst,
        Paint(),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TurnPainter oldPainter) =>
      oldPainter.turn != turn ||
      oldPainter.bend != bend ||
      oldPainter.dull != dull ||
      oldPainter.back != back;
}

/// A page (or the cover) with the shadow it casts on what lies under it.
class _PageShadow extends StatelessWidget {
  const _PageShadow({
    required this.child,
    this.cover = false,
    this.lift = 0,
    this.shown = true,
  });

  final Widget child;
  final bool cover;

  /// 0 flat .. 1 standing: the shadow spreads.
  final double lift;

  /// False: no shadow (the box stays, so the page keeps its place in the
  /// tree).
  final bool shown;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: cover ? PassportCover.radius : _Spread._pageRadius,
      boxShadow: [
        if (shown)
          BoxShadow(
            color: AppColors.mediaBlack.withValues(
              alpha: (cover ? 0.2 : 0.1) + 0.08 * lift,
            ),
            offset: Offset(0, (cover ? 6 : 3) + 4 * lift),
            blurRadius: (cover ? 16 : 10) + 14 * lift,
          ),
      ],
    ),
    child: child,
  );
}

/// The pages' edges showing at the right and the bottom of the book.
class _Edges extends StatelessWidget {
  const _Edges({required this.thick});

  /// Under the closed cover: the whole block of pages.
  final bool thick;

  @override
  Widget build(BuildContext context) {
    const size = PassportBook.pageSize;
    Widget edge(double offset, double radius, {double shorter = 0}) =>
        Positioned(
          left: offset,
          top: offset,
          width: size.width - (thick ? 0 : 1),
          height: size.height - shorter,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.passportEdge,
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(color: AppColors.passportHairline, width: 0.5),
            ),
          ),
        );
    return Stack(
      children: thick
          ? [edge(PassportBook.edges, 18.2, shorter: 2.6)]
          : [edge(3, 10), edge(1.5, 10)],
    );
  }
}

/// Under the book: the page dots and the hint; on the year page a pill
/// that shares it, over the dots.
class _Footer extends StatelessWidget {
  const _Footer({
    required this.count,
    required this.current,
    required this.hint,
    required this.shareLabel,
    required this.onShare,
    required this.hintColor,
  });

  final int count;
  final int current;
  final String hint;
  final String? shareLabel;
  final VoidCallback onShare;
  final Color hintColor;

  static const height = 64.0;

  @override
  Widget build(BuildContext context) {
    final dots = _Dots(count: count, current: current);
    final share = shareLabel;
    return SizedBox(
      height: height,
      child: AnimatedSwitcher(
        duration: AppMotion.of(context, AppMotion.standard),
        child: share != null
            ? Column(
                key: const ValueKey('share'),
                children: [
                  const SizedBox(height: 4),
                  Semantics(
                    button: true,
                    label: share,
                    excludeSemantics: true,
                    child: GestureDetector(
                      onTap: onShare,
                      child: Container(
                        height: 36,
                        padding: const EdgeInsets.symmetric(horizontal: 22),
                        decoration: BoxDecoration(
                          color: AppColors.brandGreen.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Center(
                          widthFactor: 1,
                          child: Text(
                            share,
                            style: AppTextStyles.body.copyWith(
                              fontSize: 14,
                              height: 1.2,
                              fontWeight: FontWeight.bold,
                              color: AppColors.stampGreen,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  dots,
                ],
              )
            : Column(
                key: const ValueKey('hint'),
                children: [
                  const SizedBox(height: 6),
                  dots,
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      hint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body.copyWith(
                        fontSize: 13,
                        height: 1.2,
                        color: hintColor,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// The page dots: the open page dark, the others faint.
class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    // A long book: the page and the count instead of a row of dots.
    if (count > 14) {
      return SizedBox(
        height: 8,
        child: FittedBox(
          child: Text(
            '${current + 1} / $count',
            style: AppTextStyles.body.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: palette.textSecondary,
            ),
          ),
        ),
      );
    }
    return ExcludeSemantics(
      child: SizedBox(
        height: 8,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < count; i++)
              AnimatedContainer(
                duration: AppMotion.of(context, AppMotion.standard),
                curve: AppMotion.standardCurve,
                width: 6,
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: i == current
                      ? AppColors.passportPrint
                      : AppColors.passportHairline,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The book's flight between what was tapped and its place: along the
/// emphasized curve.
class _EmphasizedRectTween extends RectTween {
  _EmphasizedRectTween(Rect? begin, Rect? end) : super(begin: begin, end: end);

  @override
  Rect? lerp(double t) =>
      Rect.lerp(begin, end, AppMotion.emphasizedCurve.transform(t));
}

/// The book in flight: the closed passport ([cover]; else a page) growing
/// out of what was tapped, appearing as it leaves it.
class _Flight extends StatelessWidget {
  const _Flight({
    required this.animation,
    required this.cover,
    required this.holder,
    required this.totals,
  });

  final Animation<double> animation;
  final bool cover;
  final String holder;
  final String totals;

  @override
  Widget build(BuildContext context) {
    const size = PassportBook.pageSize;
    // In the navigator's overlay there is no page around it: its words
    // need a Material to take their style from.
    return Material(type: MaterialType.transparency, child: _flight(size));
  }

  Widget _flight(Size size) {
    return FadeTransition(
      // It appears out of the row in the first third of the way.
      opacity: CurvedAnimation(
        parent: animation,
        curve: const Interval(0, 0.3, curve: Curves.easeOut),
      ),
      // Never squashed: out of a wide row it shows as much of itself as
      // the row's shape holds.
      child: FittedBox(
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(
          width: size.width + PassportBook.edges,
          height: size.height + PassportBook.edges,
          child: Stack(
            children: [
              Positioned.fill(child: _Edges(thick: cover)),
              Positioned(
                left: 0,
                top: 0,
                width: size.width,
                height: size.height,
                child: _PageShadow(
                  cover: cover,
                  lift: 0.6,
                  // Drawn once for the whole flight.
                  child: _Sheet(
                    still: true,
                    child: cover
                        ? PassportCover(holder: holder, totals: totals)
                        : const ClipRRect(
                            borderRadius: _Spread._pageRadius,
                            child: ColoredBox(
                              color: AppColors.passportPaperLight,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The Passport's way in and out (docs/passport/SPEC.md, "Ways in"): the
/// screen behind fades to the page's grey while the closed passport grows
/// out of what was tapped (a [Hero] with [PassportBook.heroTag]); going
/// back it shrinks into it again. The page under it stays where it is.
class PassportRoute<T> extends PageRoute<T> {
  PassportRoute({required this.builder, super.settings});

  final WidgetBuilder builder;

  /// How long the passport takes to grow out of (or back into) a row.
  static const flight = Duration(milliseconds: 450);

  @override
  Duration get transitionDuration => flight;

  @override
  Duration get reverseTransitionDuration => flight;

  @override
  bool get opaque => true;

  @override
  bool get maintainState => true;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => builder(context);

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (AppMotion.reduced(context)) return child;
    return FadeTransition(
      opacity: CurvedAnimation(
        parent: animation,
        curve: const Interval(0, 0.7, curve: Curves.easeOut),
        reverseCurve: const Interval(0.2, 1, curve: Curves.easeIn),
      ),
      child: child,
    );
  }
}

/// What the Passport grows out of: a row or a line that opens it. It stays
/// where it is while the passport flies out of it (and back into it).
class PassportSource extends StatelessWidget {
  const PassportSource({super.key, required this.tag, required this.child});

  /// The same as [PassportBook.heroTag] of the Passport it opens.
  final Object tag;
  final Widget child;

  @override
  Widget build(BuildContext context) => Hero(
    tag: tag,
    createRectTween: _EmphasizedRectTween.new,
    // Not lifted out of the page: the passport comes out of it.
    placeholderBuilder: (_, _, child) => child,
    child: child,
  );
}
