import 'dart:developer';
import 'dart:io';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/profile.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/widget/footer_images.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:multiselect/multiselect.dart';
import '../../../../../core/cache_helper.dart';
import '../../../../../core/helpers/app_regs.dart';
import '../../../../../core/helpers/spacing.dart';
import '../../../../../core/location_provider.dart';
import '../../../../../core/networking/api_constants.dart';
import '../../../../../core/shared_constants.dart';
import '../../../../../core/theming/app_theme.dart';
import '../../../../../core/theming/colors.dart';
import '../../../../../core/theming/styles.dart';
import '../../../../../core/widgets/app_text_booton.dart';
import '../../../../../core/widgets/app_text_form_field.dart';
import '../../../../../core/widgets/damarota_logo.dart';
import '../../../../../core/widgets/drop_down_button_list.dart';
import '../profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
import '../profile_follower_screen/get_profile_data/get_profile_state.dart';
import '../profile_follower_screen/get_profile_data/model/profile_model.dart';
import '../../../../../generated/l10n.dart';
import 'cubit/update_sub_cubit.dart';

class UpdateProfileSubscriberScreen extends StatefulWidget {
  const UpdateProfileSubscriberScreen({super.key});

  @override
  State<UpdateProfileSubscriberScreen> createState() =>
      _UpdateProfileSubscriberScreenState();
}

