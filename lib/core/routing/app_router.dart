import 'package:damarota_new/core/routing/routes.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/features/Get_all_reels/get_all_reels_screen.dart';
import 'package:damarota_new/features/auth/login/login_screen.dart';
import 'package:damarota_new/features/auth/register/cubit/register_cubit.dart';
import 'package:damarota_new/features/auth/register/cubit/otp_cubit.dart';
import 'package:damarota_new/features/auth/register/screens/follower_register_screen.dart';
import 'package:damarota_new/features/auth/register/screens/phone_auth.dart';
import 'package:damarota_new/features/auth/register/screens/subscriber_register_screen.dart';
import 'package:damarota_new/features/edit_post/edit_post_screen.dart';
import 'package:damarota_new/features/home/cubit/app_cubit/app_states.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/Jobs_screen/jobs.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/Jobs_screen/jobs_list_screen.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/deals_screen/deals.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/export_screens/export.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/import_screens/import.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/industerial_screens/industerial.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/investment_screen/investment.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/marketing_screen/marketing.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/professional_screens/professinal.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_follower_screen/profile_follower_screen.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_follower_screen/update_profile_cubit/update_profile_cubit.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/add_screen/category_car_screen.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/add_screen/cubit/categorycar_cubit.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/rental_screens/rental.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/services_screens/services.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/trade_screens/trade.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/trade_screens/trade_zone_screens/motor_zone.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/trade_screens/trade_zone_screens/motor_zone/cubit/motor_zone_cubit.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/trade_screens/trade_zone_screens/motor_zone/cubit/motor_zone_state.dart';
import 'package:damarota_new/features/home/screens/home_screen.dart';
import 'package:damarota_new/features/home/screens/main_screens_of_nav_bar/community_screen.dart';
import 'package:damarota_new/features/home/screens/main_screens_of_nav_bar/damarota_screen.dart';
import 'package:damarota_new/features/home/screens/main_screens_of_nav_bar/tab_bar_for_notifications_and_statistics.dart';
import 'package:damarota_new/features/home/screens/main_screens_of_nav_bar/rent_screen.dart';
import 'package:damarota_new/features/home/screens/main_screens_of_nav_bar/sell_screen.dart';
import 'package:damarota_new/features/my_today_motors/add_today_motors.dart';
import 'package:damarota_new/features/onboarding/onboarding_screen.dart';
import 'package:damarota_new/features/post_plate_jobs_form/add/add_post_screen.dart';
import 'package:damarota_new/features/post_plate_jobs_form/jobs/add_jobs_screen.dart';
import 'package:damarota_new/features/post_plate_jobs_form/plate/add_plate_post_screen.dart';
import 'package:damarota_new/features/post_plate_jobs_form/plate/cubit/plate_post_form_cubit.dart';
import 'package:damarota_new/features/post_plate_jobs_form/plate/edit_plate_post_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/Get_all_stories/get_all_stories_screen.dart';
import '../../features/auth/forgetpassword/screens/ResetPassword.dart';
import '../../features/auth/login/cubit/login_cubit.dart';
import '../../features/category_car_search/category_car_search.dart';
import '../../features/chat/models/chat_models.dart';
import '../../features/chat/screens/chat_conversation_screen.dart';
import '../../features/chat/screens/chat_users_screen.dart';
import '../../features/confirmationwating/screens/Confirmation_WaitingScreen.dart';
import '../../features/home/cubit/app_cubit/app_cubit.dart';
import '../../features/home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
import '../../features/home/screens/damarota_page_screens/profile_follower_screen/update_profile_screen.dart';
import '../../features/home/screens/damarota_page_screens/profile_subscriber_screen/add_screen/preview_post_screen copy.dart';
import '../../features/home/screens/damarota_page_screens/profile_subscriber_screen/profile.dart';
import '../../features/home/screens/damarota_page_screens/profile_subscriber_screen/update_Profile_SubscriberScreen.dart';
import '../../features/home/screens/damarota_page_screens/profile_subscriber_screen/user_reels/user_reel_viewscreen.dart';
import '../../features/home/screens/damarota_page_screens/profile_subscriber_screen/user_story/UserStoryViewScreen.dart';
import '../../features/home/screens/damarota_page_screens/trade_screens/trade_zone_screens/motor_zone/widget/today_motors_screen.dart';
import '../../features/main_category/cuibt/main_category_cuibt.dart';
import '../../features/my_today_motors/cuibt/today_motor_cuibt.dart';
import '../../features/reels/FullScreenMediaScreenReels.dart';
import '../../features/reels/model/reels_model.dart';
import '../../features/reels/reels_screen.dart';
import '../../features/stories/add_story.dart';
import '../../features/visitor_profile/VisitedFolloweScreen.dart';
import '../../features/visitor_profile/VisitedProfileScreen.dart';
import '../../injection.dart';
import '../GeneralService/ErrorScreen.dart';
import '../GeneralService/NoDataFoundScreen.dart';

