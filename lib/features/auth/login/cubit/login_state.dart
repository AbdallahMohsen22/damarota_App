part of 'login_cubit.dart';

abstract class LoginState {}

class LoginInitial extends LoginState {}

class LoginfollowerLoadingState extends LoginState {}

class LoginfollowerSuccessState extends LoginState {}

class LoginfollowerFailedState extends LoginState {
  final String errorMessage;

  LoginfollowerFailedState({required this.errorMessage});

}
class LoginEmailNotConfirmedState extends LoginState {}
// class LoginSubscriberInitial extends LoginState {}

class LoginSubscriberLoadingState extends LoginState {}

class LoginSubscriberSuccessState extends LoginState {}

class LoginSubscriberFailedState extends LoginState {
  final String errorMessage;

  LoginSubscriberFailedState({required this.errorMessage});

}