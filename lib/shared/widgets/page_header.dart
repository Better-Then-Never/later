import 'package:flutter/material.dart';
import 'package:later/shared/widgets/default_text.dart';
import 'package:later/shared/widgets/default_search_bar.dart';
import 'package:later/core/theme/app_motion.dart';
import 'package:later/core/theme/app_dimens.dart';
import '../../core/assets/app_assets.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text_styles.dart';

/// The header of the app's pages (F-33): it starts below the real status
/// bar (not 4 % of the screen height, which collided with tall cutouts),
/// the title is a fixed size, and its row is at least 44 dp tall so the
/// buttons on either side are full tap targets (D-24).
class PageHeader extends StatelessWidget {
  final String mainText;
  final String? description;
  final Widget? leadingButton;
  final Widget? trailingButton;
  final DefaultSearchBar? searchBar;
  final Widget? actionButtonsRow;

  const PageHeader({
    super.key,
    required this.mainText,
    this.description,
    this.leadingButton,
    this.trailingButton,
    this.searchBar,
    this.actionButtonsRow,
  });

  /// Title size (what 4 % of the height gave on the reference phone).
  static const titleSize = 32.0;

  /// Height of the title row: a tap target for its buttons.
  static const rowHeight = 44.0;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final statusBar = MediaQuery.viewPaddingOf(context).top;