class AppRouter {
  Route generateRoute(RouteSettings settings) {
    //this arguments to be bassed in any screen like this >> (arguments as ClassName)
    //final args = settings.arguments;
    final Dio dio = Dio();

    switch (settings.name) {
      case Routes.ConfirmationWaitingScreen:
        return MaterialPageRoute(builder: (_) => ConfirmationWaitingScreen());

      case Routes.onBoardingScreen:
        return MaterialPageRoute(builder: (_) => const OnboardingScreen());

      case Routes.loginScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => getIt<LoginCubit>(),
            child: const LoginScreen(),
          ),
        );
      case Routes.phoneAuth:
        return MaterialPageRoute(
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => getIt<OtpCubit>()),
              BlocProvider(create: (_) => RegisterCubits()),
            ],
            child: const PhoneAuth(),
          ),
        );
      case Routes.followerRegisterScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => RegisterCubits(),
            child: const FollowerRegisterScreen(),
          ),
        );

      //profile Subscriber
      case Routes.profileScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => AppCubit(),
            child: BlocConsumer<AppCubit, AppStates>(
              listener: (context, state) {},
              builder: (context, state) {
                return const ProfileScreen();
              },
            ),
          ),
        );

      case Routes.visitedProfileScreen:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => AppCubit(),
            child: BlocConsumer<AppCubit, AppStates>(
              listener: (context, state) {},
              builder: (context, state) {
                return VisitedProfileScreen(
                  visitorId: args['visitorId']!,
                  profileUserId: args['profileUserId']!,
                  profileusername: args['profileusername'],
                );
              },
            ),
          ),
        );

      case Routes.visitedFollowerScreen:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => AppCubit(),
            child: BlocConsumer<AppCubit, AppStates>(
              listener: (context, state) {},
              builder: (context, state) {
                return VisitedFollowerScreen(
                  visitorId: args['visitorId']!,
                  profileUserId: args['profileUserId']!,
                  profileusername: args['profileusername'],
                );
              },
            ),
          ),
        );

      case '/':
        return MaterialPageRoute(builder: (_) => const HomeScreen());

      case Routes.resetPasswordRequestDialog:
        final args = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => ResetPasswordRequestDialog(phoneNumber: args),
        );

      //profile follower
      case Routes.profileFollowerScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => AppCubit(),
            child: BlocConsumer<AppCubit, AppStates>(
              listener: (context, state) {},
              builder: (context, state) {
                return const ProfileFollowerScreen();
              },
            ),
          ),
        );
      case Routes.updateProfileFollowerScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => ProfileCubit(),
            child: BlocConsumer<ProfileCubit, ProfileState>(
              listener: (context, state) {},
              builder: (context, state) {
                return const UpdateProfileScreen();
              },
            ),
          ),
        );
      case Routes.updateProfileSubscriberScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => AppCubit(),
            child: BlocConsumer<AppCubit, AppStates>(
              listener: (context, state) {},
              builder: (context, state) {
                return const UpdateProfileSubscriberScreen();
              },
            ),
          ),
        );
      case Routes.homeScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (BuildContext context) => AppCubit(),
            child: BlocConsumer<AppCubit, AppStates>(
              listener: (context, state) {},
              builder: (context, state) {
                return const HomeScreen();
              },
            ),
          ),
        );
      case Routes.notificationScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (BuildContext context) => AppCubit(),
            child: BlocConsumer<AppCubit, AppStates>(
              listener: (context, state) {},
              builder: (context, state) {
                return const TabBarForNotificationsAndStatistics();
              },
            ),
          ),
        );
      case Routes.communityScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (BuildContext context) => AppCubit(),
            child: BlocConsumer<AppCubit, AppStates>(
              listener: (context, state) {},
              builder: (context, state) {
                return const CommunityScreen();
              },
            ),
          ),
        );
      case Routes.sellScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (BuildContext context) => AppCubit(),
            child: BlocConsumer<AppCubit, AppStates>(
              listener: (context, state) {},
              builder: (context, state) {
                return SellScreen();
              },
            ),
          ),
        );
      case Routes.rentMainScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (BuildContext context) => AppCubit(),
            child: BlocConsumer<AppCubit, AppStates>(
              listener: (context, state) {},
              builder: (context, state) {
                return const RentScreen();
              },
            ),
          ),
        );
      case Routes.damarotaScreen:
        return MaterialPageRoute(
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider<AppCubit>(create: (context) => AppCubit()),
              BlocProvider<GetProfileCubit>(
                create: (context) => GetProfileCubit()..getProfile(uId!),
              ),
            ],
            child: BlocConsumer<AppCubit, AppStates>(
              listener: (context, state) {},
              builder: (context, state) {
                return const DamarotaScreen();
              },
            ),
          ),
        );

      case Routes.getAllReels:
        final args = settings.arguments as Map<String, dynamic>;
        final subcatid = args['subcatid'] as int;
        final userid = args['userid'] as String;
        final businessGate = args['businessGate'] as String?;

        return MaterialPageRoute(
          builder: (_) => AllReelsScreen(
            subcatid: subcatid,
            userid: userid,
            businessGate: businessGate,
          ),
        );

      case Routes.getUserStoryView:
        final args = settings.arguments as Map<String, dynamic>;
        final userid = args['userid'] as String;
        final initialStoryIndex = args['initialStoryIndex'] as int;
        final initialStoryId = args['initialStoryId'] as int?;
        final isvisitor = args['isvisitor'] as bool;

        return MaterialPageRoute(
          builder: (_) => UserStoryViewScreen(
            userId: userid,
            initialStoryIndex: initialStoryIndex,
            initialStoryId: initialStoryId,
            isvisitor: isvisitor,
          ),
        );

      case Routes.fullScreenMediaScreenReels:
        final args = settings.arguments as Map<String, dynamic>;
        final reels = args['allReels'] as List<Reel>;
        final initialIndex = args['initialIndex'] as int?;
        final isProfile = args['isprofile'] as bool;
        final subcat = args['subcat'] as int;
        return MaterialPageRoute(
          builder: (_) => FullScreenMediaScreenReels(
            allReels: reels,
            initialIndex: initialIndex,
            isprofile: isProfile,
            subcat: subcat,
          ),
        );

      case Routes.userReelViewscreen:
        final args = settings.arguments as Map<String, dynamic>;
        final reels = args['allReels'] as List<Reel>;
        final initialIndex = args['initialIndex'] as int;
        final isvisitor = args['isvisitor'] as bool;
        return MaterialPageRoute(
          builder: (_) => UserReelViewscreen(
            allReels: reels,
            initialIndex: initialIndex,
            isvisitor: isvisitor,
          ),
        );

      case Routes.getAllStories:
        final args = settings.arguments as Map<String, dynamic>;
        final subcatid = args['subcatid'] as int;
        final userid = args['userid'] as String? ?? '';
        final initialStoryIndex = args['initialStoryIndex'] as int?;
        final initialStoryId = args['initialStoryId'] as int?;
        // final businessGate =
        //     args['businessGate'] as String? ??
        //     ((args['subcatid'] as int) == 16 ? "Rental" : 'Sell');
        final businessGate =
            args['businessGate'] as String? ??
            ((args['subcatid'] as int) == 16 ? '' : 'Sell');

        return MaterialPageRoute(
          builder: (_) => AllStoriesScreen(
            subcatid: subcatid,
            userid: userid,
            initialStoryIndex: initialStoryIndex,
            initialStoryId: initialStoryId,
            businessGate: businessGate,
          ),
        );

      case Routes.getAllTodayMotors:
        final args = settings.arguments as Map<String, dynamic>;
        final subcatid = args['subcatid'] as int;
        final userid = args['userid'] as String;
        final businessGate = args['businessGate'] as String;

        return MaterialPageRoute(
          builder: (_) => TodayMotorsScreen(
            subcatid: subcatid,
            userid: userid,
            businessGate: businessGate,
          ),
        );

      case Routes.tradeScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (BuildContext context) => AppCubit(),
            child: BlocConsumer<AppCubit, AppStates>(
              listener: (context, state) {},
              builder: (context, state) {
                return const TradeCityScreen();
              },
            ),
          ),
        );
      case Routes.rentalScreen:
        return MaterialPageRoute(builder: (_) => const RentalCityScreen());
      case Routes.professionalScreen:
        return MaterialPageRoute(
          builder: (_) => const ProfessionalCityScreen(),
        );
      case Routes.servicesScreen:
        return MaterialPageRoute(builder: (_) => const ServicesCityScreen());
      case Routes.industerialScreen:
        return MaterialPageRoute(builder: (_) => const IndusterialCityScreen());
      case Routes.importScreen:
        return MaterialPageRoute(builder: (_) => const ImportCityScreen());
      case Routes.exportScreen:
        return MaterialPageRoute(builder: (_) => const ExportCityScreen());
      case Routes.dealsScreen:
        return MaterialPageRoute(builder: (_) => const DealsCityScreen());
      case Routes.investmenetScreen:
        return MaterialPageRoute(builder: (_) => const InvestmentCityScreen());
      case Routes.jobsScreen:
        return MaterialPageRoute(builder: (_) => const JobsCityScreen());
      case Routes.jobsListScreen:
        return MaterialPageRoute(builder: (_) => const JobsListScreen());
      case Routes.marketingScreen:
        return MaterialPageRoute(builder: (_) => const MarketingCityScreen());

      case Routes.motorZoneScreen:
        return MaterialPageRoute(
          builder: (routeContext) {
            final Object? rawArgs = ModalRoute.of(
              routeContext,
            )!.settings.arguments;
            if (rawArgs == null || rawArgs is! Map<String, dynamic>) {
              return const Center(
                child: Text("لم يتم تمرير بيانات صحيحة للصفحة"),
              );
            }

            final args = rawArgs;
            final int mainCategoryId =
                int.tryParse(args['mainCategoryId'] ?? '') ?? -1;
            final int subCategoryId =
                int.tryParse(args['subCategoryId'] ?? '') ?? -1;

            if (mainCategoryId == -1 || subCategoryId == -1) {
              return const Center(child: Text("فشل في جلب الفئات"));
            }

            return MultiBlocProvider(
              providers: [
                BlocProvider<MotorZoneCubit>(
                  create: (context) => MotorZoneCubit(dio)
                    ..setCategory(mainCategoryId, subCategoryId)
                    ..loadPostsForCurrentCategory(),
                ),
                BlocProvider<TodayMotorCubit>(
                  create: (context) => TodayMotorCubit()
                    ..getAllTodayMotor(
                      subCatId: subCategoryId,
                      userId: uId ?? "",
                    ),
                ),
              ],
              child: MotorZoneScreen(
                mainCategoryId: mainCategoryId,
                subCategoryId: subCategoryId,
              ),
            );
          },
        );

      case Routes.addPostsScreens:
        return MaterialPageRoute(builder: (_) => const AddPostScreenNew());
      case Routes.addTodayMotors:
        return MaterialPageRoute(builder: (_) => const AddTodayMotors());

      case Routes.categoryCarScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => CategoryCarAddCubit(),
            child: CategoryCarScreen(),
          ),
        );

      case Routes.addPlatePostScreen:
        return MaterialPageRoute(builder: (_) => const AddPlatePostScreen());

      case Routes.addJobsPostScreen:
        return MaterialPageRoute(builder: (_) => const AddJobsScreen());

      case Routes.editPlatePostScreen:
        final args = settings.arguments as Map<String, dynamic>?;
        final postId = args != null
            ? (args['postId'] is int
                  ? args['postId'] as int
                  : int.tryParse(args['postId']?.toString() ?? ''))
            : null;
        if (postId == null) {
          return MaterialPageRoute(
            builder: (_) => Scaffold(
              body: Center(child: Text('Missing postId for edit plate post')),
            ),
          );
        }
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => PlatePostFormCubit(),
            child: EditPlatePostScreen(postId: postId),
          ),
        );

      case Routes.categoryCarSearchScreen:
        return MaterialPageRoute(
          builder: (_) => const CategoryCarSearchScreen(),
        );
      case Routes.chatUsersScreen:
        return MaterialPageRoute(builder: (_) => const ChatUsersScreen());

      case Routes.chatConversationScreen:
        final args = settings.arguments as ChatUser;
        return MaterialPageRoute(
          builder: (_) => ChatConversationScreen(targetUser: args),
        );

      case Routes.previewPostScreenCopy:
        final args = settings.arguments;
        int? postId;
        String? userId;

        if (args is int) {
          postId = args;
        } else if (args is Map<String, dynamic>) {
          postId = args['postId'] is int
              ? args['postId'] as int
              : int.tryParse(args['postId']?.toString() ?? '');
          userId = args['userId'] as String?;
        }

        if (postId == null) {
          return MaterialPageRoute(
            builder: (_) => Scaffold(
              body: Center(child: Text('Missing postId for shared post')),
            ),
          );
        }

        return MaterialPageRoute(
          builder: (_) => PreviewPostScreenCopy(postId: postId, userId: userId),
        );

      default:
        // ✅ FIX: Fallback handler for raw share links like
        // "/share/post/537" or "/share/profile/123" that sometimes arrive
        // as a literal route name (e.g. from a web/browser context, or an
        // App-Link edge case where the URL path itself is used as the
        // route name instead of being parsed by DynamicLinkService first).
        //
        // Without this, these links fall straight into the "No route
        // define" error screen below. This parses the same "/share/{type}/{id}"
        // pattern that DynamicLinkService._handleUri already understands,
        // so the user always lands on the right screen no matter how the
        // link reached the router.
        final rawName = settings.name ?? '';
        if (rawName.startsWith('/share/')) {
          final uri = Uri.parse(rawName);
          final segments = uri.pathSegments
              .where((s) => s.isNotEmpty)
              .toList(); // e.g. ['share', 'post', '537']

          if (segments.length >= 3 && segments[0] == 'share') {
            final type = segments[1];
            final id = segments[2];

            switch (type) {
              case 'post':
                final postId = int.tryParse(id);
                if (postId != null) {
                  return MaterialPageRoute(
                    builder: (_) => PreviewPostScreenCopy(postId: postId),
                  );
                }
                break;

              case 'profile':
                return MaterialPageRoute(
                  builder: (_) => BlocProvider(
                    create: (context) => AppCubit(),
                    child: BlocConsumer<AppCubit, AppStates>(
                      listener: (context, state) {},
                      builder: (context, state) {
                        return const ProfileScreen();
                      },
                    ),
                  ),
                );

              case 'reel':
                return MaterialPageRoute(
                  builder: (_) => AllReelsScreen(
                    subcatid: 1,
                    userid: uId ?? '',
                    businessGate: null,
                  ),
                );

              case 'story':
                return MaterialPageRoute(
                  builder: (_) => AllStoriesScreen(
                    subcatid: 1,
                    userid: uId ?? '',
                    businessGate: 'Sell',
                  ),
                );
            }
          }
        }

        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route define for ${settings.name}')),
          ),
        );
    }
  }
}
