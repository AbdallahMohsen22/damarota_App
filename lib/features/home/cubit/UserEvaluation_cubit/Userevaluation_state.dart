// الحالة الأساسية
abstract class UserEvaluationState {}

class UserEvaluationInitial extends UserEvaluationState {}

class UserEvaluationLoading extends UserEvaluationState {}

class UserEvaluationLoaded extends UserEvaluationState {
  final int evaluation;
  UserEvaluationLoaded(this.evaluation);
}

class UserEvaluationError extends UserEvaluationState {
  final String message;
  UserEvaluationError(this.message);
}
