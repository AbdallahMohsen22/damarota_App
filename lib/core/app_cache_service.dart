// lib/core/app_cache_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AppCacheService {
  static const String _prefix = 'app_cache_';
  static const String _timeSuffix = '_ts';

  static String reelsKey(String userId) => 'reels_$userId';
  static String storiesKey(String userId) => 'stories_$userId';
  static const String categoriesKey = 'main_categories';

  // ── AllReels/AllStories per-request keys (with 24h TTL) ──
  static String allReelsKey(String key) => 'all_reels_$key';
  static String allStoriesKey(String key) => 'all_stories_$key';

  // ── Posts: last-10 cache per userId ──
  static String postsKey(String userId) => 'posts_$userId';
  static String soldPostsKey(String userId) => 'sold_posts_$userId';

  // ── Visitor profile cache ──
  static String visitorProfileKey(String profileId) =>
      'visitor_profile_$profileId';

  // ── Report / statistics / about cache ──
  static String reportsKey(String userId) => 'reports_$userId';
  static String userStatisticsKey(String userId) => 'user_statistics_$userId';
  static String aboutKey(String userId) => 'about_$userId';

  static String todayMotorsKey(String userId) => 'today_motors_$userId';

  static Future<void> saveJson(String key, dynamic data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(data);
      await prefs.setString('$_prefix$key', encoded);
      await prefs.setInt(
        '$_prefix$key$_timeSuffix',
        DateTime.now().millisecondsSinceEpoch,
      );
    } catch (e) {
      print('⚠️ [Cache] Failed to save "$key": $e');
    }
  }

  static Future<dynamic> getJson(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('$_prefix$key');
      if (raw == null || raw.isEmpty) return null;
      return jsonDecode(raw);
    } catch (e) {
      print('⚠️ [Cache] Failed to read "$key": $e');
      return null;
    }
  }

  /// Returns cached data only if it's within maxAge. Used for 24h TTL caches.
  static Future<dynamic> getJsonIfFresh(
    String key, {
    Duration maxAge = const Duration(hours: 24),
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final ts = prefs.getInt('$_prefix$key$_timeSuffix');
      if (ts == null) return null;
      final ageMs = DateTime.now().millisecondsSinceEpoch - ts;
      if (ageMs > maxAge.inMilliseconds) {
        // expired — clear it
        await clear(key);
        return null;
      }
      final raw = prefs.getString('$_prefix$key');
      if (raw == null || raw.isEmpty) return null;
      return jsonDecode(raw);
    } catch (e) {
      print('⚠️ [Cache] Failed to read fresh "$key": $e');
      return null;
    }
  }

  static Future<bool> isStale(
    String key, {
    Duration maxAge = const Duration(minutes: 15),
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final ts = prefs.getInt('$_prefix$key$_timeSuffix');
      if (ts == null) return true;
      final ageMs = DateTime.now().millisecondsSinceEpoch - ts;
      return ageMs > maxAge.inMilliseconds;
    } catch (_) {
      return true;
    }
  }

  static Future<void> clear(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('$_prefix$key');
      await prefs.remove('$_prefix$key$_timeSuffix');
    } catch (_) {}
  }
}