    return AnimatedSize(
      duration: AppMotion.of(context, AppMotion.emphasized),
      curve: AppMotion.emphasizedCurve,
      child: Container(
        width: screenWidth,
        decoration: BoxDecoration(
          color: context.palette.surface,
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(UnderHeader.radius),
            bottomRight: Radius.circular(UnderHeader.radius),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.only(top: statusBar + AppSpacing.s),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: screenWidth,
                  maxWidth: screenWidth,
                  minHeight: rowHeight,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Long titles shrink instead of running under the
                    // buttons on either side.
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal:
                            leadingButton != null || trailingButton != null
                            ? screenWidth * 0.17
                            : AppSpacing.l,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: DefaultText(
                          mainText,
                          fontSize: titleSize,
                          fontWeight: FontWeight.bold,
                          maxLines: 1,
                        ),
                      ),
                    ),
                    if (leadingButton != null)
                      Positioned(
                        left: 16,
                        top: 0,
                        bottom: 0,
                        child: leadingButton!,
                      ),
                    if (trailingButton != null)
                      Positioned(
                        right: 16,
                        top: 0,
                        bottom: 0,
                        child: trailingButton!,
                      ),
                  ],
                ),
              ),
              if (description != null)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.07),
                  child: DefaultText(
                    description!,
                    color: context.palette.textSecondary,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),

              if (searchBar != null)
                Padding(
                  padding: EdgeInsets.only(
                    left: screenWidth * 0.04,
                    right: screenWidth * 0.04,
                    top: screenHeight * 0.01,
                  ),
                  child: searchBar!,
                ),

              Padding(
                padding: EdgeInsets.only(
                  left: screenWidth * 0.04,
                  right: screenWidth * 0.04,
                  bottom: screenHeight * 0.01,
                ),
                child: AnimatedSwitcher(
                  duration: AppMotion.of(context, AppMotion.fast),
                  switchInCurve: AppMotion.enter,
                  switchOutCurve: AppMotion.exit,
                  child: actionButtonsRow == null
                      ? const SizedBox.shrink()
                      : actionButtonsRow!,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The page header of the v2 design (Figma "PageHeaderV2", 7202:48): the
/// white card with rounded bottom corners and no shadow (owner, 2 Nov). Its
/// title row is 56 dp: a 64 dp back button 8 dp from the left edge (the
/// 30 dp arrow 16 dp from the edge; none when [onBack] is null, a page one
/// cannot leave), the 26 dp title centred between 72 dp insets (it shrinks
/// rather than run under the buttons), and [trailing] in a 64 dp slot 8 dp
/// from the right edge, its content 16 dp from the edge (a
/// [PageHeaderIconButton] or a [PageHeaderTextButton]). The card ends 10 dp
/// under the row; [bottom] goes inside it under the title (tabs, filters or
/// a search field, owner 6 Nov), and the card then ends 12 dp under that.
class PageHeaderV2 extends StatelessWidget {
  const PageHeaderV2({
    super.key,
    required this.title,
    required this.onBack,
    required this.backLabel,
    this.trailing,
    this.bottom,
    this.leading,
    this.subtitle,
    this.sideInset = titleInset,
    this.onTitleTap,
    this.titleMark,
  });

  final String title;

  /// A tap on the title (a year: the other years), with [titleMark] after
  /// it (a small chevron).
  final VoidCallback? onTitleTap;
  final Widget? titleMark;

  /// A small grey line under the title ("31 capsules · 6 towns").
  final String? subtitle;
  final VoidCallback? onBack;
  final String backLabel;
  final Widget? trailing;
  final Widget? bottom;

  /// On the left instead of the back arrow, on a page one cannot leave (the
  /// places button of My capsules): 44 dp tall, 8 dp from the edge.
  final Widget? leading;

  /// Room the title leaves on either side (more for two icons).
  final double sideInset;

  /// The title row (Figma: 56 dp, its buttons 44 dp tall in the middle).
  static const rowHeight = 56.0;

  /// The title row's height with something under it (tabs, a search).
  static const compactRowHeight = 44.0;

  /// The buttons' tap targets: 64 dp wide, 44 dp tall (D-24).
  static const buttonWidth = 64.0;
  static const buttonHeight = 44.0;

  /// From the screen edge to a button's tap target, and from there to its
  /// arrow or icon.
  static const edgeInset = 8.0;
  static const contentInset = 8.0;

  /// Room the title leaves for the buttons on either side.
  static const titleInset = edgeInset + buttonWidth;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.viewPaddingOf(context).top,
        // Tabs or a search under the title: a tighter card (owner, 3 Dec:
        // too much room above and below them).
        bottom: bottom == null ? 10 : 6,
      ),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(UnderHeader.radius),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // The whole width: the buttons sit at the screen's edges, not
          // around the title.
          SizedBox(
            width: double.infinity,
            height: bottom == null && subtitle == null
                ? rowHeight
                : compactRowHeight,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: sideInset),
                  // A new title (a count while selecting) cross-fades.
                  child: AnimatedSwitcher(
                    duration: AppMotion.of(context, AppMotion.standard),
                    child: FittedBox(
                      key: ValueKey(title),
                      fit: BoxFit.scaleDown,
                      child: Semantics(
                        button: onTitleTap != null,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: onTitleTap,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                title,
                                maxLines: 1,
                                style: TextStyle(
                                  fontFamily: kAppFontFamily,
                                  fontSize: 26,
                                  height: 1.1,
                                  fontWeight: FontWeight.bold,
                                  color: palette.textPrimary,
                                ),
                              ),
                              if (titleMark != null && onTitleTap != null) ...[
                                const SizedBox(width: 4),
                                titleMark!,
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (onBack case final back?)
                  Positioned(
                    left: edgeInset,
                    width: buttonWidth,
                    height: buttonHeight,
                    child: Semantics(
                      button: true,
                      label: backLabel,
                      child: InkResponse(
                        onTap: back,
                        radius: 24,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.only(left: contentInset),
                            child: Image.asset(AppIcons.goBack, width: 30),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (leading != null && onBack == null)
                  Positioned(
                    left: edgeInset,
                    height: buttonHeight,
                    child: leading!,
                  ),
                if (trailing != null)
                  Positioned(
                    right: edgeInset,
                    height: buttonHeight,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: buttonWidth),
                      child: Align(
                        alignment: Alignment.centerRight,
                        widthFactor: 1,
                        child: trailing,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (subtitle case final words?)
            Padding(
              padding: EdgeInsets.fromLTRB(24, 0, 24, bottom == null ? 2 : 6),
              child: AnimatedSwitcher(
                duration: AppMotion.of(context, AppMotion.standard),
                child: Text(
                  words,
                  key: ValueKey(words),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body.copyWith(
                    fontSize: 13,
                    height: 1.2,
                    color: palette.textSecondary,
                  ),
                ),
              ),
            ),
          if (bottom != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              child: bottom,
            ),
        ],
      ),
    );
  }
}

/// An icon on the right of a [PageHeaderV2] (share, QR): 28 dp, 16 dp from
/// the screen edge, in a 64 × 44 dp tap target.
class PageHeaderIconButton extends StatelessWidget {
  const PageHeaderIconButton({
    super.key,
    required this.assetPath,
    required this.label,
    required this.onTap,
    this.size = 28,
  });

  final String assetPath;
  final String label;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: InkResponse(
      onTap: onTap,
      radius: 24,
      child: SizedBox(
        width: PageHeaderV2.buttonWidth,
        height: PageHeaderV2.buttonHeight,
        child: Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(right: PageHeaderV2.contentInset),
            child: Image.asset(assetPath, width: size),
          ),
        ),
      ),
    ),
  );
}

/// A word on the right of a [PageHeaderV2] ("Save", "Edit"): 16 dp green,
/// bold, 16 dp from the screen edge, 44 dp tall; grey while [enabled] is
/// false.
class PageHeaderTextButton extends StatelessWidget {
  const PageHeaderTextButton({
    super.key,
    required this.label,
    required this.onTap,
    this.enabled = true,
  });

  final String label;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: enabled,
    child: InkResponse(
      onTap: enabled ? onTap : null,
      radius: 28,
      child: SizedBox(
        height: PageHeaderV2.buttonHeight,
        child: Center(
          widthFactor: 1,
          child: Padding(
            padding: const EdgeInsets.only(
              left: PageHeaderV2.contentInset,
              right: PageHeaderV2.contentInset,
            ),
            child: Text(
              label,
              maxLines: 1,
              style: AppTextStyles.body.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: enabled
                    ? context.palette.accentText
                    : context.palette.textSecondary,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// What is under a page's header, when that fills the rest of a [Column]:
/// see [UnderHeader].
class ExpandedUnderHeader extends StatelessWidget {
  const ExpandedUnderHeader({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Expanded(child: UnderHeader(child: child));
}

/// The page under a header: what scrolls up shows in the header's rounded
/// corners too, instead of being cut on a straight line with the page's
/// grey in the corners (owner, 11 Dec). The lists inside take
/// `clipBehavior: Clip.none`; this clips them to the page and the two
/// corners above it.
class UnderHeader extends StatelessWidget {
  const UnderHeader({super.key, required this.child});

  /// The header's bottom corners.
  static const radius = 25.0;

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ClipPath(clipper: const _UnderHeaderClip(), child: child);
}

class _UnderHeaderClip extends CustomClipper<Path> {
  const _UnderHeaderClip();

  @override
  Path getClip(Size size) {
    const r = UnderHeader.radius;
    // The strip beside the header's corners: all of it but the header.
    final corners = Path.combine(
      PathOperation.difference,
      Path()..addRect(Rect.fromLTWH(0, -r, size.width, r)),
      Path()..addRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(0, -2 * r, size.width, 2 * r),
          bottomLeft: const Radius.circular(r),
          bottomRight: const Radius.circular(r),
        ),
      ),
    );
    // Wide below: a tab sliding in from the side is not cut.
    return corners..addRect(
      Rect.fromLTRB(-size.width, 0, 2 * size.width, size.height + 1000),
    );
  }

  @override
  bool shouldReclip(_UnderHeaderClip old) => false;
}
