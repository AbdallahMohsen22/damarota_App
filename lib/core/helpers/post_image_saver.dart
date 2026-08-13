// import 'dart:io';
// import 'dart:typed_data';
// import 'dart:ui' as ui;
// import 'package:device_info_plus/device_info_plus.dart';
// import 'package:dio/dio.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/rendering.dart';
// import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:permission_handler/permission_handler.dart';

// class PostImageSaver {
//   static Future<bool> captureAndSave(
//     BuildContext context,
//     GlobalKey repaintKey,
//     String filename,
//   ) async {
//     try {
//       // ── 1. Permission ─────────────────────────────────────────
//       bool granted = false;

//       if (Platform.isAndroid) {
//         final androidInfo = await DeviceInfoPlugin().androidInfo;
//         final sdkInt = androidInfo.version.sdkInt;

//         if (sdkInt >= 33) {
//           // Android 13+ — storage permission is gone; photos permission needed
//           final status = await Permission.photos.request();
//           granted = status.isGranted || status.isLimited;
//         } else {
//           // Android 12 and below
//           final status = await Permission.storage.request();
//           granted = status.isGranted;
//         }
//       } else if (Platform.isIOS) {
//         final status = await Permission.photos.request();
//         granted = status.isGranted || status.isLimited;
//       } else {
//         granted = true; // desktop/web — no permission needed
//       }

//       if (!granted) {
//         _snack(context,
//             'Permission denied — please allow photo access in Settings');
//         debugPrint('[PostImageSaver] permission denied');
//         return false;
//       }

//       // ── 2. Find the RepaintBoundary ───────────────────────────
//       final ctx = repaintKey.currentContext;
//       if (ctx == null) {
//         _snack(context, 'Cannot find widget to capture');
//         debugPrint('[PostImageSaver] repaintKey.currentContext is null');
//         return false;
//       }

//       final ro = ctx.findRenderObject();
//       if (ro == null || ro is! RenderRepaintBoundary) {
//         _snack(context, 'Widget not ready for capture');
//         debugPrint('[PostImageSaver] RenderObject is null or wrong type: $ro');
//         return false;
//       }

//       // ── 3. Capture ────────────────────────────────────────────
//       final ui.Image image = await ro.toImage(pixelRatio: 3.0);
//       final ByteData? byteData =
//           await image.toByteData(format: ui.ImageByteFormat.png);
//       if (byteData == null) {
//         _snack(context, 'Failed to encode image');
//         return false;
//       }
//       final Uint8List bytes = byteData.buffer.asUint8List();

//       // ── 4. Save ───────────────────────────────────────────────
//       final result = await ImageGallerySaverPlus.saveImage(
//         bytes,
//         quality: 95,
//         name: '${filename}_${DateTime.now().millisecondsSinceEpoch}',
//       );

//       debugPrint('[PostImageSaver] save result: $result');
//       final success = result['isSuccess'] == true;
//       _snack(context, success ? '✓ Saved to gallery' : 'Save failed: $result');
//       return success;
//     } catch (e, st) {
//       debugPrint('[PostImageSaver] ERROR: $e\n$st');
//       _snack(context, 'Error: $e');
//       return false;
//     }
//   }

//   static void _snack(BuildContext context, String msg) {
//     if (!context.mounted) return;
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text(msg), duration: const Duration(seconds: 3)),
//     );
//   }

//   static Future<bool> saveImageFromUrl(
//     BuildContext context,
//     String imageUrl,
//     String filename,
//   ) async {
//     try {
//       // ── 1. Permission ─────────────────────────────────────────
//       bool granted = await _requestPermission(context);
//       if (!granted) return false;

//       // ── 2. Download image bytes ───────────────────────────────
//       final response = await Dio().get<List<int>>(
//         imageUrl,
//         options: Options(responseType: ResponseType.bytes),
//       );

//       if (response.data == null || response.data!.isEmpty) {
//         _snack(context, 'Failed to download image');
//         return false;
//       }

//       final bytes = Uint8List.fromList(response.data!);

//       // ── 3. Save ───────────────────────────────────────────────
//       final result = await ImageGallerySaverPlus.saveImage(
//         bytes,
//         quality: 95,
//         name: '${filename}_${DateTime.now().millisecondsSinceEpoch}',
//       );

//       debugPrint('[PostImageSaver] saveImageFromUrl result: $result');
//       final success = result['isSuccess'] == true;
//       _snack(context, success ? '✓ Saved to gallery' : 'Save failed: $result');
//       return success;
//     } catch (e, st) {
//       debugPrint('[PostImageSaver] saveImageFromUrl ERROR: $e\n$st');
//       _snack(context, 'Error: $e');
//       return false;
//     }
//   }

