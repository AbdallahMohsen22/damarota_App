import 'dart:developer';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/core/widgets/damarota_logo.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/core/widgets/drop_down_button_list.dart';
import 'package:damarota_new/features/carModel/carModel.dart';
import 'package:damarota_new/features/filtering_sorting/sort_filter_variable.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/add_screen/cubit/add_post_cubit.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/add_screen/cubit/add_post_state.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/add_screen/preview_post_screen.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/widget/add_screens_widgets/pictures_post_widgets.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../core/GeneralService/maincatbyname.dart';
import '../../../../../../core/cache_helper.dart';
import '../../../../../../core/networking/api_constants.dart';
import '../../../../../../core/data/local_categories_data.dart';
import '../../../../../../core/theming/colors.dart';
import '../../../../../../core/widgets/app_text_booton.dart';
import '../../../../../carMake/carMake_model.dart';
import '../../../../../carMake/carMake_service.dart';
import '../../../../../carModel/carModel_service.dart';
import '../../../../../carTrim/carTrim_model.dart';
import '../../../../../carTrim/carTrim_service.dart';
import '../../../../../post/post_view.dart';
import '../../../../../posts/variable/add&update.dart';
import '../../../../widgets/contact_dialog.dart';
import '../../profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
import '../profile.dart';
import '../widget/add_screens_widgets/auction_information.dart';
import '../widget/add_screens_widgets/contact_information.dart';
import '../widget/add_screens_widgets/damage_information.dart';
import '../widget/add_screens_widgets/new_price.dart';
import '../widget/add_screens_widgets/specification_information.dart';
import '../widget/add_screens_widgets/technical_information.dart';

class AddPostScreen extends StatefulWidget {
  final String? bodyType;
  final String? motorWorld;
  final bool? isAddPost;

  const AddPostScreen(
      {super.key, this.isAddPost, this.bodyType, this.motorWorld});

  @override
  State<AddPostScreen> createState() => _AddPostScreenState();
}

class _AddPostScreenState extends State<AddPostScreen> {
  final formKey = GlobalKey<FormState>();
  int? _mainCategoryId;
  int? _subCategoryId;
  late final AddPostCubit _cc;
  late final CarMakeService carMakeService;
  late Future<List<CarMake>> carMakesFuture;
  CarMake? selectedCarMake;

  late final CarModelService carModelService;
  Future<List<CarModel>>? carModelsFuture;
  CarModel? selectedCarModel;

  late final CarTrimService _carTrimService;
  Future<List<CarTrim>>? _carTrimsFuture;
  CarTrim? _selectedCarTrim;
  // bool isDamage = profileBusinessActivity1 != 'Damage Cars' &&
  //     profileBusinessActivity1 != 'Used & Damage Cars' &&
  //     profileBusinessActivity1 != 'New & Damage Cars' &&
  //     profileBusinessActivity1 != 'Used & New & Damage';
  bool isDamage = !(carConditionValue?.contains('Damage') ?? false);
  bool isAuctionUsed =
      profileBusinessGate == 'Auction' && carConditionValue == 'Used';
  bool isrental = false;

  @override
  void initState() {
    super.initState();
    _cc = context.read<AddPostCubit>();
    _init();

    carMakeService = CarMakeService(Dio());
    carMakesFuture = carMakeService.getCarMakes();

    carModelService = CarModelService();
    _carTrimService = CarTrimService(Dio());

    // جلب أول قائمة من Car Makes لاستخدام أول عنصر منها لجلب الموديلات
    carMakesFuture.then((carMakes) {
      if (carMakes.isNotEmpty) {
        final firstCarMakeId = carMakes[0].id!;
        _fetchCarModels(firstCarMakeId);

        // ← نختار أول موديل لتحميل الترامات إذا توفر
        carModelService.getCarModelsByMakeId(firstCarMakeId).then((carModels) {
          if (carModels.isNotEmpty) {
            final firstCarModelId = carModels[0].id!;
            _fetchCarTrim(firstCarModelId);
          }
        });
      }
    });

    if (profileBusinessActivity1 != null &&
        profileBusinessActivity1!.isNotEmpty) {
      carConditionValue = profileBusinessActivity1?.split('-').first;
    }
    isDamage = !(carConditionValue?.contains('Damage') ?? false);
    isAuctionUsed =
        profileBusinessGate == 'Auction' && carConditionValue == 'Used';
  }

