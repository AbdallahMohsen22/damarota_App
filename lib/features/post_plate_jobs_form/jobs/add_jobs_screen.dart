import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/core/widgets/app_text_booton.dart';
import 'package:damarota_new/core/widgets/damarota_logo.dart';
import 'package:damarota_new/features/post_plate_jobs_form/cubit/post_form_state.dart';
import 'package:damarota_new/features/post_plate_jobs_form/jobs/cubit/job_post_form_cubit.dart';
import 'package:damarota_new/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AddJobsScreen extends StatelessWidget {
  const AddJobsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => JobPostFormCubit(),
      child: const _AddJobsView(),
    );
  }
}

class _AddJobsView extends StatefulWidget {
  const _AddJobsView();

  @override
  State<_AddJobsView> createState() => _AddJobsViewState();
}

class _AddJobsViewState extends State<_AddJobsView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _jobTitleCtrl;
  late final TextEditingController _descriptionCtrl;
  late final TextEditingController _salaryCtrl;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _jobTitleCtrl = TextEditingController();
    _descriptionCtrl = TextEditingController();
    _salaryCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _jobTitleCtrl.dispose();
    _descriptionCtrl.dispose();
    _salaryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const DamarotaAppBarLogo(),
        centerTitle: false,
      ),
      body: BlocConsumer<JobPostFormCubit, PostFormState>(
        listener: (context, state) {
          if (!context.mounted) return;
          final messenger = ScaffoldMessenger.maybeOf(context);
          final navigator = Navigator.maybeOf(context);
          if (messenger == null) return;

          if (state is PostFormSuccessState) {
            if (mounted) setState(() => _isSubmitting = false);
            Constants.showToast(
              msg: "Job post added successfully",
              color: ColorsManager.deepGold(context),
            );
            navigator?.pop(true);
          }
          if (state is PostFormErrorState) {
            if (mounted) setState(() => _isSubmitting = false);
            messenger.showSnackBar(
              SnackBar(
                content: Text(state.errorMessage),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          final cubit = context.read<JobPostFormCubit>();
          final isLoading = _isSubmitting;

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    S.of(context).addJobsPost,
                    style: TextStyles.font20BlackBold(context),
                  ),
                  verticalSpace(20),
                  _buildField(
                    context,
                    label: 'Job Title',
                    controller: _jobTitleCtrl,
                    onChanged: cubit.setJobTitle,
                    hint: 'e.g. Software Engineer',
                  ),
                  verticalSpace(12),
                  _buildField(
                    context,
                    label: 'Description',
                    controller: _descriptionCtrl,
                    onChanged: cubit.setDescription,
                    hint: 'Describe the job role and requirements',
                    maxLines: 4,
                  ),
                  verticalSpace(12),
                  _buildField(
                    context,
                    label: 'Salary',
                    controller: _salaryCtrl,
                    onChanged: (v) {
                      final num? n = num.tryParse(v ?? '');
                      cubit.setSalary(n);
                    },
                    hint: 'e.g. 5000',
                    keyboardType: TextInputType.number,
                  ),
                  verticalSpace(24),
                  AppTextButton(
                    buttonText: isLoading ? '...' : S.of(context).save,
                    textStyle: TextStyles.font14BlackBold(context),
                    onPressed: () {
                      if (isLoading) return;
                      cubit.setJobTitle(_jobTitleCtrl.text.trim());
                      cubit.setDescription(_descriptionCtrl.text.trim());
                      cubit.setSalary(num.tryParse(_salaryCtrl.text.trim()));
                      if (cubit.jobTitle == null || cubit.jobTitle!.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please enter job title')),
                        );
                        return;
                      }
                      setState(() => _isSubmitting = true);
                      cubit.submitAdd();
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildField(
    BuildContext context, {
    required String label,
    required TextEditingController controller,
    required ValueChanged<String?> onChanged,
    String? hint,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyles.font14BlackBold(context)),
        verticalSpace(4),
        TextFormField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          keyboardType: keyboardType,
          maxLines: maxLines,
          onChanged: (v) => onChanged(v.isEmpty ? null : v),
        ),
      ],
    );
  }
}
