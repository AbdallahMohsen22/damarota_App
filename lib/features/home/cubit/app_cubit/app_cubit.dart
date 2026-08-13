import 'dart:async';
import 'dart:developer';
import 'package:damarota_new/core/routing/routes.dart';
import 'package:damarota_new/features/home/cubit/app_cubit/app_states.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/Jobs_screen/jobs.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/deals_screen/deals.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/export_screens/export.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/import_screens/import.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/industerial_screens/industerial.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/investment_screen/investment.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/marketing_screen/marketing.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/professional_screens/professinal.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/rental_screens/rental.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/services_screens/services.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/trade_screens/trade.dart';
import 'package:damarota_new/features/home/screens/main_screens_of_nav_bar/community_screen.dart';
import 'package:damarota_new/features/home/screens/main_screens_of_nav_bar/damarota_screen.dart';
import 'package:damarota_new/features/home/screens/main_screens_of_nav_bar/tab_bar_for_notifications_and_statistics.dart';
import 'package:damarota_new/features/home/screens/main_screens_of_nav_bar/rent_screen.dart';
import 'package:damarota_new/features/home/screens/main_screens_of_nav_bar/sell_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/GeneralService/MotorZoneWrapper.dart';
import '../../../../core/cache_helper.dart';
import '../../../../core/shared_constants.dart';
import '../../../../core/shared_constants.dart' as globals;
import '../../screens/main_screens_of_nav_bar/model/Notification_repository.dart';

class AppCubit extends Cubit<AppStates> {
  late final List<Widget> screens;

  AppCubit() : super(InitialState()) {
    checkUserStatus();
    screens = [
      SellScreen(
        // maincat: 2,
        maincat: 1,
        subcat: 1,
        // key: ValueKey('sell-2-1'),
        key: ValueKey('sell-1-1'),
        scrollController: sellScrollController,
      ),
      const CommunityScreen(key: ValueKey('community')),
      const DamarotaScreen(key: ValueKey('damarota')),
      const TabBarForNotificationsAndStatistics(
        key: ValueKey('notifications-stats'),
      ),
      SellScreen(
        maincat: 2,
        subcat: 16,
        key: ValueKey('sell-2-16'),
        scrollController: rentScrollController,
      ),
    ];
  }
  static AppCubit get(context) => BlocProvider.of(context);

  final ScrollController scrollController = ScrollController();
  final ScrollController sellScrollController = ScrollController();
  final ScrollController rentScrollController = ScrollController();

  ScrollController get activeScrollController {
    switch (currentIndex) {
      case 0:
        return sellScrollController;
      case 4:
        return rentScrollController;
      default:
        return scrollController;
    }
  }

  bool shouldChangeIndex = true;
  bool isBottomBarVisible = true;

  void changeBottomBarVisibility(bool visibility) {
    if (visibility != isBottomBarVisible) {
      isBottomBarVisible = visibility;
      emit(ChangeBottomBarVisibilityState());
    }
  }

  void changeIndexAfter4Seconds(int index) {
    if (shouldChangeIndex) {
      Timer(const Duration(seconds: 4), () {
        if (currentIndex == 0) {
          changeIndex(2);
        } else if (currentIndex == 2) {
          // Stop the timer from working
          shouldChangeIndex = false;
        }
      });
    }
  }

  ///////////////
  int unreadNotificationCount = 0;

  Future<void> loadUnreadNotificationCount() async {
    // هنا نستدعي NotificationRepository مباشرة لجلب العداد من SharedPreferences
    final count = await NotificationRepository(
      CacheHelper.prefs,
    ).getUnreadCount();
    unreadNotificationCount = count;
    emit(NotificationCountUpdatedState());
  }

  void updateUnreadNotificationCount(int count) {
    unreadNotificationCount = count;
    emit(NotificationCountUpdatedState());
  }

  // /////////////

  int currentIndex = 2;

  void changeIndex(int index) {
    currentIndex = index;
    emit(ChangeBottomNavBarState());
  }

