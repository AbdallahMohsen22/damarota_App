import 'package:auto_size_text/auto_size_text.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/core/widgets/app_text_booton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:damarota_new/core/shared_constants.dart';
import '../../../../../../core/helpers/BodyImages.dart';
import '../../../../../../core/widgets/damarota_logo.dart';
import '../filtering_sorting/sort_filter_variable.dart';
import '../main_category/cuibt/main_category_cuibt.dart';
import '../main_category/cuibt/main_category_state.dart';
import '../post/cubit/post_thumbnail_cubit.dart';
import '../post/model/post_model.dart';
import '../post/post_view.dart';
import 'cubit/search_body_category_cubit.dart';
import '../home/screens/damarota_page_screens/profile_subscriber_screen/widget/add_screens_widgets/car_body_type_item.dart';
import 'package:damarota_new/generated/l10n.dart';

const _kGradient = [Color(0xFFD2B095), Color(0xFFB49076), Color(0xFFA67F62)];

class SearchVehicleItem {
  final String image;
  final String title;
  final VoidCallback onTap;
  const SearchVehicleItem({
    required this.image,
    required this.title,
    required this.onTap,
  });
}

class SearchVehicleGroup {
  final String title;
  final String statKey;
  final List<SearchVehicleItem> items;
  // Light and Medium Motors: 3 rows — row 1 & row 3 are evenly spaced rows,
  // row 2 (the middle) is a single full-width category (Pick up) styled
  // like Classic Cars.
  final bool isThreeRow;
  final bool isComingSoon;
  // Commercial Vehicles Zone keeps the "name under image" card style but the
  // cards expand to fill the row width instead of the small compact style.
  // NOTE: this is the exact same builder used for row 1 of the Light and
  // Medium Motors section, so their container widths/heights stay in sync.
  final bool isWideCompact;
  const SearchVehicleGroup({
    required this.title,
    required this.statKey,
    required this.items,
    this.isThreeRow = false,
    this.isComingSoon = false,
    this.isWideCompact = false,
  });
}

class CategoryCarSearchScreen extends StatefulWidget {
  const CategoryCarSearchScreen({Key? key}) : super(key: key);

  @override
  State<CategoryCarSearchScreen> createState() =>
      _CategoryCarSearchScreenState();
}

class _CategoryCarSearchScreenState extends State<CategoryCarSearchScreen> {
  // Row 1 of Light and Medium Motors (Pick up now lives alone in row 2, the middle row).
  final List<String> images1 = [
    BodyImages.micro,
    BodyImages.hatch,
    BodyImages.cuv,
    BodyImages.mvp,
    BodyImages.suv,
  ];

  final List<String> images2 = [
    BodyImages.coupe,
    BodyImages.convertible,
    BodyImages.sedan,
    BodyImages.station,
    BodyImages.limousine,
  ];

  final List<String> titles1 = ["Micro", "Hatch", "CUV", "MPV", "SUV"];

  final List<String> titles2 = [
    "Coupe",
    "Convertible",
    "Sedan",
    "Station",
    "Limousine",
  ];

  List<String> selectedCategories = [];

