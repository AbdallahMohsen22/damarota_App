import 'package:damarota_new/core/networking/api_service.dart';
import 'package:damarota_new/core/networking/dio_factory.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'features/auth/cubit/register_cubit.dart';
import 'features/auth/register/cubit/otp_cubit.dart';
import 'features/auth/register/domain/register_repo.dart';




final getIt=GetIt.instance;

void initGetIt (){

  Dio dio = DioFactory.getDio();
  getIt.registerLazySingleton<ApiService>(() => ApiService(dio));
  //login

  //register 
  getIt.registerLazySingleton<RegisterRepo>(() => RegisterRepo(getIt())); 
  getIt.registerLazySingleton<RegisterCubit>(() =>RegisterCubit(getIt()));
  getIt.registerFactory(() => OtpCubit());



}

