// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:damarota_new/core/helpers/spacing.dart';
// import 'package:damarota_new/core/widgets/ask_damarota_button.dart';
// import 'package:damarota_new/generated/l10n.dart';
// import 'package:damarota_new/core/shared_constants.dart';
// import 'package:damarota_new/core/theming/colors.dart';
// import 'package:damarota_new/core/theming/styles.dart';
// import 'package:damarota_new/core/widgets/app_text_booton.dart';
// import 'package:damarota_new/core/widgets/damarota_logo.dart';
// import 'package:dio/dio.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';

// import '../../../core/cache_helper.dart';
// import '../../../core/helpers/car_make_arabic_names.dart';
// import '../../../core/networking/api_constants.dart';
// import '../../../core/data/local_categories_data.dart';
// import '../../carMake/carMake_model.dart';
// import '../../carMake/carMake_service.dart';
// import '../../carModel/carModel.dart';
// import '../../carModel/carModel_service.dart';
// import '../../carTrim/carTrim_model.dart';
// import '../../carTrim/carTrim_service.dart';
// import '../../filtering_sorting/sort_filter_variable.dart';
// import '../../home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
// import '../../home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_state.dart';
// import '../../home/screens/damarota_page_screens/profile_subscriber_screen/add_screen/preview_post_screen.dart';
// import '../../home/screens/damarota_page_screens/profile_subscriber_screen/profile.dart';
// import '../../posts/variable/add&update.dart' as globals;
// import '../cubit/add_post_cubit.dart';
// import '../cubit/base_post_form_cubit.dart';
// import '../cubit/post_form_state.dart';
// import '../data/post_type_config.dart';
// import '../widgets/post_type_section.dart';
// import '../widgets/car_condition_section.dart';
// import '../widgets/brand_information_section.dart';
// import '../widgets/contact_information_section.dart';
// import '../widgets/highlights_information_section.dart';
// import '../widgets/price_information_section.dart';
// import '../widgets/specification_information_section.dart';
// import '../widgets/technical_information_section.dart';
// import 'add_post_images.dart';

// class AddPostScreenNew extends StatefulWidget {
//   final String? bodyType;
//   final String? motorWorld;

//   const AddPostScreenNew({super.key, this.bodyType, this.motorWorld});

//   @override
//   State<AddPostScreenNew> createState() => _AddPostScreenNewState();
// }

// class _AddPostScreenNewState extends State<AddPostScreenNew> {
//   final formKey = GlobalKey<FormState>();
//   int? _mainCategoryId;
//   int? _subCategoryId;

//   late final CarMakeService carMakeService;
//   late Future<List<CarMake>> carMakesFuture;
//   CarMake? selectedCarMake;

//   late final CarModelService carModelService;
//   Future<List<CarModel>>? carModelsFuture;
//   CarModel? selectedCarModel;

//   late final CarTrimService _carTrimService;
//   Future<List<CarTrim>>? _carTrimsFuture;
//   CarTrim? _selectedCarTrim;

//   // ✅ NEW: loads the REAL logged-in profile (firstName, lastName, city,
//   // subscriberType, isVerifiedSeller, latitude/longitude, ...) so we can
//   // feed it into AddPostFormCubit and get an accurate preview screen —
//   // previously the preview's User() was built with almost none of this
//   // data, which is why the member block showed an empty line + "null".
//   late final GetProfileCubit _profileCubit;

//   @override
//   void initState() {
//     super.initState();
//     _init();

//     carMakeService = CarMakeService(Dio());
//     carMakesFuture = carMakeService.getCarMakes();
//     carModelService = CarModelService();
//     _carTrimService = CarTrimService(Dio());

//     _profileCubit = GetProfileCubit()..getProfile(uId!);

//     if (profileBusinessActivity1 != null &&
//         profileBusinessActivity1!.isNotEmpty) {
//       // Still need to optionally seed the cubit initial value,
//       // but let's avoid modifying globals manually here. We let the Cubit manage this.
//     }
//   }

//   Future<void> _init() async {
//     final mainCatName = GlobalCacheHelper.getData('profileBusinessCity');
//     final subCatName = GlobalCacheHelper.getData('profileBusinessZone');

//     if (mainCatName != null && subCatName != null) {
//       String normalizedSub = subCatName.trim();
//       if (normalizedSub.toLowerCase().endsWith(' zone')) {
//         normalizedSub = normalizedSub
//             .substring(0, normalizedSub.length - 5)
//             .trim();
//       }
//       _mainCategoryId = LocalCategoriesData.getMainCategoryIdByName(
//         mainCatName,
//       );
//       if (_mainCategoryId != null) {
//         _subCategoryId = LocalCategoriesData.getSubCategoryIdByNames(
//           mainCatName,
//           normalizedSub,
//         );
//       }
//       debugPrint(
//         '📋 AddPost _init: mainCat="$mainCatName" subCat="$subCatName" '
//         'normalized="$normalizedSub" => mainId=$_mainCategoryId subId=$_subCategoryId',
//       );
//     }
//   }

//   void _fetchCarModels(int carMakeId) {
//     setState(() {
//       carModelsFuture = carModelService.getCarModelsByMakeId(carMakeId);
//       selectedCarModel = null;
//     });
//   }

//   void _fetchCarTrim(int carModelId) {
//     setState(() {
//       _carTrimsFuture = _carTrimService.getCarTrims(carModelId);
//       _selectedCarTrim = null;
//     });
//   }

//   @override
//   void dispose() {
//     resetFilters();
//     globals.resetAllGlobalVariables();
//     _profileCubit.close();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     // ✅ NEW: GetProfileCubit lives above AddPostFormCubit so the
//     // BlocListener below can read the loaded profile and push it into
//     // the form cubit as soon as it's ready.
//     return BlocProvider<GetProfileCubit>.value(
//       value: _profileCubit,
//       child: BlocProvider(
//         create: (_) {
//           final c = AddPostFormCubit();
//           if (widget.motorWorld != null) c.updateMotorWorld(widget.motorWorld);
//           if (widget.bodyType != null) c.updateBodyType(widget.bodyType);
//           return c;
//         },
//         child: Builder(
//           builder: (providerCtx) {
//             final cubit = providerCtx.read<AddPostFormCubit>();

//             // ✅ NEW: feed the real profile info into the form cubit the
//             // moment it loads, so collectPostData() can build a correct
//             // Post.user for the preview screen.
//             return BlocListener<GetProfileCubit, GetProfileState>(
//               listener: (context, state) {
//                 if (state is GetProfileLoaded) {
//                   final profile = state.profile;
//                   cubit.setUserInfo(
//                     firstName: profile.firstName,
//                     lastName: profile.lastName,
//                     firstNameArabic: profile.firstNameArabic,
//                     lastNameArabic: profile.lastNameArabic,
//                     city: profile.city,
//                     subscriberType: profile.subscriberType,
//                     latitude: profile.latitude,
//                     longitude: profile.longitude,
//                     isVerifiedSeller: profile.isVerifiedSeller,
//                     businessZone: profile.businessZone,
//                     imageLogo: profile.imageLogo,
//                   );
//                 }
//               },
//               child: BlocProvider<BasePostFormCubit>.value(
//                 value: cubit,
//                 child: Builder(
//                   builder: (context) {
//                     return BlocConsumer<AddPostFormCubit, PostFormState>(
//                       listener: (context, state) {
//                         if (state is PostFormLoadingState) {
//                           showDialog(
//                             context: context,
//                             barrierDismissible: false,
//                             builder: (_) => Center(
//                               child: CupertinoActivityIndicator(
//                                 color: ColorsManager.mainBlue(context),
//                               ),
//                             ),
//                           );
//                         } else if (state is PostFormSuccessState) {
//                           if (Navigator.of(context).canPop())
//                             Navigator.of(context).pop();
//                           Constants.showToast(
//                             msg: S.of(context).postAddedSuccessfully,
//                           );
//                           final profileCubit = GetProfileCubit()
//                             ..getProfile(uId!);
//                           Navigator.pushReplacement(
//                             context,
//                             PageRouteBuilder(
//                               pageBuilder: (ctx, anim, secAnim) =>
//                                   BlocProvider.value(
//                                     value: profileCubit,
//                                     child: ProfileScreen(),
//                                   ),
//                               transitionsBuilder: (ctx, anim, secAnim, child) {
//                                 return SlideTransition(
//                                   position:
//                                       Tween(
//                                         begin: const Offset(1, 0),
//                                         end: Offset.zero,
//                                       ).animate(
//                                         CurvedAnimation(
//                                           parent: anim,
//                                           curve: Curves.easeInOut,
//                                         ),
//                                       ),
//                                   child: child,
//                                 );
//                               },
//                               transitionDuration: const Duration(
//                                 milliseconds: 450,
//                               ),
//                             ),
//                           );
//                           Future.delayed(const Duration(milliseconds: 100), () {
//                             cubit.resetLocalVariables();
//                             globals.resetAllGlobalVariables();
//                           });
//                         } else if (state is PostFormErrorState) {
//                           if (Navigator.of(context).canPop())
//                             Navigator.of(context).pop();
//                           Constants.showToast(
//                             msg: state.errorMessage,
//                             color: Colors.black,
//                           );
//                         }
//                       },
//                       builder: (context, state) {
//                         final pType = state is AddPostFormState
//                             ? state.postType
//                             : 'sellNew';
//                         final isRent = pType == 'rent';
//                         final typeConfig =
//                             PostTypeConfig.getPostTypeConfig(pType)['addPost']
//                                 as Map<String, dynamic>;

