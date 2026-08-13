abstract class AlertSearchState {}

class AlertSearchInitial extends AlertSearchState {}

class AlertSearchLoading extends AlertSearchState {}

class AlertSearchCreated extends AlertSearchState {}

class AlertSearchLoaded extends AlertSearchState {
  final List<Map<String, dynamic>> alerts;
  AlertSearchLoaded(this.alerts);
}

class AlertSearchDeleted extends AlertSearchState {}

class AlertSearchError extends AlertSearchState {
  final String message;
  AlertSearchError(this.message);
}
