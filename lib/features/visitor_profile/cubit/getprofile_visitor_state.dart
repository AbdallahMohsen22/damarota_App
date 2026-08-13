
import '../../home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/model/profile_model.dart';

abstract class GetProfileVisitorState {}

class GetProfileInitial extends GetProfileVisitorState {}

class GetProfileLoading extends GetProfileVisitorState {}

class GetProfileLoaded extends GetProfileVisitorState {
  final UserProfile profile;

  GetProfileLoaded(this.profile);
}

class GetProfileError extends GetProfileVisitorState {
  final String error;

  GetProfileError(this.error);
}