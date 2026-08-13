import 'dart:developer';

import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_follower_screen/profile_basics_images.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_follower_screen/update_profile_cubit/update_profile_cubit.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_state.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/model/profile_model.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:flutter/services.dart';

import '../../../../../core/cache_helper.dart';
import '../../../../../core/helpers/app_regs.dart';
import '../../../../../core/helpers/spacing.dart';
import '../../../../../core/shared_constants.dart';
import '../../../../../core/theming/colors.dart';
import '../../../../../core/theming/gradientscolor.dart';
import '../../../../../core/theming/styles.dart';
import '../../../../../core/widgets/CustomSearchableDropdown.dart';
import '../../../../../core/widgets/app_text_form_field.dart';
import '../../../../../core/widgets/damarota_logo.dart';
import '../../../../../core/widgets/drop_down_button_list.dart';
import '../../../../../core/widgets/mulituple_drob_down.dart';
import '../../../../../generated/l10n.dart';
import '../../../../post_plate_jobs_form/data/post_form_constants.dart';

class UpdateProfileScreen extends StatefulWidget {
  final String? initialPhone;
  final String? initialGmail;

  const UpdateProfileScreen({super.key, this.initialPhone, this.initialGmail});

  @override
  State<UpdateProfileScreen> createState() => _UpdateProfileScreenState();
}

class _UpdateProfileScreenState extends State<UpdateProfileScreen> {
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
                S.of(context).followerProfile,
                style: TextStyles.font13BlackBold(context),
              ),
            ),
          ),
        ],
      ),
      body: MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => GetProfileCubit()),
          BlocProvider(create: (context) => ProfileCubit()),
        ],
        child: ProfileView(
          initialPhone: widget.initialPhone,
          initialGmail: widget.initialGmail,
        ),
      ),
    );
  }
}

class ProfileView extends StatefulWidget {
  final String? initialPhone;
  final String? initialGmail;

  const ProfileView({super.key, this.initialPhone, this.initialGmail});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

bool isObscureText = false;

class _ProfileViewState extends State<ProfileView> {
  bool _isInitialized = false;
  bool _isInitializing = false;

  bool _isFormValid(ProfileCubit cubit) {
    return cubit.firstNameController.text.trim().isNotEmpty &&
        cubit.lastNameController.text.trim().isNotEmpty;
  }

  @override
  void initState() {
    super.initState();
    // Fetch profile data when widget initializes
    if (uId != null) {
      context.read<GetProfileCubit>().getProfile(uId!);
      // final cubit = ProfileCubit.get(context);
      // cubit?.loadCountries();
    }
  }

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

