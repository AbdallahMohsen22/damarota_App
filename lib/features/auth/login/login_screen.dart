import 'package:damarota_new/core/helpers/extensitions.dart';
import 'package:damarota_new/generated/l10n.dart';
import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/routing/routes.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/core/widgets/app_text_booton.dart';
import 'package:damarota_new/core/widgets/damarota_logo.dart';
import 'package:damarota_new/features/auth/login/widgets/dont_have_accont_text.dart';
import 'package:damarota_new/features/auth/login/widgets/terms_and_conditions.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/profile.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
import '../../home/screens/damarota_page_screens/profile_follower_screen/profile_follower_screen.dart';
import '../forgetpassword/screens/ResetPassword.dart';
import '../register/cubit/otp_cubit.dart';
import '../register/screens/phone_auth.dart';
import 'cubit/login_cubit.dart';
import 'widgets/email_and_password.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool isObScureText = true;
  final bool isSubscriber = true;
  final bool isFollower = true;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LoginCubit(),
      child: BlocConsumer<LoginCubit, LoginState>(
        listener: (context, state) {
          if (state is LoginEmailNotConfirmedState) {
            context.pushReplacementNamed(Routes.ConfirmationWaitingScreen);
          } else if (state is LoginfollowerSuccessState) {
            // Navigator.push(context, MaterialPageRoute(
            //   builder: (context) => const ProfileFollowerScreen(),));
            //go to follower
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => BlocProvider.value(
                  value: GetProfileCubit()..getProfile(uId!),
                  child: const ProfileFollowerScreen(),
                ),
              ),
            );
          } else if (state is LoginSubscriberSuccessState) {
            // Navigator.push(context, MaterialPageRoute(
            //   builder: (context) => const ProfileScreen(),));
            //go to Subscriber
            //context.pushReplacementNamed(Routes.profileScreen);
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => BlocProvider.value(
                  value: GetProfileCubit()..getProfile(uId!),
                  child: const ProfileScreen(),
                ),
              ),
            );
          }
        },
        builder: (context, state) {
          return SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: SizedBox(
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 30.w,
                        vertical: 20.h,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Text(
                              S.of(context).welcomeBack,
                              // ✅ FIX: Theme-aware title color
                              style: TextStyles.font20BlackBold(context),
                            ),
                          ),
                          verticalSpace(10),
                          Center(
                            child: Text(
                              S.of(context).wereExcitedToHaveYouBack,
                              // ✅ FIX: Theme-aware subtitle color
                              style: TextStyles.font14GrayRegular(context),
                            ),
                          ),
                          verticalSpace(10),
                          Form(
                            key: LoginCubit.get(context)!.formKey,
                            child: Column(
                              children: [
                                const EmailAndPassword(),

                                /// ✅ زر "Forget Password" قابل للنقر
                                Align(
                                  alignment: AlignmentDirectional.centerEnd,
                                  child: GestureDetector(
                                    onTap: () {
                                      Navigator.of(
                                        context,
                                        rootNavigator: true,
                                      ).pop(); // 👈 يغلق أقرب Dialog مفتوح
                                      // showDialog(
                                      //   context: context,
                                      //   builder: (_) => const ResetPasswordRequestDialog(),
                                      // );
                                      showDialog(
                                        context: context,
                                        builder: (_) => Dialog(
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              30,
                                            ),
                                          ),
                                          // ✅ FIX: Theme-aware dialog background
                                          backgroundColor: Theme.of(
                                            context,
                                          ).scaffoldBackgroundColor,
                                          child: BlocProvider(
                                            create: (_) => OtpCubit(),
                                            child: Padding(
                                              padding: EdgeInsets.symmetric(
                                                vertical: 20.h,
                                              ),
                                              child: PhoneAuth(
                                                isForPasswordReset: true,
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                    child: Text(
                                      S.of(context).forgetPassword,
                                      // ✅ FIX: Theme-aware text color
                                      style: TextStyles.font13GrayRegular(
                                        context,
                                      ),
                                    ),
                                  ),
                                ),
                                verticalSpace(15),
                                AppTextButton(
                                  buttonText: state is LoginfollowerLoadingState
                                      ? ''
                                      : S.of(context).logIn,
                                  verticalPadding: 5.h,
                                  textStyle: TextStyles.font16WhiteSemiBold(
                                    context,
                                  ),
                                  onPressed: state is LoginfollowerLoadingState
                                      ? () {}
                                      : () {
                                          validateThenDoLogin(context);
                                        },
                                ),
                                verticalSpace(16),
                              ],
                            ),
                          ),
                          // Form(
                          //     key: LoginCubit.get(context)!.formKey,
                          //     child: Column(
                          //       children: [
                          //         const EmailAndPassword(),
                          //         Align(
                          //             alignment: AlignmentDirectional.centerEnd,
                          //             child: Text(
                          //               'Forget Password',
                          //               style: TextStyles.font13BlueRegular,
                          //             )),
                          //         verticalSpace(15),
                          //         AppTextButton(
                          //           buttonText: state is LoginfollowerLoadingState ? '' : 'Login',
                          //           textStyle: TextStyles.font16WhiteSemiBold,
                          //           onPressed: state is LoginfollowerLoadingState ? () {} : () {
                          //             validateThenDoLogin(context);
                          //           },
                          //         ),
                          //
                          //         // AppTextButton(
                          //         //     buttonText: 'Login',
                          //         //     textStyle: TextStyles.font16WhiteSemiBold,
                          //         //     onPressed: () {
                          //         //       validateThenDoLogin(context);
                          //         //       // Navigator.pop(context);
                          //         //     }),
                          //         verticalSpace(16),
                          //         // const TermsAndConditionsText(),
                          //         // verticalSpace(10),
                          //         // const DontHaveAccountText(),
                          //         // LoginBlocListener()
                          //       ],
                          //     ))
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

  void validateThenDoLogin(BuildContext context) {
    if (LoginCubit.get(context)!.formKey.currentState!.validate()) {
      LoginCubit.get(context)!.login();
    }
  }
}