//                         return Scaffold(
//                           appBar: AppBar(
//                             backgroundColor: Theme.of(
//                               context,
//                             ).scaffoldBackgroundColor,
//                             centerTitle: false,
//                             titleSpacing: 0.w,
//                             automaticallyImplyLeading: false,
//                             leadingWidth: 30.w,
//                             title: const DamarotaAppBarLogo(),
//                             actions: [
//                               Padding(
//                                 padding: EdgeInsets.symmetric(horizontal: 15.w),
//                                 child: Text(
//                                   S.of(context).addPost,
//                                   style: TextStyles.font14BlackBold(context),
//                                 ),
//                               ),
//                               horizontalSpace(2),
//                             ],
//                             leading: IconButton(
//                               icon: const Icon(Icons.arrow_back_ios_new),
//                               onPressed: () => Navigator.pop(context),
//                             ),
//                           ),
//                           body: SingleChildScrollView(
//                             child: Form(
//                               key: formKey,
//                               child: Padding(
//                                 padding: const EdgeInsets.all(8.0),
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.center,
//                                   children: [
//                                     // Car Condition
//                                     isRent
//                                         ? const SizedBox.shrink()
//                                         : CarConditionSection(
//                                             postType: pType,
//                                             config:
//                                                 typeConfig['technical']
//                                                     as Map<String, dynamic>,
//                                           ),
//                                     isRent
//                                         ? const SizedBox.shrink()
//                                         : verticalSpace(8),

//                                     const AddPostImages(),
//                                     verticalSpace(8),

//                                     // Brand Information
//                                     BrandInformationSection(
//                                       carMakesFuture: carMakesFuture,
//                                       carModelsFuture: carModelsFuture,
//                                       carTrimsFuture: _carTrimsFuture,
//                                       selectedCarMake: selectedCarMake,
//                                       selectedCarModel: selectedCarModel,
//                                       selectedCarTrim: _selectedCarTrim,
//                                       onShowCarMakeSheet: () =>
//                                           _showCarMakeBottomSheet(
//                                             context,
//                                             cubit,
//                                           ),
//                                       onCarMakeSelected: (carMake) {
//                                         setState(() {
//                                           selectedCarMake = carMake;
//                                           selectedCarModel = null;
//                                           _selectedCarTrim = null;
//                                         });
//                                         // ✅ FIX: pass the make's logo image
//                                         // too, so Post.imageCarMake is set
//                                         // and the make icon shows in preview.
//                                         cubit.updateCarMakeValue(
//                                           carMake.name,
//                                           imageUrl: carMake.image,
//                                         );
//                                         _fetchCarModels(carMake.id!);
//                                       },
//                                       onCarModelSelected: (carModel) {
//                                         setState(() {
//                                           selectedCarModel = carModel;
//                                           _selectedCarTrim = null;
//                                         });
//                                         cubit.updateCarModelValue(
//                                           carModel.name,
//                                         );
//                                         _fetchCarTrim(carModel.id!);
//                                       },
//                                       onCarTrimSelected: (carTrim) {
//                                         setState(
//                                           () => _selectedCarTrim = carTrim,
//                                         );
//                                         cubit.updateCarTrimValue(carTrim.name);
//                                       },
//                                     ),
//                                     verticalSpace(8),

//                                     TechnicalInformationSection(
//                                       config:
//                                           typeConfig['technical']
//                                               as Map<String, dynamic>,
//                                       isRental: isRent,
//                                       postType: pType,
//                                       showCondition: false,
//                                     ),
//                                     verticalSpace(8),

//                                     // Specification Information
//                                     SpecificationInformationSection(
//                                       config:
//                                           typeConfig['specification']
//                                               as Map<String, dynamic>,
//                                       bodyType: widget.bodyType,
//                                       motorWorld: widget.motorWorld,
//                                       isRental: isRent,
//                                       postType: pType,
//                                     ),
//                                     verticalSpace(8),

//                                     HighlightsInformationSection(
//                                       config:
//                                           typeConfig['highlights']
//                                               as Map<String, dynamic>,
//                                       postType: pType,
//                                     ),
//                                     isRent ? SizedBox() : verticalSpace(8),
//                                     PriceInformationSection(
//                                       config:
//                                           typeConfig['price']
//                                               as Map<String, dynamic>,
//                                       postType: pType,
//                                     ),

//                                     verticalSpace(8),
//                                     const ContactInformationSection(),
//                                     verticalSpace(10),

