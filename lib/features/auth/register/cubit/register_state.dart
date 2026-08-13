part of 'register_cubit.dart';

abstract class RegisterStates {}

class RegisterInitial extends RegisterStates {}

class RegisterFollowerLoadingState extends RegisterStates {}

class RegisterFollowerSuccessState extends RegisterStates {}

class RegisterFollowerFailedState extends RegisterStates {
  final String errorMessage;

  RegisterFollowerFailedState({required this.errorMessage});

}


class RegisterSubscriberLoadingState extends RegisterStates {}

class RegisterSubscriberSuccessState extends RegisterStates {}

class RegisterSubscriberFailedState extends RegisterStates {
  final String errorMessage;

  RegisterSubscriberFailedState({required this.errorMessage});

}

class RegisterStateUpdate extends RegisterStates {

}

class RegisterCountriesLoaded extends RegisterStates {}
class RegisterStatesLoaded extends RegisterStates {}

