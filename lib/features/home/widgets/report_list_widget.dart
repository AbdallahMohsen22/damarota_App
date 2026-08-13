import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:dio/dio.dart';

import '../../../../core/theming/colors.dart';
import '../../../../core/theming/styles.dart';
import '../../../../core/networking/api_constants.dart';
import '../../../../core/shared_constants.dart';
import '../../../../core/theming/gradientscolor.dart';

class ReportListWidget extends StatefulWidget {
  final int postId;
  final VoidCallback? onReportSent;

  const ReportListWidget({
    Key? key,
    required this.postId,
    this.onReportSent,
  }) : super(key: key);

  @override
  State<ReportListWidget> createState() => _ReportListWidgetState();
}

class _ReportListWidgetState extends State<ReportListWidget> {
  String? _selectedReport;
  bool _isSending = false;

  final List<_ReportOption> _reportOptions = const [
    _ReportOption(
        label: 'Ads take into',
        icon: Icons.warning_amber_rounded,
        description: 'Problem with listing details'),
    _ReportOption(
        label: 'Price issue',
        icon: Icons.price_change_outlined,
        description: 'Incorrect or suspicious price'),
    _ReportOption(
        label: 'Seller not responding',
        icon: Icons.phone_disabled_outlined,
        description: 'Cannot contact seller'),
    _ReportOption(
        label: 'Bad language',
        icon: Icons.block_outlined,
        description: 'Inappropriate content'),
    _ReportOption(
        label: 'Other issue',
        icon: Icons.flag_outlined,
        description: 'Something else'),
  ];

  bool get _isSendButtonEnabled => _selectedReport != null && !_isSending;

  Future<void> _sendReport() async {
    if (_selectedReport == null) {
      Constants.showToast(msg: 'Please select a report reason.');
      return;
    }
    setState(() => _isSending = true);
    try {
      final dio = Dio();
      final response = await dio.post(
        '${ApiConstants.apiBaseUrl}Posts/AddReportOnPost',
        data: FormData.fromMap({
          'Title': _selectedReport!,
          'PostId': widget.postId,
          'UserId': uId!,
        }),
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to send report: ${response.statusCode}');
      }
      Constants.showToast(msg: 'Report sent successfully');
      widget.onReportSent?.call();
      Navigator.pop(context);
    } catch (e) {
      print('❌ Report error: $e');
      Constants.showToast(msg: 'Failed to send report');
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Header ────────────────────────────────────────
          Text(
            'Why are you reporting?',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
          SizedBox(height: 12.h),

          // ── Options (scrollable if needed) ────────────────
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _reportOptions.length,
              itemBuilder: (context, index) {
                final option = _reportOptions[index];
                final isSelected = _selectedReport == option.label;
                return _ReportOptionTile(
                  option: option,
                  isSelected: isSelected,
                  onTap: () => setState(() {
                    _selectedReport = isSelected ? null : option.label;
                  }),
                );
              },
            ),
          ),

          SizedBox(height: 12.h),

          // ── Send button ───────────────────────────────────
          SizedBox(
            width: double.infinity,
            height: 46.h,
            child: Container(
              decoration: BoxDecoration(
                gradient:
                    //  _isSendButtonEnabled
                    // ?
                    GradientsManager.mainGoldGradient(context)
                // : null,
                ,
                color: _isSendButtonEnabled ? null : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: ElevatedButton(
                onPressed: _isSendButtonEnabled ? _sendReport : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  disabledBackgroundColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
                child: _isSending
                    ? SizedBox(
                        width: 18.w,
                        height: 18.h,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.black,
                        ),
                      )
                    : Text(
                        'SEND REPORT',
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                          letterSpacing: 0.6.sp,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Immutable data holder ──────────────────────────────────────
class _ReportOption {
  final String label;
  final IconData icon;
  final String description;

  const _ReportOption({
    required this.label,
    required this.icon,
    required this.description,
  });
}

// ── Single option tile ─────────────────────────────────────────
class _ReportOptionTile extends StatelessWidget {
  final _ReportOption option;
  final bool isSelected;
  final VoidCallback onTap;

  const _ReportOptionTile({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Color bgColor = isSelected
        ? const Color(0xFFD2B095).withOpacity(isDark ? 0.18 : 0.14)
        : ColorsManager.softGold(context).withOpacity(0.06);

    final Color borderColor = isSelected
        ? const Color(0xFFB49076)
        : ColorsManager.lightGray(context).withOpacity(0.5);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11.r),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: EdgeInsets.only(bottom: 7.h),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 11.h),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(11.r),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Row(
          children: [
            // ── Icon ──────────────────────────────────────
            Icon(
              option.icon,
              size: 19.sp,
              color: isSelected
                  ? const Color(0xFFA67F62)
                  : ColorsManager.secondaryText(context),
            ),
            SizedBox(width: 11.w),

            // ── Label ─────────────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.label,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: isSelected
                          ? Theme.of(context).textTheme.bodyLarge?.color
                          : ColorsManager.secondaryText(context),
                    ),
                  ),
                ],
              ),
            ),

            // ── Radio button ──────────────────────────────
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: isSelected
                    ? const LinearGradient(
                        colors: [
                          Color(0xFFD2B095),
                          Color(0xFFB49076),
                          Color(0xFFA67F62),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                border: isSelected
                    ? null
                    : Border.all(
                        color: ColorsManager.lightGray(context),
                        width: 1.5,
                      ),
              ),
              child: isSelected
                  ? const Center(
                      child: Icon(Icons.check_rounded,
                          size: 11, color: Colors.black),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
