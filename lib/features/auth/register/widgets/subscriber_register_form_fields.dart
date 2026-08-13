// ignore_for_file: prefer_const_constructors_in_immutables

import 'dart:developer';

import 'package:damarota_new/core/helpers/app_regs.dart';
import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/theming/styles.dart';

import 'package:damarota_new/features/auth/register/cubit/register_cubit.dart';
import 'package:damarota_new/features/auth/register/cubit/register_subsc_cuibt.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/intl_phone_field.dart';

//import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/cache_helper.dart';
import '../../../../core/location_provider.dart';
import '../../../../core/shared_constants.dart';
import '../../../../generated/l10n.dart';
import '../../../../core/theming/colors.dart';
import '../../../../core/widgets/app_text_form_field.dart';

class SubscriberRegisterFormFields extends StatefulWidget {
  SubscriberRegisterFormFields({
    super.key,
    required this.dealer,
    required this.personal,
  });

  final bool? dealer;
  final bool? personal;

  @override
  State<SubscriberRegisterFormFields> createState() =>
      _SubscriberRegisterFormFieldsState();
}

class _SubscriberRegisterFormFieldsState
    extends State<SubscriberRegisterFormFields> {
  bool isObscureText = true;
  bool hasLowercase = false;
  bool hasUppercase = false;
  bool hasSpecialCharacters = false;
  bool hasNumber = false;
  bool hasMinLength = false;

  late TextEditingController passwordController;

  bool isLoadingLocation = false;

  @override
  void initState() {
    super.initState();
    //passwordController = context.read<LoginCubit>().passwordController;
    //setupPasswordControllerListener();
  }

  void setupPasswordControllerListener() {
    passwordController.addListener(() {
      setState(() {
        hasLowercase = AppRegex.hasLowerCase(passwordController.text);
        hasUppercase = AppRegex.hasUpperCase(passwordController.text);
        hasSpecialCharacters = AppRegex.hasSpecialCharacter(
          passwordController.text,
        );
        hasNumber = AppRegex.hasNumber(passwordController.text);
        hasMinLength = AppRegex.hasMinLength(passwordController.text);
      });
    });
  }

  void _updateUserNameFromNames(BuildContext context) {
    final cubit = RegisterSubsCubits.get(context);
    final firstName = cubit.firstNameController.text.trim();
    final lastName = cubit.lastNameController.text.trim();

    // Combine firstName and lastName in lowercase
    final userName = '$firstName.$lastName'.toLowerCase();

    // Remove any spaces and special characters, keep only alphanumeric and dots
    final cleanUserName = userName.replaceAll(RegExp(r'[^a-z0-9.]'), '');

    // Update userNameController
    cubit.userNameController.text = cleanUserName;

    // Also update email if userName is not empty
    if (cleanUserName.isNotEmpty) {
      cubit.emailController.text = '$cleanUserName@damarota.com';
    } else {
      cubit.emailController.text = '';
    }
  }

  bool isObScureText = true;

  MyLocationProvider myLocationProvider = MyLocationProvider();
  double? latitude = 0;
  double? longitude = 0;

  String displayText(String value) {
    if (value == 'Owner') return 'Owner (free)';
    return value;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RegisterSubsCubits, RegisterStates>(
      listener: (context, state) {},
      buildWhen: (previous, current) => previous != current,
      builder: (context, state) {
        // final cubit = RegisterSubsCubits.get(context);
        return Form(
          key: RegisterSubsCubits.get(context).formKey,
          child: Column(
            children: [
              ///Ar trade name
              Row(
                children: [
                  Expanded(
                    child: AppTextFormField(
                      isArabic: true,
                      controller: RegisterSubsCubits.get(
                        context,
                      ).firstNameArController,
                      hintText: widget.dealer!
                          ? S.of(context).registerArabicTradeName
                          : S.of(context).profileArabicFirstName,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return widget.dealer!
                              ? S.of(context).registerPleaseEnterValidTradeName
                              : S
                                    .of(context)
                                    .registerPleaseEnterValidArFirstName;
                        }
                      },
                      hintStyle: TextStyles.font12LightGrayRegular(context),
                    ),
                  ),
                  horizontalSpace(5),
                  Expanded(
                    child: AppTextFormField(
                      isArabic: false,
                      controller: RegisterSubsCubits.get(
                        context,
                      ).firstNameController,
                      hintText: widget.dealer!
                          ? S.of(context).registerEnTradeName
                          : S.of(context).profileEnFirstName,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return widget.dealer!
                              ? S.of(context).registerPleaseEnterValidTradeName
                              : S
                                    .of(context)
                                    .registerPleaseEnterValidEnFirstName;
                        }
                        return null;
                      },
                      hintStyle: TextStyles.font12LightGrayRegular(context),
                      onChange: (value) {
                        // ✅ جعل أول حرف Capital تلقائياً
                        final cubit = RegisterSubsCubits.get(context);
                        if (value.isNotEmpty) {
                          final capitalized =
                              value[0].toUpperCase() + value.substring(1);
                          if (capitalized != value) {
                            cubit.firstNameController.value = cubit
                                .firstNameController
                                .value
                                .copyWith(
                                  text: capitalized,
                                  selection: TextSelection.collapsed(
                                    offset: capitalized.length,
                                  ),
                                  composing: TextRange.empty,
                                );
                          }
                        }
                        _updateUserNameFromNames(context);
                      },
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
                      controller: RegisterSubsCubits.get(
                        context,
                      ).lastNameArController,
                      hintText: widget.dealer!
                          ? S.of(context).registerArabicLastTradeName
                          : S.of(context).profileArabicLastName,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return widget.dealer!
                              ? S.of(context).registerPleaseEnterValidTradeName
                              : S
                                    .of(context)
                                    .registerPleaseEnterValidArLastName;
                        }
                      },
                      hintStyle: TextStyles.font12LightGrayRegular(context),
                    ),
                  ),
                  horizontalSpace(5),
                  Expanded(
                    child: AppTextFormField(
                      isArabic: false,
                      controller: RegisterSubsCubits.get(
                        context,
                      ).lastNameController,
                      hintText: widget.dealer!
                          ? S.of(context).profileEnLastName
                          : S.of(context).profileEnLastName,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return widget.dealer!
                              ? S.of(context).registerPleaseEnterValidTradeName
                              : S
                                    .of(context)
                                    .registerPleaseEnterValidEnLastName;
                        }
                        return null;
                      },
                      hintStyle: TextStyles.font12LightGrayRegular(context),
                      onChange: (value) {
                        // ✅ جعل أول حرف Capital تلقائياً
                        final cubit = RegisterSubsCubits.get(context);
                        if (value.isNotEmpty) {
                          final capitalized =
                              value[0].toUpperCase() + value.substring(1);
                          if (capitalized != value) {
                            cubit.lastNameController.value = cubit
                                .lastNameController
                                .value
                                .copyWith(
                                  text: capitalized,
                                  selection: TextSelection.collapsed(
                                    offset: capitalized.length,
                                  ),
                                  composing: TextRange.empty,
                                );
                          }
                        }
                        _updateUserNameFromNames(context);
                      },
                    ),
                  ),
                ],
              ),
              verticalSpace(5),

              ///username
              if (false)
                AppTextFormField(
                  controller: RegisterSubsCubits.get(
                    context,
                  ).userNameController,
                  hintText: S.of(context).profileUserName,
                  suffixIcon: Padding(
                    padding: EdgeInsets.only(
                      top: 10.h,
                      right: 10.w,
                      left: 10.w,
                    ),
                    child: Text(
                      '@gmail.com',
                      style: TextStyles.font14DarkBlueMedium(
                        context,
                      ).copyWith(color: ColorsManager.deepGold(context)),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return S.of(context).profilePleaseEnterValidUsername;
                    }
                  },
                  onChange: (value) {
                    if (value.isNotEmpty) {
                      RegisterSubsCubits.get(context).emailController.text =
                          '$value@damarota.com';
                    } else {
                      RegisterSubsCubits.get(context).emailController.text = '';
                    }
                  },
                ),

              verticalSpace(5),
              AppTextFormField(
                isEnabled: false,
                controller: RegisterSubsCubits.get(context).emailController,
                hintText: S.of(context).profileUserNameAtDamarota,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return S.of(context).profilePleaseEnterValidEmail;
                  }
                },
              ),
              verticalSpace(5),
              AppTextFormField(
                controller: RegisterSubsCubits.get(context).passwordController,
                hintText: S.of(context).password,
                isObscureText: isObScureText,
                suffixIcon: GestureDetector(
                  onTap: () {
                    setState(() {
                      isObScureText = !isObScureText;
                    });
                  },
                  child: Icon(
                    isObScureText ? Icons.visibility_off : Icons.visibility,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return S.of(context).registerPleaseEnterValidPassword;
                  }
                  if (value.length < 8) {
                    return S.of(context).registerPasswordMinLength;
                  }
                },
              ),

              verticalSpace(5),

              ///phone
              IntlPhoneField(
                style: TextStyles.font13DarkBlueMedium(context),
                controller: RegisterSubsCubits.get(
                  context,
                ).whatsNumberController,
                inputFormatters: [
                  FilteringTextInputFormatter
                      .digitsOnly, // ✅ يمنع أي رموز أو أحرف
                ],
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
                  focusedBorder: outlineBorder(ColorsManager.deepGold(context)),
                  filled: true,
                  fillColor: ColorsManager.moreLightGray(context),
                  hintText: S.of(context).phoneAuthPhoneNumber,
                  border: outlineBorder(ColorsManager.deepGold(context)),
                ),
                initialCountryCode: 'AE',
                // Default to UAE
                countries: const [
                  Country(
                    name: "United Arab Emirates",
                    nameTranslations: {
                      "sk": "Spojené arabské emiráty",
                      "se": "Ovttastuvvan Arábaemiráhtat",
                      "pl": "Zjednoczone Emiraty Arabskie",
                      "no": "De forente arabiske emirater",
                      "ja": "アラブ首長国連邦",
                      "it": "Emirati Arabi Uniti",
                      "zh": "阿拉伯联合酋长国",
                      "nl": "Verenigde Arabische Emiraten",
                      "de": "Vereinigte Arabische Emirate",
                      "fr": "Émirats arabes unis",
                      "es": "Emiratos Árabes Unidos",
                      "en": "United Arab Emirates",
                      "pt_BR": "Emirados Árabes Unidos",
                      "sr-Cyrl": "Уједињени Арапски Емирати",
                      "sr-Latn": "Ujedinjeni Arapski Emirati",
                      "zh_TW": "阿拉伯聯合大公國",
                      "tr": "Birleşik Arap Emirlikleri",
                      "ro": "Emiratele Arabe Unite",
                      "ar": "الإمارات العربية المتحدة",
                    },
                    flag: "🇦🇪",
                    code: "AE",
                    dialCode: "971",
                    minLength: 9,
                    maxLength: 9,
                  ),
                ],
                // Only UAE is allowed
                validator: (value) {
                  if (value == null || value.number.isEmpty) {
                    return S
                        .of(context)
                        .registerPleaseEnterValidUaeWhatsAppNumber;
                  }
                  return null;
                },
                onChanged: (value) async {
                  String fullPhone = value.completeNumber;
                  log(
                    "Value changed in whatsApp Field: ${value.completeNumber}",
                  );
                  //  log("Current value of whatsAppNumberController: ${RegisterCubits.get(context).whatsNumberController.text}");
                  await GlobalCacheHelper.SaveData(
                    key: 'whatsApp',
                    value: fullPhone,
                  );
                  whatsApp = fullPhone;

                  //whatsApp = GlobalCacheHelper.getData('whatsApp');
                  log(
                    '.................whatsApp Number===> ${whatsApp.toString()}',
                  );
                },
              ),

              verticalSpace(5),
              // verticalSpace(5),

              // AppTextFormField(
              //   controller: cubit.aboutController,
              //   hintText: 'About',
              //   validator: (value) {
              //     if (value == null || value.isEmpty) {
              //       return 'Please enter a valid About';
              //     }
              //   },
              //   //controller: context.read<NewRegiserCubit>().userNameController,
              // ),
              verticalSpace(5),

              ///Shownumber
              widget.dealer!
                  ? AppTextFormField(
                      controller: RegisterSubsCubits.get(
                        context,
                      ).ShopOnController,
                      keyboardType: TextInputType.phone,
                      hintText: S.of(context).profileShopNumber,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return S
                              .of(context)
                              .profilePleaseEnterValidShopNumber;
                        }
                      },
                      //controller: context.read<NewRegiserCubit>().userNameController,
                    )
                  : Container(),

              verticalSpace(10),

              FloatingActionButton.extended(
                backgroundColor: ColorsManager.moreLightGray(context),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(7),
                  side: BorderSide(
                    color: ColorsManager.deepGold(context),
                    width: 0.7,
                  ),
                ),
                onPressed: isLoadingLocation
                    ? null // يعطل الزر أثناء تحميل الموقع
                    : () {
                        setState(() {
                          widget.dealer!
                              ? RegisterSubsCubits.get(context).type =
                                    'Freelancer'
                              : RegisterSubsCubits.get(context).type =
                                    'Personal';
                        });
                        log('field 0 ${RegisterSubsCubits.get(context).type}');
                        // ... باقي اللوجات
                        getUserLocation(context);
                      },
                icon: Icon(
                  Icons.location_on,
                  color: ColorsManager.deepGold(context),
                ),
                label: isLoadingLocation
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: ColorsManager.deepGold(context),
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        S.of(context).profileGetMyLocation,
                        style: TextStyles.font14BlackBold(context),
                      ),
              ),
              verticalSpace(10),
            ],
          ),
        );
      },
    );
  }

  void getUserLocation(context) async {
    setState(() {
      isLoadingLocation = true; // بدأ التحميل، يعطل الأزرار
    });

    try {
      var locationData = await myLocationProvider.getLocation();
      RegisterSubsCubits.get(context).latitude = locationData!.latitude;
      RegisterSubsCubits.get(context).longitude = locationData.longitude;
      setState(() {
        latitude = RegisterSubsCubits.get(context).latitude;
        longitude = RegisterSubsCubits.get(context).longitude;
        isLoadingLocation = false; // انتهى التحميل، يفعل الأزرار
      });
      Constants.showToast(msg: S.of(context).registerLocationAcquiredSuccess);
    } catch (e) {
      setState(() {
        isLoadingLocation = false; // في حال الخطأ أيضاً، يفعل الأزرار
      });
      Constants.showToast(msg: S.of(context).registerFailedToAcquireLocation);
    }
  }

  // void getUserLocation(context) async {
  //
  //   var locationData = await myLocationProvider.getLocation();
  //   RegisterSubsCubits.get(context).latitude = locationData!.latitude;
  //   RegisterSubsCubits.get(context).longitude = locationData.longitude;
  //   setState(() {
  //     latitude = RegisterSubsCubits.get(context).latitude;
  //     longitude = RegisterSubsCubits.get(context).longitude;
  //   });
  //   Constants.showToast(msg: "تم أخذ الموقع بنجاح");
  // }

  @override
  void dispose() {
    //passwordController.dispose();
    super.dispose();
  }
}
