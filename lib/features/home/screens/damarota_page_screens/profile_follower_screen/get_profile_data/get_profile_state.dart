import 'model/profile_model.dart';

abstract class GetProfileState {}

class GetProfileInitial extends GetProfileState {}

class GetProfileLoading extends GetProfileState {}

class GetProfileLoaded extends GetProfileState {
  final UserProfile profile;

  GetProfileLoaded(this.profile);
}

class GetProfileError extends GetProfileState {
  final String error;

  GetProfileError(this.error);
}