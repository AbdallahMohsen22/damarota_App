import 'dart:io';

import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/features/auth/register/data/register_user_model.dart';
import 'package:damarota_new/features/home/screens/main_screens_of_nav_bar/model/general_notification_response.dart';
import 'package:damarota_new/features/post/model/post_model.dart';
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../features/auth/login/model/UserModel.dart';
import '../../features/auth/register/data/confirm_email_model.dart';
part 'api_service.g.dart';

@RestApi(baseUrl: ApiConstants.apiBaseUrl)
abstract class ApiService {
  factory ApiService(Dio dio, {String baseUrl}) = _ApiService;

  ///login
  // @POST(ApiConstants.login)
  // Future<UserModel> login(
  //     @Body() LoginBody loginBody,
  //     @Header(ApiConstants.tokenTitle) String token ,
  //     @Header(ApiConstants.contentTypeTitle) String contentType
  //     );

  ///register follower
  @POST(ApiConstants.register)
  @MultiPart()
  Future<RegisterUser> register(
    @Header('Authorization') String token,
    @Part(name: 'UserName') String username,
    @Part(name: 'Password') String password,
    @Part(name: 'Email') String email,
    @Part(name: 'PhoneNumber') String phoneNumber,
    @Part(name: 'CountryName') String countryName,
    @Part(name: 'UserType') String userType,
    @Part(name: 'ImageProfile') File imageProfile,
    @Part(name: 'ImageCover') File imageCover,
    @Part(name: 'ImageLicense') File imageLicense,
    @Part(name: 'DateTime') String dateTyme,
  );

  ///confirm email
  @POST('${ApiConstants.confirmEmail}/{email}')
  Future<ConfirmEmailModel> confirmEmail(@Header('Authorization') String token,
      @Path('email') String email, @Part() String emailAddress);

  ///confirm otp
  @GET('${ApiConstants.confirmOtp}{otp}')
  Future<ConfirmEmailModel> confirmOtp(@Header('Authorization') String token,
      @Path('otp') String otp, @Part() String otpp);

  @GET(ApiConstants.getGeneralNotifications)
  Future<GetGeneralNotificationsResponse> getGeneralNotifications(
        @Query('Userid') String userId,
    @Query('isProfile') bool isProfile,
    @Query('page') int page,
    @Query('pageSize') int pageSize,
  );

  @GET(ApiConstants.getUserNotifications)
  Future<GetGeneralNotificationsResponse> getUserNotifications(
    @Query('Userid') String userId,
    @Query('page') int page,
    @Query('pageSize') int pageSize,
  );

  @GET(ApiConstants.getOnePost)
  Future<ListPost> getOnePost(
    @Query('id') int id,
    @Query('UserId') String userId,
  );
}
