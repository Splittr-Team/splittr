import 'dart:io';

import 'package:flutter/material.dart';
import 'package:sky_design_system/sky_design_system.dart';
import 'package:sky_media_kit/sky_media_kit.dart';
import 'package:sky_router/sky_router.dart';
import 'package:splittr/di/injection.dart';
import 'package:splittr/utils/extensions/l10n_extensions.dart';

class AppMediaPicker {
  const AppMediaPicker._();

  static Future<File?> show(
    BuildContext context, {
    String? sheetTitle,
    FileSize maxFileSize = const .mb(5),
    int imageQuality = 85,
  }) {
    final mediaPickerService = getIt<MediaPickerService>();

    return AppBottomSheet.show<File>(
      context: context,
      title: sheetTitle ?? context.strings.changePhoto,
      child: Builder(
        builder: (sheetContext) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppListTile(
              leadingIcon: Icons.add_a_photo,
              title: sheetContext.strings.takePhoto,
              onTap: () => _pickAndHandle(
                sheetContext,
                mediaPickerService,
                source: ImageSource.camera,
                maxFileSize: maxFileSize,
                imageQuality: imageQuality,
              ),
            ),
            AppListTile(
              leadingIcon: Icons.photo_library_outlined,
              title: sheetContext.strings.chooseFromGallery,
              onTap: () => _pickAndHandle(
                sheetContext,
                mediaPickerService,
                source: ImageSource.gallery,
                maxFileSize: maxFileSize,
                imageQuality: imageQuality,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> _pickAndHandle(
    BuildContext context,
    MediaPickerService mediaPickerService, {
    required ImageSource source,
    required FileSize maxFileSize,
    required int imageQuality,
  }) async {
    final result = await mediaPickerService.pickImage(
      source: source,
      maxFileSize: maxFileSize,
      imageQuality: imageQuality,
    );

    if (!context.mounted) return;

    switch (result) {
      case Right(:final value):
        RouteHandler.pop<File>(context, File(value.path));
      case Left(value: MediaPickerCancelledFailure()):
        break;
      case Left(:final value):
        final message = switch (value) {
          MediaPermissionDeniedFailure(:final permission) =>
            context.strings.mediaPermissionDenied(permission ?? 'media'),
          FileSizeExceededFailure(:final message) ||
          InvalidFileTypeFailure(:final message) ||
          CameraCaptureFailure(:final message) ||
          UnknownMediaFailure(
            :final message,
          ) => context.strings.mediaPickerError(message),
          _ => value.message,
        };
        AppSnackBar.show(context, message: message, isError: true);
    }
  }
}
