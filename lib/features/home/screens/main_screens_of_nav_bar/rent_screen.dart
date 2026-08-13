import 'dart:developer';
import 'package:damarota_new/core/widgets/damarota_logo.dart';
import 'package:damarota_new/features/home/cubit/app_cubit/app_cubit.dart';
import 'package:damarota_new/features/home/widgets/post_widget.dart';
import 'package:damarota_new/generated/assets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:scroll_to_hide/scroll_to_hide.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../../../../core/helpers/spacing.dart';
import '../../../../core/networking/api_constants.dart';
import '../../../../core/theming/colors.dart';
import '../../../../core/theming/styles.dart';
import '../../../../core/widgets/app_text_booton.dart';
import '../../../post/model/post_model.dart';

class RentScreen extends StatefulWidget {
  const RentScreen({super.key});

  @override
  State<RentScreen> createState() => _RentScreenState();
}

class _RentScreenState extends State<RentScreen> with TickerProviderStateMixin {
  late TabController _storyTabcontroller;
  stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  String _spokenText = "Tap the microphone to start talking...";

  void _initializeSpeech() {
    _speech = stt.SpeechToText();
  }

  void _startListening() async {
    try {
      bool available = await _speech.initialize(
        onStatus: (status) => log("Status: $status"),
        onError: (error) => log("Error: $error"),
      );
      if (available) {
        setState(() {
          _isListening = true;
        });
        _speech.listen(
          onResult: (result) {
            setState(() {
              _spokenText = result.recognizedWords;
            });
          },
        );
      } else {
        log("Speech recognition not available.");
      }
    } catch (e) {
      log("Speech initialization failed: $e");
    }
  }

  void _stopListening() {
    setState(() {
      _isListening = false;
    });
    _speech.stop();
  }

  @override
  void initState() {
    super.initState();
    _storyTabcontroller = TabController(vsync: this, length: 3);
  }

  @override
  void dispose() {
    _speech.stop();
    _speech.cancel();
    _storyTabcontroller.dispose();
    super.dispose();
  }

  // ✅ FULL dummyPosts list - no abbreviations
  final List<Post> dummyPosts = [
    Post(
      user: User(
        firstName: 'Ahmed',
        lastName: 'Mohamed',
        city: 'Riyadh',
        imageLogo: 'https://picsum.photos/200/300?random=1',
      ),
      isLikes: false,
      isSave: true,
      imageCarMake: 'Toyota',
      post: Post_info(
        id: 1,
        images: [
          '${ApiConstants.imageApi}StaticFile/Images/categorydefult.png'
        ],
        carMake: 'Toyota',
        carModel: 'Corolla',
        modelYear: 2020,
        fuel: 'Petrol',
        transmission: 'Automatic',
        millageKm: '80,000 KM',
        extColor: 'White',
        intColor: 'Black',
        location: 'Riyadh',
        usedAndNew: UsedAndNew(sellingPriceasking: 'SAR 50,000'),
      ),
    ),
    Post(
      user: User(
        firstName: 'Omar',
        lastName: 'Ali',
        city: 'Jeddah',
        imageLogo: 'https://picsum.photos/200/300?random=2',
      ),
      isLikes: true,
      isSave: false,
      imageCarMake: 'Honda',
      post: Post_info(
        id: 2,
        images: [
          '${ApiConstants.imageApi}StaticFile/Images/categorydefult.png'
        ],
        carMake: 'Honda',
        carModel: 'Civic',
        modelYear: 2021,
        fuel: 'Diesel',
        transmission: 'Manual',
        millageKm: '60,000 KM',
        extColor: 'Black',
        intColor: 'Brown',
        location: 'Jeddah',
        usedAndNew: UsedAndNew(sellingPriceasking: 'SAR 45,000'),
      ),
    ),
    Post(
      user: User(
        firstName: 'Khalid',
        lastName: 'Abdullah',
        city: 'Dammam',
        imageLogo: 'https://picsum.photos/200/300?random=3',
      ),
      isLikes: false,
      isSave: false,
      imageCarMake: 'Ford',
      post: Post_info(
        id: 3,
        images: [
          '${ApiConstants.imageApi}StaticFile/Images/categorydefult.png'
        ],
        carMake: 'Ford',
        carModel: 'Mustang',
        modelYear: 2019,
        fuel: 'Petrol',
        transmission: 'Automatic',
        millageKm: '50,000 KM',
        extColor: 'Red',
        intColor: 'Black',
        location: 'Dammam',
        usedAndNew: UsedAndNew(sellingPriceasking: 'SAR 120,000'),
      ),
    ),
  ];