  Future<void> _init() async {
    final _mainCategoryName =
        GlobalCacheHelper.getData('profileBusinessCity'); // مثال: Trade
    final _subCategoryName =
        GlobalCacheHelper.getData('profileBusinessZone'); // مثال: Motor Zone

    print('🔍 [AddPost] businessCity: $_mainCategoryName');
    print('🔍 [AddPost] businessZone: $_subCategoryName');

    // ✅ Get IDs from local data instead of server
    if (_mainCategoryName != null && _subCategoryName != null) {
      // Normalize subCategoryName (remove "Zone" if present)
      String normalizedSubName = _subCategoryName.trim();
      if (normalizedSubName.toLowerCase().endsWith(' zone')) {
        normalizedSubName =
            normalizedSubName.substring(0, normalizedSubName.length - 5).trim();
      }

      print('🔍 [AddPost] Normalized subCategoryName: $normalizedSubName');

      // Get MainCategoryId from local data
      _mainCategoryId =
          LocalCategoriesData.getMainCategoryIdByName(_mainCategoryName);
      print('🔍 [AddPost] MainCategoryId from local: $_mainCategoryId');

      // Get SubCategoryId from local data
      if (_mainCategoryId != null) {
        _subCategoryId = LocalCategoriesData.getSubCategoryIdByNames(
          _mainCategoryName,
          normalizedSubName,
        );
        print('🔍 [AddPost] SubCategoryId from local: $_subCategoryId');
      }

      if (_mainCategoryId != null && _subCategoryId != null) {
        print('✅ [AddPost] mainCategoryId: $_mainCategoryId');
        print('✅ [AddPost] subCategoryId: $_subCategoryId');

        if (_mainCategoryId == 2) {
          isrental = true;
          print('🏷️ [AddPost] This is a Rental category');
        }
      } else {
        print('❌ [AddPost] Failed to get category IDs from local data.');
        print('   - MainCategoryId: $_mainCategoryId');
        print('   - SubCategoryId: $_subCategoryId');
      }
    } else {
      print('❌ [AddPost] MainCategoryName or SubCategoryName is null');
      print('   - MainCategoryName: $_mainCategoryName');
      print('   - SubCategoryName: $_subCategoryName');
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
      _selectedCarTrim = null; // ← إعادة تعيين القيمة المحددة
    });
  }

  void _updateCarCondition(String newCondition) {
    setState(() {
      carConditionValue = newCondition;
      isDamage = !(carConditionValue?.contains('Damage') ?? false);
      isAuctionUsed =
          profileBusinessGate == 'Auction' && carConditionValue == 'Used';
    });
  }

  @override
  void dispose() {
    resetFilters();
    resetAllGlobalVariables();
    _cc.resetLocalVariables();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    AddPostCubit cubit = AddPostCubit.get(context)!;
    return BlocProvider(
      create: (context) => AddPostCubit(),
      child: BlocConsumer<AddPostCubit, AddPostState>(
        listener: (context, state) {
          if (state is AddPostLoadingState) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (context) => Center(
                child: CupertinoActivityIndicator(
                  color: ColorsManager.mainBlue(context),
                ),
              ),
            );
          } else if (state is AddPostSuccessState) {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop(); // close loading dialog if open
            }
            Constants.showToast(msg: "تمت الاضافه بنجاح");
            final profileCubit = GetProfileCubit()..getProfile(uId!);

            Navigator.pushReplacement(
              context,
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) =>
                    BlocProvider.value(
                  value: profileCubit,
                  child: ProfileScreen(),
                ),
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) {
                  const begin = Offset(1.0, 0.0);
                  const end = Offset.zero;
                  final tween = Tween(begin: begin, end: end);
                  final curvedAnimation = CurvedAnimation(
                      parent: animation, curve: Curves.easeInOut);
                  return SlideTransition(
                    position: tween.animate(curvedAnimation),
                    child: child,
                  );
                },
                transitionDuration: Duration(milliseconds: 450),
              ),
            );

            Future.delayed(const Duration(milliseconds: 100), () {
              AddPostCubit.get(context)?.resetLocalVariables();
              resetAllGlobalVariables();
            });
          } else if (state is AddPostErrorState) {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop(); // close loading dialog if open
            }
            Constants.showToast(
              msg: state.errorMessage,
              color: Colors.black,
            );
          }
        },
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              centerTitle: false,
              titleSpacing: 0.w,
              automaticallyImplyLeading: false,
              leadingWidth: 30.w,
              title: const DamarotaAppBarLogo(),
              actions: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 15.w),
                  child: Text(
                    //'MOTOR $profileBusinessGate $profileBusinessActivity1',
                    'Add Post',
                    style: TextStyles.font14BlackBold(context),
                  ),
                ),
                horizontalSpace(2)
              ],
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            body: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  // mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      //"Add Picture to your listing , you can add up to 10 picture",
                      "Avoid using religious or political phrases or images.",
                      style: TextStyles.font12BlackBold(context),
                    ),
                    const AddPostsImages(),
                    verticalSpace(8),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 2.0.w),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).scaffoldBackgroundColor,
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 4.0.w, vertical: 4.0.h),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Brand Information",
                                style: TextStyles.font14BlackBold(context),
                              ),
                              verticalSpace(6),

                              // FutureBuilder for Car Make Dropdown
                              Container(
                                decoration: BoxDecoration(
                                  color:
                                      Theme.of(context).scaffoldBackgroundColor,
                                  borderRadius: BorderRadius.circular(7),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Car Make Dropdown
                                    FutureBuilder<List<CarMake>>(
                                      future: carMakesFuture,
                                      builder: (context, snapshot) {
                                        if (snapshot.connectionState ==
                                            ConnectionState.waiting) {
                                          return const Center(
                                              child:
                                                  CupertinoActivityIndicator());
                                        } else if (snapshot.hasError) {
                                          return Center(
                                              child: Text(
                                                  'Error: ${snapshot.error}'));
                                        } else if (!snapshot.hasData ||
                                            snapshot.data!.isEmpty) {
                                          return const Center(
                                              child: Text(
                                                  "No car makes available."));
                                        }

                                        final carMakes = snapshot.data!;

                                        return Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            // Text(
                                            //   'Car Make',
                                            //   style: TextStyles.font14DarkBlueMedium,
                                            // ),
                                            const SizedBox(height: 8),
                                            GestureDetector(
                                              onTap: () =>
                                                  _showCarMakeBottomSheetForAddScreen(
                                                      context),
                                              child: InputDecorator(
                                                decoration: InputDecoration(
                                                  isDense: true,
                                                  contentPadding:
                                                      EdgeInsets.symmetric(
                                                          horizontal: 20.w,
                                                          vertical: 12.h),
                                                  focusedBorder:
                                                      OutlineInputBorder(
                                                    borderSide: BorderSide(
                                                        color: ColorsManager
                                                            .deepGold(context),
                                                        width: 1.3),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            16.0),
                                                  ),
                                                  enabledBorder:
                                                      OutlineInputBorder(
                                                    borderSide: BorderSide(
                                                        color: ColorsManager
                                                            .lighterGray(
                                                                context),
                                                        width: 1.3),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            7.0),
                                                  ),
                                                  labelStyle: TextStyles
                                                      .font14LightGrayRegular(
                                                          context),
                                                  labelText: "Car Make",
                                                  fillColor: ColorsManager
                                                      .moreLightGray(context),
                                                  filled: true,
                                                ),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    selectedCarMake != null
                                                        ? Row(
                                                            children: [
                                                              if (selectedCarMake!
                                                                          .image !=
                                                                      null &&
                                                                  selectedCarMake!
                                                                      .image!
                                                                      .isNotEmpty)
                                                                CachedNetworkImage(
                                                                  imageUrl:
                                                                      '${ApiConstants.imageApi}${selectedCarMake!.image}',
                                                                  width: 24,
                                                                  height: 24,
                                                                  fit: BoxFit
                                                                      .cover,
                                                                  color: ColorsManager
                                                                      .deepGold(
                                                                          context),
                                                                  placeholder: (context,
                                                                          url) =>
                                                                      const Center(
                                                                          child:
                                                                              CircularProgressIndicator()),
                                                                  errorWidget: (context,
                                                                          url,
                                                                          error) =>
                                                                      const Icon(
                                                                          Icons
                                                                              .error),
                                                                )
                                                              else
                                                                const Icon(
                                                                    Icons
                                                                        .car_repair,
                                                                    size: 24),
                                                              const SizedBox(
                                                                  width: 8),
                                                              Text(selectedCarMake!
                                                                      .name ??
                                                                  "Unknown"),
                                                            ],
                                                          )
                                                        : Text(
                                                            "Select Car Make",
                                                            style: TextStyles
                                                                .font14LightGrayRegular(
                                                                    context)),
                                                    const Icon(
                                                        Icons.arrow_drop_down),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                    verticalSpace(6),
                                    // Car Model Dropdown
                                    FutureBuilder<List<CarModel>>(
                                      future: carModelsFuture,
                                      builder: (context, snapshot) {
                                        if (snapshot.connectionState ==
                                            ConnectionState.waiting) {
                                          return const Center(
                                              child:
                                                  CupertinoActivityIndicator());
                                        } else if (snapshot.hasError) {
                                          return Center(
                                              child: Text(
                                                  'Error: ${snapshot.error}'));
                                        } else if (!snapshot.hasData ||
                                            snapshot.data!.isEmpty) {
                                          return const Center(
                                              child: Text(
                                                  "No car models available."));
                                        }

                                        final carModels = snapshot.data!;

                                        return Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            DropdownButtonFormField<CarModel>(
                                              decoration: InputDecoration(
                                                isDense: true,
                                                contentPadding:
                                                    EdgeInsets.symmetric(
                                                        horizontal: 20.w,
                                                        vertical: 12.h),
                                                focusedBorder:
                                                    OutlineInputBorder(
                                                  borderSide: BorderSide(
                                                      color: ColorsManager
                                                          .deepGold(context),
                                                      width: 1.3),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          7.0),
                                                ),
                                                enabledBorder:
                                                    OutlineInputBorder(
                                                  borderSide: BorderSide(
                                                      color: ColorsManager
                                                          .lighterGray(context),
                                                      width: 1.3),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          7.0),
                                                ),
                                                labelStyle: TextStyles
                                                    .font14LightGrayRegular(
                                                        context),
                                                labelText: "Car Model",
                                                fillColor:
                                                    ColorsManager.moreLightGray(
                                                        context),
                                                filled: true,
                                              ),
                                              style: TextStyles
                                                  .font14DarkBlueMedium(
                                                      context),
                                              value: selectedCarModel,
                                              isExpanded: true,
                                              items: carModels.map((carModel) {
                                                return DropdownMenuItem<
                                                    CarModel>(
                                                  value: carModel,
                                                  child: Text(carModel.name ??
                                                      "Unknown"),
                                                );
                                              }).toList(),
                                              validator: (value) {
                                                if (value == null) {
                                                  return 'Please select a car model';
                                                }
                                                return null;
                                              },
                                              onChanged: (CarModel? value) {
                                                setState(() {
                                                  selectedCarModel = value;
                                                  _fetchCarTrim(value!.id!);
                                                });

                                                carModelValue =
                                                    selectedCarModel!.name;
                                                AddPostCubit.get(context)
                                                    ?.updatecarModelValue(
                                                        selectedCarModel!.name);
                                                print(
                                                    "Selected Car Model: $carModelValue");
                                              },
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                    verticalSpace(6),
                                    //car model drop down
                                    FutureBuilder<List<CarTrim>>(
                                      future: _carTrimsFuture,
                                      builder: (context, snapshot) {
                                        if (snapshot.connectionState ==
                                            ConnectionState.waiting) {
                                          return const Center(
                                              child:
                                                  CupertinoActivityIndicator());
                                        } else if (snapshot.hasError) {
                                          return Center(
                                              child: Text(
                                                  'Error: ${snapshot.error}'));
                                        } else if (!snapshot.hasData ||
                                            snapshot.data!.isEmpty) {
                                          return const Center(
                                              child: Text(
                                                  "No car trims available."));
                                        }

                                        final carTrims = snapshot.data!;

                                        return Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            DropdownButtonFormField<CarTrim>(
                                              decoration: InputDecoration(
                                                isDense: true,
                                                contentPadding:
                                                    EdgeInsets.symmetric(
                                                        horizontal: 20.w,
                                                        vertical: 12.h),
                                                focusedBorder:
                                                    OutlineInputBorder(
                                                  borderSide: BorderSide(
                                                      color: ColorsManager
                                                          .deepGold(context),
                                                      width: 1.3),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          7.0),
                                                ),
                                                enabledBorder:
                                                    OutlineInputBorder(
                                                  borderSide: BorderSide(
                                                      color: ColorsManager
                                                          .lighterGray(context),
                                                      width: 1.3),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          7.0),
                                                ),
                                                labelStyle: TextStyles
                                                    .font14LightGrayRegular(
                                                        context),
                                                labelText: "Car Trim",
                                                fillColor:
                                                    ColorsManager.moreLightGray(
                                                        context),
                                                filled: true,
                                              ),
                                              style: TextStyles
                                                  .font14DarkBlueMedium(
                                                      context),
                                              value: _selectedCarTrim,
                                              isExpanded: true,
                                              items: carTrims.map((carTrim) {
                                                return DropdownMenuItem<
                                                    CarTrim>(
                                                  value: carTrim,
                                                  child: Text(carTrim.name!),
                                                );
                                              }).toList(),
                                              validator: (value) {
                                                if (value == null) {
                                                  return 'Please select a car trim';
                                                }
                                                return null;
                                              },
                                              onChanged: (CarTrim? value) {
                                                setState(() {
                                                  _selectedCarTrim = value;
                                                  carTrimValue =
                                                      _selectedCarTrim!.name;
                                                });
                                                AddPostCubit.get(context)
                                                    ?.updatecarTrimValue(
                                                        _selectedCarTrim!.name);
                                                log("Selected Car Trim: $carTrimValue");
                                              },
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                    verticalSpace(6),

                                    /// Model Year Dropdown
                                    CustomDropdown(
                                      selectedValue: modelYearValue,
                                      label: 'Model Year',
                                      options: cubit.modelYearList,
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Please select model year';
                                        }
                                        return null;
                                      },
                                      onChanged: (value) {
                                        setState(() {
                                          modelYearValue = value;
                                        });
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              verticalSpace(6),
                            ],
                          ),
                        ),
                      ),
                    ),
                    verticalSpace(8),
                    TechnicalInformationWidget(
                      isAdd: true,
                      isEdite: false,
                      isrental: isrental,
                      onCarConditionChanged: _updateCarCondition,
                    ),
                    verticalSpace(8),
                    // DamageInformation(),
                    // verticalSpace(8),
                    SpecificationInformation(
                      bodyType: widget.bodyType,
                      motorWorld: widget.motorWorld,
                      isrental: isrental,
                      isAdd: true,
                    ),
                    verticalSpace(8),
                    //                 isAuctionUsed
                    // ? const AuctionPrice()
                    // : !isDamage
                    //     ? const DamagePrice()
                    //     // : const NewPrice(), // const SellingPriceInformation(),
                    //     : const SellingPriceInformation(),

                    isAuctionUsed
                        ? AuctionPrice(
                            isAdd: true,
                          )
                        : !isDamage
                            ? DamagePrice(
                                isAdd: true,
                              )
                            // : const NewPrice(), // const SellingPriceInformation(),
                            : NewPrice(
                                isAdd: true,
                                isrental: isrental,
                              ),

                    const ContactInformation(),
                    verticalSpace(10),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 15, vertical: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          OutlinedButton(
                            onPressed: () {
                              if (formKey.currentState!.validate()) {
                                // Save gmail/email in cache (if available)
                                String? email =
                                    CacheHelper.getData(key: 'email')
                                            ?.toString() ??
                                        GlobalCacheHelper.getData('email')
                                            ?.toString();
                                if (email == null || email.trim().isEmpty) {
                                  final userName =
                                      CacheHelper.getData(key: "userName")
                                          ?.toString();
                                  if (userName != null &&
                                      userName.trim().isNotEmpty) {
                                    email = userName.contains('@')
                                        ? userName.trim()
                                        : '${userName.trim()}@gmail.com';
                                  }
                                }
                                if (email != null && email.trim().isNotEmpty) {
                                  CacheHelper.saveData(
                                      key: 'email', value: email.trim());
                                  CacheHelper.saveData(
                                      key: 'gmail', value: email.trim());
                                  GlobalCacheHelper.SaveData(
                                      key: 'email', value: email.trim());
                                  GlobalCacheHelper.SaveData(
                                      key: 'gmail', value: email.trim());
                                }

                                final postDetails = context
                                    .read<AddPostCubit>()
                                    .collectPostData();
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        PreviewPostScreen(post: postDetails),
                                  ),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text("Please fill all fields.")),
                                );
                              }
                            },
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                color: Colors.transparent,
                                width: 1.2,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(8), // شكل الزر
                              ),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 12),
                            ),
                            child: Text(
                              'View',
                              style: TextStyles.font16BlackBold(context),
                            ),
                          ),

                          const SizedBox(
                            width: 8,
                          ),

                          ///Confirm
                          AppTextButton(
                              buttonWidth: 100,
                              backgroundColor: ColorsManager.deepGold(context),
                              buttonText: 'Confirm',
                              textStyle: TextStyles.font16BlackBold(context),
                              onPressed: () async {
                                print('onPressed');
                                printfield();

                                final addpostcubit =
                                    context.read<AddPostCubit>();

                                if (formKey.currentState!.validate()) {
                                  if (!addpostcubit.validateImages()) {
                                    Constants.showToast(
                                        msg: "Please add at least 3 images.");
                                  } else {
                                    // ✅ Try to get IDs from local data if they are null
                                    if (_mainCategoryId == null ||
                                        _subCategoryId == null) {
                                      print(
                                          '⚠️ [AddPost] Category IDs are null, trying to get from local data...');
                                      final _mainCategoryName =
                                          GlobalCacheHelper.getData(
                                              'profileBusinessCity');
                                      final _subCategoryName =
                                          GlobalCacheHelper.getData(
                                              'profileBusinessZone');

                                      if (_mainCategoryName != null &&
                                          _subCategoryName != null) {
                                        // Normalize subCategoryName (remove "Zone" if present)
                                        String normalizedSubName =
                                            _subCategoryName.trim();
                                        if (normalizedSubName
                                            .toLowerCase()
                                            .endsWith(' zone')) {
                                          normalizedSubName = normalizedSubName
                                              .substring(0,
                                                  normalizedSubName.length - 5)
                                              .trim();
                                        }

                                        _mainCategoryId = LocalCategoriesData
                                            .getMainCategoryIdByName(
                                                _mainCategoryName);
                                        if (_mainCategoryId != null) {
                                          _subCategoryId = LocalCategoriesData
                                              .getSubCategoryIdByNames(
                                            _mainCategoryName,
                                            normalizedSubName,
                                          );
                                        }

                                        print(
                                            '🔍 [AddPost] After fallback - MainCategoryId: $_mainCategoryId, SubCategoryId: $_subCategoryId');
                                      }
                                    }

                                    if (_mainCategoryId != null &&
                                        _subCategoryId != null &&
                                        selectedCarMake != null) {
                                      await AddPostCubit.get(context)!
                                          .uploadPost(
                                        catId: _subCategoryId!,
                                        mainCategoryId: _mainCategoryId!,
                                        context: context,
                                      );
                                    } else {
                                      if (_mainCategoryId == null ||
                                          _subCategoryId == null) {
                                        Constants.showToast(
                                            msg:
                                                '⚠️ Category information is missing. Please try again.');
                                      } else {
                                        Constants.showToast(
                                            msg: 'Please Select a Car make');
                                      }
                                    }
                                  }
                                } else {
                                  Constants.showToast(
                                      msg: 'Please fill all required fields.');
                                }

                                // AddPostCubit.get(context)!.uploadPost(
                                //     catId: _subCategoryId!,
                                //        mainCategoryId: _mainCategoryId!,
                                //      context: context,
                                //        );
                              }),

                          const SizedBox(
                            width: 8,
                          ),

                          ///Help
                          AppTextButton(
                              buttonWidth: 100,
                              backgroundColor: ColorsManager.deepGold(context),
                              buttonText: 'Help',
                              textStyle: TextStyles.font16BlackBold(context),
                              onPressed: () {
                                contactDialog(context);
                              }),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showCarMakeBottomSheetForAddScreen(BuildContext context) {
    final cubit = AddPostCubit.get(context); // ← حفظ نسخة من الكيوبت

    List<CarMake> filteredCarMakes = []; // قائمة مؤقتة للبحث

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateBS) {
            return FractionallySizedBox(
              heightFactor: 0.8,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TextField(
                      decoration: InputDecoration(
                        hintText: "Search Car Make",
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onChanged: (query) {
                        carMakesFuture.then((makes) {
                          setStateBS(() {
                            filteredCarMakes = makes
                                .where((make) => (make.name ?? "")
                                    .toLowerCase()
                                    .contains(query.toLowerCase()))
                                .toList();
                          });
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: FutureBuilder<List<CarMake>>(
                        future: carMakesFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                                child: CupertinoActivityIndicator());
                          } else if (snapshot.hasError) {
                            return Center(
                                child: Text('Error: ${snapshot.error}'));
                          } else if (!snapshot.hasData ||
                              snapshot.data!.isEmpty) {
                            return const Center(
                                child: Text("No car makes available."));
                          }

                          final carMakes = snapshot.data!;

                          if (filteredCarMakes.isEmpty) {
                            filteredCarMakes = [...carMakes];
                          }

                          return ListView.builder(
                            itemCount: filteredCarMakes.length,
                            itemBuilder: (context, index) {
                              final carMake = filteredCarMakes[index];
                              bool isSelected = carMake == selectedCarMake;
                              return ListTile(
                                leading: carMake.image != null &&
                                        carMake.image!.isNotEmpty
                                    ? CachedNetworkImage(
                                        imageUrl:
                                            '${ApiConstants.imageApi}${carMake.image}',
                                        width: 24,
                                        height: 24,
                                        fit: BoxFit.cover,
                                        color: ColorsManager.deepGold(context),
                                        placeholder: (context, url) =>
                                            const Center(
                                                child:
                                                    CircularProgressIndicator()),
                                        errorWidget: (context, url, error) =>
                                            const Icon(Icons.error),
                                      )
                                    : const Icon(Icons.car_repair, size: 24),
                                title: Text(carMake.name ?? "Unknown"),
                                trailing: isSelected
                                    ? Icon(Icons.check,
                                        color: ColorsManager.deepGold(context))
                                    : null,
                                onTap: () async {
                                  setState(() {
                                    selectedCarMake = carMake;
                                    selectedCarModel = null; // إعادة تعيين
                                    _selectedCarTrim = null; // العناصر المرتبطة
                                  });

                                  // تحديث القيم
                                  carMakeValue = carMake.name;
                                  cubit?.updatecarMakeValue(
                                      carMake.name); // تحديث الكيوبت

                                  // جلب Car Models جديد بناءً على carMake.id
                                  carModelsFuture = carModelService
                                      .getCarModelsByMakeId(carMake.id!);

                                  Navigator.pop(context); // إغلاق الديالوج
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

  void printfield() {
    log('modelYearValue $modelYearValue' ?? 'modelYearValue');
    log('fuelValue $fuelValue' ?? 'fuelValue');
    log('transmissionValue $transmissionValue');
    log('driveSystemValue $driveSystemValue' ?? 'driveSystemValue');
    log('littersValue $littersValue' ?? 'littersValue');
    log('cylinderValue $cylinderValue' ?? 'cylinderValue');
    log('engineAspiratedValue $engineAspiratedValue' ?? 'engineAspiratedValue');
    log('carConditionValue $carConditionValue' ?? 'carConditionValue');
    log('kilometresValue $kilometresValue' ?? 'kilometresValue');
    log('IntColor $IntColorValue' ?? 'zeroTypingList');
    log('ExtColor $ExtColorValue' ?? 'zeroTypingList');
    log('kmOrMileController ${kmOrMileController!.text}' ??
        'kmOrMileController');
    log('carMakeOriginValue $carMakeOriginValue' ?? 'carMakeOriginValue');
    log('regionalSpecsValue $regionalSpecsValue' ?? 'regionalSpecsValue');
    log('motorWorldValueController $postMotorWorld ' ??
        'motorWorldValueController');
    log('bodyTypeValueController $bodyType' ?? 'bodyTypeValueController');
    log('specsTrimValue $specsTrimValue' ?? 'specsTrimValue');
    log('IntColorValue $IntColorValue' ?? 'IntColorValue');
    log('steeringSideValue $steeringSideValue' ?? 'steeringSideValue');
    log('doorsValue $doorsValue' ?? 'doorsValue');
    log('seatsValue $seatsValue' ?? 'seatsValue');
    log('sunRoofValue $sunRoofValue' ?? 'sunRoofValue');
    log('ConversationBodyValue $ConversationBodyValue' ??
        'ConversationBodyValue');
    log('warrantyValue $warrantyValue' ?? 'warrantyValue');
    log('sellingCountryValue $sellingCountryValue' ?? 'sellingCountryValue');
    log('loseTypeValue $loseTypeValue' ?? 'loseTypeValue');
    log('startValue $startValue' ?? 'startValue');
    log('saleValue $saleValue' ?? 'saleValue');
    log('keysValue $keysValue' ?? 'keysValue');
    log('sellingPriceNumberController ${sellingPriceNumberController?.text}' ??
        'sellingPriceNumberController');
    log('primaryValues $primaryValues' ?? 'primaryValues');
    log('secondaryValue $secondaryValue' ?? 'secondaryValue');
    log('loseTypeValue $loseTypeValue' ?? 'loseTypeValue');
    log('PaymentMethodValue $paymentMethodValue' ?? 'PaymentMethodValue');
    log('Monthly price asking $monthlyPriceAsking' ?? 'PaymentMethodValue');
    log('Monthly Typing  $monthlyPriceValue' ?? 'PaymentMethodValue');
    log('Selling Asking $sellingPriceAsking' ?? 'PaymentMethodValue');
    log('sellingPriceValue $sellingPriceValue' ?? 'PaymentMethodValue');
    log(exportToValue.toString());
    log(priceForExportValue.toString());
    // log('saleValue ${ saleValue}'??'saleValue');
    log('........_subCategoryId.........${_subCategoryId}');
    log('........_mainCategoryId.........${_mainCategoryId}');
  }
}
