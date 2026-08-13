import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/core/widgets/app_text_booton.dart';
import 'package:damarota_new/core/widgets/damarota_logo.dart';
import 'package:damarota_new/features/post_plate_jobs_form/cubit/post_form_state.dart';
import 'package:damarota_new/features/post_plate_jobs_form/plate/cubit/plate_post_form_cubit.dart';
import 'package:damarota_new/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EditPlatePostScreen extends StatefulWidget {
  final int postId;

  const EditPlatePostScreen({super.key, required this.postId});

  @override
  State<EditPlatePostScreen> createState() => _EditPlatePostScreenState();
}

class _EditPlatePostScreenState extends State<EditPlatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _plateCityCtrl;
  late final TextEditingController _plateCodeCtrl;
  late final TextEditingController _plateNumberCtrl;
  late final TextEditingController _priceCtrl;
  bool _initialLoadDone = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _plateCityCtrl = TextEditingController();
    _plateCodeCtrl = TextEditingController();
    _plateNumberCtrl = TextEditingController();
    _priceCtrl = TextEditingController();
    context.read<PlatePostFormCubit>().loadPostForEdit(widget.postId);
  }

  @override
  void dispose() {
    _plateCityCtrl.dispose();
    _plateCodeCtrl.dispose();
    _plateNumberCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  void _syncControllers(PlatePostFormCubit cubit) {
    if (_plateCityCtrl.text != (cubit.plateCity ?? '')) {
      _plateCityCtrl.text = cubit.plateCity ?? '';
    }
    if (_plateCodeCtrl.text != (cubit.plateCode ?? '')) {
      _plateCodeCtrl.text = cubit.plateCode ?? '';
    }
    if (_plateNumberCtrl.text != (cubit.plateNumber ?? '')) {
      _plateNumberCtrl.text = cubit.plateNumber ?? '';
    }
    final priceStr = cubit.sellingPriceNumber?.toString() ?? '';
    if (_priceCtrl.text != priceStr) {
      _priceCtrl.text = priceStr;
    }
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
      body: BlocConsumer<PlatePostFormCubit, PostFormState>(
        listener: (context, state) {
          if (!context.mounted) return;
          final messenger = ScaffoldMessenger.maybeOf(context);
          final navigator = Navigator.maybeOf(context);
          final savedMessage = S.of(context).saved;

          if (state is PostFormDataLoaded && !_initialLoadDone) {
            _initialLoadDone = true;
            final cubit = context.read<PlatePostFormCubit>();
            _syncControllers(cubit);
          }
          if (messenger == null) return;

          if (state is PostFormSuccessState) {
            if (mounted) setState(() => _isSubmitting = false);
            messenger.showSnackBar(
              SnackBar(
                content: Text(savedMessage),
                backgroundColor: Colors.green,
              ),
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
          final cubit = context.read<PlatePostFormCubit>();
          final isLoading = _isSubmitting;
          final loadingData =
              state is PostFormLoadingState && !_initialLoadDone;

          if (loadingData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is PostFormDataLoaded || state is PostFormFieldUpdated) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _syncControllers(cubit);
            });
          }

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Edit Plate Post',
                    style: TextStyles.font20BlackBold(context),
                  ),
                  verticalSpace(20),
                  _buildField(
                    context,
                    label: 'Plate City',
                    controller: _plateCityCtrl,
                    onChanged: cubit.setPlateCity,
                    hint: 'e.g. Riyadh',
                  ),
                  verticalSpace(12),
                  _buildField(
                    context,
                    label: 'Plate Code',
                    controller: _plateCodeCtrl,
                    onChanged: cubit.setPlateCode,
                    hint: 'e.g. A, B',
                  ),
                  verticalSpace(12),
                  _buildField(
                    context,
                    label: 'Plate Number',
                    controller: _plateNumberCtrl,
                    onChanged: cubit.setPlateNumber,
                    hint: 'e.g. 1234',
                    keyboardType: TextInputType.number,
                  ),
                  verticalSpace(12),
                  _buildDropdown(
                    context,
                    label: 'Number Type',
                    value: cubit.numberType,
                    items: const ['|', '||', '|||', '||||', '|||||', 'Other'],
                    onChanged: cubit.setNumberType,
                  ),
                  verticalSpace(12),
                  _buildDropdown(
                    context,
                    label: 'Plate Type',
                    value: cubit.plateType,
                    items: const ['Standard', 'Premium', 'VIP', 'Other'],
                    onChanged: cubit.setPlateType,
                  ),
                  verticalSpace(16),
                  Text(
                    S.of(context).price,
                    style: TextStyles.font14BlackBold(context),
                  ),
                  verticalSpace(8),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _priceCtrl,
                          decoration: InputDecoration(
                            hintText: S.of(context).enterPrice,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (v) {
                            cubit.setSellingPriceNumber(double.tryParse(v));
                            if (v.trim().isNotEmpty) {
                              cubit.setTypingNumder(true);
                              cubit.setAsking(false);
                            }
                          },
                        ),
                      ),
                      horizontalSpace(12),
                      Text('Or', style: TextStyles.font13GrayRegular(context)),
                      horizontalSpace(12),
                      Row(
                        children: [
                          Text('Ask',
                              style: TextStyles.font13GrayRegular(context)),
                          Switch(
                            value: cubit.asking,
                            onChanged: (v) {
                              cubit.setAsking(v);
                              if (v) {
                                cubit.setSellingPriceasking('Ask');
                                cubit.setTypingNumder(false);
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                  verticalSpace(12),
                  Row(
                    children: [
                      Text(
                        'Price negotiation',
                        style: TextStyles.font14BlackBold(context),
                      ),
                      const Spacer(),
                      Switch(
                        value: cubit.priceNegotiation,
                        onChanged: cubit.setPriceNegotiation,
                      ),
                    ],
                  ),
                  verticalSpace(24),
                  AppTextButton(
                    buttonText: isLoading ? '...' : S.of(context).save,
                    textStyle: TextStyles.font14BlackBold(context),
                    onPressed: () {
                      if (isLoading) return;
                      if (_formKey.currentState?.validate() ?? false) {
                        if (cubit.plateCity == null ||
                            cubit.plateCity!.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please enter plate city'),
                            ),
                          );
                          return;
                        }
                        if (cubit.plateNumber == null ||
                            cubit.plateNumber!.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please enter plate number'),
                            ),
                          );
                          return;
                        }
                        cubit.setPlateCity(_plateCityCtrl.text.trim());
                        cubit.setPlateCode(_plateCodeCtrl.text.trim());
                        cubit.setPlateNumber(_plateNumberCtrl.text.trim());
                        cubit.setSellingPriceNumber(
                            double.tryParse(_priceCtrl.text.trim()));
                        setState(() => _isSubmitting = true);
                        cubit.submitUpdate(widget.postId);
                      }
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
          onChanged: (v) => onChanged(v.isEmpty ? null : v),
        ),
      ],
    );
  }

  Widget _buildDropdown(
    BuildContext context, {
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyles.font14BlackBold(context)),
        verticalSpace(4),
        DropdownButtonFormField<String>(
          key: ValueKey(value),
          initialValue: value,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          items: [
            const DropdownMenuItem<String>(value: null, child: Text('—')),
            ...items.map((e) => DropdownMenuItem(value: e, child: Text(e))),
          ],
          onChanged: onChanged,
        ),
      ],
    );
  }
}
