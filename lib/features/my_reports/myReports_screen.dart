import 'package:damarota_new/core/shared_constants.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theming/styles.dart';
import 'cuibt/my_report_cuibt.dart';
import 'cuibt/my_report_state.dart';

class MyReportScreen extends StatelessWidget {
  const MyReportScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ReportCubit()..getReports(uId!),
      child: SafeArea(
        child: BlocConsumer<ReportCubit, ReportState>(
          listener: (context, state) {
            if (state is ReportError) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            if (state is ReportLoading) {
              return const Center(child: CupertinoActivityIndicator());
            } else if (state is ReportSuccess) {
              final reports = state.reports;
              if (state.reports.isEmpty) {
                // Show "No posts found" message when the list is empty
                return Center(
                  child: Text(
                    "No reports found",
                    style: TextStyles.font13BlackBold(context),
                  ),
                );
              }
              return ListView.builder(
                itemCount: reports.length,
                itemBuilder: (context, index) {
                  final report = reports[index];

                  return Card(
                    elevation: 0,
                    margin: const EdgeInsets.all(8.0),
                    child: ListTile(
                      title: Text(
                        report.title!,
                        style: TextStyles.font18BlackBold(context),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Reported by: ${report.userName}',
                              style: TextStyles.font13BlackBold(context)),
                          //Text('WhatsApp: ${report.whatsAppNumber}'),

                          const SizedBox(height: 8.0),
                          ...report.postuser!.map((user) => Text(
                              'Owner of the post: ${user.firstName} ${user.lastName}',
                              style: TextStyles.font10BlackBold(context))),
                        ],
                      ),
                    ),
                  );
                },
              );
            } else {
              return const Center(child: Text('No reports found.'));
            }
          },
        ),
      ),
    );
  }
}
