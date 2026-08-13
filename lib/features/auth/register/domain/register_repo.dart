import 'dart:io';
import '../../../../core/networking/api_constants.dart';
import '../../../../core/networking/api_error_handler.dart';
import '../../../../core/networking/api_result/api_result.dart';
import '../../../../core/networking/api_service.dart';
import '../data/confirm_email_model.dart';
import '../data/register_user_model.dart';

class RegisterRepo {
  final ApiService apiService;
  RegisterRepo (this.apiService);


  Future<ApiResult<RegisterUser>> newRegister({
      required String email,
      required String username,
      required String password,
      required String phoneNumber,
      required File imageProfile,
      required File imageCover,
      required File imageLicense,
    })async{
   try{
      var response = await apiService.register
      (
        ApiConstants.tokenBody,
        username, password, email,
        phoneNumber, 'Egypt', 'Subscriber',
        imageProfile, imageCover,
        imageLicense, '10/12/2000');

          return ApiResult.success(response);
    }catch(error){
      return ApiResult.failure(ErrorHandler.handle(error));
    }
  }



  Future<ApiResult<ConfirmEmailModel>> confirmEmail({
      required String email,
    })async{
   try{
      var response = await apiService.confirmEmail
      (
        ApiConstants.tokenBody,
         email,email,
      );
       return ApiResult.success(response);
    }catch(error){
      return ApiResult.failure(ErrorHandler.handle(error));
    }
  }


  Future<ApiResult<ConfirmEmailModel>> confirmOtp({
      required String otp,
    })async{
   try{
      var response = await apiService.confirmOtp
      (
        ApiConstants.tokenBody,
         otp,otp,
      );
       return ApiResult.success(response);
    }catch(error){
      return ApiResult.failure(ErrorHandler.handle(error));
    }
  }



}



