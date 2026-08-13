import 'dart:developer';
import 'package:damarota_new/core/helpers/extensitions.dart';
import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/core/widgets/app_text_booton.dart';
import 'package:damarota_new/features/auth/register/widgets/register_footer.dart';
import 'package:damarota_new/features/auth/register/widgets/subscriber_register_basics_images.dart';
import 'package:damarota_new/features/auth/register/widgets/subscriber_register_form_fields.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/cubit/update_sub_cubit.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../../../core/cache_helper.dart';
import '../../../../core/routing/routes.dart';
import '../../../../core/shared_constants.dart';
import '../cubit/register_cubit.dart';
import '../cubit/register_subsc_cuibt.dart';

class SubscriberRegisterScreen extends StatelessWidget {
  const SubscriberRegisterScreen(
      {super.key, required this.dealer, required this.personal});

  final bool? dealer;
  final bool? personal;

  Future<void> _loadPhoneFromCache(BuildContext context) async {
    // ✅ استخدم نفس الـ CacheHelper الذي حفظنا به الرقم في phone_auth
    final cached = CacheHelper.getData(key: 'phone');
    final String? phonee = cached?.toString();
    final registerSubsCubits = RegisterSubsCubits.get(context);
    if (phonee != null && phonee.isNotEmpty) {
      registerSubsCubits.phoneNumberController.text = phonee;
      phone = phonee;
      log('phone................${phone ?? phonee}');
    } else {
      log('phone from cache is null or empty');
    }
    log("phone controller text................${registerSubsCubits.phoneNumberController.text} | raw cache: $cached");
  }

