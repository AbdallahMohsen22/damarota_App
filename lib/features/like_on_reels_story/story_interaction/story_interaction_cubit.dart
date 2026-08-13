import 'dart:ui';
import 'package:bloc/bloc.dart';
import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:dio/dio.dart';
import '../../stories/model/stories_model.dart';

part 'story_interaction_state.dart';

class StoryInteractionCubit extends Cubit<StoryInteractionState> {
  final Dio dio;
  final StoryDetails story;

  int currentCallCount;
  int currentShareCount;
  int currentWhatsAppCount;

  StoryInteractionCubit(this.dio, this.story)
      : currentCallCount = story.countCall,
        currentShareCount = story.countShare,
        currentWhatsAppCount = story.countWhatsApp,
        super(StoryInteractionInitial());

  Future<void> addCall({required String userId, required int postId}) async {
    await _sendInteraction(
      endpoint: 'AddCallOnStory',
      userId: userId,
      postId: postId,
      interactionType: StoryInteractionType.call,
      onSuccess: () {
        currentCallCount++;
      },
    );
  }

  Future<void> addShare({required String userId, required int postId}) async {
    await _sendInteraction(
      endpoint: 'AddShareOnStory',
      userId: userId,
      postId: postId,
      interactionType: StoryInteractionType.share,
      onSuccess: () {
        currentShareCount++;
      },
    );
  }

  Future<void> addWhatsApp({required String userId, required int postId}) async {
    await _sendInteraction(
      endpoint: 'AddWhatsAppOnStory',
      userId: userId,
      postId: postId,
      interactionType: StoryInteractionType.whatsapp,
      onSuccess: () {
        currentWhatsAppCount++;
      },
    );
  }

  Future<void> _sendInteraction({
    required String endpoint,
    required String userId,
    required int postId,
    required StoryInteractionType interactionType,
    required VoidCallback onSuccess,
  }) async {
    emit(StoryInteractionLoading(interactionType));

    try {
      final formData = FormData.fromMap({
        'UserId': userId,
        'PostId': postId,
      });

      final response = await dio.post(
        '${ApiConstants.apiBaseUrl}ReelsAndStories/$endpoint',
        data: formData,
      );

      final message = response.data['message'] ?? 'Done';

      onSuccess();

      emit(StoryInteractionSuccess(interactionType, message));
    } catch (e) {
      emit(StoryInteractionError(
        interactionType,
        'حدث خطأ أثناء العملية: ${e is DioError ? (e.response?.data != null ? e.response!.data["message"] : e.message) : e.toString()}',
      ));
    }
  }
}


