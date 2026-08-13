import 'dart:typed_data';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

/// كاش الفيديو نفسه على الـ disk — TTL = 25 ساعة، مطابق تقريبًا لعمر
/// الريلز/الاستوريز في الباك إند (24 ساعة) + ساعة هامش أمان.
class ReelCacheService {
  ReelCacheService._();

  static final CacheManager _videoCacheManager = CacheManager(
    Config(
      'reelVideoCache',
      stalePeriod: const Duration(hours: 25),
      maxNrOfCacheObjects: 100,
    ),
  );

  static final Map<String, Future<dynamic>> _memory = {};

  static Future<dynamic> getVideoFile(String videoUrl) {
    return _memory.putIfAbsent(
      videoUrl,
      () => _videoCacheManager.getSingleFile(videoUrl),
    );
  }
}

/// كاش صور الـ thumbnails بتاعة الفيديوهات على الـ disk — بنفس منطق
/// ReelCacheService: TTL = 25 ساعة، وكمان memoization في الذاكرة عشان
/// منولّدش نفس الصورة أكتر من مرة في نفس الجلسة.
class ThumbnailCacheService {
  ThumbnailCacheService._();

  static final CacheManager _thumbnailCacheManager = CacheManager(
    Config(
      'reelThumbnailCache',
      stalePeriod: const Duration(hours: 25),
      maxNrOfCacheObjects: 300,
    ),
  );

  static final Map<String, Future<Uint8List?>> _memory = {};

  static Future<Uint8List?> getThumbnail(String videoUrl) {
    return _memory.putIfAbsent(videoUrl, () => _loadOrGenerate(videoUrl));
  }

  static Future<Uint8List?> _loadOrGenerate(String videoUrl) async {
    // 1) هل الصورة محفوظة على الـ disk من زيارة سابقة (حتى لو التطبيق
    //    اتقفل وفتح تاني)؟
    try {
      final fileInfo = await _thumbnailCacheManager.getFileFromCache(videoUrl);
      if (fileInfo != null && fileInfo.validTill.isAfter(DateTime.now())) {
        return await fileInfo.file.readAsBytes();
      }
    } catch (_) {}

    // 2) لو مش موجودة، ولّدها من الفيديو زي ما كان بيحصل قبل كده
    Uint8List? bytes;
    try {
      bytes = await VideoThumbnail.thumbnailData(
        video: videoUrl,
        imageFormat: ImageFormat.JPEG,
        maxWidth: 300,
        maxHeight: 400,
        quality: 75,
      );
    } catch (_) {
      return null;
    }

    // 3) احفظها على الـ disk للمرة الجاية / بعد إعادة فتح التطبيق
    if (bytes != null) {
      try {
        await _thumbnailCacheManager.putFile(
          videoUrl,
          bytes,
          fileExtension: 'jpg',
          maxAge: const Duration(hours: 25),
        );
      } catch (_) {}
    }

    return bytes;
  }
}
