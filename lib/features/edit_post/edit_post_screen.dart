import 'dart:developer';

import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/add_screen/preview_post_screen.dart';
import 'package:damarota_new/features/post/model/post_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';

import '../../core/cache_helper.dart';
import '../../core/helpers/spacing.dart';
import '../../core/networking/api_constants.dart';
import '../../core/shared_constants.dart';
import '../../core/theming/colors.dart';
import '../../core/theming/styles.dart';
import '../../core/widgets/app_text_booton.dart';
import '../../core/widgets/damarota_logo.dart';
import '../../core/widgets/drop_down_button_list.dart';
import '../carMake/carMake_model.dart';
import '../carMake/carMake_service.dart';
import '../carModel/carModel.dart';
import '../carModel/carModel_service.dart';
import '../carTrim/carTrim_model.dart';
import '../carTrim/carTrim_service.dart';
import '../filtering_sorting/sort_filter_variable.dart';
import '../home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
import '../home/screens/damarota_page_screens/profile_subscriber_screen/profile.dart';
import '../home/screens/damarota_page_screens/profile_subscriber_screen/widget/add_screens_widgets/auction_information.dart';
import '../home/screens/damarota_page_screens/profile_subscriber_screen/widget/add_screens_widgets/contact_information.dart';
import '../home/screens/damarota_page_screens/profile_subscriber_screen/widget/add_screens_widgets/damage_information.dart';
import '../home/screens/damarota_page_screens/profile_subscriber_screen/widget/add_screens_widgets/new_price.dart';
import '../home/screens/damarota_page_screens/profile_subscriber_screen/widget/add_screens_widgets/specification_information.dart';
import '../home/screens/damarota_page_screens/profile_subscriber_screen/widget/add_screens_widgets/technical_information.dart';
import '../posts/variable/add&update.dart';
import 'cuibt/edit_post_cuibt.dart';
import 'cuibt/edit_post_stste.dart';
import 'edit_post_images.dart';

class EditPostScreen extends StatefulWidget {
  final int postId;
  final Post? postmodel;
  const EditPostScreen({super.key, required this.postId, this.postmodel});

  @override
  State<EditPostScreen> createState() => _EditPostScreenState();
}

class _EditPostScreenState extends State<EditPostScreen> {
  final formKey = GlobalKey<FormState>();
  bool isDamage = profileBusinessActivity1 != 'Damage Cars' &&
      profileBusinessActivity1 != 'Used & Damage Cars' &&
      profileBusinessActivity1 != 'New & Damage Cars' &&
      profileBusinessActivity1 != 'Used & New & Damage';

  late final CarMakeService carMakeService;
  late Future<List<CarMake>> carMakesFuture;
  CarMake? selectedCarMake; // Selected car make

  late final CarModelService carModelService; // Car model service
  Future<List<CarModel>>? carModelsFuture; // Future to fetch car models
  CarModel? selectedCarModel; // Selected car model

  late final CarTrimService carTrimService;
  Future<List<CarTrim>>? carTrimsFuture;
  CarTrim? selectedCarTrim;

  late final EditPostCubit _cc;

