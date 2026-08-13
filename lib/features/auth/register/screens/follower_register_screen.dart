import 'dart:developer';
import 'package:damarota_new/core/helpers/extensitions.dart';
import 'package:damarota_new/generated/l10n.dart';
import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/core/widgets/app_text_booton.dart';
import 'package:damarota_new/features/auth/register/cubit/register_cubit.dart';
import 'package:damarota_new/features/auth/register/widgets/follower_register_form_fields.dart';
import 'package:damarota_new/features/auth/register/widgets/follower_registeration_basics_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/cache_helper.dart';
import '../../../../core/routing/routes.dart';
import '../../../home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
import '../../../home/screens/damarota_page_screens/profile_follower_screen/profile_follower_screen.dart';
import '../../login/login_screen.dart';

class FollowerRegisterScreen extends StatefulWidget {
  const FollowerRegisterScreen({super.key});

  @override
  State<FollowerRegisterScreen> createState() => _FollowerRegisterScreenState();
}

class _FollowerRegisterScreenState extends State<FollowerRegisterScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadPhoneFromCache();
      log("phone111................${phone}");
    });
  }

  Future<void> _loadPhoneFromCache() async {
    String? phonee = GlobalCacheHelper.getData('phone');
    final registerCubit = RegisterCubits.get(context);
    if (phonee != null && phonee.isNotEmpty) {
      registerCubit.phoneNumberController.text = phonee;
    }
    log("phone................${phonee}");
  }

  @override
  Widget build(BuildContext context) {
    // return WillPopScope(
    //   onWillPop: () async {
    //     Constants.showToast(msg: 'لا يمكنك العودة الآن');
    //     return false; // ❌ منع العودة
    //   },
    return BlocProvider(
      create: (context) => RegisterCubits(),
      child: BlocConsumer<RegisterCubits, RegisterStates>(
        listener: (context, state) {
          if (state is RegisterFollowerFailedState) {
            Constants.showErrorDialog(
                context: context, msg: state.errorMessage);
          } else if (state is RegisterFollowerSuccessState) {
            context.pushReplacementNamed(Routes.ConfirmationWaitingScreen);
          }
        },
        builder: (context, state) {
          final registerCubit = RegisterCubits.get(context);
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 8.0.h, horizontal: 15.0.w),
            child: SingleChildScrollView(
              child: Form(
                key: registerCubit.formKey,
                child: Stack(
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: 30.h),
                      child: Column(
                        children: [
                          const FollowerRegisterationBasicsImages(),
                          verticalSpace(15),
                          const FollowerRegisterFormFields(), // 👈 هنا يتم إدخال رقم الهاتف
                          verticalSpace(15),
                          state is RegisterFollowerLoadingState
                              ? CircularProgressIndicator(
                                  color: ColorsManager.mainBlue(context),
                                )
                              : AppTextButton(
                                  buttonText: S.of(context).authConfirm,
                                  textStyle:
                                      TextStyles.font16WhiteSemiBold(context),
                                  onPressed: () {
                                    validateThenDoRegister(context);
                                  },
                                ),
                          verticalSpace(20),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 0,
                      left: 0,
                      child: GestureDetector(
                        onTap: () {
                          Navigator.of(context).pop(); // إغلاق الديالوج الثاني
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 5.w, vertical: 2.h),
                          child: Icon(
                            Icons.arrow_back_ios_new,
                            // ✅ FIX: Safe theme-aware icon color
                            color:
                                Theme.of(context).textTheme.bodyLarge?.color ??
                                    Colors.black,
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
    // );
  }

  void validateThenDoRegister(BuildContext context) async {
    if (!mounted) return;
    final registerCubit = RegisterCubits.get(context);
    await Future.delayed(const Duration(milliseconds: 100));
    // التحقق من الصور أولًا
    if (registerCubit.profileImageFile == null ||
        registerCubit.coverImageFile == null) {
      Constants.showErrorDialog(
          context: context,
          msg: S.of(context).authPleaseAddProfileAndCoverPhotos);
      return;
    }
    // ✅ التحقق من صحة النموذج باستخدام formKey
    if (!registerCubit.formKey.currentState!.validate()) {
      Constants.showErrorDialog(
          context: context, msg: S.of(context).authPleaseFixErrorsInForm);
      return;
    }
    // ✅ بعد تجاوز التحقق الأولي، نأخذ باقي القيم
    log("Phonebefor: ${phone}");
    log("WhatsApp: $whatsApp");
    // ✅ التحقق من الحقول الأساسية إن كانت فارغة (لا يجب أن تكون)
    if (phone!.isEmpty || whatsApp!.isEmpty) {
      Constants.showErrorDialog(
          context: context, msg: S.of(context).authPhoneOrWhatsAppMissing);
      return;
    }
    // ✅ الآن يمكنك تنفيذ التسجيل
    try {
      await registerCubit
          .registerFollower(context); // ✅ هذه المرة ستكون الآلة آمنة
      // final String? userId = CacheHelper.getData(key: "uId");
      // final String? userRole = CacheHelper.getData(key: "Roles");
      // if (userId != null && userRole == 'User') {
      //   Navigator.pushReplacement(
      //     context,
      //     MaterialPageRoute(
      //       builder: (_) => BlocProvider.value(
      //         value: GetProfileCubit()..getProfile(userId),
      //         child: const ProfileFollowerScreen(),
      //       ),
      //     ),
      //   );
      //
      // }
    } catch (e) {
      Constants.showErrorDialog(
          context: context,
          msg: S.of(context).authRegistrationFailed(e.toString()));
    }
  }
}
