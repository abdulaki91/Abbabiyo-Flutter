import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/app_spacing.dart';
import '../utils/extensions.dart';

enum SnackType { info, success, error }

/// Shows a floating snack bar, replacing any visible one.
void showAppSnackBar(
  BuildContext context,
  String message, {
  SnackType type = SnackType.info,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final colors = context.colors;
  final semantic = context.semanticColors;
  final icon = switch (type) {
    SnackType.info => Icons.info_outline_rounded,
    SnackType.success => Icons.check_circle_outline_rounded,
    SnackType.error => Icons.error_outline_rounded,
  };
  final iconColor = switch (type) {
    SnackType.info => colors.onInverseSurface,
    SnackType.success => semantic.successContainer,
    SnackType.error => colors.errorContainer,
  };
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: iconColor),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: Text(message)),
          ],
        ),
        action: actionLabel == null || onAction == null
            ? null
            : SnackBarAction(label: actionLabel, onPressed: onAction),
      ),
    );
}

/// Shows a localized error snack bar for any repository error.
void showErrorSnackBar(BuildContext context, Object? error) => showAppSnackBar(
  context,
  context.errorMessage(error),
  type: SnackType.error,
);

/// Confirmation dialog. Returns true when the user confirms.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  String? message,
  String? confirmLabel,
  bool destructive = false,
  IconData? icon,
}) async {
  final l10n = context.l10n;
  final result = await showDialog<bool>(
    context: context,
    builder: (context) {
      final colors = context.colors;
      return AlertDialog(
        icon: icon == null
            ? null
            : Icon(icon, color: destructive ? colors.error : colors.primary),
        title: Text(title, textAlign: icon == null ? null : TextAlign.center),
        content: message == null ? null : Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: colors.error,
                    foregroundColor: colors.onError,
                    minimumSize: const Size(64, 44),
                  )
                : FilledButton.styleFrom(minimumSize: const Size(64, 44)),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(confirmLabel ?? l10n.commonConfirm),
          ),
        ],
      );
    },
  );
  return result ?? false;
}

/// Bottom sheet asking where a photo should come from.
abstract final class ImageSourceSheet {
  static Future<ImageSource?> show(BuildContext context, {String? title}) {
    final l10n = context.l10n;
    return showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title ?? l10n.commonChoosePhoto,
                style: context.textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: Text(l10n.commonTakePhoto),
                onTap: () => Navigator.of(context).pop(ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: Text(l10n.commonGallery),
                onTap: () => Navigator.of(context).pop(ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Picks a photo, re-encoded as JPEG and downscaled for upload.
/// Returns null when the user cancels.
Future<XFile?> pickPhoto(
  BuildContext context, {
  String? title,
  double maxWidth = 1600,
  int imageQuality = 85,
}) async {
  final source = await ImageSourceSheet.show(context, title: title);
  if (source == null) return null;
  return ImagePicker().pickImage(
    source: source,
    maxWidth: maxWidth,
    imageQuality: imageQuality,
  );
}
