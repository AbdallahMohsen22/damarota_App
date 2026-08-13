// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:image_cropper/image_cropper.dart';
// import '../theming/colors.dart';
// import '../../generated/l10n.dart';

// /// Central place for all "pick then crop to a fixed frame" logic.
// /// Mirrors Facebook's cover/profile crop UX: the user must fit the
// /// image into the frame (drag/zoom) before it's accepted.
// ///
// /// Crop screen text is localized (Arabic/English) via S.of(context),
// /// matching the app's supported locales.
// class ImageCropHelper {
//   ImageCropHelper._();

//   static Future<File?> _crop({
//     required BuildContext context,
//     required File sourceFile,
//     required double aspectRatioX,
//     required double aspectRatioY,
//     required String title,
//   }) async {
//     final saveLabel = S.of(context).save;
//     final cancelLabel = S.of(context).cancel;

//     final croppedFile = await ImageCropper().cropImage(
//       sourcePath: sourceFile.path,
//       aspectRatio: CropAspectRatio(ratioX: aspectRatioX, ratioY: aspectRatioY),
//       compressQuality: 90,
//       compressFormat: ImageCompressFormat.jpg,
//       uiSettings: [
//         AndroidUiSettings(
//           toolbarTitle: title,
//           toolbarColor: ColorsManager.deepGold(context),
//           toolbarWidgetColor: Colors.white,
//           backgroundColor: Colors.black,
//           activeControlsWidgetColor: ColorsManager.deepGold(context),
//           initAspectRatio: CropAspectRatioPreset.original,
//           lockAspectRatio: true, // user can't change the frame's shape
//           hideBottomControls: false,
//         ),
//         IOSUiSettings(
//           title: title,
//           aspectRatioLockEnabled: true, // locked frame on iOS too
//           resetAspectRatioEnabled: false,
//           aspectRatioPickerButtonHidden: true,
//           doneButtonTitle: saveLabel,
//           cancelButtonTitle: cancelLabel,
//         ),
//       ],
//     );

//     if (croppedFile == null) return null; // user cancelled
//     return File(croppedFile.path);
//   }

//   /// Profile / logo photo — square frame (1:1), like a normal avatar.
//   static Future<File?> cropProfile(BuildContext context, File sourceFile) {
//     return _crop(
//       context: context,
//       sourceFile: sourceFile,
//       aspectRatioX: 1,
//       aspectRatioY: 1,
//       title: S.of(context).cropAdjustProfilePhoto,
//     );
//   }

//   /// Cover photo — Facebook-style wide banner frame (~2.7:1).
//   static Future<File?> cropCover(BuildContext context, File sourceFile) {
//     return _crop(
//       context: context,
//       sourceFile: sourceFile,
//       aspectRatioX: 2.7,
//       aspectRatioY: 1,
//       title: S.of(context).cropAdjustCoverPhoto,
//     );
//   }

//   /// Post images — landscape frame (3:2, i.e. 1200x800).
//   static Future<File?> cropPostImage(BuildContext context, File sourceFile) {
//     return _crop(
//       context: context,
//       sourceFile: sourceFile,
//       aspectRatioX: 3,
//       aspectRatioY: 2,
//       title: S.of(context).cropAdjustPhoto,
//     );
//   }
// }

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import '../theming/colors.dart';
import '../../generated/l10n.dart';

class ImageCropHelper {
  ImageCropHelper._();

  static Future<File?> _crop({
    required BuildContext context,
    required File sourceFile,
    required double aspectRatioX,
    required double aspectRatioY,
    required String title,
  }) async {
    final saveLabel = S.of(context).save;
    final cancelLabel = S.of(context).cancel;

    final croppedFile = await ImageCropper().cropImage(
      sourcePath: sourceFile.path,
      aspectRatio: CropAspectRatio(ratioX: aspectRatioX, ratioY: aspectRatioY),
      compressQuality: 90,
      compressFormat: ImageCompressFormat.jpg,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: title,
          toolbarColor: ColorsManager.deepGold(context),
          toolbarWidgetColor: Colors.white,
          backgroundColor: Colors.black,
          activeControlsWidgetColor: ColorsManager.deepGold(context),
          initAspectRatio: CropAspectRatioPreset.original,
          lockAspectRatio: true,
          hideBottomControls: false,
        ),
        IOSUiSettings(
          title: title,
          aspectRatioLockEnabled: true,
          resetAspectRatioEnabled: false,
          aspectRatioPickerButtonHidden: true,
          doneButtonTitle: saveLabel,
          cancelButtonTitle: cancelLabel,
        ),
      ],
    );

    if (croppedFile == null) return null;
    return File(croppedFile.path);
  }

  /// Profile / logo photo — square frame (1:1).
  static Future<File?> cropProfile(BuildContext context, File sourceFile) {
    return _crop(
      context: context,
      sourceFile: sourceFile,
      aspectRatioX: 1,
      aspectRatioY: 1,
      title: S.of(context).cropAdjustProfilePhoto,
    );
  }

  /// Cover photo — wide banner frame (~2.7:1).
  static Future<File?> cropCover(BuildContext context, File sourceFile) {
    return _crop(
      context: context,
      sourceFile: sourceFile,
      aspectRatioX: 2.7,
      aspectRatioY: 1,
      title: S.of(context).cropAdjustCoverPhoto,
    );
  }

  // ❌ REMOVED: cropPostImage — post/ad images are now added as-is,
  // with no forced crop. Keep cropProfile/cropCover as they were,
  // since only ad-image cropping was asked to be removed.
}