class _UpdateProfileSubscriberScreenState
    extends State<UpdateProfileSubscriberScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        leading: InkWell(
          onTap: () {
            Navigator.pop(context);
            //Navigator.pop(context);
          },
          child: Icon(
            Icons.arrow_back_ios_new,
            color: ColorsManager.deepGold(context),
          ),
        ),
        centerTitle: false,
        titleSpacing: -5.w,
        automaticallyImplyLeading: false,
        leadingWidth: 30.w,
        title: const DamarotaAppBarLogo(),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 20.w),
            child: Center(
              child: Text(
                S.of(context).subscriberProfile,
                style: TextStyles.font10BlackBold(context),
              ),
            ),
          ),
        ],
      ),
      body: MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => UpdateSubCubit()),
          BlocProvider(create: (context) => GetProfileCubit()),
        ],
        child: const ProfileView(),
      ),
    );
  }
}

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  bool isObScureText = true;
  MyLocationProvider myLocationProvider = MyLocationProvider();
  double? latitude = 0;
  double? longitude = 0;
  bool _isInitialized = false;
  bool _isInitializing = false;
  late final UpdateSubCubit _updateSubCubit;

  @override
  void initState() {
    super.initState();
    _updateSubCubit = context.read<UpdateSubCubit>();
    // Fetch profile data when widget initializes
    if (uId != null) {
      context.read<GetProfileCubit>().getProfile(uId!);
    }
  }

  String normalizeSubscriberType(String? value) {
    if (value == null) return '';
    return value.replaceAll('-', '').trim();
  }

  void _initializeFormWithUserData(
    UserProfile userProfile,
    UpdateSubCubit updateSubCubit,
  ) async {
    if (_isInitialized || _isInitializing) return;
    _isInitializing = true; // ✅ FIX: نمنع أي نداء تاني قبل ما نخلص

    // 1. جلب المناطق والمدن
    await updateSubCubit.fetchBusinessCities();

    // 2. تحديد المدينة والمنطقة
    businessCity = userProfile.businessCity;
    businessZone = userProfile.businessZone;

    if (businessCity != null && updateSubCubit.businessZoneMapping.isNotEmpty) {
      await updateSubCubit.updateBusinessZones(businessCity!);

      if (businessZone != null) {
        final selectedZone = businessZone!.trim().toLowerCase();
        final zoneExists = updateSubCubit.businessZoneList.any(
          (zone) => zone.trim().toLowerCase() == selectedZone,
        );

        if (zoneExists) {
          businessZone = updateSubCubit.businessZoneList.firstWhere(
            (zone) => zone.trim().toLowerCase() == selectedZone,
          );
        } else if (updateSubCubit.businessZoneList.isNotEmpty) {
          businessZone = updateSubCubit.businessZoneList.first;
        }
      }
    }

    // 3. تعبئة الحقول النصية
    updateSubCubit.firstNameController.text = userProfile.firstName ?? "";
    updateSubCubit.lastNameController.text = userProfile.lastName ?? "";
    updateSubCubit.firstNameArController.text =
        userProfile.firstNameArabic ?? "";
    updateSubCubit.lastNameArController.text = userProfile.lastNameArabic ?? "";
    updateSubCubit.userNameController.text = "${userProfile.userName}";
    updateSubCubit.emailController.text = userProfile.email ?? "";
    updateSubCubit.gmailAccountController.text = userProfile.gmailAccount ?? "";

    updateSubCubit.phoneNumberController.text = updateSubCubit
        .extractLocalNumber(userProfile.phoneNumber ?? "")!;
    updateSubCubit.whatsNumberController.text = updateSubCubit
        .extractLocalNumber(userProfile.whatsAppNumber ?? "")!;

    updateSubCubit.shopNumberController.text = userProfile.shopOn ?? "";
    updateSubCubit.nationalityController.text = userProfile.nationality ?? "";

    // 4. Business Gate & Activity
    businessGate = userProfile.businessGate;
    updateSubCubit.businessGateValue = userProfile.businessGate ?? "";

    if (userProfile.businessGate != null) {
      updateSubCubit.businessActivityList =
          updateSubCubit.businessActivityMapping[userProfile.businessGate] ??
          [];
    } else {
      updateSubCubit.businessActivityList = [];
    }

    if (userProfile.businessActivity != null &&
        updateSubCubit.businessActivityList.contains(
          userProfile.businessActivity,
        )) {
      updateSubCubit.businessActivityValue = userProfile.businessActivity;
    } else if (updateSubCubit.businessActivityList.isNotEmpty) {
      updateSubCubit.businessActivityValue =
          updateSubCubit.businessActivityList.first;
    }

    // 5. Motor World
    if (userProfile.motorGate != null && userProfile.motorGate!.isNotEmpty) {
      updateSubCubit.initMotorWorld(
        userProfile.motorGate!.cast<String>().toList(),
      );
    } else {
      updateSubCubit.initMotorWorld(null);
    }

    businessCity = userProfile.businessCity;
    businessZone = userProfile.businessZone;
    otherBusinessActivity = userProfile.otherBusinessActivity;
    city = userProfile.city;
    final normalizedSubscriberType = normalizeSubscriberType(
      userProfile.subscriberType,
    );

    subType = normalizedSubscriberType;
    updateSubCubit.subscriberValue = normalizedSubscriberType;
    updateSubCubit.businessCityValue = userProfile.businessCity;
    updateSubCubit.otherBusinessActivityValue =
        userProfile.otherBusinessActivity;

    // 6. الموقع
    updateSubCubit.latitude = double.tryParse(userProfile.latitude ?? '') ?? 0;
    updateSubCubit.longitude =
        double.tryParse(userProfile.longitude ?? '') ?? 0;

    updateSubCubit.originalImageLogo = userProfile.imageLogo;
    updateSubCubit.originalImageCover = userProfile.imageCover;
    updateSubCubit.originalImageID = userProfile.imageID;
    updateSubCubit.originalImageLicense = userProfile.imageLicense;
    updateSubCubit.originalImageContract = userProfile.imageContract;
    updateSubCubit.originalImageReceipt = userProfile.imageReceipt;

    _isInitialized = true;
    _isInitializing = false;
    // ✅ FIX: setState هنا هي اللي بتقول للـ build() إن الفورم بقى
    // جاهز يتعرض دلوقتي (شوف شرط !_isInitialized في build تحت)
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    // ✅ FIX: بنستخدم المرجع اللي مسكناه في initState بدل ما ننادي
    // context.read/UpdateSubCubit.get(context) هنا، لأن الـ context في
    // dispose() ممكن يكون بقى غير آمن (deactivated) لو الشاشة اتشالت
    // بسرعة قبل ما التهيئة تخلص.
    _updateSubCubit.firstNameController.dispose();
    _updateSubCubit.lastNameController.dispose();
    _updateSubCubit.firstNameArController.dispose();
    _updateSubCubit.lastNameArController.dispose();
    _updateSubCubit.userNameController.dispose();
    _updateSubCubit.emailController.dispose();
    _updateSubCubit.gmailAccountController.dispose();
    _updateSubCubit.phoneNumberController.dispose();
    _updateSubCubit.whatsNumberController.dispose();
    super.dispose();
  }

  void _showMotorWorldDialog(BuildContext context) {
    final cubit = UpdateSubCubit.get(context);
    //List<String> selectedItems = [...motorWorld];
    List<String> selectedItems = List.from(
      cubit.motorWorldValue,
    ); // نبدأ بالقيمة الحالية

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text(S.of(context).profileSelectMotorWorld),
              content: SizedBox(
                width: double.maxFinite,
                height: 250.h,
                child: ListView(
                  shrinkWrap: true,
                  children: cubit.motorWorldList.map((item) {
                    return CheckboxListTile(
                      title: Text(item),
                      value: selectedItems.contains(item),
                      onChanged: (bool? val) {
                        setStateDialog(() {
                          if (val == true) {
                            if (!selectedItems.contains(item)) {
                              selectedItems.add(item);
                            }
                          } else {
                            selectedItems.remove(item);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: Navigator.of(context).pop,
                  child: Text(S.of(context).cancel),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      motorWorld = selectedItems.isEmpty
                          ? ['Heigh Performance']
                          : selectedItems;

                      cubit.updateMotorWorld(
                        selectedItems.isEmpty
                            ? ['Heigh Performance']
                            : selectedItems,
                      );
                    });

                    String savedValue = selectedItems.isEmpty
                        ? 'Heigh Performance'
                        : selectedItems.join(',');

                    // ✅ هنا يتم حفظ القيمة الجديدة في الكاش
                    GlobalCacheHelper.SaveData(
                      key: 'motorWorld',
                      value: savedValue,
                    );
                    cubit.updateMotorWorld(
                      selectedItems.isEmpty
                          ? ['Heigh Performance']
                          : selectedItems,
                    );

                    Navigator.pop(context);
                  },
                  child: Text(S.of(context).confirm),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    bool dealer = profileType == 'Dealer';
    return BlocConsumer<GetProfileCubit, GetProfileState>(
      listener: (context, state) {
        if (state is ProfileUpdated) {
          // Future.delayed(Duration(seconds: 1), () {
          //   Navigator.pushReplacement(
          //     context,
          //     MaterialPageRoute(
          //       builder: (_) => BlocProvider.value(
          //         value: GetProfileCubit()..getProfile(uId!),
          //         child: const ProfileScreen(),
          //       ),
          //     ),
          //   );
          // });
        } else if (state is GetProfileError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.error), backgroundColor: Colors.red),
          );
        }
      },
      builder: (context, state) {
        if (state is GetProfileLoading) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text(S.of(context).profileUpdatingProfile),
              ],
            ),
          );
        }
        // Extract the profile when available
        UserProfile? userProfile;
        if (state is GetProfileLoaded) {
          userProfile = state.profile;
        }

        return BlocConsumer<UpdateSubCubit, UpdateSubState>(
          listener: (context, state) {
            if (state is UpdateSubSuccessState) {
              // هنا يمكنك الانتقال للشاشة التالية
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            } else if (state is UpdateSubErrorState) {
              Constants.showErrorDialog(context: context, msg: state.error);
            }
            ;
          },
          builder: (context, state) {
            final updateSubCubit = UpdateSubCubit.get(context);
            print(
              "updateSubCubit.businessZoneList: ${updateSubCubit.businessZoneList}",
            );
            if (userProfile != null) {
              _initializeFormWithUserData(userProfile, updateSubCubit);
            }

            if (!_isInitialized) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: CupertinoActivityIndicator(),
                ),
              );
            }

            print(
              "updateSubCubit.businessZoneList: ${updateSubCubit.businessZoneList}",
            );

            return Padding(
              padding: EdgeInsets.symmetric(
                vertical: 8.0.h,
                horizontal: 15.0.w,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: updateSubCubit.formKey,
                  child: Column(
                    children: [
                      PersonalImagesUpdate(userProfile: userProfile),
                      verticalSpace(15),

                      // Subscriber type dropdown
                      // CustomDropdown(
                      //   //isReadOnly: true,
                      //   label: S.of(context).profileSubscriberType,
                      //   enable: false,
                      //   options: profileType == 'Dealer'
                      //       ? updateSubCubit.subscriberList
                      //       : updateSubCubit.subscriberPersonalList,
                      //   selectedValue: subType,
                      //   onChanged: (value) {
                      //     setState(() {
                      //       subType = value!;
                      //     });
                      //     updateSubCubit.updatesubscriberValue(value);
                      //   },
                      // ),
                      CustomDropdown(
                        label: S.of(context).profileSubscriberType,
                        enable: false,
                        options: profileType == 'Dealer'
                            ? updateSubCubit.subscriberList
                            : updateSubCubit.subscriberPersonalList,
                        selectedValue: subType == 'Dealer'
                            ? 'Freelancer'
                            : subType,
                        onChanged: (value) {
                          setState(() {
                            subType = (value == 'Freelancer')
                                ? 'Dealer'
                                : value!;
                          });
                          updateSubCubit.updatesubscriberValue(subType);
                        },
                      ),
                      verticalSpace(10.h),

                      // Business City dropdown
                      CustomDropdown(
                        // key: ValueKey('businessCity_$businessCity'),
                        key: ValueKey(
                          'businessCity_${businessCity}_${updateSubCubit.businessCityNamesList.length}',
                        ),

                        label: S.of(context).businessCity,
                        enable: false,
                        options: updateSubCubit.businessCityNamesList,
                        selectedValue: businessCity,
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              updateSubCubit.businessZoneList =
                                  updateSubCubit.businessZoneMapping[value]!;
                              businessZone =
                                  updateSubCubit.businessZoneList.first;
                              businessCity = value;
                            });
                          }
                        },
                      ),
                      verticalSpace(10.h),

                      //Business Zone dropdown
                      CustomDropdown(
                        key: ValueKey(
                          'businessZone_${businessZone}_${updateSubCubit.businessZoneList.length}',
                        ),

                        label: S.of(context).profileBusinessZone,
                        enable: false,
                        options: businessCity == "Trade"
                            ? ['Motor']
                            : ['Motor'],
                        selectedValue: businessZone,
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              businessZone = value;
                              updateSubCubit.businessActivityList =
                                  updateSubCubit
                                      .businessActivityMapping[value]!;
                            });
                          }
                        },
                      ),
                      verticalSpace(10.h),

                      // Business Gate dropdown
                      if (businessCity != 'Rental')
                        CustomDropdown(
                          label: S.of(context).businessGate,
                          enable: false,
                          options: profileType == 'Dealer'
                              ? updateSubCubit.businessGateList
                              : updateSubCubit.businessGatepersonalList,
                          selectedValue:
                              businessGate ?? userProfile?.businessGate,
                          // onChanged: (value) {
                          //   if (value != null) {
                          //     setState(() {
                          //       businessGate = value;
                          //       updateSubCubit.businessActivityList =
                          //           updateSubCubit.businessActivityMapping[value]!;
                          //       updateSubCubit.businessActivityValue =
                          //           updateSubCubit.businessActivityList.first;
                          //     });
                          //   }
                          // },
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                businessGate = value;
                                updateSubCubit.businessActivityList =
                                    updateSubCubit
                                        .businessActivityMapping[value]!;
                                updateSubCubit.businessActivityValue =
                                    updateSubCubit.businessActivityList.first;

                                // استخدم قيمة المستخدم إذا كانت موجودة
                                if (userProfile?.businessActivity != null &&
                                    updateSubCubit.businessActivityList
                                        .contains(
                                          userProfile!.businessActivity,
                                        )) {
                                  updateSubCubit.businessActivityValue =
                                      userProfile.businessActivity;
                                }
                              });
                              updateSubCubit.updatebusinessGateValue(value);
                            }
                          },
                        ),
                      if (businessCity != 'Rental') verticalSpace(10.h),
                      // Business Activity

                      // Business Activity
                      if (businessCity != 'Rental')
                        // CustomDropdown(
                        // key: ValueKey(
                        //   'businessActivity_${updateSubCubit.businessActivityValue}_${updateSubCubit.businessActivityList.length}',
                        // ),
                        updateSubCubit.businessActivityList.isEmpty
                            ? const Center(child: CupertinoActivityIndicator())
                            : CustomDropdown(
                                key: ValueKey(
                                  'businessActivity_${updateSubCubit.businessActivityValue}_${updateSubCubit.businessActivityList.length}',
                                ),
                                label: S.of(context).businessActivity,
                                enable: false,
                                options: updateSubCubit.businessActivityList,
                                selectedValue:
                                    updateSubCubit.businessActivityValue,
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() {
                                      updateSubCubit
                                          .updatebusinessActivityValue(value);
                                    });
                                  }
                                },
                              ),
                      if (businessCity != 'Rental') verticalSpace(10.h),

                      // Other Business Activity dropdown
                      if (businessCity != 'Rental')
                        CustomDropdown(
                          label: S.of(context).profileBusinessCountry,
                          enable: false,
                          options: updateSubCubit.otherBusinessActivityList,
                          selectedValue: otherBusinessActivity,
                          onChanged: (value) {
                            setState(() {
                              otherBusinessActivity = value!;
                            });
                          },
                        ),
                      if (businessCity != 'Rental') verticalSpace(10.h),

                      // Motor world multi-select
                      GestureDetector(
                        onTap: () {},
                        child: InputDecorator(
                          decoration: InputDecoration(
                            hintText: S.of(context).profileMotorWorld,
                            filled: true,
                            fillColor: ColorsManager.moreLightGray(context),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 8.h,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(7),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 30.h,
                                  child:
                                      updateSubCubit.motorWorldValue.isEmpty ||
                                          updateSubCubit
                                              .motorWorldValue
                                              .first
                                              .isEmpty
                                      ? Text(
                                          S.of(context).profileMotorWorld,
                                          style:
                                              TextStyles.font14DarkBlueMedium(
                                                context,
                                              ),
                                        )
                                      : SingleChildScrollView(
                                          scrollDirection: Axis.horizontal,
                                          child: Wrap(
                                            crossAxisAlignment:
                                                WrapCrossAlignment.center,
                                            children: updateSubCubit
                                                .motorWorldValue
                                                .where(
                                                  (item) => item.isNotEmpty,
                                                ) // تأكيد عدم وجود قيم فارغة
                                                .map(
                                                  (text) => Container(
                                                    margin:
                                                        const EdgeInsets.only(
                                                          right: 4,
                                                        ),
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 6,
                                                          vertical: 2,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color:
                                                          Colors.blue.shade100,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            7,
                                                          ),
                                                    ),
                                                    child: Text(
                                                      text,
                                                      style:
                                                          TextStyles.font13DarkBlueMedium(
                                                            context,
                                                          ).copyWith(
                                                            color: Colors.black,
                                                          ),
                                                    ),
                                                  ),
                                                )
                                                .toList(),
                                          ),
                                        ),
                                ),
                              ),
                              const Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),

                      verticalSpace(10.h),

                      // City dropdown
                      CustomDropdown(
                        enable: true,
                        label: S.of(context).profileCityLife,
                        options: updateSubCubit.cityList,
                        selectedValue: city,
                        onChanged: (value) {
                          setState(() {
                            city = value!;
                          });
                        },
                      ),
                      verticalSpace(10.h),

                      // Name fields
                      Row(
                        children: [
                          Expanded(
                            child: AppTextFormField(
                              isArabic: true,
                              hintText: '',
                              isEnabled: false,
                              labelText: S.of(context).profileArabicFirstName,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return S
                                      .of(context)
                                      .profilePleaseEnterFirstNameArabic;
                                }
                              },
                              controller: updateSubCubit.firstNameArController,
                              hintStyle: TextStyles.font12LightGrayRegular(
                                context,
                              ),
                            ),
                          ),
                          Expanded(
                            child: AppTextFormField(
                              isArabic: false,
                              hintText: '',
                              isEnabled: false,
                              labelText: S.of(context).profileEnFirstName,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return S
                                      .of(context)
                                      .profilePleaseEnterValidFirstName;
                                }
                              },
                              controller: updateSubCubit.firstNameController,
                              hintStyle: TextStyles.font12LightGrayRegular(
                                context,
                              ),
                            ),
                          ),
                        ],
                      ),
                      verticalSpace(5),

                      Row(
                        children: [
                          Expanded(
                            child: AppTextFormField(
                              isArabic: true,
                              hintText: '',
                              isEnabled: false,
                              labelText: S.of(context).profileArabicLastName,
                              validator: (value) {
                                return null;
                                // if (value == null || value.isEmpty) {
                                //   return 'Please enter a last Name Arabic';
                                // }
                              },
                              controller: updateSubCubit.lastNameArController,
                              hintStyle: TextStyles.font12LightGrayRegular(
                                context,
                              ),
                            ),
                          ),
                          Expanded(
                            child: AppTextFormField(
                              isArabic: false,
                              hintText: '',
                              isEnabled: false,
                              labelText: S.of(context).profileEnLastName,
                              validator: (value) {
                                return null;
                                // if (value == null || value.isEmpty) {
                                //   return 'Please enter a valid last name';
                                // }
                              },
                              controller: updateSubCubit.lastNameController,
                              hintStyle: TextStyles.font12LightGrayRegular(
                                context,
                              ),
                            ),
                          ),
                        ],
                      ),
                      verticalSpace(5),

                      // Username field
                      AppTextFormField(
                        isEnabled: false,
                        controller: updateSubCubit.userNameController,
                        hintText: '',
                        labelText: S.of(context).profileUserName,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return S
                                .of(context)
                                .profilePleaseEnterValidUsername;
                          }
                        },
                        onChange: (value) {
                          if (value.isNotEmpty) {
                            updateSubCubit.emailController.text =
                                '$value@damarota.com';
                          } else {
                            updateSubCubit.emailController.text = '';
                          }
                        },
                      ),
                      verticalSpace(5),

                      // Email field
                      AppTextFormField(
                        isEnabled: false,
                        controller: updateSubCubit.emailController,
                        hintText: '',
                        labelText: S.of(context).profileUserNameAtDamarota,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return S.of(context).profilePleaseEnterValidEmail;
                          }
                        },
                      ),
                      verticalSpace(5),

                      // Gmail Account field
                      AppTextFormField(
                        controller: updateSubCubit.gmailAccountController,
                        hintText: '',
                        labelText: S.of(context).profileGmailAccount,
                        validator: (value) {
                          if (value != null &&
                              value.trim().isNotEmpty &&
                              !AppRegex.isEmailValid(value.trim())) {
                            return S
                                .of(context)
                                .profilePleaseEnterValidGmailAccount;
                          }
                          return null;
                        },
                      ),
                      verticalSpace(5),

                      // Phone number fields
                      IntlPhoneField(
                        style: TextStyles.font13DarkBlueMedium(context),
                        controller: updateSubCubit.phoneNumberController,
                        decoration: InputDecoration(
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 20.w,
                            vertical: 12.h,
                          ),
                          errorBorder: outlineBorder(Colors.red),
                          focusedErrorBorder: outlineBorder(Colors.red),
                          disabledBorder: outlineBorder(
                            ColorsManager.lighterGray(context),
                          ),
                          enabledBorder: outlineBorder(
                            ColorsManager.lighterGray(context),
                          ),
                          focusedBorder: outlineBorder(
                            ColorsManager.deepGold(context),
                          ),
                          filled: true,
                          fillColor: ColorsManager.moreLightGray(context),
                          labelText: S.of(context).phoneNumber,
                          labelStyle: TextStyles.font14LightGrayRegular(
                            context,
                          ),
                          floatingLabelBehavior: FloatingLabelBehavior.always,
                          border: outlineBorder(
                            ColorsManager.deepGold(context),
                          ),
                        ),
                        initialCountryCode: 'AE',
                        countries: _getFilteredCountries(),
                        // Excluding SY & IL
                        onChanged: (value) async {
                          final fullNumber = value.countryCode + value.number;
                          await GlobalCacheHelper.SaveData(
                            key: 'phone',
                            value: fullNumber,
                          );
                          updateSubCubit.phoneNumberController.text =
                              updateSubCubit.extractLocalNumber(fullNumber)!;
                          phone = GlobalCacheHelper.getData('phone');
                          log('Phone Number===> ${phone.toString()}');
                        },
                      ),
                      verticalSpace(5),

                      IntlPhoneField(
                        style: TextStyles.font13DarkBlueMedium(context),
                        controller: updateSubCubit.whatsNumberController,
                        decoration: InputDecoration(
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 20.w,
                            vertical: 12.h,
                          ),
                          errorBorder: outlineBorder(Colors.red),
                          focusedErrorBorder: outlineBorder(Colors.red),
                          disabledBorder: outlineBorder(
                            ColorsManager.lighterGray(context),
                          ),
                          enabledBorder: outlineBorder(
                            ColorsManager.lighterGray(context),
                          ),
                          focusedBorder: outlineBorder(
                            ColorsManager.deepGold(context),
                          ),
                          filled: true,
                          fillColor: ColorsManager.moreLightGray(context),
                          labelText: S.of(context).whatsAppNumber,
                          labelStyle: TextStyles.font14LightGrayRegular(
                            context,
                          ),
                          floatingLabelBehavior: FloatingLabelBehavior.always,
                          border: outlineBorder(
                            ColorsManager.deepGold(context),
                          ),
                        ),
                        initialCountryCode: 'AE',
                        countries: _getFilteredCountries(),
                        // Excluding SY & IL
                        onChanged: (value) async {
                          final fullNumber = value.countryCode + value.number;
                          await GlobalCacheHelper.SaveData(
                            key: 'whatsApp',
                            value: fullNumber,
                          );
                          updateSubCubit.whatsNumberController.text =
                              updateSubCubit.extractLocalNumber(fullNumber)!;
                          whatsApp = GlobalCacheHelper.getData('whatsApp');
                          log('WhatsApp Number===> ${whatsApp.toString()}');
                        },
                      ),
                      verticalSpace(5),

                      // Shop number (for dealers)
                      dealer
                          ? AppTextFormField(
                              controller: updateSubCubit.shopNumberController,
                              keyboardType: TextInputType.phone,
                              hintText: '',
                              labelText: S.of(context).profileShopNumber,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return S
                                      .of(context)
                                      .profilePleaseEnterValidShopNumber;
                                }
                              },
                            )
                          : Container(),
                      verticalSpace(8),
                      if (subType == 'Company' ||
                          subType == 'Showroom' ||
                          subType == 'Office')
                        FooterUpdateBasicsImages(userProfile: userProfile),
                      if (subType == 'Company' ||
                          subType == 'Showroom' ||
                          subType == 'Office')
                        verticalSpace(30),

                      // Location button
                      FloatingActionButton.extended(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(7),
                          side: BorderSide(
                            color: ColorsManager.deepGold(context),
                            width: 0.7,
                          ),
                        ),
                        backgroundColor: ColorsManager.moreLightGray(context),
                        onPressed: () {
                          getUserLocation(context);
                        },
                        icon: Icon(
                          Icons.location_on,
                          color: ColorsManager.darkBlue(context),
                        ),
                        label: Text(
                          S.of(context).profileGetMyLocation,
                          style: TextStyles.font14BlackBold(context),
                        ),
                      ),
                      verticalSpace(24),

                      // Update button
                      AppTextButton(
                        isLoading: state is ProfileLoading,
                        colorIndicator: ColorsManager.moreLightGray(context),
                        buttonText: S.of(context).profileUpdate,
                        textStyle: TextStyles.font16WhiteSemiBold(context),
                        onPressed: () async {
                          // Log all data before updating
                          log('1i${updateSubCubit.idImageFile?.path}');
                          log('2i${updateSubCubit.coverImageFile?.path}');
                          log('3i${updateSubCubit.profileImageFile?.path}');
                          log('4i${updateSubCubit.ImageContract?.path}');
                          log('5i${updateSubCubit.ImageLicense?.path}');
                          log('6i${updateSubCubit.ImageReceipt?.path}');

                          log('7${updateSubCubit.subscriberValue}');
                          log('8${updateSubCubit.businessCityValue}');
                          log(
                            '300${updateSubCubit.whatsNumberController.text}',
                          );
                          log(
                            '500${updateSubCubit.phoneNumberController.text}',
                          );

                          log('9${updateSubCubit.businessZoneValue}');
                          log('10${updateSubCubit.businessGateValue}');
                          log('11${updateSubCubit.businessActivityValue}');
                          //null
                          log('12${updateSubCubit.otherBusinessActivityValue}');

                          log('13${updateSubCubit.motorWorldValue}');
                          log('14${updateSubCubit.cityValue}');
                          log('15${updateSubCubit.firstNameArController.text}');
                          log('16${updateSubCubit.firstNameController.text}');
                          log('17${updateSubCubit.lastNameArController.text}');
                          log('18${updateSubCubit.lastNameController.text}');
                          log('19${updateSubCubit.userNameController.text}');
                          log('20${updateSubCubit.emailController.text}');
                          log('23${updateSubCubit.latitude}');
                          log('24${updateSubCubit.longitude}');

                          // Call update profile
                          //  if (updateSubCubit.formKey.currentState!.validate()) {
                          //    updateSubCubit.updateProfile(uId!);
                          //  }
                          await validateThenUpdate(
                            context,
                            updateSubCubit,
                            userProfile,
                          );
                        },
                      ),
                      verticalSpace(24),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> validateThenUpdate(
    BuildContext context,
    UpdateSubCubit updateSubCubit,
    UserProfile? userProfile,
  ) async {
    // التحقق من بيانات الموقع
    if (updateSubCubit.latitude == null || updateSubCubit.longitude == null) {
      Constants.showErrorDialog(
        context: context,
        msg: "Please add your location",
      );
      return;
    }

    // التحقق من الحقول النصية المطلوبة
    if (updateSubCubit.firstNameArController.text.isEmpty ||
        updateSubCubit.firstNameController.text.isEmpty ||
        updateSubCubit.userNameController.text.isEmpty ||
        updateSubCubit.emailController.text.isEmpty ||
        updateSubCubit.phoneNumberController.text.isEmpty) {
      Constants.showErrorDialog(
        context: context,
        msg: "Please fill in all required fields",
      );
      return;
    }

    // التحقق من صور Logo و Cover (مطلوبة دائماً)
    final hasLogo = _validateImage(
      newImage: updateSubCubit.profileImageFile,
      originalImage: userProfile?.imageLogo,
      isModified: updateSubCubit.isImageLogoModified,
      imageType: S.of(context).profileLogoPhoto,
    );

    final hasCover = _validateImage(
      newImage: updateSubCubit.coverImageFile,
      originalImage: userProfile?.imageCover,
      isModified: updateSubCubit.isImageCoverModified,
      imageType: S.of(context).profileCoverPhoto,
    );

    if (!hasLogo || !hasCover) return;

    // التحقق من الصور حسب نوع الاشتراك
    bool shouldContinue = true;

    if (subType == 'Owner') {
      shouldContinue = await _validateOwnerImages(
        updateSubCubit,
        userProfile,
        context,
      );
    } else if (['Company', 'Showroom', 'Auction'].contains(subType)) {
      shouldContinue = await _validateCompanyImages(
        updateSubCubit,
        userProfile,
        context,
      );
    } else if (['Dealer', 'Broker', 'Trader'].contains(subType)) {
      shouldContinue = await _validateDealerImages(
        updateSubCubit,
        userProfile,
        context,
      );
    }

    if (!shouldContinue) return;

    // التحقق النهائي من النموذج
    if (updateSubCubit.formKey.currentState?.validate() ?? false) {
      updateSubCubit.updateProfile(uId!);
    }
  }

  bool _validateImage({
    required File? newImage,
    required String? originalImage,
    required bool isModified,
    required String imageType,
  }) {
    final hasOriginal = originalImage != null && originalImage != 'No Image';
    final hasNewImage = newImage != null;

    // حالة حذف الصورة دون إضافة بديل
    if (isModified && !hasNewImage && hasOriginal) {
      Constants.showErrorDialog(
        context: context,
        msg: S.of(context).profileCantRemoveImageWithoutReplacement(imageType),
      );
      return false;
    }

    return true;
  }

  Future<bool> _validateOwnerImages(
    UpdateSubCubit cubit,
    UserProfile? profile,
    BuildContext context,
  ) async {
    final hasOriginalID =
        profile?.imageID != null && profile!.imageID != 'No Image';
    final hasNewID = cubit.idImageFile != null;

    if (cubit.isImageIDModified && !hasNewID && hasOriginalID) {
      Constants.showErrorDialog(
        context: context,
        msg: "You can't remove ID Copy without uploading a replacement",
      );
      return false;
    }

    return true;
  }

  Future<bool> _validateCompanyImages(
    UpdateSubCubit cubit,
    UserProfile? profile,
    BuildContext context,
  ) async {
    final hasOriginalLicense =
        profile?.imageLicense != null && profile!.imageLicense != 'No Image';
    final hasNewLicense = cubit.ImageLicense != null;

    // الرخصة التجارية إلزامية للشركات
    if (cubit.isImageLicenseModified && !hasNewLicense && hasOriginalLicense) {
      Constants.showErrorDialog(
        context: context,
        msg: S.of(context).profileCantRemoveTradeLicense,
      );
      return false;
    }

    // إذا لم يكن هناك رخصة أصلية ولم يتم إضافة جديدة
    if (!hasOriginalLicense && !hasNewLicense) {
      Constants.showErrorDialog(
        context: context,
        msg: S.of(context).profileTradeLicenseRequired,
      );
      return false;
    }

    return true;
  }

  Future<bool> _validateDealerImages(
    UpdateSubCubit cubit,
    UserProfile? profile,
    BuildContext context,
  ) async {
    bool hasError = false;

    // التحقق من الرخصة التجارية
    final hasOriginalLicense =
        profile?.imageLicense != null && profile!.imageLicense != 'No Image';
    final hasNewLicense = cubit.ImageLicense != null;

    if (cubit.isImageLicenseModified && !hasNewLicense && hasOriginalLicense) {
      hasError = true;
      Constants.showErrorDialog(
        context: context,
        msg: S.of(context).profileCantRemoveTradeLicense,
      );
    }

    // التحقق من صورة الهوية
    final hasOriginalID =
        profile?.imageID != null && profile!.imageID != 'No Image';
    final hasNewID = cubit.idImageFile != null;

    if (cubit.isImageIDModified && !hasNewID && hasOriginalID) {
      hasError = true;
      Constants.showErrorDialog(
        context: context,
        msg: "You can't remove ID Copy without uploading a replacement",
      );
    }

    // يجب أن يكون هناك على الأقل رخصة أو هوية
    if ((!hasOriginalLicense && !hasNewLicense) &&
        (!hasOriginalID && !hasNewID)) {
      hasError = true;
      Constants.showErrorDialog(
        context: context,
        msg: S.of(context).profileMustProvideTradeLicenseOrID,
      );
    }

    return !hasError;
  }

  // Future<void> validateThenUpdate(
  //     BuildContext context,
  //     UpdateSubCubit updateSubCubit,
  //     UserProfile? userProfile,
  //     ) async {
  //
  //   // Validate location data
  //   if (updateSubCubit.latitude == null || updateSubCubit.longitude == null) {
  //     Constants.showErrorDialog(context: context, msg: "Please add your location");
  //     return;
  //   }
  //
  //   // Motor World
  //   if (motorWorld.isEmpty || motorWorld == []) {
  //     Constants.showErrorDialog(
  //       context: context,
  //       msg: "Please select at least one MotorWorld category",
  //     );
  //     return;
  //   }
  //
  //   // Validate required text fields
  //   if (updateSubCubit.firstNameArController.text.isEmpty ||
  //       updateSubCubit.firstNameController.text.isEmpty ||
  //       updateSubCubit.userNameController.text.isEmpty ||
  //       updateSubCubit.emailController.text.isEmpty ||
  //       updateSubCubit.phoneNumberController.text.isEmpty) {
  //     Constants.showErrorDialog(context: context, msg: "Please fill in all required fields");
  //     return;
  //   }
  //
  //   // Shop number for Dealer
  //   if (subType == 'Dealer' && updateSubCubit.shopNumberController.text.isEmpty) {
  //     Constants.showErrorDialog(context: context, msg: "Please enter shop number");
  //     return;
  //   }
  //
  //   // Validate Logo and Cover Photos (always required)
  //   if (updateSubCubit.profileImageFile == null && !updateSubCubit.isImageLogoModified) {
  //     Constants.showErrorDialog(context: context, msg: "Please add Logo Photo");
  //     return;
  //   }
  //
  //   if (updateSubCubit.coverImageFile == null && !updateSubCubit.isImageCoverModified) {
  //     Constants.showErrorDialog(context: context, msg: "Please add Cover Photo");
  //     return;
  //   }
  //
  //   // Validate based on subType
  //   bool shouldContinue = true;
  //
  //   if (subType == 'Owner') {
  //     // Owner needs ID Copy optionally if no existing image
  //     final hasExistingID = (userProfile?.imageID != null && userProfile!.imageID != 'No Image');
  //     if (updateSubCubit.idImageFile == null && !updateSubCubit.isImageIDModified && !hasExistingID) {
  //       shouldContinue = await showOptionalImageDialog(context, 'ID Copy');
  //     }
  //   } else if (['Company', 'Showroom', 'Auction'].contains(subType)) {
  //     // Company/Showroom/Auction need Trade License always
  //     if (updateSubCubit.ImageLicense == null && !updateSubCubit.isImageLicenseModified) {
  //       Constants.showErrorDialog(context: context, msg: "Trade License is required for this type");
  //       return;
  //     }
  //   } else if (['Dealer', 'Broker', 'Trader'].contains(subType)) {
  //     // Dealer/Broker/Trader can have optional Trade License & ID
  //     final hasExistingLicense = (userProfile?.imageLicense != null && userProfile!.imageLicense != 'No Image');
  //     final hasExistingID = (userProfile?.imageID != null && userProfile!.imageID != 'No Image');
  //
  //     final needLicense = updateSubCubit.ImageLicense == null && !updateSubCubit.isImageLicenseModified && !hasExistingLicense;
  //     final needID = updateSubCubit.idImageFile == null && !updateSubCubit.isImageIDModified && !hasExistingID;
  //
  //     if (needLicense && needID) {
  //       shouldContinue = await showOptionalImageDialog(context, 'Trade License and ID Copy');
  //     } else {
  //       if (needLicense) {
  //         shouldContinue = await showOptionalImageDialog(context, 'Trade License');
  //       }
  //       if (shouldContinue && needID) {
  //         shouldContinue = await showOptionalImageDialog(context, 'ID Copy');
  //       }
  //     }
  //   }
  //
  //   if (!shouldContinue) return;
  //
  //   // Final form validation
  //   if (updateSubCubit.formKey.currentState?.validate() ?? false) {
  //     updateSubCubit.updateProfile(uId!);
  //   }
  // }
  //////////////////////////////////
  // Future<void> validateThenUpdate(
  //     BuildContext context,
  //     UpdateSubCubit updateSubCubit,
  //     UserProfile? userProfile,
  //     ) async {
  //   // التحقق من بيانات الموقع
  //   if (updateSubCubit.latitude == null || updateSubCubit.longitude == null) {
  //     Constants.showErrorDialog(context: context, msg: "Please add your location");
  //     return;
  //   }
  //
  //   // التحقق من Motor World
  //   if (motorWorld.isEmpty) {
  //     Constants.showErrorDialog(
  //       context: context,
  //       msg: "Please select at least one MotorWorld category",
  //     );
  //     return;
  //   }
  //
  //   // التحقق من الحقول النصية المطلوبة
  //   if (updateSubCubit.firstNameArController.text.isEmpty ||
  //       updateSubCubit.firstNameController.text.isEmpty ||
  //       updateSubCubit.userNameController.text.isEmpty ||
  //       updateSubCubit.emailController.text.isEmpty ||
  //       updateSubCubit.phoneNumberController.text.isEmpty) {
  //     Constants.showErrorDialog(context: context, msg: "Please fill in all required fields");
  //     return;
  //   }
  //
  //   // رقم المحل للتجار
  //   if (subType == 'Dealer' && updateSubCubit.shopNumberController.text.isEmpty) {
  //     Constants.showErrorDialog(context: context, msg: "Please enter shop number");
  //     return;
  //   }
  //
  //   // التحقق من صور Logo و Cover (مطلوبة دائماً)
  //   final hasLogo = updateSubCubit.profileImageFile != null ||
  //       (userProfile?.imageLogo != null && userProfile!.imageLogo != 'No Image' && !updateSubCubit.isImageLogoModified);
  //
  //   final hasCover = updateSubCubit.coverImageFile != null ||
  //       (userProfile?.imageCover != null && userProfile!.imageCover != 'No Image' && !updateSubCubit.isImageCoverModified);
  //
  //   if (!hasLogo) {
  //     Constants.showErrorDialog(context: context, msg: "Please add Logo Photo");
  //     return;
  //   }
  //
  //   if (!hasCover) {
  //     Constants.showErrorDialog(context: context, msg: "Please add Cover Photo");
  //     return;
  //   }
  //
  //   // التحقق حسب نوع الاشتراك
  //   bool shouldContinue = true;
  //
  //   if (subType == 'Owner') {
  //     // Owner يحتاج صورة الهوية (اختيارية إذا كانت موجودة)
  //     final hasExistingID = (userProfile?.imageID != null && userProfile!.imageID != 'No Image');
  //     if (updateSubCubit.idImageFile == null && !hasExistingID && !updateSubCubit.isImageIDModified) {
  //       shouldContinue = await showOptionalImageDialog(context, 'ID Copy');
  //     }
  //   }
  //   else if (['Company', 'Showroom', 'Auction'].contains(subType)) {
  //     // الشركات تحتاج رخصة تجارية (إلزامية)
  //     final hasExistingLicense = (userProfile?.imageLicense != null && userProfile!.imageLicense != 'No Image');
  //     if (updateSubCubit.ImageLicense == null && !hasExistingLicense && !updateSubCubit.isImageLicenseModified) {
  //       Constants.showErrorDialog(context: context, msg: "Trade License is required for this type");
  //       return;
  //     }
  //   }
  //   else if (['Dealer', 'Broker', 'Trader'].contains(subType)) {
  //     // التاجر/الوسيط يمكنه إرسال الرخصة أو الهوية (اختيارية)
  //     final hasExistingLicense = (userProfile?.imageLicense != null && userProfile!.imageLicense != 'No Image');
  //     final hasExistingID = (userProfile?.imageID != null && userProfile!.imageID != 'No Image');
  //
  //     final needLicense = updateSubCubit.ImageLicense == null && !hasExistingLicense && !updateSubCubit.isImageLicenseModified;
  //     final needID = updateSubCubit.idImageFile == null && !hasExistingID && !updateSubCubit.isImageIDModified;
  //
  //     if (needLicense && needID) {
  //       shouldContinue = await showOptionalImageDialog(context, 'Trade License and ID Copy');
  //     } else {
  //       if (needLicense) {
  //         shouldContinue = await showOptionalImageDialog(context, 'Trade License');
  //       }
  //       if (shouldContinue && needID) {
  //         shouldContinue = await showOptionalImageDialog(context, 'ID Copy');
  //       }
  //     }
  //   }
  //
  //   if (!shouldContinue) return;
  //
  //   // التحقق النهائي من النموذج
  //   if (updateSubCubit.formKey.currentState?.validate() ?? false) {
  //     updateSubCubit.updateProfile(uId!);
  //   }
  // }
  Future<bool> showOptionalImageDialog(
    BuildContext context,
    String imageName,
  ) async {
    return await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(S.of(context).profileOptionalImageTitle(imageName)),
            content: Text(S.of(context).profileOptionalImageMessage(imageName)),
            actions: [
              TextButton(
                onPressed: Navigator.of(context).pop,
                child: Text(S.of(context).cancel),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(S.of(context).profileContinue),
              ),
            ],
          ),
        ) ??
        false;
  }

  void getUserLocation(context) async {
    var locationData = await myLocationProvider.getLocation();
    UpdateSubCubit.get(context).latitude = locationData!.latitude;
    UpdateSubCubit.get(context).longitude = locationData.longitude;
    setState(() {
      latitude = UpdateSubCubit.get(context).latitude;
      longitude = UpdateSubCubit.get(context).longitude;
    });
    Constants.showToast(msg: S.of(context).profileLocationSavedSuccess);
  }

  List<Country> _getFilteredCountries() {
    return countries
        .where((country) => country.code != 'SY' && country.code != 'IL')
        .toList();
  }
}
