import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/features/alert_search/alert_search_cubit.dart';
import 'package:damarota_new/features/alert_search/alert_search_state.dart';
import 'package:damarota_new/features/home/show_need_login_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

void showAlertSearchSheet(BuildContext context, Map<String, dynamic>? post) {
  if (uId == null) {
    showNeedLoginSheet(context);
    return;
  }
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => BlocProvider(
      create: (_) => AlertSearchCubit()..fetchAlerts(),
      child: _AlertSearchSheet(post: post),
    ),
  );
}

class _AlertSearchSheet extends StatefulWidget {
  final Map<String, dynamic>? post;
  const _AlertSearchSheet({this.post});

  @override
  State<_AlertSearchSheet> createState() => _AlertSearchSheetState();
}

class _AlertSearchSheetState extends State<_AlertSearchSheet> {
  late final TextEditingController _makeCtrl;
  late final TextEditingController _modelCtrl;
  late final TextEditingController _yearCtrl;
  late final TextEditingController _priceCtrl;

  static const _gradient = LinearGradient(
    colors: [Color(0xFFD2B095), Color(0xFFB49076), Color(0xFFA67F62)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  @override
  void initState() {
    super.initState();
    // Pre-fill from post if provided
    final p = widget.post;
    _makeCtrl = TextEditingController(text: p?['carMake'] ?? '');
    _modelCtrl = TextEditingController(text: p?['carModel'] ?? '');
    _yearCtrl = TextEditingController(text: p?['modelYear']?.toString() ?? '');
    // Price defaults to 0 (user fills it)
    _priceCtrl = TextEditingController(text: '');
  }

  @override
  void dispose() {
    _makeCtrl.dispose();
    _modelCtrl.dispose();
    _yearCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AlertSearchCubit, AlertSearchState>(
      listener: (context, state) {
        if (state is AlertSearchCreated) {
          Constants.showToast(msg: 'Alert created successfully');
          context.read<AlertSearchCubit>().fetchAlerts();
        } else if (state is AlertSearchError) {
          Constants.showToast(msg: state.message);
        }
      },
      builder: (context, state) {
        final cubit = context.read<AlertSearchCubit>();

        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.85,
            minChildSize: 0.5,
            maxChildSize: 0.95,
            builder: (context, scroll) {
              return SingleChildScrollView(
                controller: scroll,
                padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Header ──────────────────────────────
                    Center(
                      child: Text(
                        'Create Alert',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Jannah',
                        ),
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Center(
                      child: Text(
                        'Get notified when a matching car is listed',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: ColorsManager.secondaryText(context),
                        ),
                      ),
                    ),
                    SizedBox(height: 20.h),

                    // ── Form ─────────────────────────────────
                    _fieldLabel('Car Make'),
                    SizedBox(height: 6.h),
                    _buildField(_makeCtrl, 'e.g. Toyota', context),
                    SizedBox(height: 12.h),

                    _fieldLabel('Car Model'),
                    SizedBox(height: 6.h),
                    _buildField(_modelCtrl, 'e.g. Camry', context),
                    SizedBox(height: 12.h),

                    _fieldLabel('Model Year'),
                    SizedBox(height: 6.h),
                    _buildField(_yearCtrl, 'e.g. 2025', context,
                        keyboardType: TextInputType.number),
                    SizedBox(height: 12.h),

                    _fieldLabel('Max Price (AED)'),
                    SizedBox(height: 6.h),
                    _buildField(_priceCtrl, 'e.g. 150000', context,
                        keyboardType: TextInputType.number),
                    SizedBox(height: 20.h),

                    // ── Submit ────────────────────────────────
                    if (state is AlertSearchLoading)
                      const Center(child: CircularProgressIndicator())
                    else
                      InkWell(
                        onTap: () {
                          final make = _makeCtrl.text.trim();
                          final model = _modelCtrl.text.trim();
                          final year = int.tryParse(_yearCtrl.text.trim()) ?? 0;
                          final price =
                              double.tryParse(_priceCtrl.text.trim()) ?? 0;
                          if (make.isEmpty ||
                              model.isEmpty ||
                              year == 0 ||
                              price == 0) {
                            Constants.showToast(msg: 'Please fill all fields');
                            return;
                          }
                          cubit.createAlert(
                            carMake: make,
                            carModel: model,
                            modelYear: year,
                            maxPrice: price,
                          );
                        },
                        borderRadius: BorderRadius.circular(12.r),
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          decoration: BoxDecoration(
                            gradient: _gradient,
                            borderRadius: BorderRadius.circular(12.r),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFA67F62).withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.notifications_active_outlined,
                                  color: Colors.black, size: 18),
                              SizedBox(width: 8.w),
                              Text(
                                'Create Alert',
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black,
                                  fontFamily: 'Jannah',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    SizedBox(height: 28.h),

                    // ── My Alerts ─────────────────────────────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'My Alerts',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Jannah',
                          ),
                        ),
                        IconButton(
                          onPressed: () => cubit.fetchAlerts(),
                          icon: const Icon(Icons.refresh_rounded, size: 20),
                          color: const Color(0xFFB49076),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),

                    if (state is AlertSearchLoaded) ...[
                      if (state.alerts.isEmpty)
                        Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 16.h),
                            child: Text(
                              'No alerts yet',
                              style: TextStyle(
                                color: ColorsManager.secondaryText(context),
                                fontSize: 13.sp,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        )
                      else
                        ...state.alerts.map(
                            (alert) => _AlertTile(alert: alert, cubit: cubit)),
                    ] else if (state is AlertSearchLoading)
                      const Center(child: CircularProgressIndicator()),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _fieldLabel(String label) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 13.sp,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).textTheme.bodyLarge?.color,
      ),
    );
  }

  Widget _buildField(
    TextEditingController controller,
    String hint,
    BuildContext context, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: TextStyle(fontSize: 13.sp),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          fontSize: 13.sp,
          color: ColorsManager.secondaryText(context),
          fontStyle: FontStyle.italic,
        ),
        filled: true,
        fillColor: Theme.of(context).scaffoldBackgroundColor,
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide:
              BorderSide(color: const Color(0xFFD2B095).withOpacity(0.6)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide:
              BorderSide(color: const Color(0xFFD2B095).withOpacity(0.6)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: const BorderSide(color: Color(0xFFB49076), width: 1.5),
        ),
      ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  final Map<String, dynamic> alert;
  final AlertSearchCubit cubit;

  const _AlertTile({required this.alert, required this.cubit});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: const Color(0xFFD2B095).withOpacity(0.4),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFA67F62).withOpacity(0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.notifications_active_outlined,
              color: Color(0xFFB49076), size: 20),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${alert['carMake'] ?? ''} ${alert['carModel'] ?? ''}',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Year: ${alert['modelYear']} · Max: AED ${alert['maxPrice']}',
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: ColorsManager.secondaryText(context),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => cubit.deleteAlert(alert['id']?.toString() ?? ''),
            icon: const Icon(Icons.delete_outline_rounded,
                color: Colors.redAccent, size: 20),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}