  // ✅ Helper methods for theme-aware colors
  Color _getChipBackgroundColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.grey[800]!
        : Colors.grey.withOpacity(.4);
  }

  Color _getChipTextColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.white70
        : Colors.black87;
  }

  @override
  Widget build(BuildContext context) {
    AppCubit cubit = AppCubit.get(context);
    return SafeArea(
      child: Column(
        children: <Widget>[
          ScrollToHide(
            scrollController: cubit.scrollController,
            height: 60.h,
            hideDirection: Axis.vertical,
            child: Row(
              children: [
                horizontalSpace(2),
                InkWell(
                  child: Image.asset(
                    Assets.reloadIcon,
                    height: 30,
                    width: 30,
                  ),
                  onTap: () {},
                ),
                horizontalSpace(2),
                InkWell(
                  child: Image.asset(
                    Assets.imagesShow,
                    height: 30,
                    width: 30,
                  ),
                  onTap: () {},
                ),
                horizontalSpace(2),
                InkWell(
                  child: Image.asset(
                    Assets.imagesSort,
                    height: 30.h,
                    width: 30.w,
                  ),
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(16.r)),
                      ),
                      // ✅ FIX: Theme-aware modal background
                      backgroundColor:
                          Theme.of(context).scaffoldBackgroundColor,
                      builder: (BuildContext context) {
                        return StatefulBuilder(
                          builder: (BuildContext context,
                              StateSetter setModalState) {
                            return Padding(
                              padding: EdgeInsets.all(16.0.w),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    "Sort List",
                                    style: TextStyle(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.bold,
                                      // ✅ FIX: Theme-aware title color
                                      color: Theme.of(context)
                                              .textTheme
                                              .bodyLarge
                                              ?.color ??
                                          Colors.black,
                                    ),
                                  ),
                                  SizedBox(height: 16.h),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      Text(
                                        "Price",
                                        style: TextStyle(
                                          fontSize: 20.sp,
                                          fontWeight: FontWeight.bold,
                                          color: Theme.of(context)
                                                  .textTheme
                                                  .bodyLarge
                                                  ?.color ??
                                              Colors.black,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                      SizedBox(width: 8.w),
                                      Text(
                                        "Year",
                                        style: TextStyle(
                                          fontSize: 20.sp,
                                          fontWeight: FontWeight.bold,
                                          color: Theme.of(context)
                                                  .textTheme
                                                  .bodyLarge
                                                  ?.color ??
                                              Colors.black,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                      SizedBox(width: 8.w),
                                      Text(
                                        "Millage",
                                        style: TextStyle(
                                          fontSize: 20.sp,
                                          fontWeight: FontWeight.bold,
                                          color: Theme.of(context)
                                                  .textTheme
                                                  .bodyLarge
                                                  ?.color ??
                                              Colors.black,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 16.h),
                                  Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            "Body Types",
                                            style: TextStyle(
                                              fontSize: 20.sp,
                                              fontWeight: FontWeight.bold,
                                              color: Theme.of(context)
                                                      .textTheme
                                                      .bodyLarge
                                                      ?.color ??
                                                  Colors.black,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 16.h),
                                      Row(
                                        children: [
                                          Text(
                                            "Fuel Types",
                                            style: TextStyle(
                                              fontSize: 18.sp,
                                              fontWeight: FontWeight.bold,
                                              color: Theme.of(context)
                                                      .textTheme
                                                      .bodyLarge
                                                      ?.color ??
                                                  Colors.black,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                          Container(
                                            height: 30.h,
                                            margin: EdgeInsets.symmetric(
                                                horizontal: 8.w),
                                            // ✅ FIX: Theme-aware background
                                            color: _getChipBackgroundColor(
                                                context),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  "Petrol",
                                                  style: TextStyles
                                                          .font14BlackBold(
                                                              context)
                                                      .copyWith(
                                                    // ✅ FIX: Theme-aware text color
                                                    color: _getChipTextColor(
                                                        context),
                                                  ),
                                                )
                                              ],
                                            ),
                                          ),
                                          Container(
                                            height: 30.h,
                                            margin: EdgeInsets.symmetric(
                                                horizontal: 8.w),
                                            color: _getChipBackgroundColor(
                                                context),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  "Diesel",
                                                  style: TextStyles
                                                          .font14BlackBold(
                                                              context)
                                                      .copyWith(
                                                    color: _getChipTextColor(
                                                        context),
                                                  ),
                                                )
                                              ],
                                            ),
                                          ),
                                          Container(
                                            height: 30.h,
                                            margin: EdgeInsets.symmetric(
                                                horizontal: 8.w),
                                            color: _getChipBackgroundColor(
                                                context),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  "Hybrid",
                                                  style: TextStyles
                                                          .font14BlackBold(
                                                              context)
                                                      .copyWith(
                                                    color: _getChipTextColor(
                                                        context),
                                                  ),
                                                )
                                              ],
                                            ),
                                          ),
                                          Container(
                                            height: 30.h,
                                            margin: EdgeInsets.symmetric(
                                                horizontal: 7.h),
                                            color: _getChipBackgroundColor(
                                                context),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  "Electric",
                                                  style: TextStyles
                                                          .font14BlackBold(
                                                              context)
                                                      .copyWith(
                                                    color: _getChipTextColor(
                                                        context),
                                                  ),
                                                )
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 16.h),
                                      Row(
                                        children: [
                                          Text(
                                            "Car Condition",
                                            style: TextStyle(
                                              fontSize: 18.sp,
                                              fontWeight: FontWeight.bold,
                                              color: Theme.of(context)
                                                      .textTheme
                                                      .bodyLarge
                                                      ?.color ??
                                                  Colors.black,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                          Container(
                                            height: 30.h,
                                            margin: EdgeInsets.symmetric(
                                                horizontal: 8.w),
                                            color: _getChipBackgroundColor(
                                                context),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  "new",
                                                  style: TextStyles
                                                          .font14BlackBold(
                                                              context)
                                                      .copyWith(
                                                    color: _getChipTextColor(
                                                        context),
                                                  ),
                                                )
                                              ],
                                            ),
                                          ),
                                          Container(
                                            height: 30.h,
                                            margin: EdgeInsets.symmetric(
                                                horizontal: 8.w),
                                            color: _getChipBackgroundColor(
                                                context),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  "certified",
                                                  style: TextStyles
                                                          .font14BlackBold(
                                                              context)
                                                      .copyWith(
                                                    color: _getChipTextColor(
                                                        context),
                                                  ),
                                                )
                                              ],
                                            ),
                                          ),
                                          Container(
                                            height: 30.h,
                                            margin: EdgeInsets.symmetric(
                                                horizontal: 8.w),
                                            color: _getChipBackgroundColor(
                                                context),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  "used",
                                                  style: TextStyles
                                                          .font14BlackBold(
                                                              context)
                                                      .copyWith(
                                                    color: _getChipTextColor(
                                                        context),
                                                  ),
                                                )
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 16.h),
                                      Row(
                                        children: [
                                          Text(
                                            "Regional Specs",
                                            style: TextStyle(
                                              fontSize: 18.sp,
                                              fontWeight: FontWeight.bold,
                                              color: Theme.of(context)
                                                      .textTheme
                                                      .bodyLarge
                                                      ?.color ??
                                                  Colors.black,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                          Container(
                                            height: 30,
                                            margin: const EdgeInsets.symmetric(
                                                horizontal: 8),
                                            color: _getChipBackgroundColor(
                                                context),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  "GCC Specs",
                                                  style: TextStyles
                                                          .font14BlackBold(
                                                              context)
                                                      .copyWith(
                                                    color: _getChipTextColor(
                                                        context),
                                                  ),
                                                )
                                              ],
                                            ),
                                          ),
                                          Container(
                                            height: 30.h,
                                            margin: EdgeInsets.symmetric(
                                                horizontal: 8.w),
                                            color: _getChipBackgroundColor(
                                                context),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  "Saudi Specs",
                                                  style: TextStyles
                                                          .font14BlackBold(
                                                              context)
                                                      .copyWith(
                                                    color: _getChipTextColor(
                                                        context),
                                                  ),
                                                )
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(
                                        height: 30.h,
                                      ),
                                      InkWell(
                                        onTap: () {},
                                        child: Container(
                                          height: 30.h,
                                          margin: EdgeInsets.symmetric(
                                              horizontal: 8.w),
                                          // ✅ FIX: Theme-aware button background
                                          color: Theme.of(context).brightness ==
                                                  Brightness.dark
                                              ? Colors.grey[700]
                                              : Colors.grey,
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                "Go",
                                                style:
                                                    TextStyles.font20BlackBold(
                                                            context)
                                                        .copyWith(
                                                  // ✅ FIX: Ensure text visibility on dark bg
                                                  color: Theme.of(context)
                                                              .brightness ==
                                                          Brightness.dark
                                                      ? Colors.white
                                                      : Colors.black,
                                                ),
                                              )
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
                horizontalSpace(2),
                const DamarotaAppBarLogo(),
                horizontalSpace(2),
                InkWell(
                  child: Image.asset(
                    Assets.search_icon,
                    height: 30.h,
                    width: 30.w,
                  ),
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(16.r)),
                      ),
                      // ✅ FIX: Theme-aware modal background
                      backgroundColor:
                          Theme.of(context).scaffoldBackgroundColor,
                      builder: (BuildContext context) {
                        return StatefulBuilder(
                          builder: (BuildContext context,
                              StateSetter setModalState) {
                            return Padding(
                              padding: EdgeInsets.all(16.0.w),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    "Voice Search",
                                    style: TextStyle(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context)
                                              .textTheme
                                              .bodyLarge
                                              ?.color ??
                                          Colors.black,
                                    ),
                                  ),
                                  SizedBox(height: 8.h),
                                  Text(
                                    _spokenText,
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      // ✅ FIX: Theme-aware spoken text color
                                      color: Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? Colors.grey[400]
                                          : Colors.grey,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  SizedBox(height: 16.w),
                                  InkWell(
                                    onTap: _isListening
                                        ? () {
                                            _stopListening();
                                            setModalState(() {
                                              _isListening = false;
                                            });
                                          }
                                        : () {
                                            _startListening();
                                            setModalState(() {
                                              _isListening = true;
                                            });
                                          },
                                    child: Image.asset(
                                      _isListening
                                          ? Assets.imagesVoiceSearch
                                          : Assets.imagesVoiceSearch,
                                      height: 200.h,
                                      width: 200.w,
                                      // ✅ FIX: Theme-aware icon color
                                      color: Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? Colors.white70
                                          : Colors.black,
                                    ),
                                  ),
                                  SizedBox(height: 16.h),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: AppTextButton(
                                          // ✅ FIX: Theme-aware button background
                                          backgroundColor:
                                              Theme.of(context).brightness ==
                                                      Brightness.dark
                                                  ? Colors.grey[800]!
                                                  : Colors.black,
                                          buttonText: "Clear Filters",
                                          textStyle:
                                              TextStyles.font16WhiteSemiBold(
                                                  context),
                                          onPressed: () {
                                            setModalState(() {
                                              _spokenText =
                                                  "Tap the microphone to start talking...";
                                            });
                                          },
                                        ),
                                      ),
                                      const SizedBox(width: 2),
                                      Expanded(
                                        child: AppTextButton(
                                          backgroundColor:
                                              Theme.of(context).brightness ==
                                                      Brightness.dark
                                                  ? Colors.grey[800]!
                                                  : Colors.black,
                                          buttonText: "Show Results (0)",
                                          textStyle:
                                              TextStyles.font16WhiteSemiBold(
                                                  context),
                                          onPressed: () {
                                            log("Search Query: $_spokenText");
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
                horizontalSpace(2),
                InkWell(
                  child: Image.asset(
                    Assets.imagesFilter,
                    height: 30,
                    width: 30,
                  ),
                  onTap: () {},
                ),
                horizontalSpace(2),
                InkWell(
                  child: Image.asset(
                    Assets.suv_icon,
                    height: 40,
                    width: 40,
                  ),
                  onTap: () {},
                ),
              ],
            ),
          ),

          /// tab of reels
          ScrollToHide(
            scrollController: cubit.scrollController,
            height: MediaQuery.of(context).size.height <= 669 ? 154.h : 143.h,
            hideDirection: Axis.vertical,
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 0.0.h),
              decoration: BoxDecoration(
                // ✅ FIX: Theme-aware reels section background
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.grey[900]?.withOpacity(0.3)
                    : Colors.black.withOpacity(0.1),
              ),
              child: Padding(
                padding:
                    EdgeInsets.symmetric(horizontal: 2.0.w, vertical: 0.0.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      child: TabBar(
                        controller: _storyTabcontroller,
                        labelColor: ColorsManager.mainBlue(context),
                        isScrollable: false,
                        indicatorSize: TabBarIndicatorSize.tab,
                        dividerColor: Colors.transparent,
                        // ✅ FIX: Theme-aware indicator & unselected colors
                        indicatorColor:
                            Theme.of(context).brightness == Brightness.dark
                                ? Colors.white70
                                : Colors.black,
                        unselectedLabelColor:
                            Theme.of(context).brightness == Brightness.dark
                                ? Colors.white70
                                : Colors.black,
                        labelStyle: MediaQuery.of(context).size.width <= 360
                            ? TextStyles.font12BlackBold(context)
                            : MediaQuery.of(context).size.width <= 390
                                ? TextStyles.font13BlackBold(context)
                                : TextStyles.font15BlackBold(context),
                        unselectedLabelStyle:
                            MediaQuery.of(context).size.width <= 360
                                ? TextStyles.font12BlackBold(context)
                                : MediaQuery.of(context).size.width <= 390
                                    ? TextStyles.font13BlackBold(context)
                                    : TextStyles.font15BlackBold(context),
                        tabs: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Tab(
                                text: "Reels",
                              ),
                              Text(
                                '1.2k',
                                style: TextStyles.font12BlackBold(context),
                              ),
                            ],
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Tab(
                                text: "Motors",
                              ),
                              Text(
                                '1.2k',
                                style: TextStyles.font12BlackBold(context),
                              ),
                            ],
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Tab(
                                text: "Stories",
                              ),
                              Text(
                                '1.2k',
                                style: TextStyles.font12BlackBold(context),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      height: 115.h,
                      child: TabBarView(
                        controller: _storyTabcontroller,
                        children: [
                          Row(
                            children: [
                              Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 4.0.w, vertical: 8.h),
                                child: RotatedBox(
                                  quarterTurns: 1,
                                  child: Row(
                                    children: [
                                      const Spacer(),
                                      Text("Adding",
                                          style: TextStyles.font13BlackBold(
                                              context)),
                                      const Icon(Icons.add),
                                      const Spacer(),
                                    ],
                                  ),
                                ),
                              ),
                              Expanded(
                                child: SizedBox(
                                  height: 120.h,
                                  child: ListView.builder(
                                    physics: const BouncingScrollPhysics(),
                                    scrollDirection: Axis.horizontal,
                                    itemBuilder: (context, index) {
                                      return Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 3.0.w,
                                            vertical: 10.0.h),
                                        child: Container(
                                          height: 50.h,
                                          width: 80.w,
                                          decoration: BoxDecoration(
                                            color:
                                                ColorsManager.mainBlue(context)
                                                    .withOpacity(0.7),
                                            borderRadius:
                                                BorderRadius.circular(20.0),
                                          ),
                                        ),
                                      );
                                    },
                                    itemCount: 5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 4.0.w, vertical: 8.h),
                                child: RotatedBox(
                                  quarterTurns: 1,
                                  child: Row(
                                    children: [
                                      const Spacer(),
                                      Text("Adding",
                                          style: TextStyles.font13BlackBold(
                                              context)),
                                      const Icon(Icons.add),
                                      const Spacer(),
                                    ],
                                  ),
                                ),
                              ),
                              Expanded(
                                child: SizedBox(
                                  height: 120.h,
                                  child: ListView.builder(
                                    physics: const BouncingScrollPhysics(),
                                    scrollDirection: Axis.horizontal,
                                    itemBuilder: (context, index) {
                                      return Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 3.0.w,
                                            vertical: 10.0.h),
                                        child: Container(
                                          height: 50.h,
                                          width: 80.w,
                                          decoration: BoxDecoration(
                                            color:
                                                ColorsManager.mainBlue(context)
                                                    .withOpacity(0.7),
                                            borderRadius:
                                                BorderRadius.circular(20.0),
                                          ),
                                        ),
                                      );
                                    },
                                    itemCount: 5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 4.0.w, vertical: 8.h),
                                child: RotatedBox(
                                  quarterTurns: 1,
                                  child: Row(
                                    children: [
                                      const Spacer(),
                                      Text("Adding",
                                          style: TextStyles.font13BlackBold(
                                              context)),
                                      const Icon(Icons.add),
                                      const Spacer(),
                                    ],
                                  ),
                                ),
                              ),
                              Expanded(
                                child: SizedBox(
                                  height: 120.h,
                                  child: ListView.builder(
                                    physics: const BouncingScrollPhysics(),
                                    scrollDirection: Axis.horizontal,
                                    itemBuilder: (context, index) {
                                      return Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 3.0.w,
                                            vertical: 10.0.h),
                                        child: Container(
                                          height: 50.h,
                                          width: 80.w,
                                          decoration: BoxDecoration(
                                            color:
                                                ColorsManager.mainBlue(context)
                                                    .withOpacity(0.7),
                                            borderRadius:
                                                BorderRadius.circular(20.0),
                                          ),
                                        ),
                                      );
                                    },
                                    itemCount: 5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              // ✅ FIX: Theme-aware list background
              color: Theme.of(context).scaffoldBackgroundColor,
              child: ListView.builder(
                controller: cubit.scrollController,
                physics: const BouncingScrollPhysics(),
                cacheExtent: 500,
                itemCount: dummyPosts.length,
                itemBuilder: (context, index) {
                  final postItem = dummyPosts[index];
                  final carInfo = postItem.post;
                  return PostWidget(
                    imageUrl: carInfo?.images?.first ??
                        '${ApiConstants.imageApi}StaticFile/Images/categorydefult.png',
                    carName: '${carInfo?.carMake} ${carInfo?.carModel}',
                    postsModel: postItem,
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
