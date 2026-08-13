import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../../../core/networking/api_constants.dart';
import '../../../reels/model/reels_model.dart';


part 'reel_interaction_state.dart';

class ReelInteractionCubit extends Cubit<ReelInteractionState> {
  final Dio dio;
  final ReelDetails reel;

  int currentCallCount;
  int currentShareCount;
  int currentWhatsAppCount;

  ReelInteractionCubit(this.dio, this.reel)
      : currentCallCount = reel.countCall ?? 0,
        currentShareCount = reel.countShare ?? 0,
        currentWhatsAppCount = reel.countWhatsApp ?? 0,
        super(ReelInteractionInitial());

  Future<void> addCall({required String userId, required int postId}) async {
    await _sendInteraction(
      endpoint: 'AddCallOnStory',
      userId: userId,
      postId: postId,
      interactionType: ReelInteractionType.call,
      onSuccess: () => currentCallCount++,
    );
  }

  Future<void> addShare({required String userId, required int postId}) async {
    await _sendInteraction(
      endpoint: 'AddShareOnStory',
      userId: userId,
      postId: postId,
      interactionType: ReelInteractionType.share,
      onSuccess: () => currentShareCount++,
    );
  }

  Future<void> addWhatsApp({required String userId, required int postId}) async {
    await _sendInteraction(
      endpoint: 'AddWhatsAppOnStory',
      userId: userId,
      postId: postId,
      interactionType: ReelInteractionType.whatsapp,
      onSuccess: () => currentWhatsAppCount++,
    );
  }

  Future<void> _sendInteraction({
    required String endpoint,
    required String userId,
    required int postId,
    required ReelInteractionType interactionType,
    required VoidCallback onSuccess,
  }) async {
    emit(ReelInteractionLoading(interactionType));

    try {
      final formData = FormData.fromMap({
        'UserId': userId,
        'PostId': postId,
      });

      final response = await dio.post(
        '${ApiConstants.apiBaseUrl}ReelsAndStories/$endpoint',
        data: formData,
      );

      final message = response.data['message'] ?? 'تمت العملية بنجاح';

      onSuccess();

      emit(ReelInteractionSuccess(interactionType, message));
    } catch (e) {
      emit(ReelInteractionError(
        interactionType,
        'حدث خطأ أثناء العملية: ${e is DioError ? (e.response?.data != null ? e.response!.data["message"] : e.message) : e.toString()}',
      ));
    }
  }
}
