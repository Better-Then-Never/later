import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/repositories.dart';
import '../../../data/services/app_image_cache.dart';
import '../../../data/services/profile_image_cache.dart';
import '../../../shared/widgets/popup/popup_notification_service.dart';
import '../profile_image_editor.dart';
import '../../../core/l10n/l10n.dart';
import '../sheets/profile_sheet.dart';
import 'image_options_sheet.dart';
import 'pick_image.dart';

/// What the signed-in user's own picture shows: the one being uploaded,
/// else the stored picture, else the one just uploaded (until its URL
/// resolves), else nothing.
ImageProvider? ownImage(BuildContext context, ProfileImageEditor editor) {
  final small = editor.kind != ProfileImageKind.profile;
  final url = context.select<ProfileImageCache, String?>(
    (c) => c.url(editor.uid, editor.kind, small: small),
  );
  final preview = editor.preview;
  if (editor.pending case final pending?) return MemoryImage(pending);
  if (url != null) return AppImageCache.provider(url);
  if (preview != null) return MemoryImage(preview);
  return null;
}

/// Whether the lookup finished, so the "choose a picture" icon does not
/// flash before an existing picture appears.
bool isOwnImageResolved(BuildContext context, ProfileImageEditor editor) {
  final small = editor.kind != ProfileImageKind.profile;
  return context.select<ProfileImageCache, bool>(
    (c) => c.isResolved(editor.uid, editor.kind, small: small),
  );
}

/// Shows the gallery / camera / delete menu and runs the choice.
///
/// The pop-up (Figma page 18, 2A): [preview] on top (the picture, wide)
/// with [title] and [note] under it, then View full (when [onView]), Take
/// a photo, Choose from gallery and Delete as large tiles.
Future<void> editProfileImage(
  BuildContext context,
  ProfileImageEditor editor, {
  required String title,
  required String deleteLabel,
  required String successMessage,
  Widget? preview,
  String? note,
  VoidCallback? onView,
}) async {
  final l10n = context.l10n;
  final option = await ProfileSheet.show<ImageOption>(
    context,
    (sheet) => ProfileSheet(
      preview: ProfileSheetPreview(title: title, wide: preview, note: note),
      tiles: [
        if (onView != null)
          ProfileSheetTile(
            icon: ProfileSheetIcons.view(sheet),
            label: l10n.profileViewFull,
            onTap: () => Navigator.pop(sheet, ImageOption.view),
          ),
        ProfileSheetTile(
          icon: ProfileSheetIcons.camera(sheet),
          label: l10n.profileImageTakePhoto,
          onTap: () => Navigator.pop(sheet, ImageOption.camera),
        ),
        ProfileSheetTile(
          icon: ProfileSheetIcons.gallery(sheet),
          label: l10n.profileImageFromGallery,
          onTap: () => Navigator.pop(sheet, ImageOption.gallery),
        ),
        ProfileSheetTile(
          icon: ProfileSheetIcons.delete(sheet),
          label: l10n.commonDelete,
          danger: true,
          onTap: () => Navigator.pop(sheet, ImageOption.delete),
        ),
      ],
    ),
  );
  if (option == null || !context.mounted) return;
  if (option == ImageOption.view) {
    onView?.call();
    return;
  }

  void showError(String message) => PopupNotificationService.showError(
    context: context,
    message: message,
    duration: const Duration(seconds: 3),
  );

  if (option == ImageOption.delete) {
    final failure = await editor.delete();
    if (failure != null && context.mounted) showError(failure.message);
    return;
  }

  final bytes = await pickImageBytes(
    option == ImageOption.camera ? ImageSource.camera : ImageSource.gallery,
  );
  if (bytes == null) return;
  final failure = await editor.upload(bytes);
  if (!context.mounted) return;
  if (failure != null) {
    showError(failure.message);
    return;
  }
  PopupNotificationService.showSuccess(
    context: context,
    message: successMessage,
    duration: const Duration(seconds: 2),
  );
}