  @override
  void initState() {
    super.initState();
    _cc = context.read<EditPostCubit>();
    carMakeService = CarMakeService(Dio());
    carMakesFuture = carMakeService.getCarMakes();

    carModelService = CarModelService();
    carTrimService = CarTrimService(Dio());

    if (widget.postmodel != null && widget.postmodel!.post != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final cubit = EditPostCubit.get(context);

        // ✅ التأكد من أن cubit غير null
        if (cubit != null) {
          cubit.initializeDataFromPost(widget.postmodel);
          await carMakesFuture;

          selectedCarMake = cubit.carMakeValue != null
              ? carMakeService.getCarMakeByName(cubit.carMakeValue!)
              : null;

          if (selectedCarMake != null) {
            // 2. تحميل Car Models للـ Make المحدد
            carModelsFuture =
                carModelService.getCarModelsByMakeId(selectedCarMake!.id!);
            await carModelsFuture;

            selectedCarModel = cubit.carModelValue != null
                ? carModelService.getCarModelByName(cubit.carModelValue)
                : null;
          }

          // if (selectedCarModel != null) {
          //   // 3. تحميل Car Trims للـ Model المحدد
          //   carTrimsFuture = carTrimService.getCarTrims(selectedCarModel!.id!);
          //   final carTrims = await carTrimsFuture;
          //
          //   selectedCarTrim = cubit.carTrimValue != null
          //       ? carTrimService.getCarTrimByName(cubit.carTrimValue)
          //       : null;
          // }

          if (selectedCarModel != null) {
            carTrimsFuture = carTrimService.getCarTrims(selectedCarModel!.id!);
            final carTrims = await carTrimsFuture;

            if (carTrims != null && carTrims.isNotEmpty) {
              selectedCarTrim = cubit.carTrimValue != null
                  ? carTrims.firstWhereOrNull(
                      (trim) => trim.name == cubit.carTrimValue)
                  : null;
            } else {
              selectedCarTrim = null; // لا توجد أطراز للاختيار منها
            }
          }

          setState(() {
            modelYearValue = cubit.modelYearValue ?? '';
            fuelValue = cubit.fuelValue ?? '';
            // _asking1 = cubit.sellingPriceAsking ;
            // _asking2 = cubit.monthlyPriceAsking ;
            sellingPriceAsking = cubit.sellingPriceAsking ?? '';
            sellingPriceValue = cubit.sellingPriceValue;
            monthlyPriceAsking = cubit.monthlyPriceAsking;
            monthlyPriceValue = cubit.monthlyPriceValue;
            paymentMethodValue = cubit.PaymentMethodValue;
            warrantyValue = cubit.warrantyValue;
            sellingCountryValue = cubit.sellingCountryValue;
            exportToValue = cubit.exportTo;
            priceForExportValue = cubit.ExportpriceValue;
            priceForExporAsking = cubit.exportPriceAsking;
            ConversationBodyValue = cubit.ConversationBodyValue;
            transmissionValue = cubit.transmissionValue ?? '';
            driveSystemValue = cubit.driveSystemValue ?? '';
            littersValue = cubit.littersValue ?? '';
            cylinderValue = cubit.cylinderValue ?? '';
            engineAspiratedValue = cubit.engineAspiratedValue ?? '';
            carConditionValue = cubit.carConditionValue ?? '';
            bodyTypeValue = cubit.bodyTypeValue ?? '';
            specsTrimValue = cubit.specsTrimValue ?? '';
            carMakeOriginValue = cubit.carMakeOriginValue ?? '';
            regionalSpecsValue = cubit.regionalSpecsValue ?? '';
            sunRoofValue = cubit.sunRoofValue ?? '';
            IntColorValue = cubit.IntColorValue ?? '';
            ExtColorValue = cubit.ExtColorValue ?? '';
            steeringSideValue = cubit.steeringSideValue ?? '';
            doorsValue = cubit.doorsValue ?? '';
            seatsValue = cubit.seatsValue ?? '';
            motorWorldValue = cubit.motorWorldValue ?? '';
            // PaymentMethodValue = cubit.PaymentMethodValue ?? '';

            print(
                ".....cubittt.......sellingPriceAsking.${sellingPriceAsking}");
          });
        }
      });
    }
  }

  void _updateCarCondition(String newCondition) {
    setState(() {
      carConditionValue = newCondition;
      isDamage = !(carConditionValue?.contains('Damage') ?? false);
    });
  }

  void _fetchCarTrim(int carModelId) {
    setState(() {
      carTrimsFuture = carTrimService.getCarTrims(carModelId);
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
    return BlocProvider(
      create: (context) =>
          EditPostCubit()..initializeDataFromPost(widget.postmodel),
      child: BlocConsumer<EditPostCubit, EditPostState>(
        listener: (context, state) {
          if (state is EditPostLoadingState) {
            showDialog(
              context: context,
              builder: (context) => Center(
                child: CupertinoActivityIndicator(
                  color: ColorsManager.mainBlue(context),
                ),
              ),
            );
          } else if (state is EditPostSuccessState) {
            Navigator.pop(context);
            Constants.showToast(msg: "تم التعديل بنجاح");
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
            Future.delayed(Duration(milliseconds: 100), () {
              EditPostCubit.get(context)?.resetLocalVariables();
              resetAllGlobalVariables();
            });

            // Navigator.push(
            //   context,
            //   MaterialPageRoute(
            //     builder: (context) => const ProfileScreen(),
            //   ),
            // );
          } else if (state is EditPostErrorState) {
            Navigator.pop(context);
            Constants.showToast(
              msg: state.errorMessage,
              color: Colors.black,
            );
          }
        },
        /*      final userGate =
          GlobalCacheHelper.getData('profileBusinessGate') ?? 'Sell'; 

         print("userCity...${userCity} userGate...${userGate}");
         print(
          "userCity == 'Trade' ? userGate : userCity...${userCity == 'Trade' ? userGate : userCity}"); */
        builder: (context, state) {
          var isrental = GlobalCacheHelper.getData('profileBusinessCity') ??
              GlobalCacheHelper.getData('profileBusinessZone') ??
              'Sell';
          isrental = isrental == 'Rental';
          var isAuction =
              GlobalCacheHelper.getData('profileBusinessGate') ?? 'Sell';
          isAuction = isAuction == 'Auction';
          print(
              "profileBusinessGate:...... ${GlobalCacheHelper.getData('profileBusinessGate')}");

          print("isrental:...... $isrental isAuction:...... $isAuction");

          EditPostCubit cubit = EditPostCubit.get(context)!;
          return Scaffold(
            appBar: AppBar(
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new),
                onPressed: () => Navigator.pop(context),
              ),
              title: const DamarotaAppBarLogo(),
              titleSpacing: 0,
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: Text(
                    'Edit Posts',
                    style: TextStyles.font11_5BlackBold(context),
                  ),
                ),
                horizontalSpace(2)
              ],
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
                    //AddPostsImages(),
                    EditPostsImages(),
                    verticalSpace(8),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 2.0.w),
                      child: Container(
                        decoration: BoxDecoration(
                          color: ColorsManager.moreLightGray(context),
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
                                  color: ColorsManager.moreLightGray(context),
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

                                        return Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            GestureDetector(
                                              onTap: () =>
                                                  _showCarMakeBottomSheet(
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
                                                            7.0),
                                                  ),
                                                  enabledBorder:
                                                      OutlineInputBorder(
                                                    borderSide: BorderSide(
                                                        color: ColorsManager
                                                            .deepGold(context),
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
                                                                  imageUrl: '${ApiConstants.imageApi}${selectedCarMake!.image}',
                                                                  width: 24,
                                                                  height: 24,
                                                                  fit: BoxFit
                                                                      .cover,
                                                                  placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                                                                  errorWidget: (context, url, error) => const Icon(Icons.error),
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
                                    if (selectedCarMake != null &&
                                        carModelsFuture != null)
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
                                              const SizedBox(height: 8),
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
                                                      width: 1.3,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            7.0),
                                                  ),
                                                  enabledBorder:
                                                      OutlineInputBorder(
                                                    borderSide: BorderSide(
                                                      color: ColorsManager
                                                          .deepGold(context),
                                                      width: 1.3,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            7.0),
                                                  ),
                                                  labelStyle: TextStyles
                                                      .font14LightGrayRegular(
                                                          context),
                                                  labelText: "Car Model",
                                                  fillColor: ColorsManager
                                                      .moreLightGray(context),
                                                  filled: true,
                                                ),
                                                style: TextStyles
                                                    .font14DarkBlueMedium(
                                                        context),
                                                value: selectedCarModel,
                                                isExpanded: true,
                                                items:
                                                    carModels.map((carModel) {
                                                  return DropdownMenuItem<
                                                      CarModel>(
                                                    value:
                                                        carModel, // Ensure `carModel` is unique
                                                    child: Text(carModel.name ??
                                                        "Unknown"),
                                                  );
                                                }).toList(),
                                                onChanged: (CarModel? value) {
                                                  setState(() {
                                                    selectedCarModel = value;
                                                    _fetchCarTrim(
                                                        selectedCarModel!.id!);
                                                    selectedCarTrim = null;
                                                  });
                                                  carModelValue =
                                                      selectedCarModel!.name;
                                                  EditPostCubit.get(context)
                                                      ?.updatecarModelValue(
                                                          selectedCarModel!
                                                              .name);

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
                                    if (selectedCarMake != null &&
                                        carModelsFuture != null)
                                      FutureBuilder<List<CarTrim>>(
                                        future: carTrimsFuture,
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
                                                      width: 1.3,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            7.0),
                                                  ),
                                                  enabledBorder:
                                                      OutlineInputBorder(
                                                    borderSide: BorderSide(
                                                      color: ColorsManager
                                                          .lighterGray(context),
                                                      width: 1.3,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            7.0),
                                                  ),
                                                  labelStyle: TextStyles
                                                      .font14LightGrayRegular(
                                                          context),
                                                  labelText: "Car Trim",
                                                  fillColor: ColorsManager
                                                      .moreLightGray(context),
                                                  filled: true,
                                                ),
                                                style: TextStyles
                                                    .font14DarkBlueMedium(
                                                        context),
                                                value: selectedCarTrim,
                                                isExpanded: true,
                                                //hint: Text('Select Car Trim'),
                                                items: carTrims.map((carTrim) {
                                                  return DropdownMenuItem<
                                                      CarTrim>(
                                                    value: carTrim,
                                                    child: Text(carTrim.name!),
                                                  );
                                                }).toList(),
                                                onChanged: (CarTrim? value) {
                                                  setState(() {
                                                    selectedCarTrim = value;
                                                    carTrimValue =
                                                        selectedCarTrim!.name;
                                                  });

                                                  EditPostCubit.get(context)
                                                      ?.updatecarTrimValue(
                                                          selectedCarTrim!
                                                              .name);

                                                  log("Selected Car Trim: $carTrimValue");
                                                },
                                              ),
                                            ],
                                          );
                                        },
                                      ),
                                  ],
                                ),
                              ),
                              verticalSpace(6),

                              /// Model Year Dropdown
                              CustomDropdown(
                                selectedValue: modelYearValue,
                                label: 'Model Year',
                                options: cubit.modelYearList,
                                onChanged: (value) {
                                  setState(() {
                                    modelYearValue = value;
                                  });
                                  // Update value in cubit
                                  EditPostCubit.get(context)
                                      ?.updateModelYear(value);
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    verticalSpace(8),
                    TechnicalInformationWidget(
                      isAdd: true,
                      isEdite: true,
                      onCarConditionChanged: _updateCarCondition,
                    ),
                    verticalSpace(8),
                    // DamageInformation(),
                    // verticalSpace(8),
                    SpecificationInformation(
                      bodyType: widget.postmodel!.post!.bodyCategory,
                      motorWorld: widget.postmodel!.post!.motorWord,
                      isAdd: true,
                    ),
                    verticalSpace(8),
                    // BlocBuilder<EditPostCubit, EditPostState>(
                    //   builder: (context, state) {
                    //     if (state is EditPostLoaded) {
                    //       return !isDamage ? const DamagePrice() :  NewPrice(isAdd: true,isEdit: true);
                    //     } else  {
                    //       return const CircularProgressIndicator();
                    //     }
                    //   },
                    // ),
                    BlocBuilder<EditPostCubit, EditPostState>(
                      builder: (context, state) {
                        // التعامل مع الحالة النهائية التي تحتوي على البيانات
                        if (state is EditPostLoaded ||
                            state is EditPostDataUpdated) {
                          return profileBusinessGate == 'Auction'
                              ? AuctionPrice(
                                  isAdd: true,
                                )
                              : !isDamage
                                  ? const DamagePrice()
                                  : NewPrice(
                                      isAdd: true,
                                      isEdit: true,
                                      isrental: isrental,
                                    );
                          //
                        }

                        // إذا كانت هناك حالات أخرى مثل التحميل أو الخطأ
                        if (state is EditPostDataInitializing ||
                            state is EditPostLoadingState) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }

                        if (state is EditPostErrorState) {
                          return Text('خطأ: ${state.errorMessage}');
                        }

                        // حالة افتراضية
                        return const Center(child: CircularProgressIndicator());
                      },
                    ),
                    // isAuctionUsed
                    //     ? const AuctionPrice()
                    //     : !isDamage
                    //         ? const DamagePrice()
                    //         :  NewPrice(isAdd: true,),
                    verticalSpace(8),
                    const ContactInformation(),
                    verticalSpace(10),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 15, vertical: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          AppTextButton(
                              buttonWidth: 100,
                              backgroundColor: Colors.grey,
                              buttonText: 'View',
                              textStyle: TextStyles.font16BlackBold(context),
                              onPressed: () {
                                if (formKey.currentState!.validate()) {
                               
                                        final postDetails = cubit.collectPostData();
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
                             
                              }),
                          const SizedBox(
                            width: 8,
                          ),
                          AppTextButton(
                              buttonWidth: 100,
                              backgroundColor: Colors.grey,
                              buttonText: 'Edit',
                              textStyle: TextStyles.font16BlackBold(context),
                              onPressed: () async {
                                print("Edit post id= ${widget.postId}");
                                print(uId);
                                // if (formKey.currentState!.validate()) {

                                final int totalImagesCount = cubit.oldImageUrls
                                        .where((e) => e.isNotEmpty)
                                        .length +
                                    cubit.newImages
                                        .where((f) => f != null)
                                        .length;
                                if (totalImagesCount < 3) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                          'You must have at least 3 images before saving the changes'),
                                    ),
                                  );
                                  return;
                                }

                                await cubit.editPost(widget.postId);
                                // }
                              }),
                          const SizedBox(
                            width: 8,
                          ),
                          AppTextButton(
                              buttonWidth: 100,
                              backgroundColor: Colors.grey,
                              buttonText: 'Help',
                              textStyle: TextStyles.font16BlackBold(context),
                              onPressed: () {
                                // print("Edit");
                                print(uId);
                                // EditPostCubit.get(context)!.uploadPost();
                                // if (formKey.currentState!.validate()) {
                                //
                                // }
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

  void _showCarMakeBottomSheet(BuildContext context) {
    final cubit = EditPostCubit.get(context); // ← حفظ نسخة من الـ Cubit
    List<CarMake> filteredCarMakes = []; // ← قائمة مؤقتة للبحث

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateBS) {
            // إعادة تحميل القائمة المؤقتة عند كل مرة يفتح فيها الديالوج
            if (filteredCarMakes.isEmpty) {
              carMakesFuture.then((makes) {
                filteredCarMakes = [...makes];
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

                          return ListView.builder(
                            itemCount: filteredCarMakes.length,
                            itemBuilder: (context, index) {
                              final carMake = filteredCarMakes[index];
                              bool isSelected = carMake == selectedCarMake;
                              return ListTile(
                                leading: carMake.image != null &&
                                        carMake.image!.isNotEmpty
                                    ? CachedNetworkImage(
                                        imageUrl: '${ApiConstants.imageApi}${carMake.image}',
                                        width: 24,
                                        height: 24,
                                        fit: BoxFit.cover,
                                        placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                                        errorWidget: (context, url, error) => const Icon(Icons.error),
                                      )
                                    : const Icon(Icons.car_repair, size: 24),
                                title: Text(carMake.name ?? "Unknown"),
                                trailing: isSelected
                                    ? const Icon(Icons.check,
                                        color: Colors.blue)
                                    : null,
                                onTap: () async {
                                  setState(() {
                                    selectedCarMake = carMake;
                                    selectedCarModel = null;
                                    selectedCarTrim = null;
                                  });

                                  // تحديث القيم
                                  carMakeValue = carMake.name;
                                  cubit?.updatecarMakeValue(carMake
                                      .name); // ✅ استخدام النسخة المحفوظة من الـ Cubit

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
}
