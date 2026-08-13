import 'dart:developer';
import 'package:damarota_new/core/helpers/app_regs.dart';
import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/core/widgets/drop_down_button_list.dart';
import 'package:damarota_new/features/auth/cubit/register_cubit.dart';
import 'package:damarota_new/features/auth/register/cubit/register_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
//import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/cache_helper.dart';
import '../../../../core/shared_constants.dart';
import '../../../../core/widgets/mulituple_drob_down.dart';
import '../../../../generated/l10n.dart';
import '../../../../core/theming/colors.dart';
import '../../../../core/widgets/CustomSearchableDropdown.dart';
import '../../../../core/widgets/app_text_form_field.dart';
import '../../../post_plate_jobs_form/data/post_form_constants.dart';

class FollowerRegisterFormFields extends StatefulWidget {
  const FollowerRegisterFormFields({super.key});

  @override
  State<FollowerRegisterFormFields> createState() =>
      _FollowerRegisterFormFieldsState();
}

class _FollowerRegisterFormFieldsState
    extends State<FollowerRegisterFormFields> {
  bool isObscureText = true;
  bool hasLowercase = false;
  bool hasUppercase = false;
  bool hasSpecialCharacters = false;
  bool hasNumber = false;
  bool hasMinLength = false;
  late TextEditingController passwordController;

  double _maxBudget = 500000;
  static const double _aedToUsd = 1 / 3.67;
  String _budgetCurrency = 'AED';

  // String _formatBudget(double value) {
  //   final v = _budgetCurrency == 'USD' ? value * _aedToUsd : value;
  //   return v.round().toString().replaceAllMapped(
  //     RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
  //     (m) => '${m[1]},',
  //   );
  // }

  String _formatBudget(double value) {
    final v = _budgetCurrency == 'USD' ? value * _aedToUsd : value;
    final formatted = v.round().toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    final isAtMax = value >= _maxBudget;
    return isAtMax ? '+$formatted' : formatted; // + فقط في العرض
  }

  Widget _buildBudgetSection(RegisterCubits cubit) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: ColorsManager.lighterGray(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Budget', style: TextStyles.font14BlackBold(context)),
          verticalSpace(6),
          Row(
            children: [
              Radio<String>(
                value: 'AED',
                groupValue: _budgetCurrency,
                activeColor: ColorsManager.deepGold(context),
                onChanged: (v) => setState(() => _budgetCurrency = v!),
              ),
              const Text('AED'),
              horizontalSpace(12),
              Radio<String>(
                value: 'USD',
                groupValue: _budgetCurrency,
                activeColor: ColorsManager.deepGold(context),
                onChanged: (v) => setState(() => _budgetCurrency = v!),
              ),
              const Text('USD'),
            ],
          ),
          Text(
            '${_formatBudget(cubit.budgetValue)} $_budgetCurrency',
            style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
          ),
          verticalSpace(4),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: ColorsManager.deepGold(context),
              thumbColor: ColorsManager.deepGold(context),
              inactiveTrackColor: Colors.grey[300],
            ),
            child:
                //  Slider(
                //   min: 0,
                //   max: _maxBudget,
                //   divisions: 100,
                //   value: cubit.budgetValue.clamp(0, _maxBudget),
                //   onChanged: (v) => setState(() => cubit.budgetValue = v),
                // ),
                Slider(
                  min: 0,
                  max: _maxBudget, // 500000
                  divisions: (_maxBudget / 1000).round(), // كانت 100 → بقت 500
                  value: cubit.budgetValue.clamp(0, _maxBudget),
                  onChanged: (v) => setState(() => cubit.budgetValue = v),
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
                '${_formatBudget(_maxBudget)} $_budgetCurrency',
                style: TextStyle(fontSize: 11.sp, color: Colors.grey[500]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMotorWorldSection(RegisterCubits cubit) {
    return MultipleDrobDown(
      selectedValues: cubit.motorWorldValue1,
      label: 'Motor World',
      options: PostFormConstants.motorWorldList,
      showSelectAll: true,
      placeholder: 'Select Options',
      onChanged: (values) {
        cubit.motorWorldValue1 = values;
        if (mounted) setState(() {});
      },
    );
  }

  @override
  void initState() {
    super.initState();
    passwordController = context.read<RegisterCubit>().passwordController;
    setupPasswordControllerListener();
    final cubit = RegisterCubits.get(context);
    cubit.loadCountries().then((_) {
      // 2. اقرأ الكاش بعد التحميل
      final savedCountry = GlobalCacheHelper.getData(
        'country',
      )?.toString().trim();
      if (savedCountry != null && cubit.countryList.contains(savedCountry)) {
        cubit.cityValue = savedCountry;
        cubit.updateStatesForCountry(savedCountry); // هذا سيُحدث cityList
        // 3. اقرأ المدينة بعد تحديث cityList
        final savedCity = GlobalCacheHelper.getData('city')?.toString().trim();
        if (savedCity != null && cubit.cityList.contains(savedCity)) {
          cubit.city2Value = savedCity;
        }
      }
      // 4. أعد بناء الواجهة
      if (mounted) setState(() {});
    });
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
    final cubit = RegisterCubits.get(context);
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

  List<Country> _getFilteredCountries() {
    return countries
        .where((country) => country.code != 'SY' && country.code != 'IL')
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RegisterCubits, RegisterStates>(
      listener: (context, state) {},
      buildWhen: (previous, current) => previous != current,
      builder: (context, state) {
        final cubit = RegisterCubits.get(context);
        return SizedBox(
          child: Column(
            children: [
              ///first name -last name
              Row(
                children: [
                  Expanded(
                    child: AppTextFormField(
                      isArabic: true,
                      hintText: S.of(context).profileArabicFirstName,
                      validator: (value) {
                        return null;
                      },
                      hintStyle: TextStyles.font12LightGrayRegular(context),
                      controller: cubit.firstNameArController,
                    ),
                  ),
                  Expanded(
                    child: AppTextFormField(
                      isArabic: false,
                      hintText: S.of(context).profileEnFirstName,
                      validator: (value) {
                        // ✅ فقط التحقق أن الحقل غير فارغ بدون شرط الكابتل
                        if (value == null || value.isEmpty) {
                          return S.of(context).registerPleaseEnterEnFirstName;
                        }
                        return null;
                      },
                      controller: RegisterCubits.get(
                        context,
                      ).firstNameController,
                      hintStyle: TextStyles.font12LightGrayRegular(context),
                      onChange: (value) {
                        // ✅ جعل أول حرف Capital تلقائياً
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
                  verticalSpace(5),

                  ///last Name
                ],
              ),
              verticalSpace(5),

              ///Full Name
              Row(
                children: [
                  Expanded(
                    child: AppTextFormField(
                      isArabic: true,
                      hintText: S.of(context).profileArabicLastName,
                      validator: (value) {
                        return null;
                      },
                      controller: RegisterCubits.get(
                        context,
                      ).lastNameArController,
                      hintStyle: TextStyles.font12LightGrayRegular(context),
                    ),
                  ),
                  Expanded(
                    child: AppTextFormField(
                      isArabic: false,
                      hintText: S.of(context).profileEnLastName,
                      validator: (value) {
                        // ✅ فقط التحقق أن الحقل غير فارغ بدون شرط الكابتل
                        if (value == null || value.isEmpty) {
                          return S.of(context).registerPleaseEnterEnLastName;
                        }
                        return null;
                      },
                      controller: RegisterCubits.get(
                        context,
                      ).lastNameController,
                      hintStyle: TextStyles.font12LightGrayRegular(context),
                      onChange: (value) {
                        // ✅ جعل أول حرف Capital تلقائياً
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
              AppTextFormField(
                isEnabled: false,
                controller: cubit.emailController,
                hintText: S.of(context).profileUserNameAtDamarota,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return S.of(context).profilePleaseEnterValidEmail;
                  }
                  if (!AppRegex.isEmailValid(value)) {
                    return S.of(context).profilePleaseEnterValidEmail;
                  }
                  return null;
                },
              ),
              verticalSpace(5),

              ///password
              AppTextFormField(
                controller: cubit.passwordController,
                hintText: S.of(context).password,
                isObscureText: isObscureText,
                suffixIcon: GestureDetector(
                  onTap: () {
                    setState(() {
                      isObscureText = !isObscureText;
                    });
                  },
                  child: Icon(
                    isObscureText ? Icons.visibility_off : Icons.visibility,
                    // ✅ FIX: Theme-aware icon color
                    color:
                        Theme.of(context).textTheme.bodyLarge?.color ??
                        Colors.grey,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return S.of(context).registerPleaseEnterValidPassword;
                  }
                  // else if(!AppRegex.isPasswordValid(value)){
                  //   return 'must have num character upper & lower case';
                  // }
                },
              ),
              verticalSpace(5),
              // AppTextFormField(
              //     controller: cubit.phoneNumberController,
              //     hintText: 'Phone number',
              //     keyboardType: TextInputType.phone,
              //     validator: (value) {
              //       if (value == null || value.isEmpty) {
              //         return 'Please enter a valid  Phone Number';
              //       }
              //     }),
              IntlPhoneField(
                style: TextStyles.font13DarkBlueMedium(context),
                controller: cubit.whatsNumberController,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 12.h,
                  ),
                  // ✅ FIX: Theme-aware error border
                  errorBorder: outlineBorder(
                    Theme.of(context).colorScheme.error,
                  ),
                  focusedErrorBorder: outlineBorder(
                    Theme.of(context).colorScheme.error,
                  ),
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
                  border: outlineBorder(ColorsManager.mainBlue(context)),
                ),
                initialCountryCode: 'AE', // Default to UAE
                countries: _getFilteredCountries(), // Excluding SY & IL
                onChanged: (value) async {
                  String fullPhone = value.completeNumber;
                  log(
                    "Value changed in whatsApp Field: ${value.completeNumber}",
                  );
                  //   log("Current value of whatsAppNumberController: ${cubit.whatsNumberController.text}");
                  await GlobalCacheHelper.SaveData(
                    key: 'whatsApp',
                    value: fullPhone,
                  );
                  whatsApp = fullPhone;
                  log('........whatsApp Number===> ${whatsApp.toString()}');
                },
              ),
              verticalSpace(5),
              _buildBudgetSection(cubit),
              verticalSpace(8),
              _buildMotorWorldSection(cubit),
              verticalSpace(8),

              // verticalSpace(5),
              ///age-sex-nationality
              Row(
                children: [
                  Flexible(
                    flex: 1,
                    child: CustomDropdown(
                      label: S.of(context).profileAge,
                      options: cubit.ageList,
                      selectedValue: cubit.ageValue,
                      onChanged: (value) {
                        cubit.ageValue = value!;
                      },
                    ),
                  ),
                  Flexible(
                    flex: 1,
                    child: CustomDropdown(
                      label: S.of(context).profileGender,
                      options: cubit.genderList,
                      selectedValue: cubit.genderValue,
                      onChanged: (value) {
                        cubit.genderValue = value!;
                      },
                    ),
                  ),
                ],
              ),
              verticalSpace(5),
              CustomSearchableDropdown(
                label: S.of(context).profileNationality,
                isExpanded: true,
                options: cubit.nationalities,
                selectedValue: cubit.selectedNationality,
                onChanged: (value) {
                  if (value == null) return;
                  cubit.selectedNationality = value;
                  if (mounted) setState(() {});
                },
              ),
              // Row(
              //   children: [
              //     Expanded(
              //       child: AppTextFormField(
              //         keyboardType: TextInputType.number,
              //         hintText: 'Age',
              //         validator: (value) {
              //           if (value == null || value.isEmpty) {
              //             return 'Please enter your age';
              //           }
              //         },
              //         controller: RegisterCubits.get(context)!.ageController,
              //       ),
              //     ),
              //     Expanded(
              //       child: AppTextFormField(
              //         hintText: 'Gender',
              //         validator: (value) {
              //           if (value == null || value.isEmpty) {
              //             return 'Please enter your gender';
              //           }
              //         },
              //         controller: RegisterCubits.get(context)!.genderController,
              //       ),
              //     ),
              //     Expanded(
              //       child: AppTextFormField(
              //         hintText: 'Nationality',
              //         validator: (value) {
              //           if (value == null || value.isEmpty) {
              //             return 'Please enter your nationality';
              //           }
              //         },
              //         controller:
              //             RegisterCubits.get(context)!.nationalityController,
              //       ),
              //     ),
              //   ],
              // ),
              verticalSpace(5),

              ///Whatsapp
              /*
              verticalSpace(5),
              DropDownButtonList(
                list: countryList,
                listValue: countryValue,
                lableText: 'Country',
                lableStyle: TextStyles.font14DarkBlueMedium,
              ),
              */
              ///city
              CustomSearchableDropdown(
                label: S.of(context).profileCountryLife,
                isExpanded: true,
                options: cubit.countryList,
                selectedValue: cubit.cityValue,
                onChanged: (value) {
                  if (value == null) return;
                  print('Selected Country: $value');
                  cubit.cityValue = value;
                  cubit.city2Value = null; // ✅ امسح المدينة
                  cubit.updateStatesForCountry(value); // ✅ حدّث المدن
                  GlobalCacheHelper.SaveData(key: 'country', value: value);
                  if (mounted)
                    setState(() {}); // إعادة بناء لعرض المدينة الجديدة
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return S.of(context).profilePleaseSelectCountry;
                  }
                  return null;
                },
                isEnabled: true,
                fillBackground: true,
              ),
              verticalSpace(5),
              CustomSearchableDropdown(
                label: S.of(context).profileCityLife,
                isExpanded: true,
                options: cubit.cityList,
                selectedValue: cubit.city2Value,
                onChanged: (value) {
                  if (value == null) return;
                  cubit.city2Value = value;
                  GlobalCacheHelper.SaveData(key: 'city', value: value);
                  if (mounted) setState(() {});
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return S.of(context).profilePleaseSelectCity;
                  }
                  return null;
                },
                isEnabled: cubit
                    .cityList
                    .isNotEmpty, // ❗ لا يمكن الاختيار إن لم تُحدد دولة
                fillBackground: true,
              ),

              ///email
              /*
              PasswordValidations(
                hasLowerCase: hasLowercase,
                hasUpperCase: hasUppercase,
                hasSpecialCharacters: hasSpecialCharacters,
                hasNumber: hasNumber,
                hasMinLength: hasMinLength,
              ),
              */
            ],
          ),
        );
      },
    );
  }

  OutlineInputBorder outlineBorder(Color color) {
    return OutlineInputBorder(
      borderSide: BorderSide(color: color),
      borderRadius: BorderRadius.circular(8.r),
    );
  }

  // @override
  // void dispose() {
  //   passwordController.dispose();
  //   super.dispose();
  // }
}
