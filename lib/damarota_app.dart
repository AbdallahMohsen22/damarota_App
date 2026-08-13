import 'dart:io';

import 'package:damarota_new/core/routing/app_router.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/features/auth/cubit/register_cubit.dart';
import 'package:damarota_new/features/auth/register/cubit/register_cubit.dart';
import 'package:damarota_new/features/auth/register/domain/register_repo.dart';
import 'package:damarota_new/features/filtering_sorting/cubit/sorrting_cubit.dart';
import 'package:damarota_new/features/follow/follow_cuibt.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/trade_screens/trade_zone_screens/motor_zone/cubit/motor_zone_cubit.dart';
import 'package:damarota_new/features/reels/cuibt/reels_cuibt.dart';
import 'package:damarota_new/generated/l10n.dart';
import 'package:damarota_new/injection.dart';
import 'package:device_preview/device_preview.dart';
import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'core/locale/cubit/locale_cubit.dart';
import 'core/networking/api_constants.dart';
import 'core/report_on_posts/cuibt/report_on_post_cuibt.dart';
import 'core/shared_constants.dart';
import 'core/theming/cubit/theme_cubit.dart';
import 'features/Get_all_reels/cuibt/all_reels_cuibt.dart';
import 'features/Get_all_stories/cuibt/all_stories_cuibt.dart';
import 'features/auth/account/cubit/account_manage_cubit.dart';
import 'features/auth/forgetpassword/cubit/resetpassword_cubit.dart';
import 'features/auth/register/cubit/register_subsc_cuibt.dart';
import 'features/edit_post/cuibt/edit_post_cuibt.dart';
import 'features/get_all_subscribers/cuibt/all_subscriber_cuibt.dart';
import 'features/home/cubit/app_cubit/app_cubit.dart';
import 'features/home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
import 'features/home/screens/damarota_page_screens/profile_follower_screen/update_profile_cubit/update_profile_cubit.dart';
import 'features/home/screens/damarota_page_screens/profile_subscriber_screen/add_screen/cubit/add_post_cubit.dart';
import 'features/home/screens/damarota_page_screens/profile_subscriber_screen/add_screen/cubit/categorycar_cubit.dart';
import 'features/home/screens/damarota_page_screens/profile_subscriber_screen/sub_contract/cubit/agreements_cubit.dart';
import 'features/home/screens/main_screens_of_nav_bar/cubit/SellCubit.dart';
import 'features/like_on_post/cuibt/like_post_cuibt.dart';
import 'features/like_on_reels_story/cuibt/like_reel_story_cuibt.dart';
import 'features/main_category/cuibt/main_category_state.dart';
import 'features/mention/cuibt/mention_cuibt.dart';
import 'features/my_beep/cuibt/mention_cuibt.dart';
import 'features/my_today_motors/cuibt/today_motor_cuibt.dart';
import 'features/main_category/cuibt/main_category_cuibt.dart';
import 'features/posts/cuibt/post_cuibt.dart';
import 'features/search_by_username/cuibt.dart';
import 'features/sold_posts/sold_cuibt.dart';
import 'features/statistics/cuibt/statistics_cuibt.dart';
import 'features/stories/cuibt/stories_cuibt.dart';
import 'package:damarota_new/core/theming/app_theme.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<ScaffoldMessengerState> rootScaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();
bool _didSubscribeToAllTopic = false;
String? _subscribedMessagingUserId;

class DamarotaApp extends StatefulWidget {
  final AppRouter appRouter;
  final Widget initialScreen;
  DamarotaApp({
    super.key,
    required this.appRouter,
    required this.initialScreen,
  });

  @override
  State<DamarotaApp> createState() => _DamarotaAppState();
}

class _DamarotaAppState extends State<DamarotaApp> {
  final Dio dio = Dio();

  @override
  void initState() {
    super.initState();
    _subscribeToFirebaseTopics();
  }

