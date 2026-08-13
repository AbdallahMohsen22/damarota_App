import 'dart:async';
import 'dart:developer';
import 'package:damarota_new/core/cache_helper.dart';
import 'package:damarota_new/core/helpers/dimensions.dart';
import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/widgets/app_text_form_field.dart';
import 'package:damarota_new/features/auth/register/screens/follower_register_screen.dart';
import 'package:damarota_new/features/auth/register/screens/subscriber_befor_register_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:pinput/pinput.dart';
import '../../../../core/theming/styles.dart';
import '../../forgetpassword/cubit/resetpassword_cubit.dart';
import '../../forgetpassword/screens/ResetPassword.dart';
import '../cubit/otp_cubit.dart';
import '../cubit/register_cubit.dart';
import '../cubit/register_subsc_cuibt.dart';
import '../../../../core/shared_constants.dart' as globals;
import '../../../../core/email_service.dart';
import '../../../../generated/l10n.dart';

class PhoneAuth extends StatefulWidget {
  const PhoneAuth({
    super.key,
    this.follower,
    this.subscriber,
    this.deler,
    this.personal,
    this.isForPasswordReset = false,
  });

  final bool? follower;
  final bool? subscriber;
  final bool? deler;
  final bool? personal;
  final bool? isForPasswordReset;

  @override
  State<PhoneAuth> createState() => _PhoneAuthState();
}

class _PhoneAuthState extends State<PhoneAuth> {
  final formKey = GlobalKey<FormState>();
  final otpController = TextEditingController();
  final phoneNumberController = TextEditingController();
  final emailController = TextEditingController();
  String? fullPhoneNumber;
  String? gmailAccount;
  bool canResend = false;
  int countdown = 60;
  Timer? _timer;
  bool hasSentOtp = false;
  bool hasOtpError = false;
  String? emailOtp;
  bool isSendingEmailOtp = false;
  final Color focusedBorderColor = const Color.fromRGBO(23, 171, 144, 1);
  final Color fillColor = const Color.fromRGBO(243, 246, 249, 0);
  final Color borderColor = const Color.fromRGBO(23, 171, 144, 0.4);
  late PinTheme defaultPinTheme;
  String? verificationId;

  @override
  void initState() {
    super.initState();
    phone = null;
    gmail = null;
    GlobalCacheHelper.removeData('phone');
    GlobalCacheHelper.removeData('gmail');

    // ✅ FIX: Initialize with default values that don't depend on Theme.of(context)
    // Theme access in initState() causes the error - move to build() method instead
    defaultPinTheme = _createDefaultPinTheme();
  }

