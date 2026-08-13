import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/features/post_plate_jobs_form/jobs/job_model.dart';
import 'package:damarota_new/features/post_plate_jobs_form/jobs/jobs_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract class JobsListState {}

class JobsListInitial extends JobsListState {}

class JobsListLoading extends JobsListState {}

class JobsListError extends JobsListState {
  final String message;
  JobsListError(this.message);
}

class JobsListLoaded extends JobsListState {
  final List<JobPost> jobs;
  JobsListLoaded({required this.jobs});
}

class JobsListCubit extends Cubit<JobsListState> {
  JobsListCubit([JobsService? service])
      : _service = service ?? JobsService(),
        super(JobsListInitial());

  final JobsService _service;

  Future<void> fetchAllJobs() async {
    final userId = uId ?? '';
    emit(JobsListLoading());
    try {
      final data = await _service.getAllJobs(userId);
      final result = data['result'];
      if (result == null || result is! List) {
        emit(JobsListLoaded(jobs: []));
        return;
      }
      final list = <JobPost>[];
      for (final item in result) {
        if (item is Map<String, dynamic>) {
          try {
            list.add(JobPost.fromApiMap(item));
          } catch (_) {}
        }
      }
      emit(JobsListLoaded(jobs: list));
    } catch (e) {
      emit(JobsListError(e.toString().replaceFirst('Exception: ', '')));
    }
  }
}
