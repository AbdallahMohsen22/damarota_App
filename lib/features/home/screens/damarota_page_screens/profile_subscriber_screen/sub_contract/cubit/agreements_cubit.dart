// agreements_cubit.dart
import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import '../../../../../../../core/networking/api_constants.dart';
import '../model/user_agreement_model.dart';
part 'agreements_state.dart';

// كيوت لإدارة الاتفاقيات
class AgreementsCubit extends Cubit<AgreementsState> {
  final Dio dio;
  AgreementsCubit({required this.dio}) : super(AgreementsInitial());

  final String baseUrl = '${ApiConstants.apiBaseUrl}Profile/Profile/';

  // تحميل حالة الاتفاقيات من السيرفر
  Future<void> fetchAgreementsStatus(String userId) async {
    emit(AgreementsLoading());
    try {
      final response = await dio.get(
        '${baseUrl}GetAgreeementsStatus',
      );

      final data = response.data;
      final agreement = UserAgreementModel.fromJson(data);
      emit(AgreementsLoaded(agreement));
    } on DioException catch (e) {
      // معالجة حالة 404 - لا يوجد عقد/سند، إنشاء واحد جديد
      if (e.response?.statusCode == 404) {
        // إنشاء عقد/سند جديد بحالة NotStarted
        final newAgreement = UserAgreementModel(
          contractStatus: null, // NotStarted
          receiptStatus: null, // NotStarted
          paymentMethod: null,
          selectedPackage: null,
        );
        emit(AgreementsLoaded(newAgreement));
      } else {
        emit(AgreementsError(
            'Failed to load agreements status: ${e.toString()}'));
      }
    } catch (e) {
      emit(
          AgreementsError('Failed to load agreements status: ${e.toString()}'));
    }
  }

  // إرسال موافقة العقد (Contract)
  Future<void> submitContract(String userId) async {
    emit(AgreementsLoading());
    try {
      final response = await dio.post(
        '${baseUrl}SubmitContractAgreement',
        queryParameters: {'userId': userId},
        options: Options(
          headers: {
            ApiConstants.tokenTitle: ApiConstants.tokenBody,
            'Content-Type': 'application/json',
          },
        ),
      );
      print("submitContract response.data=====>>> ${response.data}");
      if (response.statusCode == 200) {
        // بعد الإرسال يعاد تحميل الحالة لعرض التحديث
        await fetchAgreementsStatus(userId);
      } else {
        emit(AgreementsError('Failed to submit contract agreement'));
      }
    } catch (e) {
      emit(AgreementsError(
          'Failed to submit contract agreement: ${e.toString()}'));
    }
  }

  // إرسال موافقة الفاتورة (Receipt) مع طريقة الدفع والحزمة المختارة
  Future<void> submitReceipt(
    String userId,
    String paymentMethod,
    String selectedPackage,
  ) async {
    emit(AgreementsLoading());
    try {
      print("userId=====>>> $userId");
      log("userId=====>>> $userId");
      final response = await dio.post(
        '${baseUrl}SubmitReceiptAgreement',
        queryParameters: {
          'userId': userId,
          'paymentMethod': paymentMethod,
          'selectedPackage': selectedPackage,
         
        },
        options: Options(
          headers: {
            ApiConstants.tokenTitle: ApiConstants.tokenBody,
            'Content-Type': 'application/json',
          },
        ),
      );
      print("submitReceipt response.data=====>>> ${response.data}");
      if (response.statusCode == 200) {
        // إعادة تحميل الحالة بعد الإرسال
        await fetchAgreementsStatus(userId);
      } else {
        emit(AgreementsError('Failed to submit receipt agreement'));
      }
    } catch (e) {
      emit(AgreementsError(
          'Failed to submit receipt agreement: ${e.toString()}'));
    }
  }

  Future<void> submitReceiptAndContractRegistration(
    String userId,
    String paymentMethod,
    String selectedPackage,
  ) async {
    final response = await dio.post(
        '${baseUrl}SubmitContractAgreement',
        queryParameters: {'userId': userId},
        options: Options(
          headers: {
            ApiConstants.tokenTitle: ApiConstants.tokenBody,
            'Content-Type': 'application/json',
          },
        ),
      );
      print("submitContractAndReceipt response.data=====>>> ${response.data}");
     final response2 = await dio.post(
        '${baseUrl}SubmitReceiptAgreement',
        queryParameters: {
          'userId': userId,
           'paymentMethod': paymentMethod,
           'selectedPackage': selectedPackage,
        },
        options: Options(
          headers: {
            ApiConstants.tokenTitle: ApiConstants.tokenBody,
            'Content-Type': 'application/json',
          },
        ),
      );
      print("submitReceiptAndContractRegistration response2.data=====>>> ${response2.data}");

  }


}
