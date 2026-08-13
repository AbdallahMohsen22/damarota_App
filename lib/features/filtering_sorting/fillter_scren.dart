// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:damarota_new/core/helpers/custome_loader.dart';
// import 'package:damarota_new/core/helpers/spacing.dart';
// import 'package:damarota_new/core/shared_constants.dart';
// import 'package:damarota_new/core/theming/colors.dart';
// import 'package:damarota_new/core/theming/styles.dart';
// import 'package:damarota_new/core/widgets/mulituple_drob_down.dart';
// import 'package:damarota_new/features/filtering_sorting/sort_filter_variable.dart';
// import 'package:dio/dio.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:get/get.dart';
// import '../../core/networking/api_constants.dart';
// import '../../core/theming/gradientscolor.dart';
// import '../../core/widgets/damarota_logo.dart';
// import '../carMake/carMake_model.dart';
// import '../carMake/carMake_service.dart';
// import '../carModel/carModel_service.dart';
// import '../carTrim/carTrim_service.dart';
// import '../post/model/post_model.dart';
// import '../post_plate_jobs_form/data/post_form_constants.dart';
// import 'cubit/sorrting_cubit.dart';
// import 'package:damarota_new/generated/l10n.dart';

// class FilterScreen extends StatefulWidget {
//   final String? bodyType;
//   final String? motorWorld;
//   const FilterScreen({super.key, this.bodyType, this.motorWorld});

//   @override
//   State<FilterScreen> createState() => _FilterScreenState();
// }

// class _FilterScreenState extends State<FilterScreen> {
//   bool _priceTouched = false;

//   // Car Make/Model/Trim services
//   late final CarMakeService _carMakeService;
//   late final CarModelService _carModelService;
//   late final CarTrimService _carTrimService;

//   // Car Make/Model/Trim names loaded from API
//   List<String> _carMakeNames = [];
//   List<String> _carModelNames = [];
//   List<String> _carTrimNames = [];
//   bool _isLoadingCarMakes = false;
//   bool _isLoadingCarModels = false;
//   bool _isLoadingCarTrims = false;

//   // Car Make/Model raw data for ID lookups
//   List<dynamic> _carMakesRaw = [];
//   List<dynamic> _carModelsRaw = [];

//   // Price range
//   double _priceMin = 0;
//   double _priceMax = 10000000;
//   String _priceCurrency = 'AED';
//   static const double _maxPrice = 10000000;
//   static const double _aedToUsd = 1 / 3.67;

//   // Mileage range
//   double _mileageMin = 0;
//   double _mileageMax = 500000;
//   static const double _maxMileage = 500000;

//   bool get _isRental => sortMiancat == 2;
//   bool get _isDamage => sortConditionMotor == 'Damage';
//   bool get _isAuction => sortBusinessGate == 'Auction';
//   bool get _isAuctionUsed => _isAuction && sortConditionMotor == 'Used';
//   bool get _fuelIsElectric =>
//       sortFuel != null && sortFuel!.any((f) => f.toLowerCase() == 'electric');

//   // Payment Method: only for sellNew & sellUsed (web: paymentMethod: true)
//   bool get _showPaymentMethod => !_isRental && !_isDamage && !_isAuction;

//   // Warranty: sellNew, sellUsed, auctionUsed (web config)
//   bool get _showWarranty {
//     if (_isRental) return false;
//     if (_isDamage) return false;
//     if (_isAuctionUsed) return true;
//     if (!_isAuction && !_isDamage) return true;
//     return false;
//   }

//   // Damages: sellDamage, auctionUsed, auctionDamage (web: damages: true)
//   bool get _showDamages => _isDamage || _isAuctionUsed;

//   // Primary/Secondary Damage: hidden for auctionUsed (web: showPrimarySecondaryDamage: false)
//   bool get _showPrimarySecondary => _showDamages && !_isAuctionUsed;

//   // Subscriber type options per section (matching web)
//   List<String> get _subscriberTypeOptions {
//     if (_isRental) return ['Owner', 'Company', 'Office', 'Broker'];
//     if (_isAuction) return ['Company'];
//     if (_isDamage) return ['Owner', 'Company', 'Dealer', 'Trader', 'Broker'];
//     // sellNew & sellUsed
//     return ['Owner', 'Company', 'Show room', 'Dealer', 'Trader', 'Broker'];
//   }

//   @override
//   void initState() {
//     super.initState();
//     _carMakeService = CarMakeService(Dio());
//     _carModelService = CarModelService();
//     _carTrimService = CarTrimService(Dio());

//     // Restore price/mileage from globals
//     _priceMin = globalsortminprice ?? 0;
//     _priceMax = globalsortmaxprice ?? _maxPrice;

//     _loadCarMakes();
//   }

//   Future<void> _loadCarMakes() async {
//     setState(() => _isLoadingCarMakes = true);
//     try {
//       final makes = await _carMakeService.getCarMakes();
//       setState(() {
//         _carMakesRaw = makes;
//         _carMakeNames = makes
//             .map((m) => m.name ?? '')
//             .where((n) => n.isNotEmpty)
//             .toList();
//         _isLoadingCarMakes = false;
//       });
//     } catch (_) {
//       if (mounted) setState(() => _isLoadingCarMakes = false);
//     }
//   }

//   Future<void> _loadCarModels(String makeName) async {
//     setState(() {
//       _isLoadingCarModels = true;
//       _carModelNames = [];
//       _carTrimNames = [];
//     });
//     try {
//       final make = _carMakesRaw.firstWhereOrNull((m) => m.name == makeName);
//       if (make?.id != null) {
//         final models = await _carModelService.getCarModelsByMakeId(make!.id!);
//         setState(() {
//           _carModelsRaw = models;
//           _carModelNames = models
//               .map((m) => m.name ?? '')
//               .where((n) => n.isNotEmpty)
//               .toList();
//           _isLoadingCarModels = false;
//         });
//       } else {
//         setState(() => _isLoadingCarModels = false);
//       }
//     } catch (_) {
//       if (mounted) setState(() => _isLoadingCarModels = false);
//     }
//   }

//   Future<void> _loadCarTrims(String modelName) async {
//     setState(() {
//       _isLoadingCarTrims = true;
//       _carTrimNames = [];
//     });
//     try {
//       final model = _carModelsRaw.firstWhereOrNull((m) => m.name == modelName);
//       if (model?.id != null) {
//         final trims = await _carTrimService.getCarTrims(model!.id!);
//         setState(() {
//           _carTrimNames = trims
//               .map((t) => t.name ?? '')
//               .where((n) => n.isNotEmpty)
//               .toList();
//           _isLoadingCarTrims = false;
//         });
//       } else {
//         setState(() => _isLoadingCarTrims = false);
//       }
//     } catch (_) {
//       if (mounted) setState(() => _isLoadingCarTrims = false);
//     }
//   }

//   String _formatPrice(double value) {
//     final v = _priceCurrency == 'USD' ? value * _aedToUsd : value;
//     return v.round().toString().replaceAllMapped(
//       RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
//       (m) => '${m[1]},',
//     );
//   }

//   // Helper to build a section header
//   Widget _sectionHeader(String title) {
//     return Padding(
//       padding: EdgeInsets.only(left: 4.w, bottom: 8.h, top: 4.h),
//       child: Text(title, style: TextStyles.font14BlackBold(context)),
//     );
//   }

//   // Helper to build a section container
//   Widget _sectionContainer({required List<Widget> children}) {
//     return Container(
//       padding: EdgeInsets.all(12.w),
//       width: context.width,
//       decoration: BoxDecoration(
//         color: Theme.of(context).scaffoldBackgroundColor,
//         borderRadius: BorderRadius.circular(7),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: children,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (context) => SortingCubits(),
//       child: BlocConsumer<SortingCubits, SortingStates>(
//         listener: (context, state) {},
//         buildWhen: (previous, current) => previous != current,
//         builder: (context, state) {
//           SortingCubits cubit = SortingCubits.get(context);
//           return Scaffold(
//             backgroundColor: Theme.of(context).scaffoldBackgroundColor,
//             appBar: AppBar(
//               backgroundColor: Theme.of(context).scaffoldBackgroundColor,
//               centerTitle: false,
//               titleSpacing: -5.w,
//               automaticallyImplyLeading: false,
//               leadingWidth: 30.w,
//               leading: IconButton(
//                 icon: const Icon(Icons.arrow_back_ios_new),
//                 onPressed: () => Navigator.pop(context),
//               ),
//               title: const DamarotaAppBarLogo(),
//               actions: [
//                 Padding(
//                   padding: EdgeInsets.only(right: 18.w),
//                   child: Text(
//                     S.of(context).filterLabel,
//                     style: TextStyles.font16BlackBold(context),
//                   ),
//                 ),
//                 horizontalSpace(2),
//               ],
//             ),
//             bottomNavigationBar: Padding(
//               padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceAround,
//                 children: [
//                   InkWell(
//                     onTap: () {
//                       setState(() {
//                         resetFilters();
//                         _priceMin = 0;
//                         _priceMax = _maxPrice;
//                         _mileageMin = 0;
//                         _mileageMax = _maxMileage;
//                         _priceCurrency = 'AED';
//                         cubit.postList = null;
//                       });
//                       cubit.sortFilterAllField();
//                     },
//                     child: Container(
//                       width: context.width * 0.4,
//                       height: 40,
//                       decoration: BoxDecoration(
//                         color: Colors.transparent,
//                         borderRadius: BorderRadius.circular(8),
//                         border: Border.all(
//                           color: ColorsManager.deepGold(context),
//                           width: 1,
//                         ),
//                       ),
//                       child: Center(
//                         child: Text(
//                           S.of(context).clear,
//                           style: TextStyles.font13BlackBold(context),
//                         ),
//                       ),
//                     ),
//                   ),
//                   InkWell(
//                     onTap: () async {
//                       globalsortminprice = _priceMin;
//                       globalsortmaxprice = _priceMax;

//                       await cubit.sortFilterAllField();
//                       final List<Post> filteredPosts = cubit.postList ?? [];

//                       if (filteredPosts.isEmpty) {
//                         Constants.showToast(msg: S.of(context).noResultsToShow);
//                         return;
//                       }

//                       Navigator.pop(context, filteredPosts);
//                     },
//                     child: Container(
//                       height: 40,
//                       width: context.width * 0.4,
//                       decoration: BoxDecoration(
//                         gradient: GradientsManager.mainGoldGradient(context),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: Center(
//                         child: state is PostsLoading
//                             ? const Loader()
//                             : Text(
//                                 S
//                                     .of(context)
//                                     .showResultsWithCount(
//                                       cubit.postList?.length ?? 0,
//                                     ),
//                                 style: TextStyles.font13WhiteBold(context),
//                               ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             body: Padding(
//               padding: EdgeInsets.symmetric(horizontal: 12.0.w),
//               child: SingleChildScrollView(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // ═══════════════════ 1. BRAND INFORMATION ═══════════════════
//                     _buildBrandSection(cubit),
//                     verticalSpace(12),

