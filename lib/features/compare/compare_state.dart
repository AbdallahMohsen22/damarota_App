abstract class CompareState {}

class CompareInitial extends CompareState {}

class CompareSearchLoading extends CompareState {}

class CompareSearchLoaded extends CompareState {
  final List<dynamic> results;
  CompareSearchLoaded(this.results);
}

class CompareCarSelected extends CompareState {
  final dynamic car1;
  final dynamic car2;
  CompareCarSelected({this.car1, this.car2});
}

class CompareLoading extends CompareState {}

class CompareLoaded extends CompareState {
  final Map<String, dynamic> car1;
  final Map<String, dynamic> car2;
  CompareLoaded({required this.car1, required this.car2});
}

class CompareError extends CompareState {
  final String message;
  CompareError(this.message);
}
