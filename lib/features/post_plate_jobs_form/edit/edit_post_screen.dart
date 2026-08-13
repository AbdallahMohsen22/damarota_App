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
import '../../../core/helpers/car_make_arabic_names.dart';
import '../../../core/networking/api_constants.dart';
import '../../carMake/carMake_model.dart';
import '../../carMake/carMake_service.dart';
import '../../carModel/carModel.dart';
import '../../carModel/carModel_service.dart';
import '../../carTrim/carTrim_model.dart';
import '../../carTrim/carTrim_service.dart';
import '../../filtering_sorting/sort_filter_variable.dart';
import '../../home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
import '../../home/screens/damarota_page_screens/profile_subscriber_screen/add_screen/preview_post_screen.dart';
import '../../home/screens/damarota_page_screens/profile_subscriber_screen/profile.dart';
import '../../post/model/post_model.dart';
import '../../posts/variable/add&update.dart' as globals;
import '../cubit/base_post_form_cubit.dart';
import '../cubit/edit_post_cubit.dart';
import '../cubit/post_form_state.dart';
import '../data/post_type_config.dart';
import '../widgets/brand_information_section.dart';
import '../widgets/contact_information_section.dart';
import '../widgets/edit_price_and_location_section.dart';
import '../widgets/specification_information_section.dart';
import '../widgets/technical_information_section.dart';
import '../widgets/highlights_information_section.dart';
import 'edit_post_images.dart';
import '../widgets/post_type_section.dart';
import '../widgets/car_condition_section.dart';

class EditPostScreenNew extends StatefulWidget {
  final Post? post;
  final int postId;

  const EditPostScreenNew({super.key, this.post, required this.postId});

  @override
  State<EditPostScreenNew> createState() => _EditPostScreenNewState();
}

class _EditPostScreenNewState extends State<EditPostScreenNew> {
  final formKey = GlobalKey<FormState>();

  late final CarMakeService carMakeService;
  late Future<List<CarMake>> carMakesFuture;
  CarMake? selectedCarMake;

  late final CarModelService carModelService;
  Future<List<CarModel>>? carModelsFuture;
  CarModel? selectedCarModel;

  late final CarTrimService _carTrimService;
  Future<List<CarTrim>>? _carTrimsFuture;
  CarTrim? _selectedCarTrim;

  bool isDamage = false;
  bool isAuctionUsed = false;
  bool isRental = false;

