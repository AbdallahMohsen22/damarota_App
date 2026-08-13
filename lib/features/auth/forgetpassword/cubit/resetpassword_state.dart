abstract class ResetPasswordState {}

class ResetPasswordInitial extends ResetPasswordState {}

class ResetPasswordLoading extends ResetPasswordState {}

class ResetPasswordCheckSuccess extends ResetPasswordState {
  final String? userName;

  ResetPasswordCheckSuccess({this.userName});
}
class ResetPasswordCheckFailure extends ResetPasswordState {
  final String message;
  ResetPasswordCheckFailure(this.message);
}

class ResetPasswordUpdateSuccess extends ResetPasswordState {}

class ResetPasswordUpdateFailure extends ResetPasswordState {
  final String message;
  ResetPasswordUpdateFailure(this.message);
}
