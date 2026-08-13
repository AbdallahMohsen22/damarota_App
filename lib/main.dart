import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:ui';
import 'package:damarota_new/core/routing/app_router.dart';
import 'package:damarota_new/damarota_app.dart';
import 'package:damarota_new/firebase_options.dart';
import 'package:damarota_new/injection.dart';
import 'package:device_preview/device_preview.dart';
import 'package:dio/dio.dart';
import 'package:facebook_app_events/facebook_app_events.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'core/cache_helper.dart';
import 'core/helpers/block_observer.dart';
import 'core/helpers/global.dart';
import 'core/routing/routes.dart';
import 'core/services/DynamicLinkService.dart';
import 'core/shared_constants.dart';
import 'core/widgets/SplashVideoScreen.dart';
import 'features/confirmationwating/screens/Confirmation_WaitingScreen.dart';
import 'features/home/screens/home_screen.dart';
import 'features/home/screens/main_screens_of_nav_bar/model/Notification_model.dart';
import 'features/home/screens/main_screens_of_nav_bar/model/Notification_repository.dart';

FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

// Store Firebase listener subscriptions for proper lifecycle management
StreamSubscription<RemoteMessage>? _onMessageSubscription;
StreamSubscription<RemoteMessage>? _onMessageOpenedAppSubscription;
final FacebookAppEvents facebookAppEvents = FacebookAppEvents();

// ✅ Notification channel constants (must match AndroidManifest.xml meta-data)
const String _kChannelId = 'high_importance_channel';
const String _kChannelName = 'High Importance Notifications';
const String _kChannelDesc =
    'This channel is used for important notifications.';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Initialize CacheHelper if not already initialized
  if (CacheHelper.sharedPreferences == null) {
    await CacheHelper.init();
  }

  // ✅ Ensure local notifications plugin + channel exist in this isolate too
  await _initLocalNotifications();

  final notificationRepo = NotificationRepository(CacheHelper.prefs);

  final currentUserId = CacheHelper.getData(key: "uId");
  final senderId = message.data['senderId'];
  final rawContentId = message.data['contentId'] ?? message.data['contentid'];
  final contentId = rawContentId is int
      ? rawContentId
      : int.tryParse(rawContentId?.toString() ?? '');

  // ✅ Determine title/body from either notification payload OR data payload
  final String title =
      message.notification?.title ??
      message.data['title'] ??
      'New notification';
  final String body = message.notification?.body ?? message.data['body'] ?? '';

  if (senderId != currentUserId) {
    final notification = NotificationModel(
      id: message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      body: body,
      timestamp: DateTime.now(),
      isRead: false,
      senderId: senderId,
      contentId: contentId,
    );

    await notificationRepo.addNotification(notification);
  }

  // ✅ Always attempt to show a notification, whether it's a `notification`
  // payload or a data-only payload. On Android, if `message.notification`
  // is present the system already renders it automatically in background/
  // terminated state — but we still show ours if it's data-only.
  if (message.notification != null) {
    await _showNotification(message.notification!, payloadData: message.data);
  } else if (title.isNotEmpty || body.isNotEmpty) {
    await _showRawNotification(
      title: title,
      body: body,
      payloadData: message.data,
    );
  }
}

Future<void> _initLocalNotifications() async {
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@drawable/ic_notification');
  const DarwinInitializationSettings initializationSettingsIOS =
      DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: initializationSettingsIOS,
  );

  await flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
    onDidReceiveNotificationResponse: (NotificationResponse response) async {
      log('Notification clicked! Payload: ${response.payload}');

      if (response.payload != null) {
        try {
          final payload = jsonDecode(response.payload!);

          // Mark as read if it's a story notification
          if (payload['type'] == 'story') {
            final notificationRepo = NotificationRepository(CacheHelper.prefs);
            if (payload['id'] != null) {
              await notificationRepo.markAsRead(payload['id']);
            }
          }
        } catch (e) {
          log('Error decoding notification payload: $e');
        }
      }

      // Navigate to notifications screen
      final context = navigatorKey.currentContext;
      if (context != null) {
        Navigator.of(context).pushNamed(Routes.notificationScreen);
      }
    },
  );

  // ✅ Explicitly create the Android notification channel
  if (Platform.isAndroid) {
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      _kChannelId,
      _kChannelName,
      description: _kChannelDesc,
      importance: Importance.max,
      playSound: true,
    );

    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);

    print('✅ Android notification channel created: $_kChannelId');
  }
}

