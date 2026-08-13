part of 'otp_cubit.dart';

abstract class OtpState {}

class OtpInitial extends OtpState {}

class OtpLoading extends OtpState {}

class OtpCodeSent extends OtpState {
  final String verificationId;

  OtpCodeSent(this.verificationId);
}

class OtpVerified extends OtpState {}

class OtpError extends OtpState {
  final String message;

  OtpError(this.message);
}
class OtpCodeInvalid extends OtpState {}
class OtpExpired extends OtpState {}
class OtpMaxAttemptsExceeded extends OtpState {}