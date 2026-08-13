// agreements_state.dart

part of 'agreements_cubit.dart';

abstract class AgreementsState extends Equatable {
  const AgreementsState();

  @override
  List<Object?> get props => [];
}

class AgreementsInitial extends AgreementsState {}

class AgreementsLoading extends AgreementsState {}

class AgreementsLoaded extends AgreementsState {
  final UserAgreementModel agreement;

  const AgreementsLoaded(this.agreement);

  @override
  List<Object?> get props => [agreement];
}

class AgreementsReceiptSubmitted extends AgreementsState {}

class AgreementsError extends AgreementsState {
  final String message;

  const AgreementsError(this.message);

  @override
  List<Object?> get props => [message];
}
