import 'package:flutter/foundation.dart';

@immutable
abstract class ConfirmationWaitingState {}

class ConfirmationInitial extends ConfirmationWaitingState {}

class ConfirmationLoading extends ConfirmationWaitingState {}

class ConfirmationEmailUnconfirmed extends ConfirmationWaitingState {}

class ConfirmationEmailConfirmed extends ConfirmationWaitingState {}

class ConfirmationError extends ConfirmationWaitingState {
  final String? message;
  ConfirmationError([this.message]);
}