  // ✅ FIX: Helper method to create PinTheme without accessing Theme in initState
  PinTheme _createDefaultPinTheme() {
    return PinTheme(
      width: 56.w,
      height: 56.h,
      textStyle: const TextStyle(
        fontSize: 22,
        color: Color.fromRGBO(30, 60, 87, 1), // Default light mode color
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: Colors.blue),
      ),
    );
  }

  List<Country> _getFilteredCountries() {
    if (widget.subscriber == true) {
      return countries.where((country) => country.code == 'AE').toList();
    } else if (widget.follower == true) {
      return countries
          .where((country) => country.code != 'SY' && country.code != 'IL')
          .toList();
    } else {
      return countries
          .where((country) => country.code != 'SY' && country.code != 'IL')
          .toList();
    }
  }

  void startCountdown() {
    canResend = false;
    countdown = 60;
    hasSentOtp = true;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (countdown == 0) {
        setState(() {
          canResend = true;
          _timer?.cancel();
        });
      } else {
        setState(() {
          countdown--;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    otpController.dispose();
    phoneNumberController.dispose();
    super.dispose();
  }

  OutlineInputBorder outlineBorder(Color color) {
    return OutlineInputBorder(
      borderSide: BorderSide(color: color),
      borderRadius: BorderRadius.circular(19.r),
    );
  }

  // ✅ FIX: _getPinTheme is called from build() where Theme.of(context) is safe
  PinTheme _getPinTheme({required bool isError}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark
        ? Colors.white
        : const Color.fromRGBO(30, 60, 87, 1);

    return PinTheme(
      width: 56.w,
      height: 56.h,
      textStyle: TextStyle(fontSize: 22.sp, color: textColor),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: isError ? Colors.redAccent : ColorsManager.deepGold(context),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () {
        final state = context.read<OtpCubit>().state;
        if (state is OtpInitial || state is OtpError) {
          return Future.value(true);
        }
        Constants.showToast(
          msg: S.of(context).phoneAuthCompleteVerificationFirst,
        );
        return Future.value(false);
      },
      child: BlocListener<OtpCubit, OtpState>(
        listener: (context, state) {
          if (state is OtpVerified) {
            Navigator.pop(context);
            if (widget.isForPasswordReset == true) {
              showDialog(
                context: context,
                builder: (_) => BlocProvider.value(
                  value: context.read<ResetPasswordCubit>(),
                  child: ResetPasswordRequestDialog(
                    phoneNumber: fullPhoneNumber!,
                  ),
                ),
              );
              return;
            }
            if (widget.subscriber == true) {
              showDialog(
                context: context,
                builder: (context) {
                  final registerSubsCubit = RegisterSubsCubits();
                  if (fullPhoneNumber != null && fullPhoneNumber!.isNotEmpty) {
                    registerSubsCubit.phoneNumberController.text =
                        fullPhoneNumber!;
                  }
                  return Dialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                    child: BlocProvider.value(
                      value: registerSubsCubit,
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 18.0.h),
                        child: SubscriberBeforeRegisterScreen(
                          dealer: widget.deler,
                          personal: widget.personal,
                        ),
                      ),
                    ),
                  );
                },
              );
            } else if (widget.follower == true) {
              showDialog(
                context: context,
                builder: (context) {
                  final registerCubit = RegisterCubits();
                  if (fullPhoneNumber != null && fullPhoneNumber!.isNotEmpty) {
                    registerCubit.phoneNumberController.text = fullPhoneNumber!;
                  }
                  return Dialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                    child: BlocProvider.value(
                      value: registerCubit,
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 8.0.h),
                        child: const FollowerRegisterScreen(),
                      ),
                    ),
                  );
                },
              );
            }
          } else if (state is OtpError) {
            Constants.showToast(msg: state.message);
          } else if (state is OtpCodeInvalid) {
            Constants.showToast(msg: S.of(context).phoneAuthCodeIncorrect);
            setState(() {
              hasOtpError = true;
            });
            otpController.clear();
            Future.delayed(const Duration(seconds: 2), () {
              if (mounted) {
                setState(() {
                  hasOtpError = false;
                });
              }
            });
          } else if (state is OtpExpired) {
            Constants.showToast(msg: S.of(context).phoneAuthCodeExpiredResend);
            setState(() {
              canResend = true;
            });
          } else if (state is OtpMaxAttemptsExceeded) {
            Constants.showToast(
              msg: S.of(context).phoneAuthMaxAttemptsExceeded,
            );
            Future.delayed(const Duration(seconds: 60), () {
              if (mounted) {
                setState(() {
                  canResend = true;
                });
              }
            });
            setState(() {
              canResend = false;
            });
          } else if (state is OtpCodeSent) {
            if (!canResend) {
              startCountdown();
              Constants.showToast(msg: S.of(context).phoneAuthOtpSent);
            }
          }
        },
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 16.0.h, horizontal: 8.w),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Text(
                      widget.follower == true
                          ? S.of(context).registrationMember
                          : widget.personal == true
                          ? S.of(context).registrationPersonalSubscriber
                          : S.of(context).registrationCommercialSubscriber,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w800,

                        // ✅ FIX: Theme-aware title color (safe in build())
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.white
                            : Colors.black,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(height: 20.0.h),
                  IntlPhoneField(
                    style: TextStyles.font13DarkBlueMedium(context),
                    controller: phoneNumberController,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (value) {
                      if (value == null || value.number.isEmpty) {
                        return S.of(context).phoneAuthPleaseEnterValidPhone;
                      }
                      if (value.number.length != 10) {
                        return S.of(context).phoneAuthPleaseEnterValidPhone;
                      }
                      return null;
                    },
                    decoration: InputDecoration(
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
                      counterText: '',
                      filled: true,
                      fillColor: Theme.of(context).scaffoldBackgroundColor,
                      hintText: S.of(context).whatsAppNumber,
                      border: outlineBorder(ColorsManager.deepGold(context)),
                    ),
                    initialCountryCode: 'AE',
                    countries: _getFilteredCountries(),
                    onChanged: (phonee) async {
                      fullPhoneNumber = phonee.completeNumber;
                      if (widget.isForPasswordReset != true) {
                        await GlobalCacheHelper.SaveData(
                          key: 'phone',
                          value: fullPhoneNumber,
                        );
                        globals.phone = await GlobalCacheHelper.getData(
                          'phone',
                        );
                      }
                      log('..................phone Number ${phone.toString()}');
                      log(phone.toString());
                    },
                  ),
                  SizedBox(height: 20.0.h),
                  AppTextFormField(
                    hintText: S.of(context).phoneAuthEnterYourEmail,
                    inputTextStyle: TextStyles.font14DarkBlueMedium(context)
                        .copyWith(
                          color: ColorsManager.deepGold(context),
                          fontSize: 14.sp,
                        ),
                    hintStyle: TextStyles.font14LightGrayRegular(
                      context,
                    ).copyWith(fontSize: 10.sp),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return S.of(context).phoneAuthPleaseEnterEmail;
                      }
                      if (!value.contains('@')) {
                        return S.of(context).phoneAuthPleaseEnterEmail;
                      }
                    },
                    controller: emailController,
                  ),
                  verticalSpace(16),
                  Pinput(
                    controller: otpController,
                    length: 6,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    // ✅ FIX: Use _getPinTheme() which safely accesses Theme.of(context) in build()
                    defaultPinTheme: _getPinTheme(isError: hasOtpError),
                    focusedPinTheme: _getPinTheme(isError: hasOtpError)
                        .copyWith(
                          decoration: _getPinTheme(isError: hasOtpError)
                              .decoration!
                              .copyWith(
                                border: Border.all(color: focusedBorderColor),
                              ),
                        ),
                    submittedPinTheme: _getPinTheme(isError: hasOtpError)
                        .copyWith(
                          decoration: _getPinTheme(isError: hasOtpError)
                              .decoration!
                              .copyWith(
                                color: fillColor,
                                border: Border.all(color: focusedBorderColor),
                              ),
                        ),
                    errorPinTheme: _getPinTheme(isError: true),
                    showCursor: true,
                    onCompleted: (pin) {
                      if (emailOtp != null && pin == emailOtp) {
                        String email = emailController.text.trim();
                        CacheHelper.saveData(
                          key: 'phone',
                          value: fullPhoneNumber,
                        );
                        context.read<OtpCubit>().skipOtpVerification();
                        Constants.showToast(
                          msg: S.of(context).phoneAuthOtpVerifiedSuccess,
                          gravity: ToastGravity.BOTTOM,
                          color: Colors.green,
                        );
                      } else if (emailOtp == null) {
                        Constants.showToast(
                          msg: S.of(context).phoneAuthPleaseSendOtpFirst,
                          gravity: ToastGravity.BOTTOM,
                          color: Colors.orange,
                        );
                        otpController.text = '';
                      } else {
                        hasOtpError = true;
                        Constants.showToast(
                          msg: S.of(context).phoneAuthInvalidOtpTryAgain,
                          gravity: ToastGravity.BOTTOM,
                          color: ColorsManager.deepGold(context),
                        );
                        otpController.text = '';
                        setState(() {});
                      }
                    },
                  ),
                  SizedBox(height: 20.0.h),
                  Center(
                    child: TextButton(
                      onPressed:
                          (canResend || !hasSentOtp) && !isSendingEmailOtp
                          ? () async {
                              if (!formKey.currentState!.validate()) {
                                return;
                              }
                              if (fullPhoneNumber == null ||
                                  fullPhoneNumber!.isEmpty) {
                                Constants.showToast(
                                  msg: S
                                      .of(context)
                                      .phoneAuthPleaseEnterValidPhone,
                                  gravity: ToastGravity.BOTTOM,
                                  color: ColorsManager.deepGold(context),
                                );
                                return;
                              }
                              String email = emailController.text.trim();
                              setState(() {
                                isSendingEmailOtp = true;
                              });
                              CacheHelper.saveData(
                                key: 'gmail',
                                value: email,
                              ).then((value) {
                                log('..................gmail ${value}');
                              });
                              try {
                                final emailService = EmailService();
                                final otp = await emailService.sendOtpEmail(
                                  toEmail: email,
                                  fromName: 'Damarota App',
                                );
                                emailOtp = otp;
                                hasSentOtp = true;
                                startCountdown();
                                Constants.showToast(
                                  msg: S.of(context).phoneAuthOtpSentToEmail,
                                  gravity: ToastGravity.BOTTOM,
                                  color: Colors.green,
                                );
                              } catch (e) {
                                Constants.showToast(
                                  msg: S.of(context).phoneAuthFailedToSendOtp,
                                  gravity: ToastGravity.BOTTOM,
                                  color: Colors.red,
                                );
                                print('Error sending OTP email: $e');
                              } finally {
                                setState(() {
                                  isSendingEmailOtp = false;
                                });
                              }
                            }
                          : null,
                      child: isSendingEmailOtp
                          ? SizedBox(
                              width: 20.w,
                              height: 20.h,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  ColorsManager.deepGold(context),
                                ),
                              ),
                            )
                          : Text(
                              hasSentOtp
                                  ? (canResend
                                        ? S.of(context).phoneAuthResendOtp
                                        : S
                                              .of(context)
                                              .phoneAuthResendInSeconds(
                                                countdown,
                                              ))
                                  : S.of(context).phoneAuthSendOtp,
                              style: TextStyle(
                                color:
                                    (canResend || !hasSentOtp) &&
                                        !isSendingEmailOtp
                                    ? ColorsManager.deepGold(context)
                                    : Colors.grey,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                  if (kDebugMode)
                    Center(
                      child: TextButton(
                        onPressed: () {
                          context.read<OtpCubit>().skipOtpVerification();
                        },
                        child: const Text(
                          '⚠️ Skip OTP (DEBUG ONLY)',
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