Future<void> _requestNotificationPermissions() async {
  try {
    // ✅ Ask Firebase for notification permission (required on iOS, harmless on Android)
    final settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    print('🔔 Notification permission status: ${settings.authorizationStatus}');

    // ✅ Android 13+ (API 33+) requires a separate runtime permission request
    if (Platform.isAndroid) {
      final androidImpl = flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final granted = await androidImpl?.requestNotificationsPermission();
      print('🔔 Android POST_NOTIFICATIONS granted: $granted');
    }

    // Foreground presentation options for iOS (so banners show while app is open)
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );

    print('✅ Foreground notification presentation options set');
  } catch (e) {
    print('❌ Error requesting notification permissions: $e');
  }
}

/// ✅ Diagnostic function to verify Firebase setup
Future<void> _verifyFirebaseSetup() async {
  try {
    print('\n📋 === FIREBASE SETUP VERIFICATION ===');

    // 1. Check Firebase initialization
    print('✅ Firebase initialized: ${Firebase.apps.isNotEmpty}');

    // 2. Check notification channel
    if (Platform.isAndroid) {
      print('✅ Notification channel ID: $_kChannelId');
      print('✅ Notification channel name: $_kChannelName');
    }

    // 3. Verify token
    final token = await FirebaseMessaging.instance.getToken();
    if (token != null && token.isNotEmpty) {
      print('✅ FCM Token received (${token.length} chars)');
      print('   Token: $token');
    } else {
      print('❌ FCM Token is null or empty!');
    }

    // 4. Check permission status
    final authStatus = await FirebaseMessaging.instance
        .getNotificationSettings();
    print('✅ Authorization status: ${authStatus.authorizationStatus}');

    // 5. Verify local notification plugin initialized
    print('✅ Local notifications plugin initialized');

    print('📋 === VERIFICATION COMPLETE ===\n');
  } catch (e) {
    print('❌ Error during verification: $e');
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock orientation to Portrait only
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  await CacheHelper.init();

  // ✅ STEP 1: Initialize Firebase with error handling
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print("✅ Firebase initialized successfully");
  } catch (e) {
    print("❌ Firebase initialization error: $e");
    rethrow;
  }
  if (Platform.isIOS) {
    await FirebaseMessaging.instance.getAPNSToken();
  }

  // ✅ STEP 2: Setup Dynamic Links Handler
  print('🔧 Setting up Dynamic Links handler...');
  DynamicLinkService.setupDynamicLinkListener((
    String host,
    String id,
    String? extra,
  ) {
    print('📱 Dynamic Link received: host=$host, id=$id');

    final context = navigatorKey.currentContext;
    if (context != null) {
      switch (host) {
        case 'profile':
          print('👤 Navigating to profile: $id');
          Navigator.of(context).pushNamed(Routes.profileScreen, arguments: id);
          break;

        case 'post':
          print('📝 Navigating to post: $id');
          final postId = int.tryParse(id);
          if (postId != null) {
            Navigator.of(
              context,
            ).pushNamed(Routes.previewPostScreenCopy, arguments: postId);
          } else {
            print('⚠️ Invalid post id in deep link: $id');
          }
          break;
        case 'reel':
          print('🎬 Navigating to reel: $id');
          Navigator.of(context).pushNamed(Routes.getAllReels);
          break;

        case 'story':
          print('📖 Navigating to story: $id');
          Navigator.of(context).pushNamed(Routes.getAllStories);
          break;

        default:
          print('⚠️ Unknown deep link host: $host');
      }
    }
  });

  print('✅ Dynamic Links handler setup complete');

  // ✅ STEP 3: Setup Firebase services (Performance, Crashlytics)
  try {
    // Enable Performance Monitoring
    await FirebasePerformance.instance.setPerformanceCollectionEnabled(true);
    print("✅ Firebase Performance Monitoring enabled");

    // Enable Crashlytics
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);

    // Catch all Flutter framework errors
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

    // Catch all async/platform errors outside Flutter framework
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };

    print("✅ Firebase Crashlytics enabled");
  } catch (e) {
    print("❌ Error setting up Firebase services: $e");
  }

  // ✅ STEP 4: Initialize Meta/Facebook
  try {
    await facebookAppEvents.activateApp();
    print("✅ Meta App Events activated successfully");
  } catch (e) {
    print("❌ Meta App Events activation error: $e");
  }

  // ✅ STEP 5: Initialize dependency injection
  initGetIt();
  await CacheHelper.init();
  await GlobalCacheHelper.init();

  // ✅ STEP 6: Initialize local notifications BEFORE requesting permissions
  print('🔧 Initializing local notifications...');
  await _initLocalNotifications();
  print('✅ Local notifications initialized');

  // ✅ STEP 7: Request notification permissions
  print('🔧 Requesting notification permissions...');
  await _requestNotificationPermissions();
  print('✅ Notification permissions requested');

  // ✅ STEP 8: Get Firebase token (just for verification/logging)
  String? deviceToken;
  try {
    if (Firebase.apps.isNotEmpty) {
      deviceToken = await FirebaseMessaging.instance.getToken();
      print('✅ Firebase token available: $deviceToken');
    }
  } catch (e) {
    print("⚠️ Could not get Firebase token: $e");
  }

  // ✅ STEP 9: Listen for token refresh events
  print('🔧 Setting up token refresh listener...');
  FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
    print("🔄 FCM token refreshed!");
    print("   New token: $newToken");
    // ✅ Save refreshed token locally (for re-login if needed)
    await CacheHelper.saveData(key: "device_token", value: newToken);
    print("✅ Token updated locally");
  });

  // ✅ STEP 10: Setup BLoC observer
  Bloc.observer = AppBlocObserver();

  // ✅ STEP 11: Setup foreground message listener
  print('🔧 Setting up foreground message listener...');
  _onMessageSubscription = FirebaseMessaging.onMessage.listen((
    RemoteMessage message,
  ) async {
    print('📥 ========== FOREGROUND MESSAGE RECEIVED ==========');
    print('   Message ID: ${message.messageId}');
    print('   Notification Title: ${message.notification?.title}');
    print('   Notification Body: ${message.notification?.body}');
    print('   Data: ${message.data}');
    print('   Full message: ${jsonEncode(message.toMap())}');
    print('=============================================');

    final currentUserId = CacheHelper.getData(key: "uId");
    final senderId = message.data['senderId'];
    final rawContentId = message.data['contentId'] ?? message.data['contentid'];
    final contentId = rawContentId is int
        ? rawContentId
        : int.tryParse(rawContentId?.toString() ?? '');

    final String title =
        message.notification?.title ??
        message.data['title'] ??
        'New notification';
    final String body =
        message.notification?.body ?? message.data['body'] ?? '';

    if (senderId != currentUserId) {
      try {
        final notificationRepo = NotificationRepository(CacheHelper.prefs);
        final notification = NotificationModel(
          id:
              message.messageId ??
              DateTime.now().millisecondsSinceEpoch.toString(),
          title: title,
          body: body,
          timestamp: DateTime.now(),
          isRead: false,
          senderId: senderId,
          contentId: contentId,
        );

        await notificationRepo.addNotification(notification);
        print('✅ Notification saved to repository');
      } catch (e) {
        print('❌ Error saving notification: $e');
      }
    }

    // ✅ In foreground, Android/iOS do NOT show system notifications automatically,
    // so we always render one ourselves
    try {
      if (message.notification != null) {
        await _showNotification(
          message.notification!,
          payloadData: message.data,
        );
      } else if (title.isNotEmpty || body.isNotEmpty) {
        await _showRawNotification(
          title: title,
          body: body,
          payloadData: message.data,
        );
      }
      print('✅ Foreground notification displayed');
    } catch (e) {
      print('❌ Error showing foreground notification: $e');
    }
  });

  // ✅ STEP 12: Setup message opened listener
  print('🔧 Setting up message opened listener...');
  _onMessageOpenedAppSubscription = FirebaseMessaging.onMessageOpenedApp.listen(
    (RemoteMessage message) {
      print('📥 App opened from notification tap');
      print('   Message data: ${message.data}');

      // Navigate on notification tap
      try {
        final context = navigatorKey.currentContext;
        if (context != null) {
          Navigator.of(context).pushNamed(Routes.notificationScreen);
          print('✅ Navigated to notification screen');
        }
      } catch (e) {
        print('❌ Error navigating to notification screen: $e');
      }
    },
  );

  // ✅ STEP 13: Setup background message handler
  print('🔧 Setting up background message handler...');
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // ✅ STEP 14: Handle terminated state (cold start)
  print('🔧 Checking for initial message (cold start)...');
  FirebaseMessaging.instance.getInitialMessage().then((message) {
    if (message != null) {
      print('📱 Cold start - message received: ${message.messageId}');
      try {
        final context = navigatorKey.currentContext;
        if (context != null) {
          Navigator.of(context).pushNamed(Routes.notificationScreen);
          print('✅ Navigated from cold start message');
        }
      } catch (e) {
        print('❌ Error handling cold start message: $e');
      }
    } else {
      print('✅ No initial message (normal launch)');
    }
  });

  // ✅ STEP 15: Run Firebase setup verification (DEBUGGING)
  await _verifyFirebaseSetup();

  // ✅ STEP 16: Determine initial screen
  bool? emailConfirmedd = CacheHelper.getData(key: "emailConfirmed");
  bool isSignedInn = CacheHelper.getData(key: "isSignIn") ?? false;
  bool? isVerified = CacheHelper.getData(key: "isVerified");

  // ✅ Restore guest session if the user isn't a registered user
  if (!isSignedInn) {
    final savedGuestToken = CacheHelper.getData(key: 'guestToken') as String?;
    final savedGuestUserId = CacheHelper.getData(key: 'guestUserId') as String?;

    if (savedGuestToken != null &&
        savedGuestToken.isNotEmpty &&
        savedGuestUserId != null &&
        savedGuestUserId.isNotEmpty) {
      guestUserId = savedGuestUserId;
      justRestoredGuestSession = true;
      print('✅ Guest session restored: $guestUserId');
    }
  }

  Widget initialScreen;

  if (isVerified == false) {
    initialScreen = const ConfirmationWaitingScreen();
  } else if (isSignedInn) {
    initialScreen = const HomeScreen();
  } else if (emailConfirmedd != null && !emailConfirmedd) {
    initialScreen = const ConfirmationWaitingScreen();
  } else {
    initialScreen = const HomeScreen();
  }

  print('✅ Initial screen determined: ${initialScreen.runtimeType}');
  print('🚀 Starting app...\n');

  // // ✅ STEP 17: Run the app
  // runApp(
  //   DevicePreview(
  //     enabled: !kReleaseMode,
  //     builder: (context) => DamarotaApp(
  //       appRouter: AppRouter(),
  //       initialScreen: SplashVideoScreen(nextScreen: initialScreen),
  //     ),
  //   ),
  // );
  // ✅ STEP 17: Run the app
  runApp(
    DamarotaApp(
      appRouter: AppRouter(),
      initialScreen: SplashVideoScreen(nextScreen: initialScreen),
    ),
  );
}