//                     // ═══════════════════ 2. PRICE INFORMATION ═══════════════════
//                     _buildPriceSection(cubit),
//                     verticalSpace(12),

//                     // ═══════════════════ 3. TECHNICAL INFORMATION ═══════════════════
//                     _buildTechnicalSection(cubit),
//                     verticalSpace(12),

//                     // ═══════════════════ 4. SPECIFICATION INFORMATION ═══════════════════
//                     _buildSpecificationSection(cubit),
//                     verticalSpace(12),

//                     // ═══════════════════ 5. HIGHLIGHTS INFORMATION ═══════════════════
//                     _buildHighlightsSection(cubit),
//                     verticalSpace(12),

//                     // ═══════════════════ 6. SUBSCRIBERS TYPE ═══════════════════
//                     _buildSubscribersSection(cubit),
//                     verticalSpace(20),
//                   ],
//                 ),
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }

//   // ═══════════════════════════════════════════════════════════════
//   // 1. BRAND INFORMATION
//   // ═══════════════════════════════════════════════════════════════
//   // Widget _buildBrandSection(SortingCubits cubit) {
//   //   return _sectionContainer(
//   //     children: [
//   //       _sectionHeader('Brand Information'),

//   //       // Car Make (from API)
//   //       _buildApiMultiSelect(
//   //         label: 'Car Make',
//   //         selectedValues: sortCarMake ?? [],
//   //         options: _carMakeNames,
//   //         isLoading: _isLoadingCarMakes,
//   //         onChanged: (values) {
//   //           setState(() => sortCarMake = values);
//   //           // Load car models for first selected make
//   //           if (values.isNotEmpty) {
//   //             _loadCarModels(values.first);
//   //           } else {
//   //             setState(() {
//   //               _carModelNames = [];
//   //               _carTrimNames = [];
//   //               sortCarModel = [];
//   //               sortCarTrim = [];
//   //             });
//   //           }
//   //         },
//   //       ),
//   //       verticalSpace(6),

//   //       // Car Model (from API, depends on Car Make)
//   //       _buildApiMultiSelect(
//   //         label: 'Car Model',
//   //         selectedValues: sortCarModel ?? [],
//   //         options: _carModelNames,
//   //         isLoading: _isLoadingCarModels,
//   //         isEnabled: (sortCarMake ?? []).isNotEmpty,
//   //         onChanged: (values) {
//   //           setState(() => sortCarModel = values);
//   //           if (values.isNotEmpty) {
//   //             _loadCarTrims(values.first);
//   //           } else {
//   //             setState(() {
//   //               _carTrimNames = [];
//   //               sortCarTrim = [];
//   //             });
//   //           }
//   //         },
//   //       ),
//   //       verticalSpace(6),

//   //       // Car Trim (from API, depends on Car Model)
//   //       _buildApiMultiSelect(
//   //         label: 'Car Trim',
//   //         selectedValues: sortCarTrim ?? [],
//   //         options: _carTrimNames,
//   //         isLoading: _isLoadingCarTrims,
//   //         isEnabled: (sortCarModel ?? []).isNotEmpty,
//   //         onChanged: (values) {
//   //           setState(() => sortCarTrim = values);
//   //         },
//   //       ),
//   //       verticalSpace(6),

//   //       // Model Year
//   //       MultipleDrobDown(
//   //         selectedValues: sortmodelyear ?? [],
//   //         label: S.of(context).modelYear,
//   //         options: cubit.modelYearList,
//   //         showSelectAll: true,
//   //         placeholder: 'Select Options',
//   //         onChanged: (values) {
//   //           setState(() => sortmodelyear = values);
//   //         },
//   //       ),
//   //     ],
//   //   );
//   // }

//   // ═══════════════════════════════════════════════════════════════
//   // 1. BRAND INFORMATION
//   // ═══════════════════════════════════════════════════════════════

//   Widget _buildBrandSection(SortingCubits cubit) {
//     return _sectionContainer(
//       children: [
//         _sectionHeader(S.of(context).brandInformation),

//         _buildCarMakeSelector(cubit),
//         verticalSpace(6),

//         _buildApiMultiSelect(
//           label: S.of(context).carModel,
//           selectedValues: sortCarModel ?? [],
//           options: _carModelNames,
//           isLoading: _isLoadingCarModels,
//           isEnabled: (sortCarMake ?? []).isNotEmpty,
//           onChanged: (values) {
//             setState(() => sortCarModel = values);
//             if (values.isNotEmpty) {
//               _loadCarTrims(values.first);
//             } else {
//               setState(() {
//                 _carTrimNames = [];
//                 sortCarTrim = [];
//               });
//             }
//             cubit.sortFilterAllField();
//           },
//         ),
//         verticalSpace(6),

//         _buildApiMultiSelect(
//           label: S.of(context).carTrim,
//           selectedValues: sortCarTrim ?? [],
//           options: _carTrimNames,
//           isLoading: _isLoadingCarTrims,
//           isEnabled: (sortCarModel ?? []).isNotEmpty,
//           onChanged: (values) {
//             setState(() => sortCarTrim = values);
//             cubit.sortFilterAllField();
//           },
//         ),
//         verticalSpace(6),

//         MultipleDrobDown(
//           selectedValues: sortmodelyear ?? [],
//           label: S.of(context).modelYear,
//           options: cubit.modelYearList,
//           showSelectAll: true,
//           placeholder: S.of(context).selectOptions,
//           onChanged: (values) {
//             setState(() => sortmodelyear = values);
//             cubit.sortFilterAllField();
//           },
//         ),
//       ],
//     );
//   }

//   // ═══════════════════════════════════════════════════════════════
//   // Car Make selector widget
//   // ═══════════════════════════════════════════════════════════════
//   Widget _buildCarMakeSelector(SortingCubits cubit) {
//     final selected = sortCarMake ?? [];
//     final displayText = selected.isEmpty
//         ? S.of(context).selectOptions
//         : selected.join(', ');

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Padding(
//           padding: EdgeInsets.only(left: 4.w, bottom: 4.h),
//           child: Text(
//             S.of(context).carMake,
//             style: TextStyles.font14LightGrayRegular(context),
//           ),
//         ),
//         InkWell(
//           onTap: _isLoadingCarMakes
//               ? null
//               : () => _showCarMakeBottomSheet(cubit),
//           child: InputDecorator(
//             decoration: InputDecoration(
//               isDense: true,
//               contentPadding: EdgeInsets.symmetric(
//                 horizontal: 20.w,
//                 vertical: 12.h,
//               ),
//               enabledBorder: OutlineInputBorder(
//                 borderSide: BorderSide(
//                   color: ColorsManager.lighterGray(context),
//                   width: 1.3,
//                 ),
//                 borderRadius: BorderRadius.circular(7),
//               ),
//               focusedBorder: OutlineInputBorder(
//                 borderSide: BorderSide(
//                   color: ColorsManager.deepGold(context),
//                   width: 1.3,
//                 ),
//                 borderRadius: BorderRadius.circular(7),
//               ),
//               fillColor: ColorsManager.moreLightGray(context),
//               filled: true,
//             ),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: _isLoadingCarMakes
//                       ? Text(
//                           S.of(context).loadingDots,
//                           style: TextStyles.font14LightGrayRegular(context),
//                         )
//                       : Text(
//                           displayText,
//                           style: selected.isEmpty
//                               ? TextStyles.font14LightGrayRegular(context)
//                               : TextStyles.font14DarkBlueMedium(context),
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                 ),
//                 if (_isLoadingCarMakes)
//                   SizedBox(
//                     width: 18.w,
//                     height: 18.h,
//                     child: CircularProgressIndicator(
//                       strokeWidth: 2,
//                       color: ColorsManager.deepGold(context),
//                     ),
//                   )
//                 else
//                   Icon(
//                     Icons.arrow_drop_down,
//                     color: ColorsManager.lighterGray(context),
//                   ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   void _showCarMakeBottomSheet(SortingCubits cubit) {
//     final List<CarMake> allMakes = List<CarMake>.from(_carMakesRaw);
//     List<CarMake> filtered = [...allMakes];

//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (ctx) {
//         return StatefulBuilder(
//           builder: (ctx, setStateBS) {
//             return FractionallySizedBox(
//               heightFactor: 0.8,
//               child: Padding(
//                 padding: const EdgeInsets.all(16.0),
//                 child: Column(
//                   children: [
//                     TextField(
//                       decoration: InputDecoration(
//                         hintText: S.of(context).searchCarMake,
//                         prefixIcon: const Icon(Icons.search),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                       ),
//                       onChanged: (query) {
//                         setStateBS(() {
//                           filtered = allMakes
//                               .where(
//                                 (m) => (m.name ?? '').toLowerCase().contains(
//                                   query.toLowerCase(),
//                                 ),
//                               )
//                               .toList();
//                         });
//                       },
//                     ),
//                     const SizedBox(height: 16),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         GestureDetector(
//                           onTap: () {
//                             final allNames = allMakes
//                                 .map((m) => m.name ?? '')
//                                 .where((n) => n.isNotEmpty)
//                                 .toList();
//                             setState(() => sortCarMake = allNames);
//                             setStateBS(() {});
//                             _loadCarModels(allNames.first);
//                           },
//                           child: Text(
//                             S.of(context).selectAll,
//                             style: TextStyle(
//                               foreground: ColorsManager.deepGoldPaint(context),
//                               fontSize: 12.sp,
//                               fontWeight: FontWeight.w500,
//                             ),
//                           ),
//                         ),
//                         GestureDetector(
//                           onTap: () {
//                             setState(() {
//                               sortCarMake = [];
//                               sortCarModel = [];
//                               sortCarTrim = [];
//                               _carModelNames = [];
//                               _carTrimNames = [];
//                             });
//                             setStateBS(() {});
//                           },
//                           child: Text(
//                             S.of(context).clear,
//                             style: TextStyle(
//                               color: Colors.grey,
//                               fontSize: 12.sp,
//                               fontWeight: FontWeight.w500,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 8),
//                     const Divider(height: 1),
//                     Expanded(
//                       child: ListView.builder(
//                         itemCount: filtered.length,
//                         itemBuilder: (ctx, index) {
//                           final carMake = filtered[index];
//                           final isSelected = (sortCarMake ?? []).contains(
//                             carMake.name,
//                           );