//                                     // Buttons
//                                     Padding(
//                                       padding: const EdgeInsets.symmetric(
//                                         horizontal: 12,
//                                         vertical: 10,
//                                       ),
//                                       child: Column(
//                                         children: [
//                                           Row(
//                                             mainAxisAlignment:
//                                                 MainAxisAlignment.center,
//                                             children: [
//                                               OutlinedButton(
//                                                 onPressed: () {
//                                                   if (!formKey.currentState!
//                                                       .validate()) {
//                                                     ScaffoldMessenger.of(
//                                                       context,
//                                                     ).showSnackBar(
//                                                       SnackBar(
//                                                         content: Text(
//                                                           S
//                                                               .of(context)
//                                                               .pleaseFillAllFields,
//                                                         ),
//                                                       ),
//                                                     );
//                                                     return;
//                                                   }
//                                                   final missing = cubit
//                                                       .validateAllFields(pType);
//                                                   if (missing.isNotEmpty) {
//                                                     ScaffoldMessenger.of(
//                                                       context,
//                                                     ).showSnackBar(
//                                                       SnackBar(
//                                                         content: Text(
//                                                           S
//                                                               .of(context)
//                                                               .missingFieldsWithList(
//                                                                 missing.join(
//                                                                   ", ",
//                                                                 ),
//                                                               ),
//                                                         ),
//                                                       ),
//                                                     );
//                                                     return;
//                                                   }
//                                                   final postDetails = cubit
//                                                       .collectPostData();
//                                                   Navigator.of(context).push(
//                                                     MaterialPageRoute(
//                                                       builder: (_) =>
//                                                           PreviewPostScreen(
//                                                             post: postDetails,
//                                                           ),
//                                                     ),
//                                                   );
//                                                 },
//                                                 style: OutlinedButton.styleFrom(
//                                                   side: const BorderSide(
//                                                     color: Colors.transparent,
//                                                     width: 1.2,
//                                                   ),
//                                                   shape: RoundedRectangleBorder(
//                                                     borderRadius:
//                                                         BorderRadius.circular(
//                                                           8,
//                                                         ),
//                                                   ),
//                                                   padding:
//                                                       const EdgeInsets.symmetric(
//                                                         horizontal: 24,
//                                                         vertical: 12,
//                                                       ),
//                                                 ),
//                                                 child: Text(
//                                                   S.of(context).view,
//                                                   style:
//                                                       TextStyles.font16BlackBold(
//                                                         context,
//                                                       ),
//                                                 ),
//                                               ),
//                                               const SizedBox(width: 8),
//                                               AppTextButton(
//                                                 buttonWidth: 100,
//                                                 backgroundColor:
//                                                     ColorsManager.deepGold(
//                                                       context,
//                                                     ),
//                                                 buttonText: S
//                                                     .of(context)
//                                                     .confirm,
//                                                 textStyle:
//                                                     TextStyles.font16BlackBold(
//                                                       context,
//                                                     ),
//                                                 onPressed: () async {
//                                                   if (!cubit.validateImages()) {
//                                                     ScaffoldMessenger.of(
//                                                       context,
//                                                     ).showSnackBar(
//                                                       SnackBar(
//                                                         content: Text(
//                                                           S
//                                                               .of(context)
//                                                               .youMustHaveAtLeast2Images,
//                                                         ),
//                                                       ),
//                                                     );
//                                                     return;
//                                                   }
//                                                   if (!formKey.currentState!
//                                                       .validate()) {
//                                                     ScaffoldMessenger.of(
//                                                       context,
//                                                     ).showSnackBar(
//                                                       SnackBar(
//                                                         content: Text(
//                                                           S
//                                                               .of(context)
//                                                               .pleaseFillAllFields,
//                                                         ),
//                                                       ),
//                                                     );
//                                                     return;
//                                                   }
//                                                   final missing = cubit
//                                                       .validateAllFields(pType);
//                                                   if (missing.isNotEmpty) {
//                                                     ScaffoldMessenger.of(
//                                                       context,
//                                                     ).showSnackBar(
//                                                       SnackBar(
//                                                         content: Text(
//                                                           S
//                                                               .of(context)
//                                                               .missingFieldsWithList(
//                                                                 missing.join(
//                                                                   ", ",
//                                                                 ),
//                                                               ),
//                                                         ),
//                                                       ),
//                                                     );
//                                                     return;
//                                                   }
//                                                   if (_mainCategoryId != null &&
//                                                       _subCategoryId != null) {
//                                                     debugPrint(
//                                                       '📋 UPLOAD: mainCategoryId=$_mainCategoryId subCategoryId=$_subCategoryId',
//                                                     );
//                                                     await cubit.uploadPost(
//                                                       catId: _subCategoryId!,
//                                                       mainCatId:
//                                                           _mainCategoryId!,
//                                                       context: context,
//                                                     );
//                                                   }
//                                                 },
//                                               ),
//                                               SizedBox(width: 8),
//                                               Expanded(
//                                                 child: AskDamarotaButton(
//                                                   phoneNumber: '971525081585',
//                                                   title: 'damarota',
//                                                 ),
//                                               ),
//                                             ],
//                                           ),
//                                           SizedBox(height: 12),
//                                         ],
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                           ),
//                         );
//                       },
//                     );
//                   },
//                 ), // inner Builder
//               ), // BlocProvider<BasePostFormCubit>.value
//             ); // BlocListener<GetProfileCubit, GetProfileState>
//           },
//         ), // outer Builder (providerCtx)
//       ), // BlocProvider<AddPostFormCubit>
//     ); // BlocProvider<GetProfileCubit>
//   }