Future<void> _showNotification(
  RemoteNotification notification, {
  Map<String, dynamic>? payloadData,
}) async {
  try {
    final AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
          _kChannelId,
          _kChannelName,
          channelDescription: _kChannelDesc,
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          icon: 'ic_notification',
        );
    const DarwinNotificationDetails iosPlatformChannelSpecifics =
        DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        );
    final NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iosPlatformChannelSpecifics,
    );

    await flutterLocalNotificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      notification.title,
      notification.body,
      platformChannelSpecifics,
      payload: payloadData != null ? jsonEncode(payloadData) : null,
    );
  } catch (e) {
    print('❌ Error showing notification: $e');
  }
}

/// ✅ For data-only FCM messages (no `notification` block), we build the
/// notification manually from title/body strings.
Future<void> _showRawNotification({
  required String title,
  required String body,
  Map<String, dynamic>? payloadData,
}) async {
  try {
    final AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
          _kChannelId,
          _kChannelName,
          channelDescription: _kChannelDesc,
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          icon: 'ic_notification',
        );
    const DarwinNotificationDetails iosPlatformChannelSpecifics =
        DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        );
    final NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iosPlatformChannelSpecifics,
    );

    await flutterLocalNotificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      platformChannelSpecifics,
      payload: payloadData != null ? jsonEncode(payloadData) : null,
    );
  } catch (e) {
    print('❌ Error showing raw notification: $e');
  }
}
