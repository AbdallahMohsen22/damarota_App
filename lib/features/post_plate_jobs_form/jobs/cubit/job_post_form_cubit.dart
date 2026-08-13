import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/features/post_plate_jobs_form/cubit/post_form_state.dart';
import 'package:damarota_new/features/post_plate_jobs_form/jobs/job_post_create_dto.dart';
import 'package:damarota_new/features/post_plate_jobs_form/jobs/jobs_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Cubit for add job post form.
class JobPostFormCubit extends Cubit<PostFormState> {
  JobPostFormCubit([JobsService? service])
      : _service = service ?? JobsService(),
        super(PostFormInitialState());

  final JobsService _service;

  String? jobTitle;
  String? description;
  num? salary;

  void setJobTitle(String? v) {
    jobTitle = v;
    emit(PostFormFieldUpdated());
  }

  void setDescription(String? v) {
    description = v;
    emit(PostFormFieldUpdated());
  }

  void setSalary(num? v) {
    salary = v;
    emit(PostFormFieldUpdated());
  }

  JobPostCreateDTO toDto() {
    return JobPostCreateDTO(
      userId: uId,
      jobTitle: jobTitle?.trim().isEmpty == true ? null : jobTitle?.trim(),
      description: description?.trim().isEmpty == true ? null : description?.trim(),
      salary: salary,
    );
  }

  Future<void> submitAdd() async {
    if (uId == null) {
      emit(PostFormErrorState(errorMessage: 'User not logged in'));
      return;
    }
    emit(PostFormLoadingState());
    try {
      await _service.addJob(toDto());
      emit(PostFormSuccessState());
    } catch (e) {
      final msg = _errorMessage(e, fallback: 'Failed to add job');
      emit(PostFormErrorState(errorMessage: msg));
    }
  }

  static String _errorMessage(Object e, {required String fallback}) {
    if (e is DioException) {
      final res = e.response;
      if (res != null) {
        final data = res.data;
        if (data is Map && data['message'] != null) {
          return data['message'].toString();
        }
        if (data is Map && data['Message'] != null) {
          return data['Message'].toString();
        }
        return '${res.statusCode ?? ''} ${res.statusMessage ?? fallback}';
      }
      return e.message ?? fallback;
    }
    if (e is Exception) {
      return e.toString().replaceFirst('Exception: ', '');
    }
    return fallback;
  }
}