//   void _showCarMakeBottomSheet(BuildContext context, AddPostFormCubit cubit) {
//     List<CarMake> filteredCarMakes = [];
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (ctx) {
//         return StatefulBuilder(
//           builder: (ctx, setStateBS) {
//             if (filteredCarMakes.isEmpty) {
//               carMakesFuture.then((makes) {
//                 setStateBS(() => filteredCarMakes = [...makes]);
//               });
//             }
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
//                         carMakesFuture.then((makes) {
//                           setStateBS(() {
//                             filteredCarMakes = makes
//                                 .where(
//                                   (m) => (m.name ?? '').toLowerCase().contains(
//                                     query.toLowerCase(),
//                                   ),
//                                 )
//                                 .toList();
//                           });
//                         });
//                       },
//                     ),
//                     const SizedBox(height: 16),
//                     Expanded(
//                       child: FutureBuilder<List<CarMake>>(
//                         future: carMakesFuture,
//                         builder: (ctx, snapshot) {
//                           if (snapshot.connectionState ==
//                               ConnectionState.waiting) {
//                             return const Center(
//                               child: CupertinoActivityIndicator(),
//                             );
//                           }
//                           if (!snapshot.hasData || snapshot.data!.isEmpty) {
//                             return Center(
//                               child: Text(S.of(context).noCarMakesAvailable),
//                             );
//                           }
//                           return ListView.builder(
//                             itemCount: filteredCarMakes.length,
//                             itemBuilder: (ctx, index) {
//                               final carMake = filteredCarMakes[index];
//                               return ListTile(
//                                 leading:
//                                     carMake.image != null &&
//                                         carMake.image!.isNotEmpty
//                                     ? CachedNetworkImage(
//                                         imageUrl:
//                                             '${ApiConstants.imageApi}${carMake.image}',
//                                         width: 24,
//                                         height: 24,
//                                         fit: BoxFit.cover,
//                                         placeholder: (context, url) =>
//                                             const Center(
//                                               child:
//                                                   CircularProgressIndicator(),
//                                             ),
//                                         errorWidget: (context, url, error) =>
//                                             const Icon(
//                                               Icons.directions_car,
//                                               size: 24,
//                                             ),
//                                       )
//                                     : const Icon(Icons.car_repair, size: 24),
//                                 title: Text(
//                                   CarMakeArabicNames.display(
//                                     context,
//                                     carMake.name,
//                                   ),
//                                 ),

//                                 trailing: carMake == selectedCarMake
//                                     ? const Icon(
//                                         Icons.check,
//                                         color: Colors.blue,
//                                       )
//                                     : null,
//                                 onTap: () {
//                                   setState(() {
//                                     selectedCarMake = carMake;
//                                     selectedCarModel = null;
//                                     _selectedCarTrim = null;
//                                   });
//                                   // ✅ FIX: same as above — pass the image
//                                   // so the preview shows the make icon.
//                                   cubit.updateCarMakeValue(
//                                     carMake.name,
//                                     imageUrl: carMake.image,
//                                   );
//                                   carModelsFuture = carModelService
//                                       .getCarModelsByMakeId(carMake.id!);
//                                   Navigator.pop(ctx);
//                                 },
//                               );
//                             },
//                           );
//                         },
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
// }

// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:damarota_new/core/helpers/spacing.dart';
// import 'package:damarota_new/core/widgets/ask_damarota_button.dart';
// import 'package:damarota_new/generated/l10n.dart';
// import 'package:damarota_new/core/shared_constants.dart';
// import 'package:damarota_new/core/theming/colors.dart';
// import 'package:damarota_new/core/theming/styles.dart';
// import 'package:damarota_new/core/widgets/app_text_booton.dart';
// import 'package:damarota_new/core/widgets/damarota_logo.dart';
// import 'package:dio/dio.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';

// import '../../../core/cache_helper.dart';
// import '../../../core/helpers/car_make_arabic_names.dart';
// import '../../../core/networking/api_constants.dart';
// import '../../../core/data/local_categories_data.dart';
// import '../../carMake/carMake_model.dart';
// import '../../carMake/carMake_service.dart';
// import '../../carModel/carModel.dart';
// import '../../carModel/carModel_service.dart';
// import '../../carTrim/carTrim_model.dart';
// import '../../carTrim/carTrim_service.dart';
// import '../../filtering_sorting/sort_filter_variable.dart';
// import '../../home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
// import '../../home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_state.dart';
// import '../../home/screens/damarota_page_screens/profile_subscriber_screen/add_screen/preview_post_screen.dart';
// import '../../home/screens/damarota_page_screens/profile_subscriber_screen/profile.dart';
// import '../../posts/variable/add&update.dart' as globals;
// import '../cubit/add_post_cubit.dart';
// import '../cubit/base_post_form_cubit.dart';
// import '../cubit/post_form_state.dart';
// import '../data/post_type_config.dart';
// import '../widgets/post_type_section.dart';
// import '../widgets/car_condition_section.dart';
// import '../widgets/brand_information_section.dart';
// import '../widgets/contact_information_section.dart';
// import '../widgets/highlights_information_section.dart';
// import '../widgets/price_information_section.dart';
// import '../widgets/specification_information_section.dart';
// import '../widgets/technical_information_section.dart';
// import 'add_post_images.dart';

// class AddPostScreenNew extends StatefulWidget {
//   final String? bodyType;
//   final String? motorWorld;

//   const AddPostScreenNew({super.key, this.bodyType, this.motorWorld});

//   @override
//   State<AddPostScreenNew> createState() => _AddPostScreenNewState();
// }

// class _AddPostScreenNewState extends State<AddPostScreenNew> {
//   final formKey = GlobalKey<FormState>();
//   int? _mainCategoryId;
//   int? _subCategoryId;

//   late final CarMakeService carMakeService;
//   late Future<List<CarMake>> carMakesFuture;
//   CarMake? selectedCarMake;

//   late final CarModelService carModelService;
//   Future<List<CarModel>>? carModelsFuture;
//   CarModel? selectedCarModel;

//   late final CarTrimService _carTrimService;
//   Future<List<CarTrim>>? _carTrimsFuture;
//   CarTrim? _selectedCarTrim;

//   // ✅ FIX: نحتفظ بآخر pType معروف عشان لما الـ state يبقى Loading أو
//   // Error مانرجعش لـ 'sellNew' ونكسر حقول الـ Rent.
//   String _lastKnownPostType = 'sellNew';

//   late final GetProfileCubit _profileCubit;

//   @override
//   void initState() {
//     super.initState();
//     _init();

//     carMakeService = CarMakeService(Dio());
//     carMakesFuture = carMakeService.getCarMakes();
//     carModelService = CarModelService();
//     _carTrimService = CarTrimService(Dio());

//     _profileCubit = GetProfileCubit()..getProfile(uId!);
//   }

//   Future<void> _init() async {
//     final mainCatName = GlobalCacheHelper.getData('profileBusinessCity');
//     final subCatName = GlobalCacheHelper.getData('profileBusinessZone');

//     if (mainCatName != null && subCatName != null) {
//       String normalizedSub = subCatName.trim();
//       if (normalizedSub.toLowerCase().endsWith(' zone')) {
//         normalizedSub = normalizedSub
//             .substring(0, normalizedSub.length - 5)
//             .trim();
//       }
//       _mainCategoryId = LocalCategoriesData.getMainCategoryIdByName(
//         mainCatName,
//       );
//       if (_mainCategoryId != null) {
//         _subCategoryId = LocalCategoriesData.getSubCategoryIdByNames(
//           mainCatName,
//           normalizedSub,
//         );
//       }
//       debugPrint(
//         '📋 AddPost _init: mainCat="$mainCatName" subCat="$subCatName" '
//         'normalized="$normalizedSub" => mainId=$_mainCategoryId subId=$_subCategoryId',
//       );
//     }
//   }

//   void _fetchCarModels(int carMakeId) {
//     setState(() {
//       carModelsFuture = carModelService.getCarModelsByMakeId(carMakeId);
//       selectedCarModel = null;
//     });
//   }

//   void _fetchCarTrim(int carModelId) {
//     setState(() {
//       _carTrimsFuture = _carTrimService.getCarTrims(carModelId);
//       _selectedCarTrim = null;
//     });
//   }

//   @override
//   void dispose() {
//     resetFilters();
//     globals.resetAllGlobalVariables();
//     _profileCubit.close();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider<GetProfileCubit>.value(
//       value: _profileCubit,
//       child: BlocProvider(
//         create: (_) {
//           final c = AddPostFormCubit();
//           if (widget.motorWorld != null) c.updateMotorWorld(widget.motorWorld);
//           if (widget.bodyType != null) c.updateBodyType(widget.bodyType);
//           return c;
//         },
//         child: Builder(
//           builder: (providerCtx) {
//             final cubit = providerCtx.read<AddPostFormCubit>();

//             return BlocListener<GetProfileCubit, GetProfileState>(
//               listener: (context, state) {
//                 if (state is GetProfileLoaded) {
//                   final profile = state.profile;
//                   cubit.setUserInfo(
//                     firstName: profile.firstName,
//                     lastName: profile.lastName,
//                     firstNameArabic: profile.firstNameArabic,
//                     lastNameArabic: profile.lastNameArabic,
//                     city: profile.city,
//                     subscriberType: profile.subscriberType,
//                     latitude: profile.latitude,
//                     longitude: profile.longitude,
//                     isVerifiedSeller: profile.isVerifiedSeller,
//                     businessZone: profile.businessZone,
//                     imageLogo: profile.imageLogo,
//                   );
//                 }
//               },
//               child: BlocProvider<BasePostFormCubit>.value(
//                 value: cubit,
//                 child: Builder(
//                   builder: (context) {
//                     return BlocConsumer<AddPostFormCubit, PostFormState>(
//                       listener: (context, state) {
//                         if (state is PostFormLoadingState) {
//                           showDialog(
//                             context: context,
//                             barrierDismissible: false,
//                             builder: (_) => Center(
//                               child: CupertinoActivityIndicator(
//                                 color: ColorsManager.mainBlue(context),
//                               ),
//                             ),
//                           );
//                         } else if (state is PostFormSuccessState) {
//                           if (Navigator.of(context).canPop())
//                             Navigator.of(context).pop();
//                           Constants.showToast(
//                             msg: S.of(context).postAddedSuccessfully,
//                           );
//                           final profileCubit = GetProfileCubit()
//                             ..getProfile(uId!);
//                           Navigator.pushReplacement(
//                             context,
//                             PageRouteBuilder(
//                               pageBuilder: (ctx, anim, secAnim) =>
//                                   BlocProvider.value(
//                                     value: profileCubit,
//                                     child: ProfileScreen(),
//                                   ),
//                               transitionsBuilder: (ctx, anim, secAnim, child) {
//                                 return SlideTransition(
//                                   position:
//                                       Tween(
//                                         begin: const Offset(1, 0),
//                                         end: Offset.zero,
//                                       ).animate(
//                                         CurvedAnimation(
//                                           parent: anim,
//                                           curve: Curves.easeInOut,
//                                         ),
//                                       ),
//                                   child: child,
//                                 );
//                               },
//                               transitionDuration: const Duration(
//                                 milliseconds: 450,
//                               ),
//                             ),
//                           );
//                           Future.delayed(const Duration(milliseconds: 100), () {
//                             cubit.resetLocalVariables();
//                             globals.resetAllGlobalVariables();
//                           });
//                         } else if (state is PostFormErrorState) {
//                           if (Navigator.of(context).canPop())
//                             Navigator.of(context).pop();
//                           Constants.showToast(
//                             msg: state.errorMessage,
//                             color: Colors.black,
//                           );
//                         }
//                       },
//                       builder: (context, state) {
//                         // ✅ FIX: بدل ما نقرأ الـ pType من الـ state (اللي
//                         // ممكن يكون Loading أو Error فيرجع 'sellNew')،
//                         // بنقراه مباشرة من الـ cubit.derivedPostType اللي
//                         // بيعتمد على profileBusinessCity وبيرجع 'rent' دايمًا
//                         // لحسابات الرينت بغض النظر عن حالة الـ state.
//                         //
//                         // كمان بنحفظ آخر قيمة معروفة في _lastKnownPostType
//                         // عشان لو الـ cubit اتعمله dispose أو حاجة غريبة
//                         // يفضل بيرجع آخر قيمة صح.
//                         final pType = cubit.derivedPostType;
//                         if (pType.isNotEmpty) {
//                           _lastKnownPostType = pType;
//                         }
//                         final effectivePType = pType.isNotEmpty
//                             ? pType
//                             : _lastKnownPostType;

//                         final isRent = effectivePType == 'rent';
//                         final typeConfig =
//                             PostTypeConfig.getPostTypeConfig(
//                                   effectivePType,
//                                 )['addPost']
//                                 as Map<String, dynamic>;

//                         return Scaffold(
//                           appBar: AppBar(
//                             backgroundColor: Theme.of(
//                               context,
//                             ).scaffoldBackgroundColor,
//                             centerTitle: false,
//                             titleSpacing: 0.w,
//                             automaticallyImplyLeading: false,
//                             leadingWidth: 30.w,
//                             title: const DamarotaAppBarLogo(),
//                             actions: [
//                               Padding(
//                                 padding: EdgeInsets.symmetric(horizontal: 15.w),
//                                 child: Text(
//                                   S.of(context).addPost,
//                                   style: TextStyles.font14BlackBold(context),
//                                 ),
//                               ),
//                               horizontalSpace(2),
//                             ],
//                             leading: IconButton(
//                               icon: const Icon(Icons.arrow_back_ios_new),
//                               onPressed: () => Navigator.pop(context),
//                             ),
//                           ),
//                           body: SingleChildScrollView(
//                             child: Form(
//                               key: formKey,
//                               child: Padding(
//                                 padding: const EdgeInsets.all(8.0),
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.center,
//                                   children: [
//                                     // Car Condition
//                                     isRent
//                                         ? const SizedBox.shrink()
//                                         : CarConditionSection(
//                                             postType: effectivePType,
//                                             config:
//                                                 typeConfig['technical']
//                                                     as Map<String, dynamic>,
//                                           ),
//                                     isRent
//                                         ? const SizedBox.shrink()
//                                         : verticalSpace(8),

//                                     const AddPostImages(),
//                                     verticalSpace(8),

//                                     // Brand Information
//                                     BrandInformationSection(
//                                       carMakesFuture: carMakesFuture,
//                                       carModelsFuture: carModelsFuture,
//                                       carTrimsFuture: _carTrimsFuture,
//                                       selectedCarMake: selectedCarMake,
//                                       selectedCarModel: selectedCarModel,
//                                       selectedCarTrim: _selectedCarTrim,
//                                       onShowCarMakeSheet: () =>
//                                           _showCarMakeBottomSheet(
//                                             context,
//                                             cubit,
//                                           ),
//                                       onCarMakeSelected: (carMake) {
//                                         setState(() {
//                                           selectedCarMake = carMake;
//                                           selectedCarModel = null;
//                                           _selectedCarTrim = null;
//                                         });
//                                         cubit.updateCarMakeValue(
//                                           carMake.name,
//                                           imageUrl: carMake.image,
//                                         );
//                                         _fetchCarModels(carMake.id!);
//                                       },
//                                       onCarModelSelected: (carModel) {
//                                         setState(() {
//                                           selectedCarModel = carModel;
//                                           _selectedCarTrim = null;
//                                         });
//                                         cubit.updateCarModelValue(
//                                           carModel.name,
//                                         );
//                                         _fetchCarTrim(carModel.id!);
//                                       },
//                                       onCarTrimSelected: (carTrim) {
//                                         setState(
//                                           () => _selectedCarTrim = carTrim,
//                                         );
//                                         cubit.updateCarTrimValue(carTrim.name);
//                                       },
//                                     ),
//                                     verticalSpace(8),

//                                     TechnicalInformationSection(
//                                       config:
//                                           typeConfig['technical']
//                                               as Map<String, dynamic>,
//                                       isRental: isRent,
//                                       postType: effectivePType,
//                                       showCondition: false,
//                                     ),
//                                     verticalSpace(8),

//                                     // Specification Information
//                                     SpecificationInformationSection(
//                                       config:
//                                           typeConfig['specification']
//                                               as Map<String, dynamic>,
//                                       bodyType: widget.bodyType,
//                                       motorWorld: widget.motorWorld,
//                                       isRental: isRent,
//                                       postType: effectivePType,
//                                     ),
//                                     verticalSpace(8),

//                                     HighlightsInformationSection(
//                                       config:
//                                           typeConfig['highlights']
//                                               as Map<String, dynamic>,
//                                       postType: effectivePType,
//                                     ),
//                                     isRent ? SizedBox() : verticalSpace(8),
//                                     PriceInformationSection(
//                                       config:
//                                           typeConfig['price']
//                                               as Map<String, dynamic>,
//                                       postType: effectivePType,
//                                     ),

//                                     verticalSpace(8),
//                                     const ContactInformationSection(),
//                                     verticalSpace(10),

//                                     // Buttons
//                                     Padding(
//                                       padding: const EdgeInsets.symmetric(
//                                         horizontal: 12,
//                                         vertical: 10,
//                                       ),
//                                       child: Column(
//                                         children: [
//                                           Row(
//                                             mainAxisAlignment:
//                                                 MainAxisAlignment.center,
//                                             children: [
//                                               OutlinedButton(
//                                                 onPressed: () {
//                                                   if (!formKey.currentState!
//                                                       .validate()) {
//                                                     ScaffoldMessenger.of(
//                                                       context,
//                                                     ).showSnackBar(
//                                                       SnackBar(
//                                                         content: Text(
//                                                           S
//                                                               .of(context)
//                                                               .pleaseFillAllFields,
//                                                         ),
//                                                       ),
//                                                     );
//                                                     return;
//                                                   }
//                                                   final missing = cubit
//                                                       .validateAllFields(
//                                                         effectivePType,
//                                                       );
//                                                   if (missing.isNotEmpty) {
//                                                     ScaffoldMessenger.of(
//                                                       context,
//                                                     ).showSnackBar(
//                                                       SnackBar(
//                                                         content: Text(
//                                                           S
//                                                               .of(context)
//                                                               .missingFieldsWithList(
//                                                                 missing.join(
//                                                                   ", ",
//                                                                 ),
//                                                               ),
//                                                         ),
//                                                       ),
//                                                     );
//                                                     return;
//                                                   }
//                                                   final postDetails = cubit
//                                                       .collectPostData();
//                                                   Navigator.of(context).push(
//                                                     MaterialPageRoute(
//                                                       builder: (_) =>
//                                                           PreviewPostScreen(
//                                                             post: postDetails,
//                                                           ),
//                                                     ),
//                                                   );
//                                                 },
//                                                 style: OutlinedButton.styleFrom(
//                                                   side: const BorderSide(
//                                                     color: Colors.transparent,
//                                                     width: 1.2,
//                                                   ),
//                                                   shape: RoundedRectangleBorder(
//                                                     borderRadius:
//                                                         BorderRadius.circular(
//                                                           8,
//                                                         ),
//                                                   ),
//                                                   padding:
//                                                       const EdgeInsets.symmetric(
//                                                         horizontal: 24,
//                                                         vertical: 12,
//                                                       ),
//                                                 ),
//                                                 child: Text(
//                                                   S.of(context).view,
//                                                   style:
//                                                       TextStyles.font16BlackBold(
//                                                         context,
//                                                       ),
//                                                 ),
//                                               ),
//                                               const SizedBox(width: 8),
//                                               AppTextButton(
//                                                 buttonWidth: 100,
//                                                 backgroundColor:
//                                                     ColorsManager.deepGold(
//                                                       context,
//                                                     ),
//                                                 buttonText: S
//                                                     .of(context)
//                                                     .confirm,
//                                                 textStyle:
//                                                     TextStyles.font16BlackBold(
//                                                       context,
//                                                     ),
//                                                 onPressed: () async {
//                                                   if (!cubit.validateImages()) {
//                                                     ScaffoldMessenger.of(
//                                                       context,
//                                                     ).showSnackBar(
//                                                       SnackBar(
//                                                         content: Text(
//                                                           S
//                                                               .of(context)
//                                                               .youMustHaveAtLeast2Images,
//                                                         ),
//                                                       ),
//                                                     );
//                                                     return;
//                                                   }
//                                                   if (!formKey.currentState!
//                                                       .validate()) {
//                                                     ScaffoldMessenger.of(
//                                                       context,
//                                                     ).showSnackBar(
//                                                       SnackBar(
//                                                         content: Text(
//                                                           S
//                                                               .of(context)
//                                                               .pleaseFillAllFields,
//                                                         ),
//                                                       ),
//                                                     );
//                                                     return;
//                                                   }
//                                                   final missing = cubit
//                                                       .validateAllFields(
//                                                         effectivePType,
//                                                       );
//                                                   if (missing.isNotEmpty) {
//                                                     ScaffoldMessenger.of(
//                                                       context,
//                                                     ).showSnackBar(
//                                                       SnackBar(
//                                                         content: Text(
//                                                           S
//                                                               .of(context)
//                                                               .missingFieldsWithList(
//                                                                 missing.join(
//                                                                   ", ",
//                                                                 ),
//                                                               ),
//                                                         ),
//                                                       ),
//                                                     );
//                                                     return;
//                                                   }
//                                                   if (_mainCategoryId != null &&
//                                                       _subCategoryId != null) {
//                                                     debugPrint(
//                                                       '📋 UPLOAD: mainCategoryId=$_mainCategoryId subCategoryId=$_subCategoryId',
//                                                     );
//                                                     await cubit.uploadPost(
//                                                       catId: _subCategoryId!,
//                                                       mainCatId:
//                                                           _mainCategoryId!,
//                                                       context: context,
//                                                     );
//                                                   }
//                                                 },
//                                               ),
//                                               SizedBox(width: 8),
//                                               Expanded(
//                                                 child: AskDamarotaButton(
//                                                   phoneNumber: '971525081585',
//                                                   title: 'damarota',
//                                                 ),
//                                               ),
//                                             ],
//                                           ),
//                                           SizedBox(height: 12),
//                                         ],
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                           ),
//                         );
//                       },
//                     );
//                   },
//                 ),
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }

