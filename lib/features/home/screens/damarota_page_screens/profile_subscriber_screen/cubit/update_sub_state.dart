part of 'update_sub_cubit.dart';

@immutable
sealed class UpdateSubState {}

final class UpdateSubInitial extends UpdateSubState {}

abstract class ProfileState {}

class ProfileInitial extends UpdateSubState {}

class ProfileLoading extends UpdateSubState {}

class ProfileLoaded extends UpdateSubState {
  final String name;
  ProfileLoaded(this.name);
}
class ProfileSuccessState extends UpdateSubState {}
class UpdateSubSuccessState extends UpdateSubState {}
class UpdateSubErrorState extends UpdateSubState {
  final String error;
  UpdateSubErrorState({required this.error});
}



class ProfileError extends UpdateSubState {
  final String errorMessage;
  ProfileError({required this.errorMessage});
}

class ProfileUpdated extends UpdateSubState {
  ProfileUpdated();
}
class ProfileStateUpdate extends UpdateSubState {

}