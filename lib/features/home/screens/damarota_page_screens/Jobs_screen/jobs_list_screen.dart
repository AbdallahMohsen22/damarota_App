import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/core/widgets/damarota_logo.dart';
import 'package:damarota_new/features/home/cubit/app_cubit/app_cubit.dart';
import 'package:damarota_new/features/post_plate_jobs_form/jobs/cubit/jobs_list_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'widgets/job_post_card.dart';

class JobsListScreen extends StatelessWidget {
  const JobsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => JobsListCubit()..fetchAllJobs(),
      child: const _JobsListContent(),
    );
  }
}

class _JobsListContent extends StatelessWidget {
  const _JobsListContent();

  @override
  Widget build(BuildContext context) {
    final appCubit = AppCubit.get(context);

    return Scaffold(
      appBar: AppBar(
        title: const DamarotaAppBarLogo(),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              'Jobs',
              style: TextStyles.font18BlackBold(context),
            ),
          )
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<JobsListCubit, JobsListState>(
          builder: (context, state) {
            if (state is JobsListLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is JobsListError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        state.message,
                        textAlign: TextAlign.center,
                        style: TextStyles.font14BlackBold(context),
                      ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: () {
                          context.read<JobsListCubit>().fetchAllJobs();
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              );
            }
            if (state is JobsListLoaded) {
              final jobs = state.jobs;
              if (jobs.isEmpty) {
                return Center(
                  child: Text(
                    'No jobs yet',
                    style: TextStyles.font16BlackBold(context),
                  ),
                );
              }
              return ListView.builder(
                controller: appCubit.scrollController,
                itemCount: jobs.length,
                itemBuilder: (context, index) {
                  return JobPostCard(job: jobs[index]);
                },
              );
            }
            return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }
}