  Future<void> _subscribeToFirebaseTopics() async {
    try {
      if (Firebase.apps.isEmpty) return;

      if (Platform.isIOS) {
        String? apnsToken = await FirebaseMessaging.instance.getAPNSToken();
        int attempts = 0;
        while (apnsToken == null && attempts < 10) {
          await Future.delayed(const Duration(seconds: 1));
          apnsToken = await FirebaseMessaging.instance.getAPNSToken();
          attempts++;
        }
      }

      if (!_didSubscribeToAllTopic) {
        await FirebaseMessaging.instance.subscribeToTopic('all');
        _didSubscribeToAllTopic = true;
      }

      if (uId != null && uId != _subscribedMessagingUserId) {
        await FirebaseMessaging.instance.subscribeToTopic('user_$uId');
        _subscribedMessagingUserId = uId;
      }
    } catch (e) {
      print("⚠️ Could not subscribe to Firebase topics: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => AppCubit()),
        BlocProvider(create: (context) => MentionCubit()),
        BlocProvider(create: (context) => StatisticsCubit()),
        BlocProvider(create: (context) => PostCubit(Dio())),
        BlocProvider(create: (context) => EditPostCubit()),
        BlocProvider(create: (context) => AddPostCubit()),
        BlocProvider(create: (context) => SortingCubits()),
        BlocProvider(create: (context) => MotorZoneCubit(dio)),
        BlocProvider(create: (_) => ResetPasswordCubit()),
        BlocProvider(create: (_) => CategoryCarAddCubit()),
        BlocProvider(create: (_) => ThemeCubit()),
        BlocProvider(create: (_) => LocaleCubit()),
        BlocProvider(create: (_) => AccountCubit()),
        BlocProvider(create: (_) => GetProfileCubit()),
        BlocProvider(create: (_) => CategoryCubit()..fetchCategories()),
        BlocProvider(create: (context) => FollowCubit(dio: dio)),
        BlocProvider(create: (_) => LikeCubit()),
        BlocProvider(create: (_) => RegisterCubit(getIt.get<RegisterRepo>())),
        BlocProvider(create: (_) => SubscriberFollowerCubit()),
        BlocProvider(create: (_) => AddPostOnSoldCubit()),
        BlocProvider(create: (_) => AllReelsCubit(Dio())),
        BlocProvider(create: (_) => ReelsCubit(Dio())),
        BlocProvider(create: (_) => StoriesCubit(Dio())),
        BlocProvider(create: (_) => LikeReelStoryCubit()),
        BlocProvider(create: (_) => AddTodayMotorCubit()),
        BlocProvider(create: (_) => TodayMotorCubit()),
        BlocProvider(create: (_) => AddReportOnPostCubit()),
        BlocProvider(create: (_) => SearchCubit()),
        BlocProvider(create: (_) => AgreementsCubit(dio: Dio())),
        // BlocProvider(
        //   create: (_) => AgreementsCubit(dio: Dio()),
        // ),
        BlocProvider<AllStoriesCubit>(create: (_) => AllStoriesCubit(Dio())),
      ],
      child: ScreenUtilInit(
        designSize: const Size(360, 690),
        minTextAdapt: false,
        splitScreenMode: true,
        builder: (context, widget) {
          final mediaQuery = MediaQuery.of(context);
          return MediaQuery(
            data: mediaQuery.copyWith(
              boldText: false,
              textScaler: TextScaler.linear(1.0),
            ),
            child: widget!,
          );
        },
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themMode) {
            return BlocBuilder<LocaleCubit, Locale>(
              builder: (context, locale) {
                return MaterialApp(
                  navigatorKey: navigatorKey,
                  scaffoldMessengerKey: rootScaffoldMessengerKey,
                  builder: (context, child) {
                    final previewChild = DevicePreview.appBuilder(
                      context,
                      child,
                    );
                    final mediaQuery = MediaQuery.of(context);
                    return MediaQuery(
                      data: mediaQuery.copyWith(
                        boldText: false,
                        textScaler: TextScaler.linear(1.0),
                      ),
                      child: _AppLifecycleGuard(
                        child: previewChild ?? const SizedBox.shrink(),
                      ),
                    );
                  },
                  title: "Damarota App",
                  theme: AppTheme.lightTheme,
                  darkTheme: AppTheme.darkTheme,
                  themeMode: themMode,
                  debugShowCheckedModeBanner: false,
                  locale: locale,
                  localizationsDelegates: const [
                    S.delegate,
                    GlobalMaterialLocalizations.delegate,
                    GlobalWidgetsLocalizations.delegate,
                    GlobalCupertinoLocalizations.delegate,
                  ],
                  supportedLocales: const [Locale('ar', ''), Locale('en', '')],
                  home: widget.initialScreen,
                  onGenerateRoute: widget.appRouter.generateRoute,
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _AppLifecycleGuard extends StatefulWidget {
  final Widget child;

  const _AppLifecycleGuard({required this.child});

  @override
  State<_AppLifecycleGuard> createState() => _AppLifecycleGuardState();
}

class _AppLifecycleGuardState extends State<_AppLifecycleGuard>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // ✅ Removed aggressive cache clearing — that's it, nothing else here
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
