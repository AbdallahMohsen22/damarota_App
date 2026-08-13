import 'package:auto_size_text/auto_size_text.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/core/widgets/ask_damarota_button.dart';
import 'package:damarota_new/features/post_plate_jobs_form/add/add_post_screen.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/widget/add_screens_widgets/car_body_type_item.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:damarota_new/core/shared_constants.dart';
import '../../../../../../core/GeneralService/maincatbyname.dart';
import '../../../../../../core/data/local_categories_data.dart';
import '../../../../../../core/cache_helper.dart';
import '../../../../../../core/helpers/BodyImages.dart';
import '../../../../../../core/widgets/damarota_logo.dart';
import '../../../../../posts/variable/add&update.dart';
import 'cubit/categorycar_cubit.dart';
import 'package:damarota_new/generated/l10n.dart';

const _kGradient = [Color(0xFFD2B095), Color(0xFFB49076), Color(0xFFA67F62)];

// ── Data classes (mirror SearchVehicleItem / SearchVehicleGroup) ──────────────

class _VehicleItem {
  final String image;
  final String title;
  final VoidCallback onTap;
  const _VehicleItem({
    required this.image,
    required this.title,
    required this.onTap,
  });
}

class _VehicleGroup {
  final String title;
  final String statKey;
  final List<_VehicleItem> items;
  // Light & Medium Vehicles Zone: 3 rows — row 1 & row 3 are evenly spaced
  // Commercial-style rows, row 2 (the middle) is a single full-width
  // category (Pick up) styled like Classic Cars.
  final bool isThreeRow;
  final bool isComingSoon;
  // Commercial Vehicles Zone keeps the "name under image" card style but the
  // cards expand to fill the row width instead of the small compact style.
  // NOTE: this is the exact same builder used for row 1 of the Light &
  // Medium Vehicles Zone, so their container widths/heights stay in sync.
  final bool isWideCompact;
  const _VehicleGroup({
    required this.title,
    required this.statKey,
    required this.items,
    this.isThreeRow = false,
    this.isComingSoon = false,
    this.isWideCompact = false,
  });
}

// ── Screen ────────────────────────────────────────────────────────────────────

class CategoryCarScreen extends StatefulWidget {
  CategoryCarScreen({Key? key}) : super(key: key);

  @override
  State<CategoryCarScreen> createState() => _CategoryCarScreenState();
}

class _CategoryCarScreenState extends State<CategoryCarScreen> {
  int? _mainCategoryId;
  int? _subCategoryId;
  bool _isrental = false;