  void checkUserStatus() async {
    uId = CacheHelper.getData(key: 'uId');
    roles = CacheHelper.getData(key: 'Roles');
    userToken = CacheHelper.getData(key: "userToken");
    userName = CacheHelper.getData(key: "userName");
    profileType = CacheHelper.getData(key: 'profileType');
    isSignIn = CacheHelper.getData(key: 'isSignIn') ?? false;
    isAuth = CacheHelper.getData(key: 'isAuth') ?? false;
    emailConfirmed = CacheHelper.getData(key: "emailConfirmed");
    useremail = CacheHelper.getData(key: "email");

    log("AppCubit: uId = $uId");
    log("AppCubit: roles = $roles");
    log("AppCubit: userToken = $userToken");
    log("AppCubit: userName = $userName");
    log("AppCubit: profileType = $profileType");
    log("AppCubit: isSignIn = $isSignIn");
    log("AppCubit: isAuth = $isAuth");

    emit(
      AppCheckUserState(
        uId: uId,
        roles: roles,
        userName: userName,
        profileType: profileType,
        userToken: userToken,
        isSignIn: isSignIn,
        isAuth: isAuth,
        useremail: useremail,
      ),
    );
  }

  void saveUserData({
    required String uId,
    required String roles,
    String? userToken,
    String? userName,
    String? useremail,
    String? profileType,
    bool? isAuth,
    bool? isSignIn,
    bool? emailConfirmed,
  }) {
    // 1. تحديث المتغيرات العالمية
    if (uId != null) globals.uId = uId;
    if (roles != null) globals.roles = roles;
    if (userToken != null) globals.userToken = userToken;
    if (userName != null) globals.userName = userName;
    if (profileType != null) globals.profileType = profileType;
    globals.isSignIn = isSignIn;
    globals.isAuth = isAuth;
    globals.emailConfirmed = emailConfirmed;
    globals.useremail = useremail;

    // حفظ البيانات في SharedPreferences
    if (uId != null) CacheHelper.saveData(key: "uId", value: uId);
    if (roles != null) CacheHelper.saveData(key: "Roles", value: roles);
    if (userToken != null)
      CacheHelper.saveData(key: "userToken", value: userToken);
    if (userName != null)
      CacheHelper.saveData(key: "userName", value: userName);
    if (profileType != null)
      CacheHelper.saveData(key: "profileType", value: profileType);
    if (useremail != null) CacheHelper.saveData(key: "email", value: useremail);
    CacheHelper.saveData(key: 'isAuth', value: true);
    CacheHelper.saveData(key: 'isSignIn', value: true);
    CacheHelper.saveData(key: 'emailConfirmed', value: true);

    // تحديث المتغيرات المحلية
    uId = uId;
    roles = roles;
    userToken = userToken;
    userName = userName;
    profileType = profileType;
    isSignIn = isSignIn;
    isAuth = isAuth;
    emailConfirmed = emailConfirmed;
    useremail = useremail;

    emit(
      UpdateUserState(
        uId: uId,
        roles: roles,
        userToken: userToken,
        userName: userName,
        profileType: profileType,
        isAuth: isAuth,
        isSignIn: isSignIn,
        emailConfirmed: emailConfirmed,
        useremail: useremail,
      ),
    );
  }

  List<String> cityTitles = [
    'Trade',
    'Rental',
    'Professional',
    'Services',
    'Industerial',
    'Import',
    'Export',
    'Deals',
    'Investment',
    'Jobs',
    'Marketing',
  ];
  List<String> cityIcons = [
    'assets/images/svg_icons/trade.svg',
    'assets/images/svg_icons/rental.svg',
    'assets/images/svg_icons/professional.svg',
    'assets/images/svg_icons/services.svg',
    'assets/images/svg_icons/industrial.svg',
    'assets/images/svg_icons/import.svg',
    'assets/images/svg_icons/export.svg',
    'assets/images/svg_icons/deals.svg',
    'assets/images/svg_icons/investment.svg',
    'assets/images/svg_icons/jobs.svg',
    'assets/images/svg_icons/marketing.svg',
  ];

  List<Widget> cityScreens = [
    const TradeCityScreen(), //Routes.tradeScreen,
    const RentalCityScreen(), //Routes.rentalScreen,
    const ProfessionalCityScreen(), //Routes.professionalScreen,
    const ServicesCityScreen(), //Routes.servicesScreen,
    const IndusterialCityScreen(), //Routes.industerialScreen,
    const ImportCityScreen(), //Routes.importScreen,
    const ExportCityScreen(), //Routes.exportScreen,
    const DealsCityScreen(), //Routes.dealsScreen,
    const InvestmentCityScreen(), //Routes.investmenetScreen,
    const JobsCityScreen(), //Routes.jobsScreen,
    const MarketingCityScreen(), //Routes.marketingScreen,
  ];

  List<String> cityScreensText = [
    Routes.tradeScreen,
    Routes.rentalScreen,
    Routes.professionalScreen,
    Routes.servicesScreen,
    Routes.industerialScreen,
    Routes.importScreen,
    Routes.exportScreen,
    Routes.dealsScreen,
    Routes.investmenetScreen,
    Routes.jobsScreen,
    Routes.marketingScreen,
  ];