//                           return InkWell(
//                             onTap: () {
//                               final name = carMake.name ?? '';
//                               if (name.isEmpty) return;
//                               setState(() {
//                                 final current = List<String>.from(
//                                   sortCarMake ?? [],
//                                 );
//                                 if (current.contains(name)) {
//                                   current.remove(name);
//                                 } else {
//                                   current.add(name);
//                                 }
//                                 sortCarMake = current;
//                                 sortCarModel = [];
//                                 sortCarTrim = [];
//                                 _carModelNames = [];
//                                 _carTrimNames = [];
//                               });
//                               setStateBS(() {});
//                               if ((sortCarMake ?? []).isNotEmpty) {
//                                 _loadCarModels((sortCarMake ?? []).first);
//                               }
//                             },
//                             child: Padding(
//                               padding: EdgeInsets.symmetric(
//                                 horizontal: 4.w,
//                                 vertical: 6.h,
//                               ),
//                               child: Row(
//                                 children: [
//                                   SizedBox(
//                                     width: 32,
//                                     height: 32,
//                                     child:
//                                         carMake.image != null &&
//                                             carMake.image!.isNotEmpty
//                                         ? CachedNetworkImage(
//                                             imageUrl:
//                                                 '${ApiConstants.imageApi}${carMake.image}',
//                                             width: 32,
//                                             height: 32,
//                                             fit: BoxFit.contain,
//                                             placeholder: (_, __) =>
//                                                 const Center(
//                                                   child:
//                                                       CircularProgressIndicator(
//                                                         strokeWidth: 1.5,
//                                                       ),
//                                                 ),
//                                             errorWidget: (_, __, ___) =>
//                                                 const Icon(
//                                                   Icons.directions_car,
//                                                   size: 24,
//                                                 ),
//                                           )
//                                         : const Icon(
//                                             Icons.car_repair,
//                                             size: 24,
//                                           ),
//                                   ),
//                                   const SizedBox(width: 12),
//                                   Expanded(
//                                     child: Text(
//                                       carMake.name ??
//                                           S.of(context).unknownCarMake,
//                                       style: TextStyles.font14DarkBlueMedium(
//                                         context,
//                                       ),
//                                     ),
//                                   ),
//                                   SizedBox(
//                                     width: 20,
//                                     height: 20,
//                                     child: Checkbox(
//                                       value: isSelected,
//                                       activeColor: ColorsManager.deepGold(
//                                         context,
//                                       ),
//                                       shape: RoundedRectangleBorder(
//                                         borderRadius: BorderRadius.circular(3),
//                                       ),
//                                       side: BorderSide(
//                                         color: Colors.grey[400]!,
//                                       ),
//                                       onChanged: (_) {
//                                         final name = carMake.name ?? '';
//                                         if (name.isEmpty) return;
//                                         setState(() {
//                                           final current = List<String>.from(
//                                             sortCarMake ?? [],
//                                           );
//                                           if (current.contains(name)) {
//                                             current.remove(name);
//                                           } else {
//                                             current.add(name);
//                                           }
//                                           sortCarMake = current;
//                                           sortCarModel = [];
//                                           sortCarTrim = [];
//                                           _carModelNames = [];
//                                           _carTrimNames = [];
//                                         });
//                                         setStateBS(() {});
//                                         if ((sortCarMake ?? []).isNotEmpty) {
//                                           _loadCarModels(
//                                             (sortCarMake ?? []).first,
//                                           );
//                                         }
//                                       },
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           );
//                         },
//                       ),
//                     ),
//                     const Divider(height: 1),
//                     const SizedBox(height: 8),
//                     Container(
//                       width: double.infinity,
//                       height: 44.h,
//                       decoration: BoxDecoration(
//                         gradient: const LinearGradient(
//                           colors: [
//                             Color(0xFFD2B095),
//                             Color(0xFFB49076),
//                             Color(0xFFA67F62),
//                           ],
//                           begin: Alignment.topLeft,
//                           end: Alignment.bottomRight,
//                         ),
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                       child: ElevatedButton(
//                         onPressed: () {
//                           Navigator.pop(ctx);
//                           cubit.sortFilterAllField();
//                         },
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.transparent,
//                           shadowColor: Colors.transparent,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                         ),
//                         child: Text(
//                           S.of(context).confirmButton,
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontSize: 14.sp,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   // ═══════════════════════════════════════════════════════════════
//   // 2. PRICE INFORMATION
//   // ═══════════════════════════════════════════════════════════════
//   Widget _buildPriceSection(SortingCubits cubit) {
//     return _sectionContainer(
//       children: [
//         _sectionHeader(S.of(context).priceInformation),

//         if (_showPaymentMethod) ...[
//           MultipleDrobDown(
//             selectedValues: sortpaymentmethod ?? [],
//             label: S.of(context).paymentMethod,
//             options: cubit.PaymentMethodList,
//             showSelectAll: true,
//             placeholder: S.of(context).selectOptions,
//             onChanged: (values) {
//               setState(() => sortpaymentmethod = values);
//               cubit.sortFilterAllField();
//             },
//           ),
//           verticalSpace(6),
//         ],

//         if (_isRental) ...[
//           MultipleDrobDown(
//             selectedValues: sortRentType ?? [],
//             label: S.of(context).rentType,
//             options: cubit.rentTypelist,
//             showSelectAll: true,
//             placeholder: S.of(context).select,
//             onChanged: (values) {
//               setState(() => sortRentType = values);
//               cubit.sortFilterAllField();
//             },
//           ),
//           verticalSpace(6),
//         ],

//         Text(
//           _isAuction ? S.of(context).currentBid : S.of(context).price,
//           style: TextStyles.font14BlackBold(context),
//         ),
//         verticalSpace(6),

//         Row(
//           children: [
//             Radio<String>(
//               value: 'AED',
//               groupValue: _priceCurrency,
//               activeColor: ColorsManager.deepGold(context),
//               onChanged: (v) => setState(() {
//                 _priceCurrency = v!;
//               }),
//             ),
//             Text(S.of(context).aed),
//             horizontalSpace(12),
//             Radio<String>(
//               value: 'USD',
//               groupValue: _priceCurrency,
//               activeColor: ColorsManager.deepGold(context),
//               onChanged: (v) => setState(() {
//                 _priceCurrency = v!;
//               }),
//             ),
//             Text(S.of(context).usd),
//           ],
//         ),

//         Text(
//           '${S.of(context).fromLabel}: ${_formatPrice(_priceMin)} – ${S.of(context).toLabel}: ${_formatPrice(_priceMax)} $_priceCurrency',
//           style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
//         ),
//         verticalSpace(4),

//         SliderTheme(
//           data: SliderTheme.of(context).copyWith(
//             activeTrackColor: ColorsManager.deepGold(context),
//             thumbColor: ColorsManager.deepGold(context),
//             inactiveTrackColor: Colors.grey[300],
//           ),
//           child: Slider(
//             min: 0,
//             max: _maxPrice,
//             divisions: 100,
//             value: _priceMin.clamp(0, _maxPrice),
//             onChanged: (v) {
//               setState(() {
//                 _priceMin = v;
//                 if (_priceMin > _priceMax) _priceMax = _priceMin;
//               });
//             },
//             // 🔽 fire the API only when the user releases the thumb,
//             // not on every pixel of drag
//             onChangeEnd: (v) {
//               globalsortminprice = _priceMin;
//               globalsortmaxprice = _priceMax;
//               cubit.sortFilterAllField();
//             },
//           ),
//         ),
//         SliderTheme(
//           data: SliderTheme.of(context).copyWith(
//             activeTrackColor: ColorsManager.deepGold(context),
//             thumbColor: ColorsManager.deepGold(context),
//             inactiveTrackColor: Colors.grey[300],
//           ),
//           child: Slider(
//             min: 0,
//             max: _maxPrice,
//             divisions: 100,
//             value: _priceMax.clamp(0, _maxPrice),
//             onChanged: (v) {
//               setState(() {
//                 _priceMax = v;
//                 if (_priceMax < _priceMin) _priceMin = _priceMax;
//               });
//             },
//             onChangeEnd: (v) {
//               globalsortminprice = _priceMin;
//               globalsortmaxprice = _priceMax;
//               cubit.sortFilterAllField();
//             },
//           ),
//         ),
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Text(
//               '0',
//               style: TextStyle(fontSize: 11.sp, color: Colors.grey[500]),
//             ),
//             Text(
//               '${_formatPrice(_maxPrice)} $_priceCurrency',
//               style: TextStyle(fontSize: 11.sp, color: Colors.grey[500]),
//             ),
//           ],
//         ),
//       ],
//     );
//   }

//   // ═══════════════════════════════════════════════════════════════
//   // 3. TECHNICAL INFORMATION
//   // ═══════════════════════════════════════════════════════════════
//   Widget _buildTechnicalSection(SortingCubits cubit) {
//     return _sectionContainer(
//       children: [
//         _sectionHeader(S.of(context).technicalInformation),

//         if (!_isRental) ...[
//           MultipleDrobDown(
//             selectedValues: sortMillageKm ?? [],
//             label: S.of(context).kilometresMiles,
//             options: cubit.kilometresList,
//             showSelectAll: true,
//             placeholder: S.of(context).select,
//             onChanged: (values) {
//               setState(() => sortMillageKm = values);
//               cubit.sortFilterAllField();
//             },
//           ),
//           verticalSpace(6),
//         ],

//         if (!_isRental && sortConditionMotor != 'New') ...[
//           Text(
//             S.of(context).kiloMetres,
//             style: TextStyles.font14BlackBold(context),
//           ),
//           verticalSpace(4),
//           Text(
//             '${S.of(context).fromLabel}: ${_mileageMin.round().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')} – ${S.of(context).toLabel}: ${_mileageMax.round().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')} ${(sortMillageKm != null && sortMillageKm!.isNotEmpty) ? sortMillageKm!.first : 'Kms'}',
//             style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
//           ),
//           SliderTheme(
//             data: SliderTheme.of(context).copyWith(
//               activeTrackColor: ColorsManager.deepGold(context),
//               thumbColor: ColorsManager.deepGold(context),
//               inactiveTrackColor: Colors.grey[300],
//             ),
//             child: Slider(
//               min: 0,
//               max: _maxMileage,
//               // divisions: 100,
//               divisions: (_maxMileage / 1000).round(),
//               value: _mileageMin.clamp(0, _maxMileage),
//               onChanged: (v) {
//                 setState(() {
//                   _mileageMin = v;
//                   if (_mileageMin > _mileageMax) _mileageMax = _mileageMin;
//                   sortminkillo = _mileageMin.round().toString();
//                   sortmaxkillo = _mileageMax.round().toString();
//                 });
//               },
//               onChangeEnd: (v) => cubit.sortFilterAllField(),
//             ),
//           ),
//           SliderTheme(
//             data: SliderTheme.of(context).copyWith(
//               activeTrackColor: ColorsManager.deepGold(context),
//               thumbColor: ColorsManager.deepGold(context),
//               inactiveTrackColor: Colors.grey[300],
//             ),
//             child: Slider(
//               min: 0,
//               max: _maxMileage,
//               // divisions: 100,
//               divisions: (_maxMileage / 1000).round(),
//               value: _mileageMax.clamp(0, _maxMileage),
//               onChanged: (v) {
//                 setState(() {
//                   _mileageMax = v;
//                   if (_mileageMax < _mileageMin) _mileageMin = _mileageMax;
//                   sortminkillo = _mileageMin.round().toString();
//                   sortmaxkillo = _mileageMax.round().toString();
//                 });
//               },
//               onChangeEnd: (v) => cubit.sortFilterAllField(),
//             ),
//           ),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 '0',
//                 style: TextStyle(fontSize: 11.sp, color: Colors.grey[500]),
//               ),
//               Text(
//                 '${_maxMileage.round().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}',
//                 style: TextStyle(fontSize: 11.sp, color: Colors.grey[500]),
//               ),
//             ],
//           ),
//           verticalSpace(6),
//         ],

//         MultipleDrobDown(
//           selectedValues: sortFuel ?? [],
//           label: S.of(context).fuel,
//           options: cubit.fuelList,
//           showSelectAll: true,
//           placeholder: S.of(context).select,
//           onChanged: (values) {
//             setState(() => sortFuel = values);
//             cubit.sortFilterAllField();
//           },
//         ),
//         verticalSpace(6),

//         MultipleDrobDown(
//           selectedValues: sortTransmission ?? [],
//           label: S.of(context).transmission,
//           options: cubit.transmissionList,
//           showSelectAll: true,
//           placeholder: S.of(context).select,
//           onChanged: (values) {
//             setState(() => sortTransmission = values);
//             cubit.sortFilterAllField();
//           },
//         ),
//         verticalSpace(6),

//         MultipleDrobDown(
//           selectedValues: sortDriveSystem ?? [],
//           label: S.of(context).driveSystem,
//           options: cubit.driveSystemList,
//           showSelectAll: true,
//           placeholder: S.of(context).select,
//           onChanged: (values) {
//             setState(() => sortDriveSystem = values);
//             cubit.sortFilterAllField();
//           },
//         ),
//         verticalSpace(6),

//         if (!_fuelIsElectric) ...[
//           // MultipleDrobDown(
//           //   selectedValues: sortEngineAspirated ?? [],
//           //   label: S.of(context).engineAspirated,
//           //   options: cubit.engineAspiratedList,
//           //   showSelectAll: true,
//           //   placeholder: S.of(context).select,
//           //   onChanged: (values) {
//           //     setState(() => sortEngineAspirated = values);
//           //     cubit.sortFilterAllField();
//           //   },
//           // ),
//           // verticalSpace(6),

//           // MultipleDrobDown(
//           //   selectedValues: sortLitters ?? [],
//           //   label: S.of(context).litters,
//           //   options: cubit.filterLitersList,
//           //   showSelectAll: true,
//           //   placeholder: S.of(context).select,
//           //   onChanged: (values) {
//           //     setState(() => sortLitters = values);
//           //     cubit.sortFilterAllField();
//           //   },
//           // ),
//           // verticalSpace(6),
//           MultipleDrobDown(
//             selectedValues: sortCylinder ?? [],
//             label: S.of(context).cylinder,
//             options: cubit.cylinderList,
//             showSelectAll: true,
//             placeholder: S.of(context).select,
//             onChanged: (values) {
//               setState(() => sortCylinder = values);
//               cubit.sortFilterAllField();
//             },
//           ),
//         ],
//       ],
//     );
//   }

//   // ═══════════════════════════════════════════════════════════════
//   // 4. SPECIFICATION INFORMATION
//   // ═══════════════════════════════════════════════════════════════
//   Widget _buildSpecificationSection(SortingCubits cubit) {
//     return _sectionContainer(
//       children: [
//         _sectionHeader(S.of(context).specificationInformation),

//         if (!_isRental) ...[
//           MultipleDrobDown(
//             selectedValues: sortCarMakeOrigin ?? [],
//             label: S.of(context).carMakeOrigin,
//             options: cubit.carMakeOriginList,
//             showSelectAll: true,
//             placeholder: S.of(context).select,
//             onChanged: (values) {
//               setState(() => sortCarMakeOrigin = values);
//               cubit.sortFilterAllField();
//             },
//           ),
//           verticalSpace(6),

//           MultipleDrobDown(
//             selectedValues: sortRegionalSpecs ?? [],
//             label: S.of(context).regionalSpecs,
//             options: cubit.regionalSpecsList,
//             showSelectAll: true,
//             placeholder: S.of(context).select,
//             onChanged: (values) {
//               setState(() => sortRegionalSpecs = values);
//               cubit.sortFilterAllField();
//             },
//           ),
//           verticalSpace(6),
//         ],

//         MultipleDrobDown(
//           selectedValues: sortMotorWord ?? [],
//           label: S.of(context).motorWorld,
//           options: PostFormConstants.motorWorldList,
//           showSelectAll: true,
//           placeholder: S.of(context).select,
//           onChanged: (values) {
//             setState(() => sortMotorWord = values);
//             cubit.sortFilterAllField();
//           },
//         ),
//         verticalSpace(6),

//         MultipleDrobDown(
//           selectedValues: sortBodyCategory ?? [],
//           label: S.of(context).bodyType,
//           options: cubit.bodyTypeList,
//           showSelectAll: true,
//           placeholder: S.of(context).select,
//           onChanged: (values) {
//             setState(() => sortBodyCategory = values);
//             cubit.sortFilterAllField();
//           },
//         ),
//         verticalSpace(6),

//         MultipleDrobDown(
//           selectedValues: sortSpecsTrim ?? [],
//           label: S.of(context).specsTrim,
//           options: cubit.specsTrimList,
//           showSelectAll: true,
//           placeholder: S.of(context).select,
//           onChanged: (values) {
//             setState(() => sortSpecsTrim = values);
//             cubit.sortFilterAllField();
//           },
//         ),
//         verticalSpace(6),

//         MultipleDrobDown(
//           selectedValues: sortIntColor ?? [],
//           label: S.of(context).interiorColor,
//           options: cubit.IntColorList,
//           showSelectAll: true,
//           placeholder: S.of(context).select,
//           onChanged: (values) {
//             setState(() => sortIntColor = values);
//             cubit.sortFilterAllField();
//           },
//         ),
//         verticalSpace(6),

//         MultipleDrobDown(
//           selectedValues: sortExtColor ?? [],
//           label: S.of(context).exteriorColor,
//           options: cubit.ExtColorList,
//           showSelectAll: true,
//           placeholder: S.of(context).select,
//           onChanged: (values) {
//             setState(() => sortExtColor = values);
//             cubit.sortFilterAllField();
//           },
//         ),
//         verticalSpace(6),

//         if (!_isRental) ...[
//           MultipleDrobDown(
//             selectedValues: sortSteeringSide ?? [],
//             label: S.of(context).steeringSide,
//             options: cubit.steeringSideList,
//             showSelectAll: true,
//             placeholder: S.of(context).select,
//             onChanged: (values) {
//               setState(() => sortSteeringSide = values);
//               cubit.sortFilterAllField();
//             },
//           ),
//           verticalSpace(6),
//         ],

//         MultipleDrobDown(
//           selectedValues: sortDoors ?? [],
//           label: S.of(context).doors,
//           options: cubit.doorsList,
//           showSelectAll: true,
//           placeholder: S.of(context).select,
//           onChanged: (values) {
//             setState(() => sortDoors = values);
//             cubit.sortFilterAllField();
//           },
//         ),
//         verticalSpace(6),

//         MultipleDrobDown(
//           selectedValues: sortSeats ?? [],
//           label: S.of(context).seats,
//           options: cubit.seatsList,
//           showSelectAll: true,
//           placeholder: S.of(context).select,
//           onChanged: (values) {
//             setState(() => sortSeats = values);
//             cubit.sortFilterAllField();
//           },
//         ),
//         verticalSpace(6),

//         MultipleDrobDown(
//           selectedValues: sortSunRoof ?? [],
//           label: S.of(context).sunRoof,
//           options: cubit.sunRoofList,
//           showSelectAll: true,
//           placeholder: S.of(context).select,
//           onChanged: (values) {
//             setState(() => sortSunRoof = values);
//             cubit.sortFilterAllField();
//           },
//         ),
//         verticalSpace(6),

//         MultipleDrobDown(
//           selectedValues: sortConversionBody ?? [],
//           label: S.of(context).conversionBody,
//           options: cubit.ConversationBodyList,
//           showSelectAll: true,
//           placeholder: S.of(context).select,
//           onChanged: (values) {
//             setState(() => sortConversionBody = values);
//             cubit.sortFilterAllField();
//           },
//         ),
//       ],
//     );
//   }

//   // ═══════════════════════════════════════════════════════════════
//   // 5. HIGHLIGHTS INFORMATION
//   // ═══════════════════════════════════════════════════════════════
//   Widget _buildHighlightsSection(SortingCubits cubit) {
//     final bool showExport =
//         sortSellingUAEOnly != null &&
//         sortSellingUAEOnly!.any(
//           (s) => s.contains('Export') || s.contains('export'),
//         );

//     return _sectionContainer(
//       children: [
//         _sectionHeader(S.of(context).highlightsInformation),

//         MultipleDrobDown(
//           selectedValues: sortSubscriberCity ?? [],
//           label: S.of(context).locationMotor,
//           options: cityList,
//           showSelectAll: true,
//           placeholder: S.of(context).select,
//           onChanged: (values) {
//             setState(() => sortSubscriberCity = values);
//             cubit.sortFilterAllField();
//           },
//         ),
//         verticalSpace(6),

//         if (!_isRental) ...[
//           MultipleDrobDown(
//             selectedValues: sortSellingUAEOnly ?? [],
//             label: S.of(context).sellingCountry,
//             options: cubit.sellingCountryList,
//             showSelectAll: true,
//             placeholder: S.of(context).select,
//             onChanged: (values) {
//               setState(() => sortSellingUAEOnly = values);
//               cubit.sortFilterAllField();
//             },
//           ),
//           verticalSpace(6),
//         ],

//         if (!_isRental && showExport) ...[
//           MultipleDrobDown(
//             selectedValues: sortExportTo ?? [],
//             label: S.of(context).exportToSelectCountries,
//             options: PostFormConstants.exportCountryList,
//             showSelectAll: true,
//             placeholder: S.of(context).select,
//             onChanged: (values) {
//               setState(() => sortExportTo = values);
//               cubit.sortFilterAllField();
//             },
//           ),
//           verticalSpace(6),
//         ],

//         if (_showWarranty) ...[
//           MultipleDrobDown(
//             selectedValues: sortWarranty ?? [],
//             label: S.of(context).warranty,
//             options: cubit.warrantyList,
//             showSelectAll: true,
//             placeholder: S.of(context).select,
//             onChanged: (values) {
//               setState(() => sortWarranty = values);
//               cubit.sortFilterAllField();
//             },
//           ),
//           verticalSpace(6),
//         ],

//         if (_showDamages) ...[
//           // if (_showPrimarySecondary) ...[
//           // MultipleDrobDown(
//           //   selectedValues: sortPrimaryDamage ?? [],
//           //   label: S.of(context).primaryDamages,
//           //   options: cubit.primaryList,
//           //   showSelectAll: true,
//           //   placeholder: S.of(context).select,
//           //   onChanged: (values) {
//           //     setState(() => sortPrimaryDamage = values);
//           //     cubit.sortFilterAllField();
//           //   },
//           // ),
//           // verticalSpace(6),

//           // MultipleDrobDown(
//           //   selectedValues: sortSecondaryDamage ?? [],
//           //   label: S.of(context).secondaryDamages,
//           //   options: cubit.secondaryList,
//           //   showSelectAll: true,
//           //   placeholder: S.of(context).select,
//           //   onChanged: (values) {
//           //     setState(() => sortSecondaryDamage = values);
//           //     cubit.sortFilterAllField();
//           //   },
//           // ),
//           // verticalSpace(6),
//           // ],
//           MultipleDrobDown(
//             selectedValues: sortLossType ?? [],
//             label: S.of(context).lossType,
//             options: cubit.loseTypeList,
//             showSelectAll: true,
//             placeholder: S.of(context).select,
//             onChanged: (values) {
//               setState(() => sortLossType = values);
//               cubit.sortFilterAllField();
//             },
//           ),
//           verticalSpace(6),

//           MultipleDrobDown(
//             selectedValues: sortStart ?? [],
//             label: S.of(context).start,
//             options: cubit.y_n,
//             showSelectAll: true,
//             placeholder: S.of(context).select,
//             onChanged: (values) {
//               setState(() => sortStart = values);
//               cubit.sortFilterAllField();
//             },
//           ),
//           verticalSpace(6),

//           MultipleDrobDown(
//             selectedValues: sortSale ?? [],
//             label: S.of(context).saleDuc,
//             options: cubit.y_n,
//             showSelectAll: true,
//             placeholder: S.of(context).select,
//             onChanged: (values) {
//               setState(() => sortSale = values);
//               cubit.sortFilterAllField();
//             },
//           ),
//           verticalSpace(6),

//           MultipleDrobDown(
//             selectedValues: sortKeys ?? [],
//             label: S.of(context).keys,
//             options: cubit.y_n,
//             showSelectAll: true,
//             placeholder: S.of(context).select,
//             onChanged: (values) {
//               setState(() => sortKeys = values);
//               cubit.sortFilterAllField();
//             },
//           ),
//         ],
//       ],
//     );
//   }

//   // ═══════════════════════════════════════════════════════════════
//   // 6. SUBSCRIBERS TYPE
//   // ═══════════════════════════════════════════════════════════════
//   Widget _buildSubscribersSection(SortingCubits cubit) {
//     return _sectionContainer(
//       children: [
//         _sectionHeader(S.of(context).businessSubscriber),
//         MultipleDrobDown(
//           selectedValues: sortSubscriberType ?? [],
//           label: S.of(context).businessSubscriber,
//           options: _subscriberTypeOptions,
//           showSelectAll: true,
//           placeholder: S.of(context).selectOptions,
//           onChanged: (values) {
//             setState(() => sortSubscriberType = values);
//             cubit.sortFilterAllField();
//           },
//         ),
//       ],
//     );
//   }

//   // ═══════════════════════════════════════════════════════════════
//   // HELPER: API-loaded multi-select (Car Make/Model/Trim)
//   // ═══════════════════════════════════════════════════════════════
//   Widget _buildApiMultiSelect({
//     required String label,
//     required List<String> selectedValues,
//     required List<String> options,
//     required bool isLoading,
//     bool isEnabled = true,
//     required ValueChanged<List<String>> onChanged,
//   }) {
//     return MultipleDrobDown(
//       selectedValues: selectedValues,
//       label: label,
//       options: options,
//       isLoading: isLoading,
//       isEnabled: isEnabled,
//       showSelectAll: true,
//       placeholder: 'Select Options',
//       onChanged: onChanged,
//     );
//   }
// }

import 'package:cached_network_image/cached_network_image.dart';
import 'package:damarota_new/core/helpers/custome_loader.dart';
import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/core/widgets/mulituple_drob_down.dart';
import 'package:damarota_new/features/filtering_sorting/sort_filter_variable.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../core/networking/api_constants.dart';
import '../../core/theming/gradientscolor.dart';
import '../../core/widgets/damarota_logo.dart';
import '../carMake/carMake_model.dart';
import '../carMake/carMake_service.dart';
import '../carModel/carModel_service.dart';
import '../carTrim/carTrim_service.dart';
import '../post/model/post_model.dart';
import '../post_plate_jobs_form/data/post_form_constants.dart';
import 'cubit/sorrting_cubit.dart';
import 'package:damarota_new/generated/l10n.dart';

/// ✅ فورماتر بيضيف فاصلة الآلاف "لايف" أثناء الكتابة نفسها
class _ThousandsInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digitsOnly = newValue.text.replaceAll(',', '');
    if (digitsOnly.isEmpty) {
      return const TextEditingValue(text: '');
    }
    final formatted = digitsOnly.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class FilterScreen extends StatefulWidget {
  final String? bodyType;
  final String? motorWorld;
  const FilterScreen({super.key, this.bodyType, this.motorWorld});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  bool _priceTouched = false;

  // Car Make/Model/Trim services
  late final CarMakeService _carMakeService;
  late final CarModelService _carModelService;
  late final CarTrimService _carTrimService;

  // Car Make/Model/Trim names loaded from API
  List<String> _carMakeNames = [];
  List<String> _carModelNames = [];
  List<String> _carTrimNames = [];
  bool _isLoadingCarMakes = false;
  bool _isLoadingCarModels = false;
  bool _isLoadingCarTrims = false;

  // Car Make/Model raw data for ID lookups
  List<dynamic> _carMakesRaw = [];
  List<dynamic> _carModelsRaw = [];

  // Price range
  double _priceMin = 0;
  double _priceMax = 10000000;
  String _priceCurrency = 'AED';
  static const double _maxPrice = 10000000;
  static const double _aedToUsd = 1 / 3.67;

  // Mileage range
  double _mileageMin = 0;
  double _mileageMax = 500000;
  static const double _maxMileage = 500000;

  // تيكست فيلدز الميليج (Min / Max)
  final TextEditingController _mileageMinController = TextEditingController();
  final TextEditingController _mileageMaxController = TextEditingController();

  bool get _isRental => sortMiancat == 2;
  bool get _isDamage => sortConditionMotor == 'Damage';
  bool get _isAuction => sortBusinessGate == 'Auction';
  bool get _isAuctionUsed => _isAuction && sortConditionMotor == 'Used';
  bool get _fuelIsElectric =>
      sortFuel != null && sortFuel!.any((f) => f.toLowerCase() == 'electric');

  // Payment Method: only for sellNew & sellUsed (web: paymentMethod: true)
  bool get _showPaymentMethod => !_isRental && !_isDamage && !_isAuction;

  // Warranty: sellNew, sellUsed, auctionUsed (web config)
  bool get _showWarranty {
    if (_isRental) return false;
    if (_isDamage) return false;
    if (_isAuctionUsed) return true;
    if (!_isAuction && !_isDamage) return true;
    return false;
  }

  // Damages: sellDamage, auctionUsed, auctionDamage (web: damages: true)
  bool get _showDamages => _isDamage || _isAuctionUsed;

  // Primary/Secondary Damage: hidden for auctionUsed (web: showPrimarySecondaryDamage: false)
  bool get _showPrimarySecondary => _showDamages && !_isAuctionUsed;

  // Subscriber type options per section (matching web)
  // List<String> get _subscriberTypeOptions {
  //   if (_isRental) return ['Owner', 'Company', 'Office', 'Broker'];
  //   if (_isAuction) return ['Company'];
  //   if (_isDamage) return ['Owner', 'Company', 'Dealer', 'Trader', 'Broker'];
  //   // sellNew & sellUsed
  //   return ['Owner', 'Company', 'Show room', 'Dealer', 'Trader', 'Broker'];
  // }

  List<String> get _subscriberTypeOptions {
    if (_isRental) return ['Owner', 'Company', 'Office', 'Broker'];
    if (_isAuction) return ['Company'];
    if (_isDamage)
      return ['Owner', 'Company', 'Freelancer', 'Trader', 'Broker'];
    return ['Owner', 'Company', 'Show room', 'Freelancer', 'Trader', 'Broker'];
  }

  String _formatWithCommas(double value) {
    return value.round().toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
  }

  double? _parseMileageInput(String value) {
    final sanitized = value.replaceAll(',', '').trim();
    if (sanitized.isEmpty) return null;
    return double.tryParse(sanitized);
  }

  @override
  void initState() {
    super.initState();
    _carMakeService = CarMakeService(Dio());
    _carModelService = CarModelService();
    _carTrimService = CarTrimService(Dio());

    // Restore price/mileage from globals
    _priceMin = globalsortminprice ?? 0;
    _priceMax = globalsortmaxprice ?? _maxPrice;

    _mileageMin = double.tryParse(sortminkillo ?? '') ?? 0;
    _mileageMax = double.tryParse(sortmaxkillo ?? '') ?? _maxMileage;
    _mileageMinController.text = _formatWithCommas(_mileageMin);
    _mileageMaxController.text = _formatWithCommas(_mileageMax);

    _loadCarMakes();
  }

  @override
  void dispose() {
    _mileageMinController.dispose();
    _mileageMaxController.dispose();
    super.dispose();
  }

  Future<void> _loadCarMakes() async {
    setState(() => _isLoadingCarMakes = true);
    try {
      final makes = await _carMakeService.getCarMakes();
      setState(() {
        _carMakesRaw = makes;
        _carMakeNames = makes
            .map((m) => m.name ?? '')
            .where((n) => n.isNotEmpty)
            .toList();
        _isLoadingCarMakes = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoadingCarMakes = false);
    }
  }

  Future<void> _loadCarModels(String makeName) async {
    setState(() {
      _isLoadingCarModels = true;
      _carModelNames = [];
      _carTrimNames = [];
    });
    try {
      final make = _carMakesRaw.firstWhereOrNull((m) => m.name == makeName);
      if (make?.id != null) {
        final models = await _carModelService.getCarModelsByMakeId(make!.id!);
        setState(() {
          _carModelsRaw = models;
          _carModelNames = models
              .map((m) => m.name ?? '')
              .where((n) => n.isNotEmpty)
              .toList();
          _isLoadingCarModels = false;
        });
      } else {
        setState(() => _isLoadingCarModels = false);
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingCarModels = false);
    }
  }

  Future<void> _loadCarTrims(String modelName) async {
    setState(() {
      _isLoadingCarTrims = true;
      _carTrimNames = [];
    });
    try {
      final model = _carModelsRaw.firstWhereOrNull((m) => m.name == modelName);
      if (model?.id != null) {
        final trims = await _carTrimService.getCarTrims(model!.id!);
        setState(() {
          _carTrimNames = trims
              .map((t) => t.name ?? '')
              .where((n) => n.isNotEmpty)
              .toList();
          _isLoadingCarTrims = false;
        });
      } else {
        setState(() => _isLoadingCarTrims = false);
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingCarTrims = false);
    }
  }

  String _formatPrice(double value) {
    final v = _priceCurrency == 'USD' ? value * _aedToUsd : value;
    return v.round().toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
  }

  // Helper to build a section header
  Widget _sectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.only(left: 4.w, bottom: 8.h, top: 4.h),
      child: Text(title, style: TextStyles.font14BlackBold(context)),
    );
  }

  // Helper to build a section container
  Widget _sectionContainer({required List<Widget> children}) {
    return Container(
      padding: EdgeInsets.all(12.w),
      width: context.width,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SortingCubits(),
      child: BlocConsumer<SortingCubits, SortingStates>(
        listener: (context, state) {},
        buildWhen: (previous, current) => previous != current,
        builder: (context, state) {
          SortingCubits cubit = SortingCubits.get(context);
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            appBar: AppBar(
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              centerTitle: false,
              titleSpacing: -5.w,
              automaticallyImplyLeading: false,
              leadingWidth: 30.w,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new),
                onPressed: () => Navigator.pop(context),
              ),
              title: const DamarotaAppBarLogo(),
              actions: [
                Padding(
                  padding: EdgeInsets.only(right: 18.w),
                  child: Text(
                    S.of(context).filterLabel,
                    style: TextStyles.font16BlackBold(context),
                  ),
                ),
                horizontalSpace(2),
              ],
            ),
            bottomNavigationBar: Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  InkWell(
                    onTap: () {
                      setState(() {
                        resetFilters();
                        _priceMin = 0;
                        _priceMax = _maxPrice;
                        _mileageMin = 0;
                        _mileageMax = _maxMileage;
                        _priceCurrency = 'AED';
                        _mileageMinController.text = _formatWithCommas(
                          _mileageMin,
                        );
                        _mileageMaxController.text = _formatWithCommas(
                          _mileageMax,
                        );
                        cubit.postList = null;
                      });
                      cubit.sortFilterAllField();
                    },
                    child: Container(
                      width: context.width * 0.4,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: ColorsManager.deepGold(context),
                          width: 1,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          S.of(context).clear,
                          style: TextStyles.font13BlackBold(context),
                        ),
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () async {
                      globalsortminprice = _priceMin;
                      globalsortmaxprice = _priceMax;

                      await cubit.sortFilterAllField();
                      final List<Post> filteredPosts = cubit.postList ?? [];

                      if (filteredPosts.isEmpty) {
                        Constants.showToast(msg: S.of(context).noResultsToShow);
                        return;
                      }

                      Navigator.pop(context, filteredPosts);
                    },
                    child: Container(
                      height: 40,
                      width: context.width * 0.4,
                      decoration: BoxDecoration(
                        gradient: GradientsManager.mainGoldGradient(context),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: state is PostsLoading
                            ? const Loader()
                            : Text(
                                S
                                    .of(context)
                                    .showResultsWithCount(
                                      cubit.postList?.length ?? 0,
                                    ),
                                style: TextStyles.font13WhiteBold(context),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            body: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.0.w),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ═══════════════════ 1. BRAND INFORMATION ═══════════════════
                    _buildBrandSection(cubit),
                    verticalSpace(12),

                    // ═══════════════════ 2. PRICE INFORMATION ═══════════════════
                    _buildPriceSection(cubit),
                    verticalSpace(12),

                    // ═══════════════════ 3. TECHNICAL INFORMATION ═══════════════════
                    _buildTechnicalSection(cubit),
                    verticalSpace(12),

                    // ═══════════════════ 4. SPECIFICATION INFORMATION ═══════════════════
                    _buildSpecificationSection(cubit),
                    verticalSpace(12),

                    // ═══════════════════ 5. HIGHLIGHTS INFORMATION ═══════════════════
                    _buildHighlightsSection(cubit),
                    verticalSpace(12),

                    // ═══════════════════ 6. SUBSCRIBERS TYPE ═══════════════════
                    _buildSubscribersSection(cubit),
                    verticalSpace(20),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // 1. BRAND INFORMATION
  // ═══════════════════════════════════════════════════════════════

  Widget _buildBrandSection(SortingCubits cubit) {
    return _sectionContainer(
      children: [
        _sectionHeader(S.of(context).brandInformation),

        _buildCarMakeSelector(cubit),
        verticalSpace(6),

        _buildApiMultiSelect(
          label: S.of(context).carModel,
          selectedValues: sortCarModel ?? [],
          options: _carModelNames,
          isLoading: _isLoadingCarModels,
          isEnabled: (sortCarMake ?? []).isNotEmpty,
          onChanged: (values) {
            setState(() => sortCarModel = values);
            if (values.isNotEmpty) {
              _loadCarTrims(values.first);
            } else {
              setState(() {
                _carTrimNames = [];
                sortCarTrim = [];
              });
            }
            cubit.sortFilterAllField();
          },
        ),
        verticalSpace(6),

        _buildApiMultiSelect(
          label: S.of(context).carTrim,
          selectedValues: sortCarTrim ?? [],
          options: _carTrimNames,
          isLoading: _isLoadingCarTrims,
          isEnabled: (sortCarModel ?? []).isNotEmpty,
          onChanged: (values) {
            setState(() => sortCarTrim = values);
            cubit.sortFilterAllField();
          },
        ),
        verticalSpace(6),

        MultipleDrobDown(
          selectedValues: sortmodelyear ?? [],
          label: S.of(context).modelYear,
          options: cubit.modelYearList,
          showSelectAll: true,
          placeholder: S.of(context).selectOptions,
          onChanged: (values) {
            setState(() => sortmodelyear = values);
            cubit.sortFilterAllField();
          },
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // Car Make selector widget
  // ═══════════════════════════════════════════════════════════════
  Widget _buildCarMakeSelector(SortingCubits cubit) {
    final selected = sortCarMake ?? [];
    final displayText = selected.isEmpty
        ? S.of(context).selectOptions
        : selected.join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4.w, bottom: 4.h),
          child: Text(
            S.of(context).carMake,
            style: TextStyles.font14LightGrayRegular(context),
          ),
        ),
        InkWell(
          onTap: _isLoadingCarMakes
              ? null
              : () => _showCarMakeBottomSheet(cubit),
          child: InputDecorator(
            decoration: InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 20.w,
                vertical: 12.h,
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color: ColorsManager.lighterGray(context),
                  width: 1.3,
                ),
                borderRadius: BorderRadius.circular(7),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color: ColorsManager.deepGold(context),
                  width: 1.3,
                ),
                borderRadius: BorderRadius.circular(7),
              ),
              fillColor: ColorsManager.moreLightGray(context),
              filled: true,
            ),
            child: Row(
              children: [
                Expanded(
                  child: _isLoadingCarMakes
                      ? Text(
                          S.of(context).loadingDots,
                          style: TextStyles.font14LightGrayRegular(context),
                        )
                      : Text(
                          displayText,
                          style: selected.isEmpty
                              ? TextStyles.font14LightGrayRegular(context)
                              : TextStyles.font14DarkBlueMedium(context),
                          overflow: TextOverflow.ellipsis,
                        ),
                ),
                if (_isLoadingCarMakes)
                  SizedBox(
                    width: 18.w,
                    height: 18.h,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: ColorsManager.deepGold(context),
                    ),
                  )
                else
                  Icon(
                    Icons.arrow_drop_down,
                    color: ColorsManager.lighterGray(context),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showCarMakeBottomSheet(SortingCubits cubit) {
    final List<CarMake> allMakes = List<CarMake>.from(_carMakesRaw);
    List<CarMake> filtered = [...allMakes];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setStateBS) {
            return FractionallySizedBox(
              heightFactor: 0.8,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TextField(
                      decoration: InputDecoration(
                        hintText: S.of(context).searchCarMake,
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onChanged: (query) {
                        setStateBS(() {
                          filtered = allMakes
                              .where(
                                (m) => (m.name ?? '').toLowerCase().contains(
                                  query.toLowerCase(),
                                ),
                              )
                              .toList();
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: () {
                            final allNames = allMakes
                                .map((m) => m.name ?? '')
                                .where((n) => n.isNotEmpty)
                                .toList();
                            setState(() => sortCarMake = allNames);
                            setStateBS(() {});
                            _loadCarModels(allNames.first);
                          },
                          child: Text(
                            S.of(context).selectAll,
                            style: TextStyle(
                              foreground: ColorsManager.deepGoldPaint(context),
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              sortCarMake = [];
                              sortCarModel = [];
                              sortCarTrim = [];
                              _carModelNames = [];
                              _carTrimNames = [];
                            });
                            setStateBS(() {});
                          },
                          child: Text(
                            S.of(context).clear,
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Divider(height: 1),
                    Expanded(
                      child: ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (ctx, index) {
                          final carMake = filtered[index];
                          final isSelected = (sortCarMake ?? []).contains(
                            carMake.name,
                          );

                          return InkWell(
                            onTap: () {
                              final name = carMake.name ?? '';
                              if (name.isEmpty) return;
                              setState(() {
                                final current = List<String>.from(
                                  sortCarMake ?? [],
                                );
                                if (current.contains(name)) {
                                  current.remove(name);
                                } else {
                                  current.add(name);
                                }
                                sortCarMake = current;
                                sortCarModel = [];
                                sortCarTrim = [];
                                _carModelNames = [];
                                _carTrimNames = [];
                              });
                              setStateBS(() {});
                              if ((sortCarMake ?? []).isNotEmpty) {
                                _loadCarModels((sortCarMake ?? []).first);
                              }
                            },
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 4.w,
                                vertical: 6.h,
                              ),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 32,
                                    height: 32,
                                    child:
                                        carMake.image != null &&
                                            carMake.image!.isNotEmpty
                                        ? CachedNetworkImage(
                                            imageUrl:
                                                '${ApiConstants.imageApi}${carMake.image}',
                                            width: 32,
                                            height: 32,
                                            fit: BoxFit.contain,
                                            placeholder: (_, __) =>
                                                const Center(
                                                  child:
                                                      CircularProgressIndicator(
                                                        strokeWidth: 1.5,
                                                      ),
                                                ),
                                            errorWidget: (_, __, ___) =>
                                                const Icon(
                                                  Icons.directions_car,
                                                  size: 24,
                                                ),
                                          )
                                        : const Icon(
                                            Icons.car_repair,
                                            size: 24,
                                          ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      carMake.name ??
                                          S.of(context).unknownCarMake,
                                      style: TextStyles.font14DarkBlueMedium(
                                        context,
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: Checkbox(
                                      value: isSelected,
                                      activeColor: ColorsManager.deepGold(
                                        context,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(3),
                                      ),
                                      side: BorderSide(
                                        color: Colors.grey[400]!,
                                      ),
                                      onChanged: (_) {
                                        final name = carMake.name ?? '';
                                        if (name.isEmpty) return;
                                        setState(() {
                                          final current = List<String>.from(
                                            sortCarMake ?? [],
                                          );
                                          if (current.contains(name)) {
                                            current.remove(name);
                                          } else {
                                            current.add(name);
                                          }
                                          sortCarMake = current;
                                          sortCarModel = [];
                                          sortCarTrim = [];
                                          _carModelNames = [];
                                          _carTrimNames = [];
                                        });
                                        setStateBS(() {});
                                        if ((sortCarMake ?? []).isNotEmpty) {
                                          _loadCarModels(
                                            (sortCarMake ?? []).first,
                                          );
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const Divider(height: 1),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      height: 44.h,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFD2B095),
                            Color(0xFFB49076),
                            Color(0xFFA67F62),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          cubit.sortFilterAllField();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          S.of(context).confirmButton,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // 2. PRICE INFORMATION
  // ═══════════════════════════════════════════════════════════════
  Widget _buildPriceSection(SortingCubits cubit) {
    return _sectionContainer(
      children: [
        _sectionHeader(S.of(context).priceInformation),

        if (_showPaymentMethod) ...[
          MultipleDrobDown(
            selectedValues: sortpaymentmethod ?? [],
            label: S.of(context).paymentMethod,
            options: cubit.PaymentMethodList,
            showSelectAll: true,
            placeholder: S.of(context).selectOptions,
            onChanged: (values) {
              setState(() => sortpaymentmethod = values);
              cubit.sortFilterAllField();
            },
          ),
          verticalSpace(6),
        ],

        if (_isRental) ...[
          MultipleDrobDown(
            selectedValues: sortRentType ?? [],
            label: S.of(context).rentType,
            options: cubit.rentTypelist,
            showSelectAll: true,
            placeholder: S.of(context).select,
            onChanged: (values) {
              setState(() => sortRentType = values);
              cubit.sortFilterAllField();
            },
          ),
          verticalSpace(6),
        ],

        Text(
          _isAuction ? S.of(context).currentBid : S.of(context).price,
          style: TextStyles.font14BlackBold(context),
        ),
        verticalSpace(6),

        Row(
          children: [
            Radio<String>(
              value: 'AED',
              groupValue: _priceCurrency,
              activeColor: ColorsManager.deepGold(context),
              onChanged: (v) => setState(() {
                _priceCurrency = v!;
              }),
            ),
            Text(S.of(context).aed),
            horizontalSpace(12),
            Radio<String>(
              value: 'USD',
              groupValue: _priceCurrency,
              activeColor: ColorsManager.deepGold(context),
              onChanged: (v) => setState(() {
                _priceCurrency = v!;
              }),
            ),
            Text(S.of(context).usd),
          ],
        ),

        Text(
          '${S.of(context).fromLabel}: ${_formatPrice(_priceMin)} – ${S.of(context).toLabel}: ${_formatPrice(_priceMax)} $_priceCurrency',
          style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
        ),
        verticalSpace(4),

        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: ColorsManager.deepGold(context),
            thumbColor: ColorsManager.deepGold(context),
            inactiveTrackColor: Colors.grey[300],
          ),
          child: Slider(
            min: 0,
            max: _maxPrice,
            divisions: 100,
            value: _priceMin.clamp(0, _maxPrice),
            onChanged: (v) {
              setState(() {
                _priceMin = v;
                if (_priceMin > _priceMax) _priceMax = _priceMin;
              });
            },
            onChangeEnd: (v) {
              globalsortminprice = _priceMin;
              globalsortmaxprice = _priceMax;
              cubit.sortFilterAllField();
            },
          ),
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: ColorsManager.deepGold(context),
            thumbColor: ColorsManager.deepGold(context),
            inactiveTrackColor: Colors.grey[300],
          ),
          child: Slider(
            min: 0,
            max: _maxPrice,
            divisions: 100,
            value: _priceMax.clamp(0, _maxPrice),
            onChanged: (v) {
              setState(() {
                _priceMax = v;
                if (_priceMax < _priceMin) _priceMin = _priceMax;
              });
            },
            onChangeEnd: (v) {
              globalsortminprice = _priceMin;
              globalsortmaxprice = _priceMax;
              cubit.sortFilterAllField();
            },
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '0',
              style: TextStyle(fontSize: 11.sp, color: Colors.grey[500]),
            ),
            Text(
              '${_formatPrice(_maxPrice)} $_priceCurrency',
              style: TextStyle(fontSize: 11.sp, color: Colors.grey[500]),
            ),
          ],
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // 3. TECHNICAL INFORMATION
  // ═══════════════════════════════════════════════════════════════
  Widget _buildTechnicalSection(SortingCubits cubit) {
    return _sectionContainer(
      children: [
        _sectionHeader(S.of(context).technicalInformation),

        if (!_isRental) ...[
          MultipleDrobDown(
            selectedValues: sortMillageKm ?? [],
            label: S.of(context).kilometresMiles,
            options: cubit.kilometresList,
            showSelectAll: true,
            placeholder: S.of(context).select,
            onChanged: (values) {
              setState(() => sortMillageKm = values);
              cubit.sortFilterAllField();
            },
          ),
          verticalSpace(6),
        ],

        if (!_isRental && sortConditionMotor != 'New') ...[
          Text(
            S.of(context).kiloMetres,
            style: TextStyles.font14BlackBold(context),
          ),
          verticalSpace(6),

          // تيكست فيلدز Min / Max — فورمات لايف بفاصلة الآلاف
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _mileageMinController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    _ThousandsInputFormatter(), // ✅ FIXED: فاصلة لايف
                  ],
                  decoration: InputDecoration(
                    labelText: S.of(context).fromLabel,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 10.h,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(7),
                    ),
                  ),
                  onChanged: (value) {
                    final parsed = _parseMileageInput(value);
                    if (parsed == null) return;
                    final clamped = parsed.clamp(0, _maxMileage).toDouble();
                    setState(() {
                      _mileageMin = clamped;
                      if (_mileageMin > _mileageMax) {
                        _mileageMax = _mileageMin;
                        _mileageMaxController.text = _formatWithCommas(
                          _mileageMax,
                        );
                      }
                      sortminkillo = _mileageMin.round().toString();
                      sortmaxkillo = _mileageMax.round().toString();
                    });
                  },
                  onSubmitted: (_) => cubit.sortFilterAllField(),
                ),
              ),
              horizontalSpace(10),
              Expanded(
                child: TextField(
                  controller: _mileageMaxController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    _ThousandsInputFormatter(), // ✅ FIXED: فاصلة لايف
                  ],
                  decoration: InputDecoration(
                    labelText: S.of(context).toLabel,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 10.h,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(7),
                    ),
                  ),
                  onChanged: (value) {
                    final parsed = _parseMileageInput(value);
                    if (parsed == null) return;
                    final clamped = parsed.clamp(0, _maxMileage).toDouble();
                    setState(() {
                      _mileageMax = clamped;
                      if (_mileageMax < _mileageMin) {
                        _mileageMin = _mileageMax;
                        _mileageMinController.text = _formatWithCommas(
                          _mileageMin,
                        );
                      }
                      sortminkillo = _mileageMin.round().toString();
                      sortmaxkillo = _mileageMax.round().toString();
                    });
                  },
                  onSubmitted: (_) => cubit.sortFilterAllField(),
                ),
              ),
            ],
          ),
          verticalSpace(8),

          Text(
            '${S.of(context).fromLabel}: ${_formatWithCommas(_mileageMin)} – ${S.of(context).toLabel}: ${_formatWithCommas(_mileageMax)} ${(sortMillageKm != null && sortMillageKm!.isNotEmpty) ? sortMillageKm!.first : 'Kms'}',
            style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: ColorsManager.deepGold(context),
              thumbColor: ColorsManager.deepGold(context),
              inactiveTrackColor: Colors.grey[300],
            ),
            child: Slider(
              min: 0,
              max: _maxMileage,
              divisions: (_maxMileage / 1000).round(), // كل قفزة = 1000
              value: _mileageMin.clamp(0, _maxMileage),
              onChanged: (v) {
                setState(() {
                  _mileageMin = v;
                  if (_mileageMin > _mileageMax) _mileageMax = _mileageMin;
                  sortminkillo = _mileageMin.round().toString();
                  sortmaxkillo = _mileageMax.round().toString();
                  _mileageMinController.text = _formatWithCommas(_mileageMin);
                  _mileageMaxController.text = _formatWithCommas(_mileageMax);
                });
              },
              onChangeEnd: (v) => cubit.sortFilterAllField(),
            ),
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: ColorsManager.deepGold(context),
              thumbColor: ColorsManager.deepGold(context),
              inactiveTrackColor: Colors.grey[300],
            ),
            child: Slider(
              min: 0,
              max: _maxMileage,
              divisions: (_maxMileage / 1000).round(), // كل قفزة = 1000
              value: _mileageMax.clamp(0, _maxMileage),
              onChanged: (v) {
                setState(() {
                  _mileageMax = v;
                  if (_mileageMax < _mileageMin) _mileageMin = _mileageMax;
                  sortminkillo = _mileageMin.round().toString();
                  sortmaxkillo = _mileageMax.round().toString();
                  _mileageMinController.text = _formatWithCommas(_mileageMin);
                  _mileageMaxController.text = _formatWithCommas(_mileageMax);
                });
              },
              onChangeEnd: (v) => cubit.sortFilterAllField(),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '0',
                style: TextStyle(fontSize: 11.sp, color: Colors.grey[500]),
              ),
              Text(
                _formatWithCommas(_maxMileage),
                style: TextStyle(fontSize: 11.sp, color: Colors.grey[500]),
              ),
            ],
          ),
          verticalSpace(6),
        ],

        MultipleDrobDown(
          selectedValues: sortFuel ?? [],
          label: S.of(context).fuel,
          options: cubit.fuelList,
          showSelectAll: true,
          placeholder: S.of(context).select,
          onChanged: (values) {
            setState(() => sortFuel = values);
            cubit.sortFilterAllField();
          },
        ),
        verticalSpace(6),

        MultipleDrobDown(
          selectedValues: sortTransmission ?? [],
          label: S.of(context).transmission,
          options: cubit.transmissionList,
          showSelectAll: true,
          placeholder: S.of(context).select,
          onChanged: (values) {
            setState(() => sortTransmission = values);
            cubit.sortFilterAllField();
          },
        ),
        verticalSpace(6),

        MultipleDrobDown(
          selectedValues: sortDriveSystem ?? [],
          label: S.of(context).driveSystem,
          options: cubit.driveSystemList,
          showSelectAll: true,
          placeholder: S.of(context).select,
          onChanged: (values) {
            setState(() => sortDriveSystem = values);
            cubit.sortFilterAllField();
          },
        ),
        verticalSpace(6),

        if (!_fuelIsElectric) ...[
          MultipleDrobDown(
            selectedValues: sortCylinder ?? [],
            label: S.of(context).cylinder,
            options: cubit.cylinderList,
            showSelectAll: true,
            placeholder: S.of(context).select,
            onChanged: (values) {
              setState(() => sortCylinder = values);
              cubit.sortFilterAllField();
            },
          ),
        ],
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // 4. SPECIFICATION INFORMATION
  // ═══════════════════════════════════════════════════════════════
  Widget _buildSpecificationSection(SortingCubits cubit) {
    return _sectionContainer(
      children: [
        _sectionHeader(S.of(context).specificationInformation),

        if (!_isRental) ...[
          MultipleDrobDown(
            selectedValues: sortCarMakeOrigin ?? [],
            label: S.of(context).carMakeOrigin,
            options: cubit.carMakeOriginList,
            showSelectAll: true,
            placeholder: S.of(context).select,
            onChanged: (values) {
              setState(() => sortCarMakeOrigin = values);
              cubit.sortFilterAllField();
            },
          ),
          verticalSpace(6),

          MultipleDrobDown(
            selectedValues: sortRegionalSpecs ?? [],
            label: S.of(context).regionalSpecs,
            options: cubit.regionalSpecsList,
            showSelectAll: true,
            placeholder: S.of(context).select,
            onChanged: (values) {
              setState(() => sortRegionalSpecs = values);
              cubit.sortFilterAllField();
            },
          ),
          verticalSpace(6),
        ],

        MultipleDrobDown(
          selectedValues: sortMotorWord ?? [],
          label: S.of(context).motorWorld,
          options: PostFormConstants.motorWorldList,
          showSelectAll: true,
          placeholder: S.of(context).select,
          onChanged: (values) {
            setState(() => sortMotorWord = values);
            cubit.sortFilterAllField();
          },
        ),
        verticalSpace(6),

        MultipleDrobDown(
          selectedValues: sortBodyCategory ?? [],
          label: S.of(context).bodyType,
          options: cubit.bodyTypeList,
          showSelectAll: true,
          placeholder: S.of(context).select,
          onChanged: (values) {
            setState(() => sortBodyCategory = values);
            cubit.sortFilterAllField();
          },
        ),
        verticalSpace(6),

        MultipleDrobDown(
          selectedValues: sortSpecsTrim ?? [],
          label: S.of(context).specsTrim,
          options: cubit.specsTrimList,
          showSelectAll: true,
          placeholder: S.of(context).select,
          onChanged: (values) {
            setState(() => sortSpecsTrim = values);
            cubit.sortFilterAllField();
          },
        ),
        verticalSpace(6),

        MultipleDrobDown(
          selectedValues: sortIntColor ?? [],
          label: S.of(context).interiorColor,
          options: cubit.IntColorList,
          showSelectAll: true,
          placeholder: S.of(context).select,
          onChanged: (values) {
            setState(() => sortIntColor = values);
            cubit.sortFilterAllField();
          },
        ),
        verticalSpace(6),

        MultipleDrobDown(
          selectedValues: sortExtColor ?? [],
          label: S.of(context).exteriorColor,
          options: cubit.ExtColorList,
          showSelectAll: true,
          placeholder: S.of(context).select,
          onChanged: (values) {
            setState(() => sortExtColor = values);
            cubit.sortFilterAllField();
          },
        ),
        verticalSpace(6),

        if (!_isRental) ...[
          MultipleDrobDown(
            selectedValues: sortSteeringSide ?? [],
            label: S.of(context).steeringSide,
            options: cubit.steeringSideList,
            showSelectAll: true,
            placeholder: S.of(context).select,
            onChanged: (values) {
              setState(() => sortSteeringSide = values);
              cubit.sortFilterAllField();
            },
          ),
          verticalSpace(6),
        ],

        MultipleDrobDown(
          selectedValues: sortDoors ?? [],
          label: S.of(context).doors,
          options: cubit.doorsList,
          showSelectAll: true,
          placeholder: S.of(context).select,
          onChanged: (values) {
            setState(() => sortDoors = values);
            cubit.sortFilterAllField();
          },
        ),
        verticalSpace(6),

        MultipleDrobDown(
          selectedValues: sortSeats ?? [],
          label: S.of(context).seats,
          options: cubit.seatsList,
          showSelectAll: true,
          placeholder: S.of(context).select,
          onChanged: (values) {
            setState(() => sortSeats = values);
            cubit.sortFilterAllField();
          },
        ),
        verticalSpace(6),

        MultipleDrobDown(
          selectedValues: sortSunRoof ?? [],
          label: S.of(context).sunRoof,
          options: cubit.sunRoofList,
          showSelectAll: true,
          placeholder: S.of(context).select,
          onChanged: (values) {
            setState(() => sortSunRoof = values);
            cubit.sortFilterAllField();
          },
        ),
        verticalSpace(6),

        MultipleDrobDown(
          selectedValues: sortConversionBody ?? [],
          label: S.of(context).conversionBody,
          options: cubit.ConversationBodyList,
          showSelectAll: true,
          placeholder: S.of(context).select,
          onChanged: (values) {
            setState(() => sortConversionBody = values);
            cubit.sortFilterAllField();
          },
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // 5. HIGHLIGHTS INFORMATION
  // ═══════════════════════════════════════════════════════════════
  Widget _buildHighlightsSection(SortingCubits cubit) {
    final bool showExport =
        sortSellingUAEOnly != null &&
        sortSellingUAEOnly!.any(
          (s) => s.contains('Export') || s.contains('export'),
        );

    return _sectionContainer(
      children: [
        _sectionHeader(S.of(context).highlightsInformation),

        MultipleDrobDown(
          selectedValues: sortSubscriberCity ?? [],
          label: S.of(context).locationMotor,
          options: cityList,
          showSelectAll: true,
          placeholder: S.of(context).select,
          onChanged: (values) {
            setState(() => sortSubscriberCity = values);
            cubit.sortFilterAllField();
          },
        ),
        verticalSpace(6),

        if (!_isRental) ...[
          MultipleDrobDown(
            selectedValues: sortSellingUAEOnly ?? [],
            label: S.of(context).sellingCountry,
            options: cubit.sellingCountryList,
            showSelectAll: true,
            placeholder: S.of(context).select,
            onChanged: (values) {
              setState(() => sortSellingUAEOnly = values);
              cubit.sortFilterAllField();
            },
          ),
          verticalSpace(6),
        ],

        if (!_isRental && showExport) ...[
          MultipleDrobDown(
            selectedValues: sortExportTo ?? [],
            label: S.of(context).exportToSelectCountries,
            options: PostFormConstants.exportCountryList,
            showSelectAll: true,
            placeholder: S.of(context).select,
            onChanged: (values) {
              setState(() => sortExportTo = values);
              cubit.sortFilterAllField();
            },
          ),
          verticalSpace(6),
        ],

        if (_showWarranty) ...[
          MultipleDrobDown(
            selectedValues: sortWarranty ?? [],
            label: S.of(context).warranty,
            options: cubit.warrantyList,
            showSelectAll: true,
            placeholder: S.of(context).select,
            onChanged: (values) {
              setState(() => sortWarranty = values);
              cubit.sortFilterAllField();
            },
          ),
          verticalSpace(6),
        ],

        if (_showDamages) ...[
          MultipleDrobDown(
            selectedValues: sortLossType ?? [],
            label: S.of(context).lossType,
            options: cubit.loseTypeList,
            showSelectAll: true,
            placeholder: S.of(context).select,
            onChanged: (values) {
              setState(() => sortLossType = values);
              cubit.sortFilterAllField();
            },
          ),
          verticalSpace(6),

          MultipleDrobDown(
            selectedValues: sortStart ?? [],
            label: S.of(context).start,
            options: cubit.y_n,
            showSelectAll: true,
            placeholder: S.of(context).select,
            onChanged: (values) {
              setState(() => sortStart = values);
              cubit.sortFilterAllField();
            },
          ),
          verticalSpace(6),

          MultipleDrobDown(
            selectedValues: sortSale ?? [],
            label: S.of(context).saleDuc,
            options: cubit.y_n,
            showSelectAll: true,
            placeholder: S.of(context).select,
            onChanged: (values) {
              setState(() => sortSale = values);
              cubit.sortFilterAllField();
            },
          ),
          verticalSpace(6),

          MultipleDrobDown(
            selectedValues: sortKeys ?? [],
            label: S.of(context).keys,
            options: cubit.y_n,
            showSelectAll: true,
            placeholder: S.of(context).select,
            onChanged: (values) {
              setState(() => sortKeys = values);
              cubit.sortFilterAllField();
            },
          ),
        ],
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // 6. SUBSCRIBERS TYPE
  // ═══════════════════════════════════════════════════════════════
  Widget _buildSubscribersSection(SortingCubits cubit) {
    return _sectionContainer(
      children: [
        _sectionHeader(S.of(context).businessSubscriber),
        // MultipleDrobDown(
        //   selectedValues: sortSubscriberType ?? [],
        //   label: S.of(context).businessSubscriber,
        //   options: _subscriberTypeOptions,
        //   showSelectAll: true,
        //   placeholder: S.of(context).selectOptions,
        //   onChanged: (values) {
        //     setState(() => sortSubscriberType = values);
        //     cubit.sortFilterAllField();
        //   },
        // ),
        MultipleDrobDown(
          selectedValues: (sortSubscriberType ?? [])
              .map((v) => v == 'Dealer' ? 'Freelancer' : v)
              .toList(),
          label: S.of(context).businessSubscriber,
          options: _subscriberTypeOptions,
          showSelectAll: true,
          placeholder: S.of(context).selectOptions,
          onChanged: (values) {
            setState(() {
              sortSubscriberType = values
                  .map((v) => v == 'Freelancer' ? 'Dealer' : v)
                  .toList();
            });
            cubit.sortFilterAllField();
          },
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // HELPER: API-loaded multi-select (Car Make/Model/Trim)
  // ═══════════════════════════════════════════════════════════════
  Widget _buildApiMultiSelect({
    required String label,
    required List<String> selectedValues,
    required List<String> options,
    required bool isLoading,
    bool isEnabled = true,
    required ValueChanged<List<String>> onChanged,
  }) {
    return MultipleDrobDown(
      selectedValues: selectedValues,
      label: label,
      options: options,
      isLoading: isLoading,
      isEnabled: isEnabled,
      showSelectAll: true,
      placeholder: 'Select Options',
      onChanged: onChanged,
    );
  }
}