//   static Future<bool> saveVideoFromUrl(
//     BuildContext context,
//     String videoUrl,
//     String filename,
//   ) async {
//     try {
//       // ── 1. Permission ─────────────────────────────────────────
//       bool granted = await _requestPermission(context);
//       if (!granted) return false;

//       _snack(context, 'Downloading video...');

//       // ── 2. Download to temp file ──────────────────────────────
//       final tempDir = await getTemporaryDirectory();
//       final tempPath =
//           '${tempDir.path}/${filename}_${DateTime.now().millisecondsSinceEpoch}.mp4';

//       await Dio().download(videoUrl, tempPath);

//       // ── 3. Save to gallery ────────────────────────────────────
//       final result = await ImageGallerySaverPlus.saveFile(tempPath);

//       // Clean up temp file
//       final tempFile = File(tempPath);
//       if (await tempFile.exists()) await tempFile.delete();

//       debugPrint('[PostImageSaver] saveVideoFromUrl result: $result');
//       final success = result['isSuccess'] == true;
//       _snack(context,
//           success ? '✓ Video saved to gallery' : 'Save failed: $result');
//       return success;
//     } catch (e, st) {
//       debugPrint('[PostImageSaver] saveVideoFromUrl ERROR: $e\n$st');
//       _snack(context, 'Error: $e');
//       return false;
//     }
//   }

// // ── Shared permission helper ──────────────────────────────────────
//   static Future<bool> _requestPermission(BuildContext context) async {
//     if (Platform.isAndroid) {
//       final androidInfo = await DeviceInfoPlugin().androidInfo;
//       final sdkInt = androidInfo.version.sdkInt;
//       final status = sdkInt >= 33
//           ? await Permission.photos.request()
//           : await Permission.storage.request();
//       final granted = status.isGranted || status.isLimited;
//       if (!granted)
//         _snack(context, 'Permission denied — allow photo access in Settings');
//       return granted;
//     } else if (Platform.isIOS) {
//       final status = await Permission.photos.request();
//       final granted = status.isGranted || status.isLimited;
//       if (!granted)
//         _snack(context, 'Permission denied — allow photo access in Settings');
//       return granted;
//     }
//     return true;
//   }
// }

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../damarota_app.dart';

class PostImageSaver {
  static Future<bool> captureAndSave(
    BuildContext context,
    GlobalKey repaintKey,
    String filename,
  ) async {
    try {
      bool granted = await _requestPermission();
      if (!granted) return false;

      final ctx = repaintKey.currentContext;
      if (ctx == null) {
        _snack('Cannot find widget to capture');
        return false;
      }

      final ro = ctx.findRenderObject();
      if (ro == null || ro is! RenderRepaintBoundary) {
        _snack('Widget not ready for capture');
        return false;
      }

      final ui.Image image = await ro.toImage(pixelRatio: 3.0);
      final ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      if (byteData == null) {
        _snack('Failed to encode image');
        return false;
      }
      final Uint8List bytes = byteData.buffer.asUint8List();

      final result = await ImageGallerySaverPlus.saveImage(
        bytes,
        quality: 95,
        name: '${filename}_${DateTime.now().millisecondsSinceEpoch}',
      );

      final success = result['isSuccess'] == true;
      _snack(success ? '✓ Saved to gallery' : 'Save failed: $result');
      return success;
    } catch (e) {
      debugPrint('[PostImageSaver] ERROR: $e');
      _snack('Error: $e');
      return false;
    }
  }

  // // ✅ مبقاش محتاج context خالص - بيستخدم الـ global key
  // static void _snack(String msg) {
  //   final messenger = rootScaffoldMessengerKey.currentState;
  //   if (messenger == null) return; // لسه مش جاهز أو مفيش messenger متاح
  //   messenger.showSnackBar(
  //     SnackBar(content: Text(msg), duration: const Duration(seconds: 3)),
  //   );
  // }