  @override
  Widget build(BuildContext context) {
    return
        // WillPopScope(
        // onWillPop: () async {
        //   Constants.showToast(msg: 'لا يمكنك العودة الآن');
        //   return false; // ❌ منع العودة
        // },
        // child:
        BlocProvider(
      create: (context) => RegisterSubsCubits(),
      child: BlocConsumer<RegisterSubsCubits, RegisterStates>(
        listener: (context, state) {
          if (state is RegisterSubscriberSuccessState) {
            Constants.showToast(
                msg:
                    "Welcome ${context.read<RegisterSubsCubits>().type}..Redirecting to confirmation page...",
                gravity: ToastGravity.BOTTOM,
                color: Colors.green);
            // context.pushReplacementNamed(
            //     Routes.profileScreen); //subscriber profile
            context.pushReplacementNamed(Routes.ConfirmationWaitingScreen);
          } else if (state is RegisterSubscriberFailedState) {
            Constants.showToast(
                msg: state.errorMessage,
                gravity: ToastGravity.BOTTOM,
                color: Colors.red);
          }
        },
        builder: (context, state) {
          return SafeArea(
            child: Padding(
              padding:
                  EdgeInsets.symmetric(vertical: 8.0.h, horizontal: 15.0.w),
              child: SingleChildScrollView(
                child: Form(
                  key: context.read<RegisterSubsCubits>().formKey2,
                  child: Stack(
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: 30.h),
                        child: Column(
                          children: [
                            SizedBox(
                              height: 120.h,
                              child: SubscriberRegisterationHeaderBasicsImages(
                                  ishavelicence: false),
                            ),
                            verticalSpace(10),
                            SubscriberRegisterFormFields(
                              dealer: dealer!,
                              personal: personal!,
                            ),
                            verticalSpace(10),
                            if ((businessCity == 'Trade' &&
                                    (subType == 'Company' ||
                                        subType == 'Showroom') ||
                                (businessCity == 'Rental' &&
                                    (subType == 'Company' ||
                                        subType == 'Office'))))
                              BlocProvider(
                                create: (context) => UpdateSubCubit(),
                                child: RegisterFooter(
                                  isRegistrationMode: true,
                                ),
                              ),
                            verticalSpace(10),
                            if (state is RegisterSubscriberLoadingState)
                              Center(
                                child: CupertinoActivityIndicator(
                                  color: ColorsManager.deepGold(context),
                                ),
                              ),
                            AppTextButton(
                              buttonText: "Sign Up",
                              textStyle:
                                  TextStyles.font16WhiteSemiBold(context),
                              onPressed: () {
                                // ✅ جلب رقم الهاتف من الكاش وربطه بحقل التليفون في الفورم
                                final cachedPhone =
                                    CacheHelper.getData(key: 'phone');
                                if (cachedPhone != null &&
                                    cachedPhone.toString().isNotEmpty) {
                                  context
                                      .read<RegisterSubsCubits>()
                                      .phoneNumberController
                                      .text = cachedPhone.toString();
                                  phone = cachedPhone.toString();
                                }
                                log('field 0 ${context.read<RegisterSubsCubits>().type}');
                                log('field 1 ${context.read<RegisterSubsCubits>().firstNameController.text}');
                                log('field 2 ${context.read<RegisterSubsCubits>().firstNameArController.text}');
                                log('field 3 ${context.read<RegisterSubsCubits>().lastNameController.text}');
                                log('field 4 ${context.read<RegisterSubsCubits>().lastNameArController.text}');
                                log('field 5 ${context.read<RegisterSubsCubits>().emailController.text}');
                                log('field 7 ${context.read<RegisterSubsCubits>().passwordController.text}');
                                log('field 8 $phone');
                                log('field 9 ${context.read<RegisterSubsCubits>().phoneNumberController.text}');
                                // log('field 9 ${context.read<RegisterSubsCubits>().whatsAppController.text}');
                                // log('field 9 ${RegisterSubsCubits.get(context).whatsAppController.text}');بثثبثبثبثب
                                log('Business Zone $businessZone');
                                log('subType $subType');
                                log('Business City $businessCity');
                                log('Business Gate $businessGate');
                                log('Business Activity $businessActivity');
                                log('Other Business Activity $otherBusinessActivity');
                                log('Motor World1 $motorWorld');
                                log('Motor World2 ${context.read<RegisterSubsCubits>().motorWorldValue}');
                                log('City $city');
                                if (dealer!) {
                                  context.read<RegisterSubsCubits>().userType =
                                      "Dealer";
                                } else {
                                  RegisterSubsCubits.get(context)
                                      .ShopOnController
                                      .text = '00000000';
                                  context.read<RegisterSubsCubits>().userType =
                                      "Personal";
                                }
                                log('Type ${context.read<RegisterSubsCubits>().userType}');
                                final registerSubsCubits =
                                    context.read<RegisterSubsCubits>();
                                // Validate contract and receipt data are saved
                                if ((!registerSubsCubits.contractDataSaved) &&
                                    ((businessCity == 'Trade' &&
                                            (subType == 'Company' ||
                                                subType == 'Showroom') ||
                                        (businessCity == 'Rental' &&
                                            (subType == 'Company' ||
                                                subType == 'Office'))))) {
                                  Constants.showErrorDialog(
                                    context: context,
                                    msg:
                                        "Please save contract data before signing up",
                                  );
                                  return;
                                }
                                if ((!registerSubsCubits.receiptDataSaved) &&
                                    ((businessCity == 'Trade' &&
                                            (subType == 'Company' ||
                                                subType == 'Showroom') ||
                                        (businessCity == 'Rental' &&
                                            (subType == 'Company' ||
                                                subType == 'Office'))))) {
                                  Constants.showErrorDialog(
                                    context: context,
                                    msg:
                                        "Please save receipt data before signing up",
                                  );
                                  return;
                                }
                                // Validate form fields
                                if (registerSubsCubits.formKey.currentState!
                                        .validate() &&
                                    registerSubsCubits.formKey2.currentState!
                                        .validate()) {
                                  validateThenDoRegister(context);
                                  // Constants.showToast(msg: "تم التسجيل بنجاح");
                                  // registerSubsCubits.registerSubscriber(context);
                                }
                                //validateThenDoRegister(context);
                              },
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        top: 0,
                        left: 0,
                        child: GestureDetector(
                          onTap: () {
                            Navigator.of(context)
                                .pop(); // إغلاق الديالوج الثاني
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 5.w, vertical: 2.h),
                            child: Icon(
                              Icons.arrow_back_ios_new,
                              // ✅ FIX: Safe theme-aware icon color
                              color:
                                  Theme.of(context).textTheme.bodyLarge!.color,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
    //);
  }

  Future<void> validateThenDoRegister(BuildContext context) async {
    await _loadPhoneFromCache(context);
    await Future.delayed(const Duration(milliseconds: 100));
    final registerSubsCubits = context.read<RegisterSubsCubits>();
    // // Validate contract and receipt data are saved
    // if (!registerSubsCubits.contractDataSaved) {
    //   Constants.showErrorDialog(
    //     context: context,
    //     msg: "Please save contract data before signing up",
    //   );
    //   return;
    // }
    // if (!registerSubsCubits.receiptDataSaved) {
    //   Constants.showErrorDialog(
    //     context: context,
    //     msg: "Please save receipt data before signing up",
    //   );
    //   return;
    // }
    // Validate Logo and Cover Photos (always required)
    if (registerSubsCubits.profileImageFile == null) {
      Constants.showErrorDialog(context: context, msg: "Please add Logo Photo");
      return;
    }
    if (registerSubsCubits.ImageLicense == null &&
        (subType == 'Company' ||
            subType == 'Showroom' ||
            subType == 'Auction' ||
            subType == 'Office')) {
      Constants.showErrorDialog(
          context: context, msg: "Please add Trade License");
      return;
    }
    if (registerSubsCubits.coverImageFile == null) {
      Constants.showErrorDialog(
          context: context, msg: "Please add Cover Photo");
      return;
    }
    // Check location data
    if (registerSubsCubits.latitude == null ||
        registerSubsCubits.longitude == null) {
      Constants.showErrorDialog(
          context: context, msg: "Please add your location");
      return;
    }
    if (motorWorld.isEmpty || motorWorld == []) {
      Constants.showErrorDialog(
        context: context,
        msg: "Please select at least one MotorWorld category",
      );
      return;
    }
    // Check required text fields
    if (registerSubsCubits.firstNameArController.text.isEmpty ||
        registerSubsCubits.firstNameController.text.isEmpty ||
        registerSubsCubits.userNameController.text.isEmpty ||
        registerSubsCubits.emailController.text.isEmpty ||
        registerSubsCubits.passwordController.text.isEmpty ||
        phone == null ||
        phone!.isEmpty) {
      Constants.showErrorDialog(
          context: context, msg: "Please fill in all required fields");
      return;
    }
    // Shop number for Dealer
    if (registerSubsCubits.userType == "Dealer" &&
        registerSubsCubits.ShopOnController.text.isEmpty) {
      Constants.showErrorDialog(
          context: context, msg: "Please enter shop number");
      return;
    }
    // Validate based on subType
    bool shouldContinue = true;
    if (subType == 'Owner') {
      if (registerSubsCubits.idImageFile == null) {
        shouldContinue = await showOptionalImageDialog(context, 'ID Copy');
      }
    } else if (['Company', 'Showroom', 'Auction'].contains(subType)) {
      if (registerSubsCubits.ImageLicense == null) {
        Constants.showErrorDialog(
            context: context, msg: "Trade License is required for this type");
        return;
      }
    } else if (['Dealer', 'Broker', 'Trader'].contains(subType)) {
      if (registerSubsCubits.ImageLicense == null &&
          registerSubsCubits.idImageFile == null) {
        shouldContinue =
            await showOptionalImageDialog(context, 'Trade License and ID Copy');
      } else {
        if (registerSubsCubits.ImageLicense == null) {
          shouldContinue =
              await showOptionalImageDialog(context, 'Trade License');
        }
        if (shouldContinue && registerSubsCubits.idImageFile == null) {
          shouldContinue = await showOptionalImageDialog(context, 'ID Copy');
        }
      }
    }
    if (!shouldContinue) return;
    // Final form validation
    //if (registerSubsCubits.formKey.currentState!.validate()) {
    registerSubsCubits.registerSubscriber(context);
    //Constants.showToast(msg: "تم التسجيل بنجاح");
    //}
  }

  Future<bool> showOptionalImageDialog(
      BuildContext context, String imageName) async {
    return await showDialog<bool>(
          // ✅ FIX: Add <bool> generic type
          context: context,
          builder: (context) => AlertDialog(
            // ✅ FIX: Theme-aware dialog background
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            title: Text(
              '$imageName is optional',
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
            content: Text(
              'You can verify your account by uploading this $imageName.\nWould you like to continue without it?',
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyMedium?.color,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context)
                    .pop(false), // ✅ Return false on Cancel
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context)
                    .pop(true), // ✅ Return true on Continue
                child: const Text('Continue'),
              ),
            ],
          ),
        ) ??
        false; // ✅ Default to false if dialog dismissed
  }
}
