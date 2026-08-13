import 'dart:io';
import 'package:damarota_new/features/auth/cubit/auth_state.dart';
import 'package:damarota_new/features/auth/register/domain/register_repo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';




class RegisterCubit extends Cubit<AuthState> {
  final RegisterRepo _registerRepo;
  RegisterCubit(this._registerRepo) : super(const AuthState.initial());

  TextEditingController emailController = TextEditingController();
  TextEditingController otpController = TextEditingController();

  TextEditingController userNameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController phoneNumberController = TextEditingController();
  File? imageProfile;
  File? imageCover;
  File? imageLicense;

  final formKey = GlobalKey<FormState>();
  void emitRegisterStates() async {
    emit(const AuthState.loading());
    final response = await _registerRepo.newRegister(
        email: emailController.text,
        username: userNameController.text,
        password: passwordController.text,
        phoneNumber: phoneNumberController.text,
        imageProfile: imageProfile!,
        imageCover: imageCover!,
        imageLicense: imageLicense!
        );
    response.when(success: (registerResponse) {
      emit(AuthState.success(registerResponse));
    }, failure: (error) {
      emit(AuthState.error(error: error.apiErrorModel.message ?? ''));
    });
  }


    void emitConfirmEmail() async {
    emit(const AuthState.loading());
    final response = await _registerRepo.confirmEmail(
        email: emailController.text,
        );
    response.when(success: (confirmResponse) {
      emit(AuthState.success(confirmResponse));
    }, failure: (error) {
      emit(AuthState.error(error: error.apiErrorModel.message ?? ''));
    });
  }


    void emitConfirmOtp() async {
    emit(const AuthState.loading());
    final response = await _registerRepo.confirmOtp(
        otp: otpController.text,
        );
    response.when(success: (confirmResponse) {
      emit(AuthState.success(confirmResponse));
    }, failure: (error) {
      emit(AuthState.error(error: error.apiErrorModel.message ?? ''));
    });
  }


}