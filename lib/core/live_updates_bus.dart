import 'package:flutter/foundation.dart';

/// Global live-update signals. ValueNotifiers fire their listeners even
/// when the listening widget is offstage (e.g. inside an IndexedStack tab
/// that isn't currently visible) — unlike relying on build()/didUpdateWidget,
/// which only run when the widget is actually rebuilt.
class LiveUpdatesBus {
  LiveUpdatesBus._();

  static final ValueNotifier<int> storiesVersion = ValueNotifier<int>(0);
  static final ValueNotifier<int> reelsVersion = ValueNotifier<int>(0);
  static final ValueNotifier<int> todayMotorVersion = ValueNotifier<int>(0);

  static void notifyStoriesAdded() => storiesVersion.value++;
  static void notifyReelsAdded() => reelsVersion.value++;
  static void notifyTodayMotorAdded() => todayMotorVersion.value++;
}
