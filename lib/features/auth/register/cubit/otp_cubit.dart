import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'otp_state.dart';

class OtpCubit extends Cubit<OtpState> {
  OtpCubit() : super(OtpInitial());

  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  String? _verificationId;
  int? _resendToken;

  // 🔒 متغيرات تتبع المحاولات
  int otpAttempts = 0;
  DateTime? lastAttemptTime;
  static const int maxOtpAttempts = 5; // ⚠️ يمكنك تعديل هذا الرقم حسب الحاجة

  /// ✅ التحقق من عدد المحاولات قبل إرسال OTP
  void _checkOtpAttemptLimit() {
    final now = DateTime.now();

    if (lastAttemptTime == null ||
        now.difference(lastAttemptTime!) > const Duration(minutes: 1)) {
      print("🔄 [OTP] Resetting attempts counter (1 minute passed)");
      otpAttempts = 0;
    }

    if (otpAttempts >= maxOtpAttempts) {
      print("❌ [OTP] Max attempts exceeded: $otpAttempts/$maxOtpAttempts");
      throw Exception("Too many OTP requests. Please try again later.");
    }

    otpAttempts++;
    lastAttemptTime = now;
    print("📊 [OTP] Attempts counter: $otpAttempts/$maxOtpAttempts");
  }

  Future<void> sendOtp(String fullPhoneNumber, {bool isResend = false}) async {
    try {
      // ❗ التحقق من حد المحاولات
      _checkOtpAttemptLimit();

      print("📱 [OTP] إرسال OTP إلى الرقم: $fullPhoneNumber");
      print("📱 [OTP] Is Resend: $isResend");
      print("📱 [OTP] Attempts: $otpAttempts/$maxOtpAttempts");

      emit(OtpLoading());

      await _firebaseAuth.verifyPhoneNumber(
        phoneNumber: fullPhoneNumber,
        forceResendingToken: isResend ? _resendToken : null,
        verificationCompleted: (PhoneAuthCredential credential) async {
          print("✅ [OTP] Auto-verification completed");
          await _firebaseAuth.signInWithCredential(credential);
          print("✅ [OTP] User signed in successfully");
          if (!isClosed) emit(OtpVerified());
        },
        verificationFailed: (FirebaseAuthException e) {
          print("❌ [OTP] Verification Failed:");
          print("   Error Code: ${e.code}");
          print("   Error Message: ${e.message}");
          print("   Stack Trace: ${e.stackTrace}");

          String message = 'حدث خطأ أثناء التحقق';

          if (e.code == 'invalid-phone-number') {
            message = 'رقم الهاتف غير صحيح';
            print("❌ [OTP] Invalid phone number error");
            emit(OtpError(message));
          } else if (e.code == 'quota-exceeded') {
            print("❌ [OTP] Quota exceeded - Max attempts reached");
            emit(OtpMaxAttemptsExceeded());
          } else if (e.code == 'session-expired') {
            print("❌ [OTP] Session expired");
            emit(OtpExpired());
          } else {
            print("❌ [OTP] Unknown error: ${e.code}");
            emit(OtpError(e.message ?? message));
          }
        },
        codeSent: (String verificationId, int? resendToken) {
          print("✅ [OTP] Code sent successfully");
          print("   Verification ID: $verificationId");
          print(
              "   Resend Token: ${resendToken != null ? 'Available' : 'Not available'}");
          _verificationId = verificationId;
          _resendToken = resendToken;
          if (!isClosed) emit(OtpCodeSent(verificationId));
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          print("⏱️ [OTP] Auto-retrieval timeout");
          print("   Verification ID: $verificationId");
          if (!isClosed) emit(OtpExpired());
        },
      );
    } catch (e, stackTrace) {
      print("❌ [OTP] Exception in sendOtp:");
      print("   Error: $e");
      print("   Stack Trace: $stackTrace");

      if (e.toString().contains("Too many OTP requests")) {
        print("❌ [OTP] Too many OTP requests - Max attempts exceeded");
        emit(OtpMaxAttemptsExceeded());
      } else {
        print("❌ [OTP] General error: $e");
        emit(OtpError("فشل في إرسال الكود: $e"));
      }
    }
  }

  Future<void> verifyOtp({required String otp}) async {
    try {
      print("🔐 [OTP] Verifying OTP...");
      print("   OTP Length: ${otp.length}");
      print("   Verification ID: ${_verificationId ?? 'NULL'}");

      if (_verificationId == null) {
        print("❌ [OTP] Verification ID is missing!");
        emit(OtpError("Verification ID is missing"));
        return;
      }

      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: otp,
      );

      print("🔐 [OTP] Credential created, signing in...");
      await _firebaseAuth.signInWithCredential(credential);
      print("✅ [OTP] OTP verified successfully!");

      emit(OtpVerified());
    } on FirebaseAuthException catch (e, stackTrace) {
      print("❌ [OTP] FirebaseAuthException in verifyOtp:");
      print("   Error Code: ${e.code}");
      print("   Error Message: ${e.message}");
      print("   Stack Trace: $stackTrace");

      if (e.code == 'invalid-verification-code') {
        print("❌ [OTP] Invalid verification code entered");
        emit(OtpCodeInvalid());
      } else {
        print("❌ [OTP] Other Firebase error: ${e.code}");
        emit(OtpError("فشل في التحقق من الكود: ${e.message}"));
      }
    } catch (e, stackTrace) {
      print("❌ [OTP] General exception in verifyOtp:");
      print("   Error: $e");
      print("   Stack Trace: $stackTrace");
      emit(OtpError("فشل في التحقق من الكود"));
    }
  }

  /// تخطي التحقق من OTP - السماح بأي OTP (للتطوير/الاختبار)
  void skipOtpVerification() {
    print("⚠️ [OTP] Skipping OTP verification - allowing any OTP");
    emit(OtpVerified());
  }
}

// import 'dart:async';
//
// import 'package:damarota_new/core/cache_helper.dart';
// import 'package:damarota_new/core/shared_constants.dart';
// import 'package:damarota_new/features/auth/register/cubit/register_cubit.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
//
// part 'otp_state.dart';
//
// class OtpCubit extends Cubit<OtpState> {
//   OtpCubit() : super(OtpInitial());
//
//   final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
//
//   String? _verificationId;
//   int? _resendToken;
//
//   // 🔒 متغيرات تتبع المحاولات
//   int otpAttempts = 0;
//   DateTime? lastAttemptTime;
//   static const int maxOtpAttempts = 5; // ⚠️ يمكنك تعديل هذا الرقم حسب الحاجة
//
//   /// ✅ التحقق من عدد المحاولات قبل إرسال OTP
//   void _checkOtpAttemptLimit() {
//     final now = DateTime.now();
//
//     if (lastAttemptTime == null ||
//         now.difference(lastAttemptTime!) > const Duration(minutes: 1)) {
//       otpAttempts = 0;
//     }
//
//     if (otpAttempts >= maxOtpAttempts) {
//       throw Exception("Too many OTP requests. Please try again later.");
//     }
//
//     otpAttempts++;
//     lastAttemptTime = now;
//   }
//
//   Future<void> sendOtp(String fullPhoneNumber, {bool isResend = false}) async {
//
//
//
//
//     print("إرسال OTP إلى الرقم: $fullPhoneNumber");
//
//
//
//   }
//
//   Future<void> verifyOtp({required String otp}) async {
//
//     emit(OtpVerified());
//
//   }
// }
