import '../model/report_model.dart';

abstract class ReportState {}

class ReportInitial extends ReportState {}

class ReportLoading extends ReportState {}

class ReportSuccess extends ReportState {
  final List<Report> reports;

  ReportSuccess(this.reports);
}

class ReportError extends ReportState {
  final String message;

  ReportError(this.message);
}