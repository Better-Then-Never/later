import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/capsule.dart';
import '../../../shared/widgets/app_sheets.dart';
import '../../../shared/widgets/popup/popup_notification_service.dart';
import '../history_index.dart';
import '../history_scaffold.dart';
import '../widgets/capsule_square.dart';
import 'history_sheet.dart';

/// A year as one picture to keep or to send (Figma page 22, "The picture
/// you share"): sixteen of its open photos as squares, spread over the
/// year, with its counts. Waiting capsules are never in it.
class YearPicture extends StatelessWidget {
  const YearPicture({super.key, required this.view, required this.year});

  final HistoryView view;
  final HistoryYear year;

  static const width = 360.0;
  static const squares = 16;

  /// The year's open photos for the picture, spread evenly over it.
  static List<Capsule> photos(HistoryView view, HistoryYear year) {
    final open = [
      for (final c in year.capsules)
        if (!c.pending && view.mayOpen(c)) c,
    ];
    if (open.length <= squares) return open;
    return [for (var i = 0; i < squares; i++) open[i * open.length ~/ squares]];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // The picture is light paper whatever the app's theme.
    const paper = AppPalette.light;
    final places = view.places.placesOf(year.capsules).length;
    const gap = 8.0;
    const side = (width - 40 - gap * 3) / 4;
    return MediaQuery.withNoTextScaling(
      child: Container(
        width: width,
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
        decoration: BoxDecoration(
          color: paper.surface,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.historyYearInSquares('${year.year}'),
              style: AppTextStyles.body.copyWith(
                fontSize: 26,
                height: 1.15,
                fontWeight: FontWeight.bold,
                color: paper.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              [
                l10n.historyCapsulesCount(year.count),
                if (places > 0) l10n.historyPlacesCount(places),
                if (year.townCount > 0) l10n.historyTownsCount(year.townCount),
              ].join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.body.copyWith(
                fontSize: 13,
                height: 1.2,
                color: paper.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final c in photos(view, year))
                  CapsuleSquare(
                    capsule: view.shown(c),
                    standing: CapsuleStanding.open,
                    now: view.now,
                    size: side,
                    radius: 12,
                  ),
              ],
            ),
            const SizedBox(height: 16),
            // Whose picture it is: the app's mark, its name and where to
            // get it (owner, 12 Dec: the picture goes to other networks).
            Row(
              children: [
                Image.asset(AppImages.laterLogo, width: 34, height: 34),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.appName,
                        style: AppTextStyles.body.copyWith(
                          fontSize: 17,
                          height: 1.15,
                          fontWeight: FontWeight.bold,
                          color: paper.textPrimary,
                        ),
                      ),
                      Text(
                        l10n.historyPhotosLeftAtPlaces,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.body.copyWith(
                          fontSize: 12,
                          height: 1.2,
                          color: paper.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  height: 32,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.brandGreen,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    l10n.historyGetLater,
                    style: AppTextStyles.body.copyWith(
                      fontSize: 13,
                      height: 1.2,
                      fontWeight: FontWeight.bold,
                      color: AppColors.onAccent,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The picture of a year before it is sent, with "Share it" under it.
class YearPictureSheet extends StatefulWidget {
  const YearPictureSheet({super.key, required this.view, required this.year});

  final HistoryView view;
  final HistoryYear year;

  static Future<void> show(
    BuildContext context, {
    required HistoryView view,
    required HistoryYear year,
  }) => showEdgeSheet<void>(
    context,
    (_) => YearPictureSheet(view: view, year: year),
  );

  @override
  State<YearPictureSheet> createState() => _YearPictureSheetState();
}

class _YearPictureSheetState extends State<YearPictureSheet> {
  final _shot = GlobalKey();
  bool _sending = false;

  Future<void> _share() async {
    if (_sending) return;
    final l10n = context.l10n;
    final year = widget.year.year;
    final boundary = _shot.currentContext?.findRenderObject();
    if (boundary is! RenderRepaintBoundary || !boundary.hasSize) return;
    setState(() => _sending = true);
    try {
      final image = await boundary.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (data == null) throw StateError('no png');
      final name = 'later_$year.png';
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              data.buffer.asUint8List(),
              mimeType: 'image/png',
              name: name,
            ),
          ],
          fileNameOverrides: [name],
          text: l10n.historyYearShareText('$year'),
        ),
      );
    } catch (e) {
      AppLogger.debug('Year picture share failed: $e');
      if (mounted) {
        PopupNotificationService.showError(
          context: context,
          message: l10n.profileErrorShare,
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    return HistorySheet(
      title: l10n.historyYearInSquares('${widget.year.year}'),
      subtitle: l10n.historyYearToKeep,
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: HistorySheetButton(
          label: l10n.historyShareIt,
          onTap: _share,
          solid: true,
        ),
      ),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: palette.background,
          borderRadius: BorderRadius.circular(20),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              boxShadow: AppShadows.card(context),
            ),
            child: RepaintBoundary(
              key: _shot,
              child: YearPicture(view: widget.view, year: widget.year),
            ),
          ),
        ),
      ),
    );
  }
}