  @override
  void initState() {
    super.initState();

    carMakeService = CarMakeService(Dio());
    carMakesFuture = carMakeService.getCarMakes();
    carModelService = CarModelService();
    _carTrimService = CarTrimService(Dio());

    // Initialize brand (make/model/trim) selection from existing post data
    final postData = widget.post?.post;
    if (postData != null) {
      carMakesFuture.then((carMakes) async {
        // 1) Resolve selected car make from post data
        CarMake? make;
        for (final m in carMakes) {
          if ((m.name ?? '') == (postData.carMake ?? '')) {
            make = m;
            break;
          }
        }

        if (make != null) {
          // 2) Load models for that make and resolve selected model
          final makeId = make.id;
          if (makeId == null) return;

          final models = await carModelService.getCarModelsByMakeId(makeId);
          CarModel? model;
          for (final m in models) {
            if ((m.name ?? '') == (postData.carModel ?? '')) {
              model = m;
              break;
            }
          }

          // 3) Load trims for that model and resolve selected trim
          List<CarTrim> trims = const [];
          CarTrim? trim;
          final modelId = model?.id;
          if (modelId != null) {
            trims = await _carTrimService.getCarTrims(modelId);
            for (final t in trims) {
              if ((t.name ?? '') == (postData.carTrim ?? '')) {
                trim = t;
                break;
              }
            }
          }

          // 4) Update state once with resolved selections and futures
          if (mounted) {
            setState(() {
              selectedCarMake = make;
              selectedCarModel = model;
              _selectedCarTrim = trim;

              // Keep futures in sync so the dropdowns have data
              final makeIdForState = make?.id;
              if (makeIdForState != null) {
                carModelsFuture = carModelService.getCarModelsByMakeId(
                  makeIdForState,
                );
              }
              final modelIdForState = model?.id;
              _carTrimsFuture = modelIdForState != null && trims.isNotEmpty
                  ? Future.value(trims)
                  : null;
            });
          }
        }
      });
    }

    // Initialize condition flags from post
    if (postData != null) {
      isDamage = postData.conditionMotor == 'Damage';
      isAuctionUsed =
          profileBusinessGate == 'Auction' && postData.conditionMotor == 'Used';
      isRental = profileBusinessCity == 'Rental';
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = EditPostFormCubit();
        cubit.initializeDataFromPost(widget.post);
        return cubit;
      },
      child: Builder(
        builder: (providerCtx) {
          final cubit = providerCtx.read<EditPostFormCubit>();
          // Also provide as BasePostFormCubit so shared widgets can find it
          return BlocProvider<BasePostFormCubit>.value(
            value: cubit,
            child: Builder(
              builder: (context) {
                return BlocConsumer<EditPostFormCubit, PostFormState>(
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
                        msg: S.of(context).postUpdatedSuccessfully,
                      );
                      final profileCubit = GetProfileCubit()..getProfile(uId!);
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
                          transitionDuration: const Duration(milliseconds: 450),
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
                    } else if (state is PostFormDataLoaded) {
                      // Data loaded from post, update local state
                      setState(() {
                        isDamage = globals.carConditionValue == 'Damage';
                        isAuctionUsed =
                            profileBusinessGate == 'Auction' &&
                            globals.carConditionValue == 'Used';
                      });
                    }
                  },
                  builder: (context, state) {
                    String pType;
                    if (isRental) {
                      pType = 'rent';
                    } else if (profileBusinessGate == 'Auction' && isDamage) {
                      pType = 'auctionDamage';
                    } else if (isAuctionUsed) {
                      pType = 'auctionUsed';
                    } else if (isDamage) {
                      pType = 'sellDamage';
                    } else if (globals.carConditionValue == 'New') {
                      pType = 'sellNew';
                    } else {
                      pType = 'sellUsed';
                    }
                    final typeConfig =
                        PostTypeConfig.getPostTypeConfig(pType)['addPost']
                            as Map<String, dynamic>;
                    final isRent = pType == 'rent';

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
                              S.of(context).editPost,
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
                                isRent
                                    ? const SizedBox.shrink()
                                    : CarConditionSection(
                                        postType: pType,
                                        config:
                                            typeConfig['technical']
                                                as Map<String, dynamic>,
                                        onChanged: (value) {
                                          setState(() {
                                            isDamage = value == 'Damage';
                                            isAuctionUsed =
                                                profileBusinessGate ==
                                                    'Auction' &&
                                                value == 'Used';
                                          });
                                          globals.carConditionValue = value;
                                          cubit.updateCarCondition(value);
                                        },
                                      ),
                                isRent
                                    ? const SizedBox.shrink()
                                    : verticalSpace(8),
                                const EditPostImages(),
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
                                      _showCarMakeBottomSheet(context, cubit),
                                  onCarMakeSelected: (carMake) {
                                    setState(() {
                                      selectedCarMake = carMake;
                                      selectedCarModel = null;
                                      _selectedCarTrim = null;
                                    });
                                    globals.carMakeValue = carMake.name;
                                    cubit.updateCarMakeValue(carMake.name);
                                    _fetchCarModels(carMake.id!);
                                  },
                                  onCarModelSelected: (carModel) {
                                    setState(() {
                                      selectedCarModel = carModel;
                                      _selectedCarTrim = null;
                                    });
                                    globals.carModelValue = carModel.name;
                                    cubit.updateCarModelValue(carModel.name);
                                    _fetchCarTrim(carModel.id!);
                                  },
                                  onCarTrimSelected: (carTrim) {
                                    setState(() => _selectedCarTrim = carTrim);
                                    globals.carTrimValue = carTrim.name;
                                    cubit.updateCarTrimValue(carTrim.name);
                                  },
                                ),
                                verticalSpace(8),

                                // Technical Information
                                TechnicalInformationSection(
                                  config:
                                      typeConfig['technical']
                                          as Map<String, dynamic>,
                                  isRental: isRental,
                                  postType: pType,
                                  showCondition: false,
                                  isEdit: true,
                                ),
                                verticalSpace(8),

                                // Specification Information
                                SpecificationInformationSection(
                                  config:
                                      typeConfig['specification']
                                          as Map<String, dynamic>,
                                  bodyType: widget.post?.post?.bodyCategory,
                                  motorWorld: widget.post?.post?.motorWord,
                                  isRental: isRental,
                                  postType: pType,
                                  isEdit: true,
                                ),
                                verticalSpace(8),

                                // Highlights Information
                                if (typeConfig.containsKey('highlights'))
                                  HighlightsInformationSection(
                                    config:
                                        typeConfig['highlights']
                                            as Map<String, dynamic>,
                                    postType: pType,
                                    isEdit: true,
                                  ),
                                if (typeConfig.containsKey('highlights'))
                                  verticalSpace(8),

                                EditPriceAndLocationSection(
                                  config:
                                      typeConfig['price']
                                          as Map<String, dynamic>,
                                  postType: pType,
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
                                              if (formKey.currentState!
                                                  .validate()) {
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
                                              } else {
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
                                              }
                                            },
                                            style: OutlinedButton.styleFrom(
                                              side: const BorderSide(
                                                color: Colors.transparent,
                                                width: 1.2,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 24,
                                                    vertical: 12,
                                                  ),
                                            ),
                                            child: Text(
                                              S.of(context).view,
                                              style: TextStyles.font16BlackBold(
                                                context,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          AppTextButton(
                                            buttonWidth: 100,
                                            backgroundColor:
                                                ColorsManager.deepGold(context),
                                            buttonText: S.of(context).save,
                                            textStyle:
                                                TextStyles.font16BlackBold(
                                                  context,
                                                ),
                                            onPressed: () async {
                                              if (formKey.currentState
                                                      ?.validate() ??
                                                  false) {
                                                if (cubit
                                                        .getImagePaths()
                                                        .length <
                                                    2) {
                                                  Constants.showToast(
                                                    msg: S
                                                        .of(context)
                                                        .youMustHaveAtLeast2Images,
                                                    color: Colors.red,
                                                  );
                                                  return;
                                                }
                                                await cubit.editPost(
                                                  widget.postId,
                                                );
                                              } else {
                                                Constants.showToast(
                                                  msg: S
                                                      .of(context)
                                                      .pleaseFillAllFields,
                                                  color: Colors.red.withValues(
                                                    alpha: 0.7,
                                                  ),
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
            ), // inner Builder
          ); // BlocProvider<BasePostFormCubit>.value
        },
      ), // outer Builder (providerCtx)
    ); // BlocProvider<EditPostFormCubit>
  }

  void _showCarMakeBottomSheet(BuildContext context, EditPostFormCubit cubit) {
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
                                            const Icon(Icons.error),
                                      )
                                    : const Icon(Icons.car_repair, size: 24),
                                // title: Text(
                                //   carMake.name ?? S.of(context).unknownCarMake,
                                // ),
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
                                  globals.carMakeValue = carMake.name;
                                  cubit.updateCarMakeValue(carMake.name);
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