  void _handleCategorySelection(String category) {
    setState(() {
      if (selectedCategories.contains(category)) {
        selectedCategories.remove(category);
      } else {
        selectedCategories.add(category);
      }
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SearchBodyCategoryCubit>().fetchPostCountByMotorWord(
        businessGate: sortBusinessGate ?? 'Sell',
        conditionMotor: sortConditionMotor ?? 'New',
        mainCategoryId: sortMiancat,
        subCategoryId: sortSubcat,
      );

      // ── جلب إجمالي البوستات بنفس طريقة DamarotaScreen ──
      final categoryState = context.read<CategoryCubit>().state;
      if (categoryState is! CategoryLoaded) {
        context.read<CategoryCubit>().fetchCategories();
      }
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  // ── Translation helpers: business-logic values stay English, only display text is localized ──
  String _translateZone(BuildContext context, String title) {
    switch (title) {
      case "High Performance Cars Zone":
        return S.of(context).zoneHighPerformance;
      case "Old Vehicles Zone":
        return S.of(context).zoneOld;
      case "Light and Medium Motors":
        return S.of(context).zoneLightMediumMotors;
      case "Commercial Vehicles Zone":
        return S.of(context).zoneCommercial;
      case "Special Vehicles Zone":
        return S.of(context).zoneSpecial;
      case "Modified Vehicles Zone":
        return S.of(context).zoneModified;
      case "Powersports Vehicles Zone":
        return S.of(context).zonePowersports;
      case "Recreation Vehicles Zone":
        return S.of(context).zoneRecreation;
      case "Heavy Vehicles Zone":
        return S.of(context).zoneHeavy;
      default:
        return title;
    }
  }

  String _translateVehicleTitle(BuildContext context, String title) {
    switch (title) {
      case "Super Sport":
        return S.of(context).vehicleTitleSuperSport;
      case "Grand Tourer":
        return S.of(context).vehicleTitleGrandTourer;
      case "Classic Cars":
        return S.of(context).vehicleTitleClassicCars;
      case "Micro":
        return S.of(context).vehicleTitleMicro;
      case "Hatch":
        return S.of(context).vehicleTitleHatch;
      case "CUV":
        return S.of(context).vehicleTitleCuv;
      case "MPV":
        return S.of(context).vehicleTitleMpv;
      case "SUV":
        return S.of(context).vehicleTitleSuv;
      case "Pick":
        return S.of(context).vehicleTitlePick;
      case "Coupe":
        return S.of(context).vehicleTitleCoupe;
      case "Convertible":
        return S.of(context).vehicleTitleConvertible;
      case "Sedan":
        return S.of(context).vehicleTitleSedan;
      case "Station":
        return S.of(context).vehicleTitleStation;
      case "Limousine":
        return S.of(context).vehicleTitleLimousine;
      case "Minivan":
        return S.of(context).vehicleTitleMinivan;
      case "Van":
        return S.of(context).vehicleTitleVan;
      case "Caravan":
        return S.of(context).vehicleTitleCaravan;
      case "Minibus":
        return S.of(context).vehicleTitleMinibus;
      case "Bus":
        return S.of(context).vehicleTitleBus;
      case "Special Purpose":
        return S.of(context).vehicleTitleSpecialPurpose;
      case "Ambulance":
        return S.of(context).vehicleTitleAmbulance;
      case "Modified Cars":
        return S.of(context).vehicleTitleModifiedCars;
      case "ATV":
        return S.of(context).vehicleTitleAtv;
      case "3 Wheels":
        return S.of(context).vehicleTitle3Wheels;
      case "UTV":
        return S.of(context).vehicleTitleUtv;
      case "Jet Water":
        return S.of(context).vehicleTitleJetWater;
      case "Sigh Seeing":
        return S.of(context).vehicleTitleSightSeeing;
      case "Golf Cart":
        return S.of(context).vehicleTitleGolfCart;
      case "Truck":
        return S.of(context).vehicleTitleTruck;
      case "Trailer":
        return S.of(context).vehicleTitleTrailer;
      case "Equipment":
        return S.of(context).vehicleTitleEquipment;
      default:
        return title;
    }
  }

  List<SearchVehicleGroup> _buildGroups() {
    return [
      SearchVehicleGroup(
        title: "High Performance Cars Zone",
        statKey: "High performance Motors",
        items: [
          SearchVehicleItem(
            image: BodyImages.superSport,
            title: "Super Sport",
            onTap: () => _handleCategorySelection("Super Sport"),
          ),
          SearchVehicleItem(
            image: BodyImages.grandTourer,
            title: "Grand Tourer",
            onTap: () => _handleCategorySelection("Grand Tourer"),
          ),
        ],
      ),
      SearchVehicleGroup(
        title: "Old Vehicles Zone",
        statKey: "Old Motors",
        items: [
          SearchVehicleItem(
            image: BodyImages.classicCar,
            title: "Classic Cars",
            onTap: () => _handleCategorySelection("Classic Cars"),
          ),
        ],
      ),
      SearchVehicleGroup(
        title: "Light and Medium Motors",
        statKey: "Light and Medium Motors",
        isThreeRow: true,
        items: [
          // Row 1 (5 items) — laid out like Commercial's containers.
          ...List.generate(
            images1.length,
            (i) => SearchVehicleItem(
              image: images1[i],
              title: titles1[i],
              onTap: () => _handleCategorySelection(titles1[i]),
            ),
          ),
          // Row 3 (5 items) — laid out like Commercial's containers, same as row 1.
          ...List.generate(
            images2.length,
            (i) => SearchVehicleItem(
              image: images2[i],
              title: titles2[i],
              onTap: () => _handleCategorySelection(titles2[i]),
            ),
          ),
          // Displayed as row 2 (middle) — Pick up alone, styled like Classic Cars (full width).
          SearchVehicleItem(
            image: BodyImages.pickup,
            title: "Pick",
            onTap: () => _handleCategorySelection("Pick"),
          ),
        ],
      ),
      SearchVehicleGroup(
        title: "Commercial Vehicles Zone",
        statKey: "Commercial Motors",
        isWideCompact: true,
        items: [
          SearchVehicleItem(
            image: BodyImages.minivan,
            title: "Minivan",
            onTap: () => _handleCategorySelection("Minivan"),
          ),
          SearchVehicleItem(
            image: BodyImages.van,
            title: "Van",
            onTap: () => _handleCategorySelection("Van"),
          ),
          SearchVehicleItem(
            image: BodyImages.caravan,
            title: "Caravan",
            onTap: () => _handleCategorySelection("Caravan"),
          ),
          SearchVehicleItem(
            image: BodyImages.minibus,
            title: "Minibus",
            onTap: () => _handleCategorySelection("Minibus"),
          ),
          SearchVehicleItem(
            image: BodyImages.bus,
            title: "Bus",
            onTap: () => _handleCategorySelection("Bus"),
          ),
        ],
      ),
      SearchVehicleGroup(
        title: "Special Vehicles Zone",
        statKey: "Special Motors",
        items: [
          SearchVehicleItem(
            image: BodyImages.specialPurpose,
            title: "Special Purpose",
            onTap: () => _handleCategorySelection("Special Purpose"),
          ),
          SearchVehicleItem(
            image: BodyImages.ambulance,
            title: "Ambulance",
            onTap: () => _handleCategorySelection("Ambulance"),
          ),
        ],
      ),
      SearchVehicleGroup(
        title: "Modified Vehicles Zone",
        statKey: "Custom Motors",
        items: [
          SearchVehicleItem(
            image: BodyImages.modifiedCar,
            title: "Modified Cars",
            onTap: () => _handleCategorySelection("Modified Cars"),
          ),
        ],
      ),
      SearchVehicleGroup(
        title: "Powersports Vehicles Zone",
        statKey: "Terrain Motors",
        isComingSoon: true,
        isWideCompact: true,
        items: [
          SearchVehicleItem(image: BodyImages.atv, title: "ATV", onTap: () {}),
          SearchVehicleItem(
            image: BodyImages.threeWheels,
            title: "3 Wheels",
            onTap: () {},
          ),
          SearchVehicleItem(image: BodyImages.utv, title: "UTV", onTap: () {}),
        ],
      ),
      SearchVehicleGroup(
        title: "Recreation Vehicles Zone",
        statKey: "Service Motors",
        isComingSoon: true,
        isWideCompact: true,
        items: [
          SearchVehicleItem(
            image: BodyImages.jetWater,
            title: "Jet Water",
            onTap: () {},
          ),
          SearchVehicleItem(
            image: BodyImages.sightSeeing,
            title: "Sigh Seeing",
            onTap: () {},
          ),
          SearchVehicleItem(
            image: BodyImages.golfCart,
            title: "Golf Cart",
            onTap: () {},
          ),
        ],
      ),
      SearchVehicleGroup(
        title: "Heavy Vehicles Zone",
        statKey: "Heavy Motors",
        isComingSoon: true,
        isWideCompact: true,
        items: [
          SearchVehicleItem(
            image: BodyImages.truck,
            title: "Truck",
            onTap: () {},
          ),
          SearchVehicleItem(
            image: BodyImages.trailer,
            title: "Trailer",
            onTap: () {},
          ),
          SearchVehicleItem(
            image: BodyImages.equipment,
            title: "Equipment",
            onTap: () {},
          ),
        ],
      ),
    ];
  }

  Widget _buildTabletThreeRowGrid(
    List<SearchVehicleItem> items, {
    bool isComingSoon = false,
  }) {
    final row1 = items.sublist(0, 5);
    final pickItem = items[10];
    final row3 = items.sublist(5, 10);

    Widget buildRow(List<SearchVehicleItem> row) => Padding(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 1.h),
      child: Row(
        children: row
            .map<Widget>(
              (item) => Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 3.w),
                  child: _buildWideItemCard(item, isComingSoon: isComingSoon),
                ),
              ),
            )
            .toList(),
      ),
    );