  Widget _buildBudgetSection(ProfileCubit cubit) {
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
          Text(
            S.of(context).budgetLabel,
            style: TextStyles.font14BlackBold(context),
          ),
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
                // Slider(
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

  Widget _buildMotorWorldSection(ProfileCubit cubit) {
    return MultipleDrobDown(
      selectedValues: cubit.motorWorldValue,
      label: S.of(context).profileMotorWorld,
      options: PostFormConstants.motorWorldList,
      showSelectAll: true,
      placeholder: S.of(context).selectOptions,
      onChanged: (values) {
        cubit.motorWorldValue = values;
        if (mounted) setState(() {});
      },
    );
  }

  // void _initializeFormWithUserData(
  //   UserProfile userProfile,
  //   ProfileCubit profileCubit,
  // ) async {
  //   if (_isInitialized) return;

  //   // Wait for countries to load
  //   await profileCubit.loadCountries();

  //   // 1. Fill text controllers
  //   // Capitalize first letter of English names
  //   final firstName = userProfile.firstName ?? "";
  //   profileCubit.firstNameController.text = firstName.isNotEmpty
  //       ? firstName[0].toUpperCase() +
  //             (firstName.length > 1 ? firstName.substring(1) : '')
  //       : "";

  //   final lastName = userProfile.lastName ?? "";
  //   profileCubit.lastNameController.text = lastName.isNotEmpty
  //       ? lastName[0].toUpperCase() +
  //             (lastName.length > 1 ? lastName.substring(1) : '')
  //       : "";
  //   profileCubit.firstNameArController.text = userProfile.firstNameArabic ?? "";
  //   profileCubit.lastNameArController.text = userProfile.lastNameArabic ?? "";
  //   profileCubit.userNameController.text = userProfile.userName ?? "";
  //   profileCubit.emailController.text = userProfile.email ?? "";
  //   profileCubit.gmailAccountController.text = userProfile.gmailAccount ?? "";

  //   // Extract local phone numbers (remove country code if present)
  //   String? phoneNumber = userProfile.phoneNumber ?? "";
  //   if (phoneNumber.isNotEmpty && phoneNumber.startsWith('+')) {
  //     final match = RegExp(r'^\+\d{1,3}(\d+)').firstMatch(phoneNumber);
  //     profileCubit.phoneNumberController.text = match?.group(1) ?? phoneNumber;
  //   } else {
  //     profileCubit.phoneNumberController.text = phoneNumber;
  //   }

  //   String? whatsAppNumber = userProfile.whatsAppNumber ?? "";
  //   if (whatsAppNumber.isNotEmpty && whatsAppNumber.startsWith('+')) {
  //     final match = RegExp(r'^\+\d{1,3}(\d+)').firstMatch(whatsAppNumber);
  //     profileCubit.whatsNumberController.text =
  //         match?.group(1) ?? whatsAppNumber;
  //   } else {
  //     profileCubit.whatsNumberController.text = whatsAppNumber;
  //   }

  //   // 2. Set dropdown values
  //   bool needsStateUpdate = false;

  //   if (userProfile.age != null &&
  //       profileCubit.ageList.contains(userProfile.age)) {
  //     profileCubit.ageValue = userProfile.age!;
  //     needsStateUpdate = true;
  //   }

  //   if (userProfile.gender != null &&
  //       profileCubit.genderList.contains(userProfile.gender)) {
  //     profileCubit.genderValue = userProfile.gender!;
  //     needsStateUpdate = true;
  //   }

  //   if (userProfile.nationality != null &&
  //       profileCubit.nationalities.contains(userProfile.nationality)) {
  //     profileCubit.selectedNationality = userProfile.nationality!;
  //     needsStateUpdate = true;
  //   }

  //   // 3. Set country and city
  //   if (userProfile.city != null &&
  //       profileCubit.countryList.contains(userProfile.city)) {
  //     profileCubit.cityValue = userProfile.city;
  //     profileCubit.updateStatesForCountry(userProfile.city!);
  //     needsStateUpdate = true;

  //     // Save country to cache
  //     GlobalCacheHelper.SaveData(key: 'country', value: userProfile.city!);

  //     // Set city after updating states
  //     if (userProfile.countryLife != null &&
  //         profileCubit.cityList.contains(userProfile.countryLife)) {
  //       profileCubit.city2Value = userProfile.countryLife;
  //       // Save city to cache
  //       GlobalCacheHelper.SaveData(
  //         key: 'city',
  //         value: userProfile.countryLife!,
  //       );
  //       needsStateUpdate = true;
  //     }
  //   }

  //   // Update UI after setting all dropdown values (gender, nationality, countryLife)
  //   // Use addPostFrameCallback to ensure setState is called after current build cycle
  //   if (needsStateUpdate && mounted) {
  //     WidgetsBinding.instance.addPostFrameCallback((_) {
  //       if (mounted) {
  //         setState(() {});
  //       }
  //     });
  //   }

  //   // 4. Set location
  //   profileCubit.latitude = double.tryParse(userProfile.latitude ?? '') ?? 0;
  //   profileCubit.longitude = double.tryParse(userProfile.longitude ?? '') ?? 0;

  //   // 5. Set image references
  //   profileCubit.originalImageLogo = userProfile.imageLogo;
  //   print('originalImageLogo${profileCubit.originalImageLogo}');
  //   profileCubit.originalImageCover = userProfile.imageCover;
  //   print('originalImageCover${profileCubit.originalImageCover}');
  //   profileCubit.originalImageID = userProfile.imageID;
  //   print('originalImageID${profileCubit.originalImageID}');

  //   // 5b. Budget & Motor World (follower-only fields)
  //   profileCubit.budgetValue = userProfile.budget ?? 0;
  //   if (userProfile.motorWorld != null && userProfile.motorWorld!.isNotEmpty) {
  //     profileCubit.motorWorldValue = List<String>.from(userProfile.motorWorld!);
  //   }

  //   _isInitialized = true;
  // }

  void _initializeFormWithUserData(
    UserProfile userProfile,
    ProfileCubit profileCubit,
  ) async {
    if (_isInitialized || _isInitializing) return;
    _isInitializing = true;

    log(
      '🔵 START init — age=${userProfile.age}, gender=${userProfile.gender}, nat=${userProfile.nationality}',
    );

    // Wait for countries to load
    await profileCubit.loadCountries();

    // 1. Fill text controllers
    final firstName = userProfile.firstName ?? "";
    profileCubit.firstNameController.text = firstName.isNotEmpty
        ? firstName[0].toUpperCase() +
              (firstName.length > 1 ? firstName.substring(1) : '')
        : "";

    final lastName = userProfile.lastName ?? "";
    profileCubit.lastNameController.text = lastName.isNotEmpty
        ? lastName[0].toUpperCase() +
              (lastName.length > 1 ? lastName.substring(1) : '')
        : "";
    profileCubit.firstNameArController.text = userProfile.firstNameArabic ?? "";
    profileCubit.lastNameArController.text = userProfile.lastNameArabic ?? "";
    profileCubit.userNameController.text = userProfile.userName ?? "";
    profileCubit.emailController.text = userProfile.email ?? "";
    profileCubit.gmailAccountController.text = userProfile.gmailAccount ?? "";

    String? phoneNumber = userProfile.phoneNumber ?? "";
    if (phoneNumber.isNotEmpty && phoneNumber.startsWith('+')) {
      final match = RegExp(r'^\+\d{1,3}(\d+)').firstMatch(phoneNumber);
      profileCubit.phoneNumberController.text = match?.group(1) ?? phoneNumber;
    } else {
      profileCubit.phoneNumberController.text = phoneNumber;
    }

    String? whatsAppNumber = userProfile.whatsAppNumber ?? "";
    if (whatsAppNumber.isNotEmpty && whatsAppNumber.startsWith('+')) {
      final match = RegExp(r'^\+\d{1,3}(\d+)').firstMatch(whatsAppNumber);
      profileCubit.whatsNumberController.text =
          match?.group(1) ?? whatsAppNumber;
    } else {
      profileCubit.whatsNumberController.text = whatsAppNumber;
    }

    // 2. Set dropdown values
    bool needsStateUpdate = false;

    if (userProfile.age != null &&
        profileCubit.ageList.contains(userProfile.age)) {
      profileCubit.ageValue = userProfile.age!;
      needsStateUpdate = true;
    }

    if (userProfile.gender != null &&
        profileCubit.genderList.contains(userProfile.gender)) {
      profileCubit.genderValue = userProfile.gender!;
      needsStateUpdate = true;
    }

    if (userProfile.nationality != null &&
        profileCubit.nationalities.contains(userProfile.nationality)) {
      profileCubit.selectedNationality = userProfile.nationality!;
      needsStateUpdate = true;
    }

    // Helper: find the option list's own casing/spacing for a saved value,
    // matched case-insensitively and trimmed, instead of requiring an exact
    // string match.
    String? _findMatch(String? savedValue, List<String> options) {
      if (savedValue == null || savedValue.trim().isEmpty) return null;
      final target = savedValue.trim().toLowerCase();
      for (final option in options) {
        if (option.trim().toLowerCase() == target) return option;
      }
      return null;
    }

    // 3. Set country and city (FIXED matching below)
    final matchedCountry = _findMatch(
      userProfile.city,
      profileCubit.countryList,
    );
    if (matchedCountry != null) {
      profileCubit.cityValue = matchedCountry;
      profileCubit.updateStatesForCountry(matchedCountry);
      needsStateUpdate = true;

      // Save country to cache
      GlobalCacheHelper.SaveData(key: 'country', value: matchedCountry);

      // Set city after updating states — only now do we have a populated
      // cityList to match against.
      final matchedCity = _findMatch(
        userProfile.countryLife,
        profileCubit.cityList,
      );
      if (matchedCity != null) {
        profileCubit.city2Value = matchedCity;
        GlobalCacheHelper.SaveData(key: 'city', value: matchedCity);
        needsStateUpdate = true;
      }
    }

    // Update UI after setting all dropdown values (gender, nationality, countryLife)
    if (needsStateUpdate && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {});
        }
      });
    }

    // 4. Set location
    profileCubit.latitude = double.tryParse(userProfile.latitude ?? '') ?? 0;
    profileCubit.longitude = double.tryParse(userProfile.longitude ?? '') ?? 0;

    // 5. Set image references
    profileCubit.originalImageLogo = userProfile.imageLogo;
    profileCubit.originalImageCover = userProfile.imageCover;
    profileCubit.originalImageID = userProfile.imageID;

    // 5b. Budget & Motor World (follower-only fields)
    profileCubit.budgetValue = userProfile.budget ?? 0;
    if (userProfile.motorWorld != null && userProfile.motorWorld!.isNotEmpty) {
      profileCubit.motorWorldValue = List<String>.from(userProfile.motorWorld!);
    }
    log('🔵 END init reached successfully');
    _isInitialized = true;
    _isInitializing = false;
    if (mounted) {
      setState(() {});
    }
  }

  bool _validateForm(ProfileCubit cubit) {
    // Validate Ar First Name
    if (cubit.firstNameArController.text.trim().isEmpty) {
      Constants.showErrorDialog(
        context: context,
        msg: S.of(context).profilePleaseEnterArabicFirstName,
      );
      return false;
    }

    // ✅ Validate Ar Last Name (required)
    if (cubit.lastNameArController.text.trim().isEmpty) {
      Constants.showErrorDialog(
        context: context,
        msg: S.of(context).profilePleaseEnterLastNameArabic,
      );
      return false;
    }

    // Validate En First Name
    final firstName = cubit.firstNameController.text.trim();
    if (firstName.isEmpty) {
      Constants.showErrorDialog(
        context: context,
        msg: S.of(context).profilePleaseEnterEnglishFirstName,
      );
      return false;
    }
    // Check if first name starts with capital letter
    if (firstName.isNotEmpty && !RegExp(r'^[A-Z]').hasMatch(firstName)) {
      Constants.showErrorDialog(
        context: context,
        msg: S.of(context).profileEnglishFirstNameCapital,
      );
      return false;
    }

    // Ar Last Name is optional - skip validation

    // Validate En Last Name
    final lastName = cubit.lastNameController.text.trim();
    if (lastName.isEmpty) {
      Constants.showErrorDialog(
        context: context,
        msg: S.of(context).profilePleaseEnterEnglishLastName,
      );
      return false;
    }
    // Check if last name starts with capital letter
    if (lastName.isNotEmpty && !RegExp(r'^[A-Z]').hasMatch(lastName)) {
      Constants.showErrorDialog(
        context: context,
        msg: S.of(context).profileEnglishLastNameCapital,
      );
      return false;
    }

    // Validate Username
    if (cubit.userNameController.text.trim().isEmpty) {
      Constants.showErrorDialog(
        context: context,
        msg: S.of(context).profilePleaseEnterUsername,
      );
      return false;
    }

    if (cubit.gmailAccountController.text.trim().isEmpty) {
      Constants.showErrorDialog(
        context: context,
        msg: S.of(context).profilePleaseEnterValidGmailAccount,
      );
      return false;
    }

    if (!AppRegex.isEmailValid(cubit.gmailAccountController.text.trim())) {
      Constants.showErrorDialog(
        context: context,
        msg: S.of(context).profilePleaseEnterValidGmailAccount,
      );
      return false;
    }

    // Validate Email
    if (cubit.emailController.text.trim().isEmpty) {
      Constants.showErrorDialog(
        context: context,
        msg: S.of(context).profilePleaseEnterEmail,
      );
      return false;
    }
    if (!AppRegex.isEmailValid(cubit.emailController.text.trim())) {
      Constants.showErrorDialog(
        context: context,
        msg: S.of(context).profilePleaseEnterValidEmail,
      );
      return false;
    }

    // Validate Phone Number
    print('phone${phone}');
    print('whatsApp${whatsApp}');
    if (phone == null || phone.toString().trim().isEmpty) {
      Constants.showErrorDialog(
        context: context,
        msg: S.of(context).profilePleaseEnterPhoneNumber,
      );
      return false;
    }

    // Validate WhatsApp Number
    if (whatsApp == null || whatsApp.toString().trim().isEmpty) {
      Constants.showErrorDialog(
        context: context,
        msg: S.of(context).profilePleaseEnterWhatsAppNumber,
      );
      return false;
    }

    // Validate Age
    if (cubit.ageValue.isEmpty) {
      Constants.showErrorDialog(
        context: context,
        msg: S.of(context).profilePleaseSelectAge,
      );
      return false;
    }

    // Validate Gender
    if (cubit.genderValue.isEmpty) {
      Constants.showErrorDialog(
        context: context,
        msg: S.of(context).profilePleaseSelectGender,
      );
      return false;
    }

    // Validate Nationality
    if (cubit.selectedNationality.isEmpty) {
      Constants.showErrorDialog(
        context: context,
        msg: S.of(context).profilePleaseSelectNationality,
      );
      return false;
    }

    // Validate Country Life
    if (cubit.cityValue == null || cubit.cityValue!.isEmpty) {
      Constants.showErrorDialog(
        context: context,
        msg: S.of(context).profilePleaseSelectCountry,
      );
      return false;
    }

    // Validate City Life
    if (cubit.city2Value == null || cubit.city2Value!.isEmpty) {
      Constants.showErrorDialog(
        context: context,
        msg: S.of(context).profilePleaseSelectCity,
      );
      return false;
    }

    // Images are optional - skip validation

    return true;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileCubit, ProfileState>(
      listener: (context, state) {
        if (state is ProfileUpdated) {
          Navigator.pop(context);
        }
      },
      child: BlocConsumer<GetProfileCubit, GetProfileState>(
        listener: (context, state) {
          if (state is GetProfileError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.error), backgroundColor: Colors.red),
            );
          }
        },
        builder: (context, state) {
          // Extract the profile when available
          UserProfile? userProfile;
          if (state is GetProfileLoaded) {
            userProfile = state.profile;
          }

          final profileCubit = ProfileCubit.get(context);
          if (userProfile != null && profileCubit != null) {
            _initializeFormWithUserData(userProfile, profileCubit);
          }

          if (!_isInitialized || state is GetProfileLoading) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: CupertinoActivityIndicator(),
              ),
            );
          }

          return Padding(
            padding: EdgeInsets.symmetric(vertical: 8.0.h, horizontal: 15.0.w),
            child: Form(
              key: context.read<ProfileCubit>().formKey,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    ProfileBasicsImages(userProfile: userProfile),
                    verticalSpace(15),

                    ///first name -last name
                    Row(
                      children: [
                        Expanded(
                          child: AppTextFormField(
                            isArabic: true,
                            hintText: S.of(context).profileArabicFirstName,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return S
                                    .of(context)
                                    .profilePleaseEnterFirstNameArabic;
                              }
                            },
                            controller: context
                                .read<ProfileCubit>()
                                .firstNameArController,
                            hintStyle: TextStyles.font12LightGrayRegular(
                              context,
                            ),
                          ),
                        ),
                        Expanded(
                          child: AppTextFormField(
                            isArabic: false,
                            hintText: S.of(context).profileEnFirstName,
                            onChange: (value) {
                              setState(() {});
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return S
                                    .of(context)
                                    .profilePleaseEnterValidFirstName;
                              }
                              if (value.isNotEmpty &&
                                  !RegExp(r'^[A-Z]').hasMatch(value)) {
                                return S.of(context).profileFirstNameCapital;
                              }
                            },
                            controller: context
                                .read<ProfileCubit>()
                                .firstNameController,
                            hintStyle: TextStyles.font12LightGrayRegular(
                              context,
                            ),
                            inputFormatters: [
                              TextInputFormatter.withFunction((
                                oldValue,
                                newValue,
                              ) {
                                if (newValue.text.isNotEmpty) {
                                  final firstChar = newValue.text[0]
                                      .toUpperCase();
                                  final rest = newValue.text.length > 1
                                      ? newValue.text.substring(1)
                                      : '';
                                  return TextEditingValue(
                                    text: firstChar + rest,
                                    selection: newValue.selection,
                                  );
                                }
                                return newValue;
                              }),
                            ],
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
                              if (value == null || value.isEmpty) {
                                return S
                                    .of(context)
                                    .profilePleaseEnterLastNameArabic;
                              }
                            },
                            controller: context
                                .read<ProfileCubit>()
                                .lastNameArController,
                          ),
                        ),
                        Expanded(
                          child: AppTextFormField(
                            isArabic: false,
                            hintText: S.of(context).profileEnLastName,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return S
                                    .of(context)
                                    .profilePleaseEnterValidLastName;
                              }
                              if (value.isNotEmpty &&
                                  !RegExp(r'^[A-Z]').hasMatch(value)) {
                                return S.of(context).profileLastNameCapital;
                              }
                            },
                            onChange: (value) {
                              setState(() {});
                            },
                            controller: context
                                .read<ProfileCubit>()
                                .lastNameController,
                            hintStyle: TextStyles.font12LightGrayRegular(
                              context,
                            ),
                            inputFormatters: [
                              TextInputFormatter.withFunction((
                                oldValue,
                                newValue,
                              ) {
                                if (newValue.text.isNotEmpty) {
                                  final firstChar = newValue.text[0]
                                      .toUpperCase();
                                  final rest = newValue.text.length > 1
                                      ? newValue.text.substring(1)
                                      : '';
                                  return TextEditingValue(
                                    text: firstChar + rest,
                                    selection: newValue.selection,
                                  );
                                }
                                return newValue;
                              }),
                            ],
                          ),
                        ),
                      ],
                    ),

                    // verticalSpace(5),
                    // AppTextFormField(
                    //   hintText: 'Username',
                    //   validator: (value) {
                    //     if (value == null || value.isEmpty) {
                    //       return 'Please enter a valid username';
                    //     }
                    //   },
                    //   controller: context.read<ProfileCubit>().userNameController,
                    //   hintStyle: TextStyles.font12LightGrayRegular,
                    //
                    // ),
                    // verticalSpace(5),
                    verticalSpace(5),
                    //    if (false)
                    AppTextFormField(
                      hintText: S.of(context).profileUserName,
                      isEnabled: true,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return S.of(context).profilePleaseEnterValidUsername;
                        }
                        return null;
                      },
                      controller: context
                          .read<ProfileCubit>()
                          .userNameController,
                      onChange: (value) {
                        if (value.isNotEmpty) {
                          context.read<ProfileCubit>().emailController.text =
                              '$value@damarota.com';
                        } else {
                          context.read<ProfileCubit>().emailController.text =
                              '';
                        }
                      },
                    ),
                    verticalSpace(5),
                    AppTextFormField(
                      isEnabled: false,
                      controller: context.read<ProfileCubit>().emailController,
                      hintText: S.of(context).profileUserNameAtDamarota,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return S.of(context).profilePleaseEnterValidEmail;
                        } else if (!AppRegex.isEmailValid(value)) {
                          return S.of(context).profilePleaseEnterValidEmail;
                        }
                      },
                    ),
                    verticalSpace(5),

                    ///Gmail Account
                    AppTextFormField(
                      controller: context
                          .read<ProfileCubit>()
                          .gmailAccountController,
                      hintText: S.of(context).profileGmailAccount,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return S
                              .of(context)
                              .profilePleaseEnterValidGmailAccount;
                        }
                        if (!AppRegex.isEmailValid(value.trim())) {
                          return S
                              .of(context)
                              .profilePleaseEnterValidGmailAccount;
                        }
                        return null;
                      },
                    ),
                    verticalSpace(5),

                    ///password
                    // AppTextFormField(
                    //   controller: context.read<ProfileCubit>().passwordController,
                    //   hintText: 'Password',
                    //   isObscureText: isObscureText,
                    //   suffixIcon: GestureDetector(
                    //     onTap: () {
                    //       setState(() {
                    //         isObscureText = !isObscureText;
                    //       });
                    //     },
                    //     child: Icon(
                    //       isObscureText ? Icons.visibility_off : Icons.visibility,
                    //     ),
                    //   ),
                    //   validator: (value) {
                    //     if (value == null || value.isEmpty) {
                    //       return 'Please enter a valid password';
                    //     }
                    //     // else if(!AppRegex.isPasswordValid(value)){
                    //     //   return 'must have num character upper & lower case';
                    //     // }
                    //   },
                    // ),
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(S.of(context).profileMobileNumber),
                        SizedBox(width: 10),
                      ],
                    ),
                    IntlPhoneField(
                      style: TextStyles.font13DarkBlueMedium(context),
                      controller: context
                          .read<ProfileCubit>()
                          .phoneNumberController,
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
                        hintText: S.of(context).profilePhone,
                        border: outlineBorder(ColorsManager.deepGold(context)),
                      ),
                      initialCountryCode: 'AE',
                      countries: _getFilteredCountries(),
                      // Excluding SY & IL
                      onChanged: (value) async {
                        await GlobalCacheHelper.SaveData(
                          key: 'phone',
                          value: (value.countryCode + value.number).toString(),
                        );
                        phone = GlobalCacheHelper.getData('phone');
                        log('Phone Number===> ${phone.toString()}');
                        log(phone.toString());
                      },
                    ),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(S.of(context).whatsAppNumber),
                        SizedBox(width: 10),
                      ],
                    ),
                    IntlPhoneField(
                      style: TextStyles.font13DarkBlueMedium(context),
                      controller: context
                          .read<ProfileCubit>()
                          .whatsNumberController,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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
                        hintText: S.of(context).whatsAppNumber,
                        border: outlineBorder(ColorsManager.mainBlue(context)),
                      ),
                      initialCountryCode: 'AE',
                      // Default to UAE
                      countries: _getFilteredCountries(),
                      // Excluding SY & IL
                      onChanged: (value) async {
                        String fullPhone = value.completeNumber;
                        log(
                          "Value changed in whatsApp Field: ${value.completeNumber}",
                        );
                        log(
                          "Current value of whatsAppNumberController: ${context.read<ProfileCubit>().whatsNumberController.text}",
                        );
                        await GlobalCacheHelper.SaveData(
                          key: 'whatsApp',
                          value: fullPhone,
                        );
                        whatsApp = GlobalCacheHelper.getData('whatsApp');
                        log(
                          '.................whatsApp Number===> ${whatsApp.toString()}',
                        );
                      },
                    ),

                    verticalSpace(5),
                    if (profileCubit != null) ...[
                      _buildBudgetSection(profileCubit),
                      verticalSpace(8),
                      _buildMotorWorldSection(profileCubit),
                      verticalSpace(8),
                    ],

                    ///age-sex
                    Row(
                      children: [
                        Flexible(
                          flex: 2,
                          child: CustomDropdown(
                            key: ValueKey(
                              'age_${context.read<ProfileCubit>().ageValue}',
                            ),

                            label: S.of(context).profileAge,
                            options: context.read<ProfileCubit>().ageList,
                            selectedValue: context
                                .read<ProfileCubit>()
                                .ageValue,
                            onChanged: (value) {
                              setState(() {
                                context.read<ProfileCubit>().ageValue = value!;
                              });
                            },
                          ),
                        ),
                        horizontalSpace(2),
                        Flexible(
                          flex: 2,
                          child: CustomDropdown(
                            key: ValueKey(
                              'gender_${context.read<ProfileCubit>().genderValue}',
                            ),
                            label: S.of(context).profileGender,
                            options: context.read<ProfileCubit>().genderList,
                            selectedValue: context
                                .read<ProfileCubit>()
                                .genderValue,
                            onChanged: (value) {
                              setState(() {
                                context.read<ProfileCubit>().genderValue =
                                    value!;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    verticalSpace(5),

                    ///nationality
                    CustomDropdown(
                      key: ValueKey(
                        'nationality_${context.read<ProfileCubit>().selectedNationality}',
                      ),
                      label: S.of(context).profileNationality,
                      options: context.read<ProfileCubit>().nationalities,
                      selectedValue: context
                          .read<ProfileCubit>()
                          .selectedNationality,
                      onChanged: (value) {
                        setState(() {
                          context.read<ProfileCubit>().selectedNationality =
                              value!;
                        });
                      },
                    ),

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
                      key: ValueKey(
                        'country_${context.read<ProfileCubit>().cityValue}',
                      ),

                      label: S.of(context).profileCountryLife,
                      isExpanded: true,
                      options: context.read<ProfileCubit>().countryList,
                      selectedValue: context.read<ProfileCubit>().cityValue,
                      onChanged: (value) {
                        if (value == null) return;
                        print('Selected Country: $value');
                        context.read<ProfileCubit>().cityValue = value;
                        context.read<ProfileCubit>().city2Value =
                            null; // ✅ امسح المدينة
                        context.read<ProfileCubit>().updateStatesForCountry(
                          value,
                        ); // ✅ حدّث المدن
                        GlobalCacheHelper.SaveData(
                          key: 'country',
                          value: value,
                        );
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
                      key: ValueKey(
                        'city_${context.read<ProfileCubit>().city2Value}_${context.read<ProfileCubit>().cityList.length}',
                      ),

                      label: S.of(context).profileCityLife,
                      isExpanded: true,
                      options: context.read<ProfileCubit>().cityList,
                      selectedValue: context.read<ProfileCubit>().city2Value,
                      onChanged: (value) {
                        if (value == null) return;
                        context.read<ProfileCubit>().city2Value = value;
                        GlobalCacheHelper.SaveData(key: 'city', value: value);
                        if (mounted) setState(() {});
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return S.of(context).profilePleaseSelectCity;
                        }
                        return null;
                      },
                      isEnabled: context
                          .read<ProfileCubit>()
                          .cityList
                          .isNotEmpty,
                      // ❗ لا يمكن الاختيار إن لم تُحدد دولة
                      fillBackground: true,
                    ),
                    // DropDownButtonList(
                    //   list: context.read<ProfileCubit>().cityList,
                    //   listValue: context.read<ProfileCubit>().cityValue,
                    //   lableText: 'Country of Residence',
                    //   lableStyle: TextStyles.font14DarkBlueMedium(context),
                    // ),
                    verticalSpace(5),

                    verticalSpace(30),
                    (state is GetProfileLoading ||
                            (profileCubit?.state is ProfileLoading))
                        ? const CupertinoActivityIndicator()
                        : InkWell(
                            onTap: _isFormValid(context.read<ProfileCubit>())
                                ? () {
                                    ProfileCubit cubit = ProfileCubit.get(
                                      context,
                                    )!;

                                    if (!cubit.formKey.currentState!
                                        .validate()) {
                                      return;
                                    }

                                    if (!_validateForm(cubit)) {
                                      return;
                                    }

                                    log(
                                      'profile${cubit.profileImageFile?.path ?? "no2"}',
                                    );
                                    log(
                                      'cover${cubit.coverImageFile?.path ?? "no"}',
                                    );
                                    log('City${cubit.cityValue}');
                                    log(
                                      'FirstName${cubit.firstNameController.text}',
                                    );
                                    log(
                                      'FirstNameArabic${cubit.firstNameArController.text}',
                                    );
                                    log(
                                      'LastName${cubit.lastNameController.text}',
                                    );
                                    log('Phone number$phone');
                                    log('WhatsAppNumber$whatsApp');
                                    log(
                                      'Username${cubit.userNameController.text}',
                                    );
                                    log('Email${cubit.emailController.text}');
                                    log(
                                      'LastNameArabic${cubit.lastNameArController.text}',
                                    );
                                    log(
                                      'Nationality${cubit.selectedNationality}',
                                    );
                                    log('Gender${cubit.genderValue}');
                                    log('Age${cubit.ageValue}');

                                    context.read<ProfileCubit>().updateProfile(
                                      uId!,
                                    );
                                  }
                                : null,
                            child: Container(
                              width: double.infinity,
                              height: 50.h,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(7.r),
                                gradient:
                                    _isFormValid(context.read<ProfileCubit>())
                                    ? GradientsManager.mainGoldGradient(context)
                                    : null,
                                color:
                                    _isFormValid(context.read<ProfileCubit>())
                                    ? null
                                    : Colors.grey,
                              ),
                              child: Center(
                                child: Text(
                                  S.of(context).save,
                                  style: TextStyles.font14WhiteBold(context),
                                ),
                              ),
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

    // return BlocProvider(
    //   create: (context) => ProfileCubit(),
    //   child: BlocConsumer<ProfileCubit, ProfileState>(
    //     listener: (context, state) {
    //       if(state is ProfileUpdated){
    //         Navigator.push(context, MaterialPageRoute(
    //           builder: (context) => const ProfileFollowerScreen(),));
    //       }
    //     },
    //     builder: (context, state) {
    //       return Padding(
    //         padding: EdgeInsets.symmetric(vertical: 8.0.h, horizontal: 15.0.w),
    //         child: SingleChildScrollView(
    //           child: Form(
    //             key: context.read<ProfileCubit>().get(context)!.formKey,
    //             child: Column(
    //               children: [
    //                 const FollowerRegisterationBasicsImages(),
    //                 verticalSpace(15),
    //                 const FollowerRegisterFormFields(),
    //                 AppTextButton(
    //                   buttonText: "Confirm",
    //                   textStyle: TextStyles.font16WhiteSemiBold,
    //                   onPressed: () {
    //                     validateThenDoRegister(context);
    //                   },
    //                 ),
    //                 // RegisterBlocListener(),
    //               ],
    //             ),
    //           ),
    //         ),
    //       );
    //     },
    //   ),
    // );
  }

  List<Country> _getFilteredCountries() {
    return countries
        .where((country) => country.code != 'SY' && country.code != 'IL')
        .toList();
  }

  void updated(BuildContext context) {
    if (context.read<ProfileCubit>().profileImageFile == null ||
        context.read<ProfileCubit>().coverImageFile == null) {
      Constants.showErrorDialog(
        context: context,
        msg: S.of(context).profilePleaseAddPhoto,
      );
    } else {
      if (context.read<ProfileCubit>().formKey.currentState!.validate()) {
        context.read<ProfileCubit>().updateProfile(
          '7c890ad9-8a85-439e-a2c0-f5b6fec96916',
        );
      }
    }
  }
}