  // Row 1 of Light & Medium Vehicles Zone (Pick up now lives alone in row 2, the middle row).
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
    'assets/images/MotorWorldGray/Medium/2/Limousine .PNG',
  ];

  final List<String> titles1 = ["Micro", "Hatch", "CUV", "MPV", "SUV"];

  final List<String> titles2 = [
    "Coupe",
    "Convertible",
    "Sedan",
    "Station",
    "Limousine",
  ];

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final mainCategoryName = GlobalCacheHelper.getData('profileBusinessCity');
    final subCategoryName = GlobalCacheHelper.getData('profileBusinessZone');

    final service = MainCategorynameService(Dio());
    final ids = await service.getCategoryIdsByNames(
      mainCategoryName: mainCategoryName ?? '',
      subCategoryName: subCategoryName,
    );

    if (ids != null) {
      _mainCategoryId = ids['mainCategoryId'];
      _subCategoryId = ids['subCategoryId'];
    } else {
      _mainCategoryId = LocalCategoriesData.getMainCategoryIdByName(
        mainCategoryName ?? '',
      );
      String normalizedSub = (subCategoryName ?? '').trim();
      if (normalizedSub.toLowerCase().endsWith(' zone')) {
        normalizedSub = normalizedSub
            .substring(0, normalizedSub.length - 5)
            .trim();
      }
      if (_mainCategoryId != null) {
        _subCategoryId = LocalCategoriesData.getSubCategoryIdByNames(
          mainCategoryName ?? '',
          normalizedSub,
        );
      }
      debugPrint(
        '📋 CategoryCar fallback: mainId=$_mainCategoryId subId=$_subCategoryId',
      );
    }

    if (_mainCategoryId != null) {
      if (_mainCategoryId == 2) _isrental = true;
      context.read<CategoryCarAddCubit>().fetchPostCountByMotorWord(
        businessGate: _isrental ? 'Rental' : (profileBusinessGate ?? 'Sell'),
        conditionMotor: profileBusinessActivity1 ?? 'New',
        mainCategoryId: _mainCategoryId ?? 1,
        subCategoryId: _subCategoryId ?? 1,
      );
    }
  }

  // ── Translation helpers: business-logic values stay English, only display text is localized ──
  String _translateZone(BuildContext context, String title) {
    switch (title) {
      case "High Performance Cars Zone":
        return S.of(context).zoneHighPerformance;
      case "Old Vehicles Zone":
        return S.of(context).zoneOld;
      case "Light & Medium Vehicles Zone":
        return S.of(context).zoneLightMediumVehicles;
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

  // ── Build groups list ─────────────────────────────────────────────────────

  List<_VehicleGroup> _buildGroups() {
    void go(String bodyType, String motorWorld) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              AddPostScreenNew(bodyType: bodyType, motorWorld: motorWorld),
        ),
      );
      postMotorWorld = motorWorld;
      bodyType = bodyType;
    }

    return [
      _VehicleGroup(
        title: "High Performance Cars Zone",
        statKey: "High performance Motors",
        items: [
          _VehicleItem(
            image: BodyImages.superSport,
            title: "Super Sport",
            onTap: () {
              Navigator.pop(context);
              go("Super Sport", "High performance Motors");
            },
          ),
          _VehicleItem(
            image: BodyImages.grandTourer,
            title: "Grand Tourer",
            onTap: () => go("Grand Tourer", "High performance Motors"),
          ),
        ],
      ),
      _VehicleGroup(
        title: "Old Vehicles Zone",
        statKey: "Old Motors",
        items: [
          _VehicleItem(
            image: BodyImages.classicCar,
            title: "Classic Cars",
            onTap: () => go("Classic Cars", "Old Motors"),
          ),
        ],
      ),
      _VehicleGroup(
        title: "Light & Medium Vehicles Zone",
        statKey: "Light and Medium Motors",
        isThreeRow: true,
        items: [
          // Row 1 (5 items) — laid out like Commercial's containers.
          ...List.generate(
            images1.length,
            (i) => _VehicleItem(
              image: images1[i],
              title: titles1[i],
              onTap: () => go(titles1[i], "Light and Medium Motors"),
            ),
          ),
          // Row 3 (5 items) — laid out like Commercial's containers, same as row 1.
          ...List.generate(
            images2.length,
            (i) => _VehicleItem(
              image: images2[i],
              title: titles2[i],
              onTap: () => go(titles2[i], "Light and Medium Motors"),
            ),
          ),
          // Displayed as row 2 (middle) — Pick up alone, styled like Classic Cars (full width).
          _VehicleItem(
            image: BodyImages.pickup,
            title: "Pick",
            onTap: () => go("Pick", "Light and Medium Motors"),
          ),
        ],
      ),
      _VehicleGroup(
        title: "Commercial Vehicles Zone",
        statKey: "Commercial Motors",
        isWideCompact: true,
        items: [
          _VehicleItem(
            image: BodyImages.minivan,
            title: "Minivan",
            onTap: () => go("Minivan", "Commercial Motors"),
          ),
          _VehicleItem(
            image: BodyImages.van,
            title: "Van",
            onTap: () => go("Van", "Commercial Motors"),
          ),
          _VehicleItem(
            image: BodyImages.caravan,
            title: "Caravan",
            onTap: () => go("Caravan", "Commercial Motors"),
          ),
          _VehicleItem(
            image: BodyImages.minibus,
            title: "Minibus",
            onTap: () => go("Minibus", "Commercial Motors"),
          ),
          _VehicleItem(
            image: BodyImages.bus,
            title: "Bus",
            onTap: () => go("Bus", "Commercial Motors"),
          ),
        ],
      ),
      _VehicleGroup(
        title: "Special Vehicles Zone",
        statKey: "Special Motors",
        items: [
          _VehicleItem(
            image: BodyImages.specialPurpose,
            title: "Special Purpose",
            onTap: () => go("Special Purpose", "Special Motors"),
          ),
          _VehicleItem(
            image: BodyImages.ambulance,
            title: "Ambulance",
            onTap: () => go("Ambulance", "Special Motors"),
          ),
        ],
      ),
      _VehicleGroup(
        title: "Modified Vehicles Zone",
        statKey: "Custom Motors",
        items: [
          _VehicleItem(
            image: BodyImages.modifiedCar,
            title: "Modified Cars",
            onTap: () => go("Modified Cars", "Custom Motors"),
          ),
        ],
      ),
      _VehicleGroup(
        title: "Powersports Vehicles Zone",
        statKey: "Terrain Motors",
        isComingSoon: true,
        isWideCompact: true,
        items: [
          _VehicleItem(image: BodyImages.atv, title: "ATV", onTap: () {}),
          _VehicleItem(
            image: BodyImages.threeWheels,
            title: "3 Wheels",
            onTap: () {},
          ),
          _VehicleItem(image: BodyImages.utv, title: "UTV", onTap: () {}),
        ],
      ),
      _VehicleGroup(
        title: "Recreation Vehicles Zone",
        statKey: "Service Motors",
        isComingSoon: true,
        isWideCompact: true,
        items: [
          _VehicleItem(
            image: BodyImages.jetWater,
            title: "Jet Water",
            onTap: () {},
          ),
          _VehicleItem(
            image: BodyImages.sightSeeing,
            title: "Sigh Seeing",
            onTap: () {},
          ),
          _VehicleItem(
            image: BodyImages.golfCart,
            title: "Golf Cart",
            onTap: () {},
          ),
        ],
      ),
      _VehicleGroup(
        title: "Heavy Vehicles Zone",
        statKey: "Heavy Motors",
        isComingSoon: true,
        isWideCompact: true,
        items: [
          _VehicleItem(image: BodyImages.truck, title: "Truck", onTap: () {}),
          _VehicleItem(
            image: BodyImages.trailer,
            title: "Trailer",
            onTap: () {},
          ),
          _VehicleItem(
            image: BodyImages.equipment,
            title: "Equipment",
            onTap: () {},
          ),
        ],
      ),
    ];
  }

  Widget _buildTabletThreeRowGrid(
    List<_VehicleItem> items, {
    bool isComingSoon = false,
  }) {
    final row1 = items.sublist(0, 5);
    final pickItem = items[10];
    final row3 = items.sublist(5, 10);

    Widget buildRow(List<_VehicleItem> row) => Padding(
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

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final groups = _buildGroups();

    return SafeArea(
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,

        // ── Bottom bar: Let's Go + Ask Damarota ─────────────────────────────
        bottomNavigationBar: Container(
          padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 12.h),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFA67F62).withValues(alpha: 0.15),
                blurRadius: 12,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: _kGradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(10.r),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFA67F62).withValues(alpha: 0.4),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      Constants.showToast(
                        msg: S.of(context).categoryComingSoonToast,
                        color: ColorsManager.softGold(context),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      elevation: 0,
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                    child: Text(
                      S.of(context).letsGoButton,
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              AskDamarotaButton(phoneNumber: '971525081585', title: 'damarota'),
              SizedBox(width: 4.w),
            ],
          ),
        ),

        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Column(
                children: [
                  // ── App bar ───────────────────────────────────────────────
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

                  // ── Groups list ───────────────────────────────────────────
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

  // ── Section ───────────────────────────────────────────────────────────────

  Widget _buildGroupSection(_VehicleGroup group) {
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
            ),
          ),
          const Spacer(),
          BlocBuilder<CategoryCarAddCubit, CategoryCarState>(
            buildWhen: (_, cur) => cur is CategoryCarStatsSuccess,
            builder: (context, state) {
              if (state is CategoryCarStatsSuccess) {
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

  /// Commercial Vehicles Zone AND row 1 of Light & Medium Vehicles Zone share
  /// this exact builder — same "name under image" card, laid out with
  /// Expanded so the row fills the full page width. Because both sections
  /// call this same function, their per-category container width AND height
  /// always stay in sync automatically.
  Widget _buildExpandedCompactRow(
    List<_VehicleItem> items, {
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

  /// All other sections (and the middle row of Light & Medium Vehicles Zone
  /// — Pick up, alone): large rectangles that together span the full page width, with the
  /// category name placed next to the icon. Items always expand evenly
  /// (Expanded) to fill the row; if a label is too long to fit on one line
  /// at the resulting width, it truncates with an ellipsis instead of
  /// requiring a horizontal scroll.
  Widget _buildFullWidthRow(
    List<_VehicleItem> items, {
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

  Widget _buildWideItemCard(_VehicleItem item, {bool isComingSoon = false}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: isComingSoon
          ? () => Constants.showToast(
              color: ColorsManager.softGold(context),
              msg: S.of(context).categoryComingSoonToast,
            )
          : item.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        constraints: BoxConstraints(minHeight: 52.h),
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: isComingSoon
              ? ColorsManager.lightGray(context)
              : (isDark ? const Color(0xFF2A2A2A) : Colors.white),
          borderRadius: BorderRadius.circular(6.r),
          border: isComingSoon
              ? null
              : Border.all(
                  color: const Color(0xFFD2B095).withValues(alpha: 0.5),
                  width: 0.8,
                ),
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
                color: Colors.black,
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
                  // color: isComingSoon
                  //     ? Colors.grey.shade600
                  //     : (Theme.of(context).textTheme.bodyMedium?.color),
                  color: isComingSoon
                      ? (isDark ? Colors.grey.shade400 : Colors.grey.shade600)
                      : (Theme.of(context).textTheme.bodyMedium?.color),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThreeRowGrid(List<_VehicleItem> items) {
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
    _VehicleItem item, {
    bool isComingSoon = false,
    bool expand = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final double cardWidth = 74.w;
    final double cardHeight = 78.h;
    return GestureDetector(
      onTap: isComingSoon
          ? () => Constants.showToast(
              msg: S.of(context).categoryComingSoonToast,
              color: ColorsManager.softGold(context),
            )
          : item.onTap,
      child: Container(
        width: expand ? null : cardWidth,
        height: cardHeight,
        decoration: BoxDecoration(
          color: isComingSoon
              ? ColorsManager.lightGray(context)
              : (isDark ? const Color(0xFF2A2A2A) : Colors.white),
          borderRadius: BorderRadius.circular(4.r),
          border: isComingSoon
              ? null
              : Border.all(
                  color: const Color(0xFFD2B095).withValues(alpha: 0.5),
                  width: 0.8,
                ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
                child: ImageBodyTypeItem(imagePath: item.image),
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
                      ? (isDark ? Colors.grey.shade400 : Colors.grey.shade600)
                      : (Theme.of(context).textTheme.bodyMedium?.color),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