  static Future<bool> saveImageFromUrl(String imageUrl, String filename) async {
    try {
      bool granted = await _requestPermission();
      if (!granted) return false;

      // ✅ عرض snackbar التحميل بمدة طويلة (يفضل ظاهر لحد ما نقفله يدويًا)
      _showPersistentSnack('Downloading image...');

      final response = await Dio().get<List<int>>(
        imageUrl,
        options: Options(responseType: ResponseType.bytes),
      );

      if (response.data == null || response.data!.isEmpty) {
        _hidePersistentSnack();
        _snack('Failed to download image');
        return false;
      }

      final bytes = Uint8List.fromList(response.data!);

      final result = await ImageGallerySaverPlus.saveImage(
        bytes,
        quality: 95,
        name: '${filename}_${DateTime.now().millisecondsSinceEpoch}',
      );

      // ✅ قفل الـ snackbar بتاع "Downloading" قبل ما نعرض النتيجة النهائية
      _hidePersistentSnack();

      final success = result['isSuccess'] == true;
      _snack(success ? '✓ Saved to gallery' : 'Save failed: $result');
      return success;
    } catch (e) {
      _hidePersistentSnack();
      debugPrint('[PostImageSaver] saveImageFromUrl ERROR: $e');
      _snack('Error: $e');
      return false;
    }
  }

  // static Future<bool> saveVideoFromUrl(String videoUrl, String filename) async {
  //   try {
  //     bool granted = await _requestPermission();
  //     if (!granted) return false;

  //     _snack('Downloading video...');

  //     final tempDir = await getTemporaryDirectory();
  //     final tempPath =
  //         '${tempDir.path}/${filename}_${DateTime.now().millisecondsSinceEpoch}.mp4';

  //     await Dio().download(videoUrl, tempPath);

  //     final result = await ImageGallerySaverPlus.saveFile(tempPath);

  //     final tempFile = File(tempPath);
  //     if (await tempFile.exists()) await tempFile.delete();

  //     final success = result['isSuccess'] == true;
  //     _snack(success ? '✓ Video saved to gallery' : 'Save failed: $result');
  //     return success;
  //   } catch (e) {
  //     debugPrint('[PostImageSaver] saveVideoFromUrl ERROR: $e');
  //     _snack('Error: $e');
  //     return false;
  //   }
  // }

  static Future<bool> saveVideoFromUrl(String videoUrl, String filename) async {
    try {
      bool granted = await _requestPermission();
      if (!granted) return false;

      // ✅ عرض snackbar التحميل بمدة طويلة (يفضل ظاهر لحد ما نقفله يدويًا)
      _showPersistentSnack('Downloading video...');

      final tempDir = await getTemporaryDirectory();
      final tempPath =
          '${tempDir.path}/${filename}_${DateTime.now().millisecondsSinceEpoch}.mp4';

      await Dio().download(videoUrl, tempPath);

      final result = await ImageGallerySaverPlus.saveFile(tempPath);

      final tempFile = File(tempPath);
      if (await tempFile.exists()) await tempFile.delete();

      // ✅ قفل الـ snackbar بتاع "Downloading" قبل ما نعرض النتيجة النهائية
      _hidePersistentSnack();

      final success = result['isSuccess'] == true;
      _snack(success ? '✓ Video saved to gallery' : 'Save failed: $result');
      return success;
    } catch (e) {
      _hidePersistentSnack();
      debugPrint('[PostImageSaver] saveVideoFromUrl ERROR: $e');
      _snack('Error: $e');
      return false;
    }
  }

  static void _snack(String msg) {
    final messenger = rootScaffoldMessengerKey.currentState;
    if (messenger == null) return;
    messenger.showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(seconds: 3)),
    );
  }

  // ✅ snackbar بيفضل ظاهر لحد ما نقفله يدويًا (مفيش duration محدود)
  static void _showPersistentSnack(String msg) {
    final messenger = rootScaffoldMessengerKey.currentState;
    if (messenger == null) return;
    messenger.hideCurrentSnackBar(); // يقفل أي واحد سابق لو موجود
    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            Text(msg),
          ],
        ),
        duration: const Duration(minutes: 5), // مدة طويلة جدًا كـ fallback
      ),
    );
  }

  static void _hidePersistentSnack() {
    rootScaffoldMessengerKey.currentState?.hideCurrentSnackBar();
  }

  // ✅ مبقاش محتاج context - permission requests أصلاً مش محتاجة context
  static Future<bool> _requestPermission() async {
    if (Platform.isAndroid) {
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      final sdkInt = androidInfo.version.sdkInt;
      final status = sdkInt >= 33
          ? await Permission.photos.request()
          : await Permission.storage.request();
      final granted = status.isGranted || status.isLimited;
      if (!granted) {
        _snack('Permission denied — allow photo access in Settings');
      }
      return granted;
    } else if (Platform.isIOS) {
      final status = await Permission.photos.request();
      final granted = status.isGranted || status.isLimited;
      if (!granted) {
        _snack('Permission denied — allow photo access in Settings');
      }
      return granted;
    }
    return true;
  }
}