  // final List<Widget> screens = [
  //    SellScreen(maincat: 1, subcat: 1, key: ValueKey('sell-1-1')),
  //   // const MotorZoneWrapper(
  //   //   key: ValueKey('motorZone-1-1'),
  //   //   mainCategoryId: 1,
  //   //   subCategoryId: 1,
  //   // ),
  //   const CommunityScreen(
  //     key: ValueKey('community'),
  //   ),
  //   const DamarotaScreen(
  //     key: ValueKey('damarota'),
  //   ),
  //   const TabBarForNotificationsAndStatistics(
  //     key: ValueKey('notifications-stats'),
  //   ),
  //   // const MotorZoneWrapper(
  //   //   key: ValueKey('motorZone-2-16'),
  //   //   mainCategoryId: 2,
  //   //   subCategoryId: 16,
  //   // ),
  //   SellScreen(maincat: 2,subcat: 16 ,key: ValueKey('sell-2-16')),
  //
  //   //const RentScreen(),
  //   //const SellScreen(subcat: 2),
  //
  // ];

  List<String> tradeNamesList = [
    'Motor Zone',
    'Parts',
    'Number Plates',
    'Tiers',
    'Rims',
    'Batteries',
    'Oils',
    'Glass',
    'Keys',
    'Accessories',
    'Material',
    'Tools & Equipment',
    'Car Models',
    'Car Furniture',
    'Kids Car',
  ];
  List<String> rentalNamesList = ["Motor Zone", "Storage Motors", "Delivery"];
  List<String> professionalNamesList = [
    "Repair",
    "Modification",
    "Care",
    "Upholstery",
    "Wash",
    "Inspection",
    "Evaluation",
  ];
  List<String> servicesNamesList = [
    "Shipping",
    "Transportation",
    "Clearance",
    "insurance",
    "Warranty",
    "Loans",
    "Disputes",
    "Courses",
  ];
  List<String> industrialNamesList = [
    "Parts",
    "Tiers",
    "Rims",
    "Batteries",
    "Oils",
    "Glass",
    "Accessories",
    "Material",
    "Tools & Equipment",
    "Car Models",
    "Car Furniture",
    "Kids Car",
  ];
  List<String> importNamesList = [
    "Motors",
    "Parts",
    "Tiers",
    "Rims",
    "Batteries",
    "Oils",
    "Glass",
    "Accessories",
    "Material",
    "Tools & Equipment",
    "Car Models",
    "Car Furniture",
    "Kids Car",
  ];
  List<String> exportNamesList = [
    "Motors",
    "Parts",
    "Tiers",
    "Rims",
    "Batteries",
    "Oils",
    "Glass",
    "Accessories",
    "Material",
    "Tools & Equipment",
    "Car Models",
    "Car Furniture",
    "Kids Car",
  ];
  List<String> dealsNamesList = [
    "Motors",
    "Parts",
    "Tiers",
    "Rims",
    "Batteries",
    "Oils",
    "Glass",
    "Accessories",
    "Material",
    "Tools & Equipment",
    "Car Models",
    "Car Furniture",
    "Kids Car",
  ];
  List<String> investmentNamesList = [
    "Trade",
    "Rental",
    "Professional",
    "Services",
    "Industrial",
  ];
  List<String> jobsNamesList = [
    "Trade",
    "Rental",
    "Professional",
    "Services",
    "Industrial",
  ];
  List<String> marketingNamesList = [
    "Trade",
    "Rental",
    "Professional",
    "Services",
    "Industrial",
  ];

  List<String> tradeCityIcons = [
    'assets/images/svg_icons/trade.svg',
    'assets/images/svg_icons/trade.svg',
    'assets/images/svg_icons/trade.svg',
    'assets/images/svg_icons/trade.svg',
    'assets/images/svg_icons/trade.svg',
    'assets/images/svg_icons/trade.svg',
    'assets/images/svg_icons/trade.svg',
    'assets/images/svg_icons/trade.svg',
    'assets/images/svg_icons/trade.svg',
    'assets/images/svg_icons/trade.svg',
    'assets/images/svg_icons/trade.svg',
    'assets/images/svg_icons/trade.svg',
    'assets/images/svg_icons/trade.svg',
    'assets/images/svg_icons/trade.svg',
    'assets/images/svg_icons/trade.svg',
  ];
}
