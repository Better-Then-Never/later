import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../app/router/app_routes.dart';
import '../../app/shell/selected_page.dart';
import '../../core/l10n/l10n.dart';
import '../../data/models/capsule.dart';
import '../../shared/widgets/popup/popup_notification_service.dart';
import '../capsules/social/capsule_detail_dialog.dart';
import '../map/map_focus.dart';
import 'favorites_store.dart';

/// What a tap on a capsule does anywhere in "My capsules" (its main page
/// and the pages under it).
class HistoryActions {
  const HistoryActions(this.context);

  final BuildContext context;

  /// Dialogs and toasts go over the navbar, not inside the tab.
  BuildContext get _over => Navigator.of(context, rootNavigator: true).context;

  /// The map, on the capsule: its card there opens it, says why it is
  /// locked or leads to its place. Nothing for a capsule without a place.
  void showOnMap(Capsule capsule) {
    if (capsule.location == null) return;
    context.read<MapFocus>().focus(capsule);
    selectedPageNotifier.value = AppTabs.map;
    // From a page under My capsules: back to the tabs.
    AppRoutes.backToRoot();
  }

  /// The opened capsule over the page.
  Future<void> open(Capsule capsule) => CapsuleDetailDialog.show(
    _over,
    capsule,
    // Its place chip and its menu lead to the map.
    onPlaceTap: capsule.location == null ? null : () => showOnMap(capsule),
  );

  /// Adds or removes the heart, and says so on top; taking it off can be
  /// undone from the toast.
  Future<void> toggleFavorite(Capsule capsule) async {
    final favorites = context.read<FavoritesStore>();
    final over = _over;
    unawaited(HapticFeedback.lightImpact());
    final failure = await favorites.toggle(capsule.id);
    if (!over.mounted) return;
    if (failure != null) {
      PopupNotificationService.showError(
        context: over,
        message: failure.message,
      );
      return;
    }
    if (favorites.isFavorite(capsule.id)) {
      PopupNotificationService.showInfo(
        context: over,
        message: over.l10n.historyFavoriteAdded(capsule.title),
      );
      return;
    }
    PopupNotificationService.showUndo(
      context: over,
      message: over.l10n.historyFavoriteRemoved(capsule.title),
      actionLabel: over.l10n.commonUndo,
      onAction: () {
        if (!favorites.isFavorite(capsule.id)) {
          unawaited(favorites.toggle(capsule.id));
        }
      },
    );
  }
}
