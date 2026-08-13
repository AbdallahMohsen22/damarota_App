import 'package:flutter/material.dart';

@immutable
abstract class AccountState {}

class AccountInitial extends AccountState {}

class AccountDeletingState extends AccountState {}

class AccountDeletedState extends AccountState {}

class AccountDeleteFailedState extends AccountState {
  final String error;
  AccountDeleteFailedState(this.error);
}
