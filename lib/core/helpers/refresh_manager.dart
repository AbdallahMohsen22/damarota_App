import 'package:shared_preferences/shared_preferences.dart';

class RefreshManager {
  static Future<void> setLastRefresh(int postId, {String prefix = ''}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
        '${prefix}last_refresh_$postId', DateTime.now().millisecondsSinceEpoch);
  }

  static Future<DateTime?> getLastRefresh(int postId,
      {String prefix = ''}) async {
    final prefs = await SharedPreferences.getInstance();
    final timestamp = prefs.getInt('${prefix}last_refresh_$postId');
    return timestamp != null
        ? DateTime.fromMillisecondsSinceEpoch(timestamp)
        : null;
  }

  static Future<bool> canRefresh(int postId, {String prefix = ''}) async {
    final lastRefresh = await getLastRefresh(postId, prefix: prefix);
    if (lastRefresh == null) return true;

    final now = DateTime.now();
    final difference = now.difference(lastRefresh);
    return difference.inHours >= 24;
  }
}