    return Column(
      children: [
        Expanded(flex: 3, child: buildRow(row1)),
        Expanded(flex: 2, child: buildRow([pickItem])),
        Expanded(flex: 3, child: buildRow(row3)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final groups = _buildGroups();

    return SafeArea(
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        bottomNavigationBar:
            BlocConsumer<SearchBodyCategoryCubit, SearchBodyCategoryState>(
              listener: (context, state) {
                if (state is SearchBodyCategoryError) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(state.message)));
                } else if (state is SearchBodyCategorySuccess) {
                  Navigator.pop(context, state.posts);
                }
              },
              builder: (context, state) {
                return Padding(
                  padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 12.h),
                  child: Row(
                    children: [
                      Expanded(
                        child: AppTextButton(
                          backgroundColor: ColorsManager.deepGold(context),
                          buttonText: state is SearchBodyCategoryLoading
                              ? S.of(context).loadingDots
                              : state is SearchBodyCategorySuccess
                              ? S
                                    .of(context)
                                    .showResultsWithCount(state.posts.length)
                              : S.of(context).showResults,
                          textStyle: TextStyles.font16WhiteSemiBold(context),
                          onPressed: () {
                            if (selectedCategories.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    S
                                        .of(context)
                                        .pleaseSelectAtLeastOneCategory,
                                  ),
                                ),
                              );
                              return;
                            }

                            context
                                .read<SearchBodyCategoryCubit>()
                                .searchPostsByBodyCategoriesWithFilters(
                                  bodyCategories: selectedCategories,
                                  userId: (uId != null && uId!.isNotEmpty)
                                      ? uId!
                                      : guestUserId ?? "",
                                  businessGate: sortBusinessGate ?? 'Sell',
                                  conditionMotor: sortConditionMotor ?? 'New',
                                  mainCategoryId: sortMiancat,
                                  subCategoryId: sortSubcat,
                                );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Column(
                children: [
                  Padding(
                    padding: EdgeInsets.only(right: 18.w),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back_ios_new),
                        ),
                        const SizedBox(child: DamarotaAppBarLogo()),
                        const Spacer(),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: _kGradient),
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Text(
                            S.of(context).motorWorld,
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 11.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(
                      right: 12.w,
                      left: 12.w,
                      bottom: 4.h,
                      // horizontal: 12.w,
                      // vertical: 4.h,
                    ),
                    child: BlocBuilder<CategoryCubit, CategoryState>(
                      builder: (context, state) {
                        int totalPosts = 0;
                        if (state is CategoryLoaded) {
                          totalPosts = state.countPosts;
                        }
                        return Center(
                          child: AutoSizeText.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text:
                                      '${S.of(context).exploreMotorWorldDamarota} ',
                                  style: TextStyles.font9_2BlackBold(context),
                                ),
                                TextSpan(
                                  text: "$totalPosts",
                                  style: TextStyle(
                                    foreground: ColorsManager.deepGoldPaint(
                                      context,
                                    ),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                TextSpan(
                                  text: ' ${S.of(context).ads}',
                                  style: TextStyles.font9_2BlackBold(context),
                                ),
                              ],
                            ),
                            style: TextStyle(fontSize: 10.sp),
                            maxLines: 1,
                            minFontSize: 8,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      },
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        ...groups
                            .map(
                              (g) => Expanded(
                                flex: g.isThreeRow ? 9 : 4,
                                child: _buildGroupSection(g),
                              ),
                            )
                            .toList(),
                        SizedBox(height: 12.h),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildGroupSection(SearchVehicleGroup group) {
    final isTablet = MediaQuery.of(context).size.shortestSide > 600;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(group.title, group.statKey),
          Expanded(
            child: isTablet && group.isThreeRow
                ? _buildTabletThreeRowGrid(
                    group.items,
                    isComingSoon: group.isComingSoon,
                  )
                : group.isThreeRow
                ? _buildThreeRowGrid(group.items)
                : group.isWideCompact
                ? _buildExpandedCompactRow(
                    group.items,
                    isComingSoon: group.isComingSoon,
                  )
                : _buildFullWidthRow(
                    group.items,
                    isComingSoon: group.isComingSoon,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, String statKey) {
    // ── Dark-mode fix: font12BlackBold ships a hardcoded black color, so on
    // a dark background the last groups' titles were invisible. We now pick
    // the text (and underline) color based on the current brightness.
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark ? Colors.white : Colors.black;

    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 2.h, 12.w, 2.h),
      child: Row(
        children: [
          Container(
            width: 3.w,
            height: 10.h,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: _kGradient,
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(width: 4.w),
          Text(
            _translateZone(context, title),
            style: TextStyles.font12BlackBold(context).copyWith(
              fontSize: 10.sp,
              letterSpacing: 0.5,
              decoration: TextDecoration.underline,
              decorationThickness: 0.5,
              color: titleColor,
              decorationColor: titleColor,
            ),
          ),
          const Spacer(),
          BlocBuilder<SearchBodyCategoryCubit, SearchBodyCategoryState>(
            buildWhen: (_, cur) => cur is SearchMotorWordStatsSuccess,
            builder: (context, state) {
              if (state is SearchMotorWordStatsSuccess) {
                final count = state.statistics[statKey] ?? 0;
                return Container(
                  padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.h),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: _kGradient),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    "$count",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 8.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              }
              return const SizedBox();
            },
          ),
        ],
      ),
    );
  }

  /// Commercial Vehicles Zone AND row 1 of Light and Medium Motors share this
  /// exact builder — same "name under image" card, laid out with Expanded so
  /// the row fills the full page width. Because both sections call this same
  /// function, their per-category container width AND height always stay in
  /// sync automatically.
  Widget _buildExpandedCompactRow(
    List<SearchVehicleItem> items, {
    bool isComingSoon = false,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 1.h),
      child: Row(
        children: items
            .map(
              (item) => Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 3.w),
                  child: _buildItemCard(
                    item,
                    isComingSoon: isComingSoon,
                    expand: true,
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  /// All other sections (and the middle row of Light and Medium Motors —
  /// Pick up, alone): large rectangles that together span the full page
  /// width, with the category name placed next to the icon. Items always
  /// expand evenly (Expanded) to fill the row; if a label is too long to fit
  /// on one line at the resulting width, it truncates with an ellipsis
  /// instead of requiring a horizontal scroll.
  Widget _buildFullWidthRow(
    List<SearchVehicleItem> items, {
    bool isComingSoon = false,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 1.h),
      child: Row(
        children: items
            .map(
              (item) => Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 3.w),
                  child: _buildWideItemCard(item, isComingSoon: isComingSoon),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildWideItemCard(
    SearchVehicleItem item, {
    bool isComingSoon = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSelected = selectedCategories.contains(item.title);

    return GestureDetector(
      onTap: isComingSoon
          ? () {
              Constants.showToast(
                color: ColorsManager.softGold(context),
                msg: S.of(context).categoryComingSoonToast,
                context: context,
              );
            }
          : item.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        constraints: BoxConstraints(minHeight: 52.h),
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(colors: _kGradient)
              : null,
          color: isSelected
              ? null
              : (isComingSoon
                    ? ColorsManager.lightGray(context)
                    : (isDark ? const Color(0xFF2A2A2A) : Colors.white)),
          borderRadius: BorderRadius.circular(6.r),
          border: (isComingSoon || isSelected)
              ? null
              : Border.all(
                  color: const Color(0xFFD2B095).withValues(alpha: 0.5),
                  width: 0.8,
                ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFFA67F62).withValues(alpha: 0.35),
                    blurRadius: 6.r,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 50.w,
              height: 42.h,
              child: ImageBodyTypeItem(
                imagePath: item.image,
                imageWidth: 50.w,
                imageHeight: 42.h,
                color: isSelected ? Colors.black : null,
              ),
            ),
            SizedBox(width: 8.w),
            Flexible(
              child: AutoSizeText(
                _translateVehicleTitle(context, item.title),
                textAlign: TextAlign.start,
                maxLines: 1,
                minFontSize: 11,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  color: isComingSoon
                      ? Colors
                            .black87 // تباين واضح مع الخلفية الرمادية الفاتحة سواء لايت أو دارك
                      : (isSelected
                            ? Colors.black
                            : Theme.of(context).textTheme.bodyMedium?.color),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Light and Medium Motors — 3 rows, same layout as category_car_screen:
  /// Row 1 (5 items) and row 3 (5 items) use the compact "name under image"
  /// card expanded to fill the row width; the middle row is Pick up alone,
  /// styled like Classic Cars (full width).
  Widget _buildThreeRowGrid(List<SearchVehicleItem> items) {
    final row1 = items.sublist(0, 5);
    final pickItem = items[10];
    final row3 = items.sublist(5, 10);

    return Column(
      children: [
        Expanded(flex: 3, child: _buildExpandedCompactRow(row1)),
        Expanded(flex: 3, child: _buildFullWidthRow([pickItem])),
        Expanded(flex: 3, child: _buildExpandedCompactRow(row3)),
      ],
    );
  }

  Widget _buildItemCard(
    SearchVehicleItem item, {
    bool isComingSoon = false,
    bool expand = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSelected = selectedCategories.contains(item.title);

    final double cardWidth = 74.w;
    final double cardHeight = 78.h;

    return GestureDetector(
      onTap: isComingSoon
          ? () {
              Constants.showToast(
                color: ColorsManager.softGold(context),
                msg: S.of(context).categoryComingSoonToast,
                context: context,
              );
            }
          : item.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: expand ? null : cardWidth,
        height: cardHeight,
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(colors: _kGradient)
              : null,
          color: isSelected
              ? null
              : (isComingSoon
                    ? ColorsManager.lightGray(context)
                    : (isDark ? const Color(0xFF2A2A2A) : Colors.white)),
          borderRadius: BorderRadius.circular(4.r),
          border: (isComingSoon || isSelected)
              ? null
              : Border.all(
                  color: const Color(0xFFD2B095).withValues(alpha: 0.5),
                  width: 0.8,
                ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFFA67F62).withValues(alpha: 0.35),
                    blurRadius: 6.r,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
                child: ImageBodyTypeItem(
                  imagePath: item.image,
                  color: isSelected ? Colors.black : null,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 2, left: 1, right: 1),
              child: Text(
                _translateVehicleTitle(context, item.title),
                textAlign: TextAlign.center,
                maxLines: 2,
                softWrap: true,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 8.sp,
                  fontWeight: FontWeight.w600,
                  color: isComingSoon
                      ? Colors.black87
                      : (isSelected
                            ? Colors.black
                            : Theme.of(context).textTheme.bodyMedium?.color),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