//   void _showCarMakeBottomSheet(BuildContext context, AddPostFormCubit cubit) {
//     List<CarMake> filteredCarMakes = [];
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (ctx) {
//         return StatefulBuilder(
//           builder: (ctx, setStateBS) {
//             if (filteredCarMakes.isEmpty) {
//               carMakesFuture.then((makes) {
//                 setStateBS(() => filteredCarMakes = [...makes]);
//               });
//             }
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
//                         carMakesFuture.then((makes) {
//                           setStateBS(() {
//                             filteredCarMakes = makes
//                                 .where(
//                                   (m) => (m.name ?? '').toLowerCase().contains(
//                                     query.toLowerCase(),
//                                   ),
//                                 )
//                                 .toList();
//                           });
//                         });
//                       },
//                     ),
//                     const SizedBox(height: 16),
//                     Expanded(
//                       child: FutureBuilder<List<CarMake>>(
//                         future: carMakesFuture,
//                         builder: (ctx, snapshot) {
//                           if (snapshot.connectionState ==
//                               ConnectionState.waiting) {
//                             return const Center(
//                               child: CupertinoActivityIndicator(),
//                             );
//                           }
//                           if (!snapshot.hasData || snapshot.data!.isEmpty) {
//                             return Center(
//                               child: Text(S.of(context).noCarMakesAvailable),
//                             );
//                           }
//                           return ListView.builder(
//                             itemCount: filteredCarMakes.length,
//                             itemBuilder: (ctx, index) {
//                               final carMake = filteredCarMakes[index];
//                               return ListTile(
//                                 leading:
//                                     carMake.image != null &&
//                                         carMake.image!.isNotEmpty
//                                     ? CachedNetworkImage(
//                                         imageUrl:
//                                             '${ApiConstants.imageApi}${carMake.image}',
//                                         width: 24,
//                                         height: 24,
//                                         fit: BoxFit.cover,
//                                         placeholder: (context, url) =>
//                                             const Center(
//                                               child:
//                                                   CircularProgressIndicator(),
//                                             ),
//                                         errorWidget: (context, url, error) =>
//                                             const Icon(
//                                               Icons.directions_car,
//                                               size: 24,
//                                             ),
//                                       )
//                                     : const Icon(Icons.car_repair, size: 24),
//                                 title: Text(
//                                   CarMakeArabicNames.display(
//                                     context,
//                                     carMake.name,
//                                   ),
//                                 ),
//                                 trailing: carMake == selectedCarMake
//                                     ? const Icon(
//                                         Icons.check,
//                                         color: Colors.blue,
//                                       )
//                                     : null,
//                                 onTap: () {
//                                   setState(() {
//                                     selectedCarMake = carMake;
//                                     selectedCarModel = null;
//                                     _selectedCarTrim = null;
//                                   });
//                                   cubit.updateCarMakeValue(
//                                     carMake.name,
//                                     imageUrl: carMake.image,
//                                   );
//                                   carModelsFuture = carModelService
//                                       .getCarModelsByMakeId(carMake.id!);
//                                   Navigator.pop(ctx);
//                                 },
//                               );
//                             },
//                           );
//                         },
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
// }

import 'package:cached_network_image/cached_network_image.dart';
import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/widgets/ask_damarota_button.dart';
import 'package:damarota_new/generated/l10n.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/core/widgets/app_text_booton.dart';
import 'package:damarota_new/core/widgets/damarota_logo.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/cache_helper.dart';
import '../../../core/helpers/car_make_arabic_names.dart';
import '../../../core/networking/api_constants.dart';
import '../../../core/data/local_categories_data.dart';
import '../../carMake/carMake_model.dart';
import '../../carMake/carMake_service.dart';
import '../../carModel/carModel.dart';
import '../../carModel/carModel_service.dart';
import '../../carTrim/carTrim_model.dart';
import '../../carTrim/carTrim_service.dart';
import '../../filtering_sorting/sort_filter_variable.dart';
import '../../home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
import '../../home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_state.dart';
import '../../home/screens/damarota_page_screens/profile_subscriber_screen/add_screen/preview_post_screen.dart';
import '../../home/screens/damarota_page_screens/profile_subscriber_screen/profile.dart';
import '../../posts/variable/add&update.dart' as globals;
import '../cubit/add_post_cubit.dart';
import '../cubit/base_post_form_cubit.dart';
import '../cubit/post_form_state.dart';
import '../data/post_type_config.dart';
import '../widgets/post_type_section.dart';
import '../widgets/car_condition_section.dart';
import '../widgets/brand_information_section.dart';
import '../widgets/contact_information_section.dart';
import '../widgets/highlights_information_section.dart';
import '../widgets/price_information_section.dart';
import '../widgets/specification_information_section.dart';
import '../widgets/technical_information_section.dart';
import 'add_post_images.dart';

class AddPostScreenNew extends StatefulWidget {
  final String? bodyType;
  final String? motorWorld;

  const AddPostScreenNew({super.key, this.bodyType, this.motorWorld});

  @override
  State<AddPostScreenNew> createState() => _AddPostScreenNewState();
}

class _AddPostScreenNewState extends State<AddPostScreenNew> {
  final formKey = GlobalKey<FormState>();
  int? _mainCategoryId;
  int? _subCategoryId;

  late final CarMakeService carMakeService;
  late Future<List<CarMake>> carMakesFuture;
  CarMake? selectedCarMake;

  late final CarModelService carModelService;
  Future<List<CarModel>>? carModelsFuture;
  CarModel? selectedCarModel;

  late final CarTrimService _carTrimService;
  Future<List<CarTrim>>? _carTrimsFuture;
  CarTrim? _selectedCarTrim;

  // ✅ FIX: نحتفظ بآخر pType معروف عشان لما الـ state يبقى Loading أو
  // Error مانرجعش لـ 'sellNew' ونكسر حقول الـ Rent.
  String _lastKnownPostType = 'sellNew';

  late final GetProfileCubit _profileCubit;

  @override
  void initState() {
    super.initState();
    _init();

    carMakeService = CarMakeService(Dio());
    carMakesFuture = carMakeService.getCarMakes();
    carModelService = CarModelService();
    _carTrimService = CarTrimService(Dio());

    _profileCubit = GetProfileCubit()..getProfile(uId!);
  }

  Future<void> _init() async {
    final mainCatName = GlobalCacheHelper.getData('profileBusinessCity');
    final subCatName = GlobalCacheHelper.getData('profileBusinessZone');

    if (mainCatName != null && subCatName != null) {
      String normalizedSub = subCatName.trim();
      if (normalizedSub.toLowerCase().endsWith(' zone')) {
        normalizedSub = normalizedSub
            .substring(0, normalizedSub.length - 5)
            .trim();
      }
      _mainCategoryId = LocalCategoriesData.getMainCategoryIdByName(
        mainCatName,
      );
      if (_mainCategoryId != null) {
        _subCategoryId = LocalCategoriesData.getSubCategoryIdByNames(
          mainCatName,
          normalizedSub,
        );
      }
      debugPrint(
        '📋 AddPost _init: mainCat="$mainCatName" subCat="$subCatName" '
        'normalized="$normalizedSub" => mainId=$_mainCategoryId subId=$_subCategoryId',
      );
    }
  }

  void _fetchCarModels(int carMakeId) {
    setState(() {
      carModelsFuture = carModelService.getCarModelsByMakeId(carMakeId);
      selectedCarModel = null;
    });
  }

  void _fetchCarTrim(int carModelId) {
    setState(() {
      _carTrimsFuture = _carTrimService.getCarTrims(carModelId);
      _selectedCarTrim = null;
    });
  }

  @override
  void dispose() {
    resetFilters();
    globals.resetAllGlobalVariables();
    _profileCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<GetProfileCubit>.value(
      value: _profileCubit,
      child: BlocProvider(
        create: (_) {
          final c = AddPostFormCubit();
          if (widget.motorWorld != null) c.updateMotorWorld(widget.motorWorld);
          if (widget.bodyType != null) c.updateBodyType(widget.bodyType);
          return c;
        },
        child: Builder(
          builder: (providerCtx) {
            final cubit = providerCtx.read<AddPostFormCubit>();

            return BlocListener<GetProfileCubit, GetProfileState>(
              listener: (context, state) {
                if (state is GetProfileLoaded) {
                  final profile = state.profile;
                  cubit.setUserInfo(
                    firstName: profile.firstName,
                    lastName: profile.lastName,
                    firstNameArabic: profile.firstNameArabic,
                    lastNameArabic: profile.lastNameArabic,
                    city: profile.city,
                    subscriberType: profile.subscriberType,
                    latitude: profile.latitude,
                    longitude: profile.longitude,
                    isVerifiedSeller: profile.isVerifiedSeller,
                    businessZone: profile.businessZone,
                    imageLogo: profile.imageLogo,
                  );
                }
              },
              child: BlocProvider<BasePostFormCubit>.value(
                value: cubit,
                child: Builder(
                  builder: (context) {
                    return BlocConsumer<AddPostFormCubit, PostFormState>(
                      listener: (context, state) {
                        if (state is PostFormLoadingState) {
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (_) => Center(
                              child: CupertinoActivityIndicator(
                                color: ColorsManager.mainBlue(context),
                              ),
                            ),
                          );
                        } else if (state is PostFormSuccessState) {
                          if (Navigator.of(context).canPop())
                            Navigator.of(context).pop();
                          Constants.showToast(
                            msg: S.of(context).postAddedSuccessfully,
                          );
                          final profileCubit = GetProfileCubit()
                            ..getProfile(uId!);
                          Navigator.pushReplacement(
                            context,
                            PageRouteBuilder(
                              pageBuilder: (ctx, anim, secAnim) =>
                                  BlocProvider.value(
                                    value: profileCubit,
                                    child: ProfileScreen(),
                                  ),
                              transitionsBuilder: (ctx, anim, secAnim, child) {
                                return SlideTransition(
                                  position:
                                      Tween(
                                        begin: const Offset(1, 0),
                                        end: Offset.zero,
                                      ).animate(
                                        CurvedAnimation(
                                          parent: anim,
                                          curve: Curves.easeInOut,
                                        ),
                                      ),
                                  child: child,
                                );
                              },
                              transitionDuration: const Duration(
                                milliseconds: 450,
                              ),
                            ),
                          );
                          Future.delayed(const Duration(milliseconds: 100), () {
                            cubit.resetLocalVariables();
                            globals.resetAllGlobalVariables();
                          });
                        } else if (state is PostFormErrorState) {
                          if (Navigator.of(context).canPop())
                            Navigator.of(context).pop();
                          Constants.showToast(
                            msg: state.errorMessage,
                            color: Colors.black,
                          );
                        }
                      },
                      builder: (context, state) {
                        // ✅ FIX: بدل ما نقرأ الـ pType من الـ state (اللي
                        // ممكن يكون Loading أو Error فيرجع 'sellNew')،
                        // بنقراه مباشرة من الـ cubit.derivedPostType اللي
                        // بيعتمد على profileBusinessCity وبيرجع 'rent' دايمًا
                        // لحسابات الرينت بغض النظر عن حالة الـ state.
                        //
                        // كمان بنحفظ آخر قيمة معروفة في _lastKnownPostType
                        // عشان لو الـ cubit اتعمله dispose أو حاجة غريبة
                        // يفضل بيرجع آخر قيمة صح.
                        final pType = cubit.derivedPostType;
                        if (pType.isNotEmpty) {
                          _lastKnownPostType = pType;
                        }
                        final effectivePType = pType.isNotEmpty
                            ? pType
                            : _lastKnownPostType;

                        final isRent = effectivePType == 'rent';
                        final typeConfig =
                            PostTypeConfig.getPostTypeConfig(
                                  effectivePType,
                                )['addPost']
                                as Map<String, dynamic>;

                        return Scaffold(
                          appBar: AppBar(
                            backgroundColor: Theme.of(
                              context,
                            ).scaffoldBackgroundColor,
                            centerTitle: false,
                            titleSpacing: 0.w,
                            automaticallyImplyLeading: false,
                            leadingWidth: 30.w,
                            title: const DamarotaAppBarLogo(),
                            actions: [
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 15.w),
                                child: Text(
                                  S.of(context).addPost,
                                  style: TextStyles.font14BlackBold(context),
                                ),
                              ),
                              horizontalSpace(2),
                            ],
                            leading: IconButton(
                              icon: const Icon(Icons.arrow_back_ios_new),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ),
                          body: SingleChildScrollView(
                            child: Form(
                              key: formKey,
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    // Car Condition
                                    isRent
                                        ? const SizedBox.shrink()
                                        : CarConditionSection(
                                            postType: effectivePType,
                                            config:
                                                typeConfig['technical']
                                                    as Map<String, dynamic>,
                                          ),
                                    isRent
                                        ? const SizedBox.shrink()
                                        : verticalSpace(8),

                                    const AddPostImages(),
                                    verticalSpace(8),

                                    // Brand Information
                                    BrandInformationSection(
                                      carMakesFuture: carMakesFuture,
                                      carModelsFuture: carModelsFuture,
                                      carTrimsFuture: _carTrimsFuture,
                                      selectedCarMake: selectedCarMake,
                                      selectedCarModel: selectedCarModel,
                                      selectedCarTrim: _selectedCarTrim,
                                      onShowCarMakeSheet: () =>
                                          _showCarMakeBottomSheet(
                                            context,
                                            cubit,
                                          ),
                                      onCarMakeSelected: (carMake) {
                                        setState(() {
                                          selectedCarMake = carMake;
                                          selectedCarModel = null;
                                          _selectedCarTrim = null;
                                        });
                                        cubit.updateCarMakeValue(
                                          carMake.name,
                                          imageUrl: carMake.image,
                                        );
                                        _fetchCarModels(carMake.id!);
                                      },
                                      onCarModelSelected: (carModel) {
                                        setState(() {
                                          selectedCarModel = carModel;
                                          _selectedCarTrim = null;
                                        });
                                        cubit.updateCarModelValue(
                                          carModel.name,
                                        );
                                        _fetchCarTrim(carModel.id!);
                                      },
                                      onCarTrimSelected: (carTrim) {
                                        setState(
                                          () => _selectedCarTrim = carTrim,
                                        );
                                        cubit.updateCarTrimValue(carTrim.name);
                                      },
                                    ),
                                    verticalSpace(8),

                                    TechnicalInformationSection(
                                      config:
                                          typeConfig['technical']
                                              as Map<String, dynamic>,
                                      isRental: isRent,
                                      postType: effectivePType,
                                      showCondition: false,
                                    ),
                                    verticalSpace(8),

                                    // Specification Information
                                    SpecificationInformationSection(
                                      config:
                                          typeConfig['specification']
                                              as Map<String, dynamic>,
                                      bodyType: widget.bodyType,
                                      motorWorld: widget.motorWorld,
                                      isRental: isRent,
                                      postType: effectivePType,
                                    ),
                                    verticalSpace(8),

                                    HighlightsInformationSection(
                                      config:
                                          typeConfig['highlights']
                                              as Map<String, dynamic>,
                                      postType: effectivePType,
                                    ),
                                    isRent ? SizedBox() : verticalSpace(8),
                                    PriceInformationSection(
                                      config:
                                          typeConfig['price']
                                              as Map<String, dynamic>,
                                      postType: effectivePType,
                                    ),

                                    verticalSpace(8),
                                    const ContactInformationSection(),
                                    verticalSpace(10),

                                    // Buttons
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 10,
                                      ),
                                      child: Column(
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              OutlinedButton(
                                                onPressed: () {
                                                  if (!formKey.currentState!
                                                      .validate()) {
                                                    ScaffoldMessenger.of(
                                                      context,
                                                    ).showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                          S
                                                              .of(context)
                                                              .pleaseFillAllFields,
                                                        ),
                                                      ),
                                                    );
                                                    return;
                                                  }
                                                  final missing = cubit
                                                      .validateAllFields(
                                                        effectivePType,
                                                      );
                                                  if (missing.isNotEmpty) {
                                                    ScaffoldMessenger.of(
                                                      context,
                                                    ).showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                          S
                                                              .of(context)
                                                              .missingFieldsWithList(
                                                                missing.join(
                                                                  ", ",
                                                                ),
                                                              ),
                                                        ),
                                                      ),
                                                    );
                                                    return;
                                                  }
                                                  final postDetails = cubit
                                                      .collectPostData();
                                                  Navigator.of(context).push(
                                                    MaterialPageRoute(
                                                      builder: (_) =>
                                                          PreviewPostScreen(
                                                            post: postDetails,
                                                          ),
                                                    ),
                                                  );
                                                },
                                                style: OutlinedButton.styleFrom(
                                                  side: const BorderSide(
                                                    color: Colors.transparent,
                                                    width: 1.2,
                                                  ),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8,
                                                        ),
                                                  ),
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 24,
                                                        vertical: 12,
                                                      ),
                                                ),
                                                child: Text(
                                                  S.of(context).view,
                                                  style:
                                                      TextStyles.font16BlackBold(
                                                        context,
                                                      ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              AppTextButton(
                                                buttonWidth: 100,
                                                backgroundColor:
                                                    ColorsManager.deepGold(
                                                      context,
                                                    ),
                                                buttonText: S
                                                    .of(context)
                                                    .confirm,
                                                textStyle:
                                                    TextStyles.font16BlackBold(
                                                      context,
                                                    ),
                                                onPressed: () async {
                                                  if (!cubit.validateImages()) {
                                                    ScaffoldMessenger.of(
                                                      context,
                                                    ).showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                          S
                                                              .of(context)
                                                              .youMustHaveAtLeast2Images,
                                                        ),
                                                      ),
                                                    );
                                                    return;
                                                  }
                                                  if (!formKey.currentState!
                                                      .validate()) {
                                                    ScaffoldMessenger.of(
                                                      context,
                                                    ).showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                          S
                                                              .of(context)
                                                              .pleaseFillAllFields,
                                                        ),
                                                      ),
                                                    );
                                                    return;
                                                  }
                                                  final missing = cubit
                                                      .validateAllFields(
                                                        effectivePType,
                                                      );
                                                  if (missing.isNotEmpty) {
                                                    ScaffoldMessenger.of(
                                                      context,
                                                    ).showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                          S
                                                              .of(context)
                                                              .missingFieldsWithList(
                                                                missing.join(
                                                                  ", ",
                                                                ),
                                                              ),
                                                        ),
                                                      ),
                                                    );
                                                    return;
                                                  }
                                                  if (_mainCategoryId != null &&
                                                      _subCategoryId != null) {
                                                    debugPrint(
                                                      '📋 UPLOAD: mainCategoryId=$_mainCategoryId subCategoryId=$_subCategoryId',
                                                    );
                                                    await cubit.uploadPost(
                                                      catId: _subCategoryId!,
                                                      mainCatId:
                                                          _mainCategoryId!,
                                                      context: context,
                                                    );
                                                  }
                                                },
                                              ),
                                              SizedBox(width: 8),
                                              Expanded(
                                                child: AskDamarotaButton(
                                                  phoneNumber: '971525081585',
                                                  title: 'damarota',
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 12),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _showCarMakeBottomSheet(BuildContext context, AddPostFormCubit cubit) {
    List<CarMake> filteredCarMakes = [];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setStateBS) {
            if (filteredCarMakes.isEmpty) {
              carMakesFuture.then((makes) {
                setStateBS(() => filteredCarMakes = [...makes]);
              });
            }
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
                        carMakesFuture.then((makes) {
                          setStateBS(() {
                            filteredCarMakes = makes
                                .where(
                                  (m) => (m.name ?? '').toLowerCase().contains(
                                    query.toLowerCase(),
                                  ),
                                )
                                .toList();
                          });
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: FutureBuilder<List<CarMake>>(
                        future: carMakesFuture,
                        builder: (ctx, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: CupertinoActivityIndicator(),
                            );
                          }
                          if (!snapshot.hasData || snapshot.data!.isEmpty) {
                            return Center(
                              child: Text(S.of(context).noCarMakesAvailable),
                            );
                          }
                          return ListView.builder(
                            itemCount: filteredCarMakes.length,
                            itemBuilder: (ctx, index) {
                              final carMake = filteredCarMakes[index];
                              return ListTile(
                                leading:
                                    carMake.image != null &&
                                        carMake.image!.isNotEmpty
                                    ? CachedNetworkImage(
                                        imageUrl:
                                            '${ApiConstants.imageApi}${carMake.image}',
                                        width: 24,
                                        height: 24,
                                        fit: BoxFit.cover,
                                        placeholder: (context, url) =>
                                            const Center(
                                              child:
                                                  CircularProgressIndicator(),
                                            ),
                                        errorWidget: (context, url, error) =>
                                            const Icon(
                                              Icons.directions_car,
                                              size: 24,
                                            ),
                                      )
                                    : const Icon(Icons.car_repair, size: 24),
                                title: Text(
                                  CarMakeArabicNames.display(
                                    context,
                                    carMake.name,
                                  ),
                                ),
                                trailing: carMake == selectedCarMake
                                    ? const Icon(
                                        Icons.check,
                                        color: Colors.blue,
                                      )
                                    : null,
                                onTap: () {
                                  setState(() {
                                    selectedCarMake = carMake;
                                    selectedCarModel = null;
                                    _selectedCarTrim = null;
                                  });
                                  cubit.updateCarMakeValue(
                                    carMake.name,
                                    imageUrl: carMake.image,
                                  );
                                  carModelsFuture = carModelService
                                      .getCarModelsByMakeId(carMake.id!);
                                  Navigator.pop(ctx);
                                },
                              );
                            },
                          );
                        },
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
}
