import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/features/auth/register/cubit/register_subsc_cuibt.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/profile.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/sub_contract/cubit/agreements_cubit.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/sub_contract/enum/agreement_enum.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../../core/shared_constants.dart';
import '../../../../../../../core/widgets/damarota_logo.dart';

class ReceiptScreen extends StatefulWidget {
  final bool isRegistrationMode;

  const ReceiptScreen({super.key, this.isRegistrationMode = false});

  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen> {
  String? selectedPaymentMethod;
  String? selectedAmount;

  @override
  void initState() {
    super.initState();
    // Note: fetchAgreementsStatus is now called when creating BlocProvider
  }

  @override
  Widget build(BuildContext context) {
    // In registration mode, skip BlocConsumer and show form directly
    if (widget.isRegistrationMode) {
      return Scaffold(
        // ✅ FIX: Theme-aware background
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: _buildAppBar(context),
        body: _buildFormBody(context),
      );
    }

    return Scaffold(
      // ✅ FIX: Theme-aware background
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: _buildAppBar(context),
      body: BlocConsumer<AgreementsCubit, AgreementsState>(
        listener: (context, state) async {
          if (state is AgreementsError) {
            Constants.showErrorDialog(context: context, msg: state.message);
          } else if (state is AgreementsLoaded) {
            final receiptStatus = state.agreement.receiptStatus;
            if (receiptStatus != null &&
                receiptStatus != SubscriptionStepStatus.NotStarted) {
              await showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  // ✅ FIX: Theme-aware dialog background
                  backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                  title: Text(
                    "Notice",
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  content: Text(
                    "Receipt has already been submitted and is awaiting admin approval. You cannot return to this page.",
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BlocProvider.value(
                              value: GetProfileCubit()..getProfile(uId!),
                              child: const ProfileScreen(),
                            ),
                          ),
                        );
                      },
                      child: Text(
                        "OK",
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }
          } else if (state is AgreementsReceiptSubmitted) {
            Constants.showToast(msg: 'Receipt submitted successfully!');
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => BlocProvider.value(
                  value: GetProfileCubit()..getProfile(uId!),
                  child: const ProfileScreen(),
                ),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is AgreementsLoading || state is AgreementsInitial) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    // ✅ FIX: Theme-aware progress indicator color
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    "Loading...",
                    style: TextStyle(
                      fontSize: 14.sp,
                      // ✅ FIX: Theme-aware text color
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                ],
              ),
            );
          }
          if (state is AgreementsLoaded) {
            final status = state.agreement.receiptStatus;
            if (status == null || status == SubscriptionStepStatus.NotStarted) {
              return _buildFormBody(context);
            } else {
              return Center(
                child: Text(
                  "Receipt already submitted. Awaiting approval.",
                  style: TextStyle(
                    fontSize: 16,
                    // ✅ FIX: Theme-aware text color
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
              );
            }
          }
          return Center(
            child: Text(
              "Failed to load agreement data.",
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      // ✅ FIX: Theme-aware app bar background
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      elevation: 0,
      titleSpacing: 0,
      automaticallyImplyLeading: false,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new),
                // ✅ FIX: Theme-aware icon color
                color: Theme.of(context).colorScheme.primary,
                onPressed: () => Navigator.pop(context),
              ),
              const DamarotaAppBarLogo(),
            ],
          ),
          Padding(
            padding: EdgeInsets.only(right: 18.w),
            child: Text(
              'Initial Receipt',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormBody(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 10.h),
            _buildRadioGroup(
              options: ['Cash', 'Visa', 'Cheque'],
              selectedValue: selectedPaymentMethod,
              onChanged: (val) => setState(() => selectedPaymentMethod = val),
            ),
            SizedBox(height: 30.h),
            SizedBox(height: 10.h),
            _buildRadioGroup(
              options: [
                '365 + 47 Charge = 412 AED',
                '365 + 365 + 47 Charge = 777 AED',
              ],
              selectedValue: selectedAmount,
              onChanged: (val) => setState(() => selectedAmount = val),
            ),
            SizedBox(height: 40.h),
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  // ✅ FIX: Theme-aware button colors
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor:
                      Theme.of(context).brightness == Brightness.dark
                          ? Colors.black
                          : Colors.white,
                  padding:
                      EdgeInsets.symmetric(horizontal: 50.w, vertical: 14.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                onPressed:
                    (selectedPaymentMethod != null && selectedAmount != null)
                        ? _submitReceipt
                        : null,
                child: Text(
                  'Confirm',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    // ✅ FIX: Theme-aware button text color
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.black
                        : Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRadioGroup({
    required List<String> options,
    required String? selectedValue,
    required Function(String?) onChanged,
  }) {
    return Column(
      children: options.map((option) {
        return Container(
          margin: EdgeInsets.symmetric(vertical: 6.h),
          decoration: BoxDecoration(
            // ✅ FIX: Theme-aware radio group background
            color: ColorsManager.softGold(context),
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.4),
              width: 1,
            ),
          ),
          child: RadioListTile<String>(
            contentPadding: EdgeInsets.symmetric(horizontal: 12.w),
            activeColor: Theme.of(context).colorScheme.primary,
            // ✅ FIX: Theme-aware radio tile text color
            title: Text(
              option,
              style: TextStyle(
                fontSize: 14.sp,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
            value: option,
            groupValue: selectedValue,
            onChanged: onChanged,
          ),
        );
      }).toList(),
    );
  }

  void _submitReceipt() {
    // If in registration mode, store data instead of submitting
    if (widget.isRegistrationMode) {
      try {
        final registerCubit = RegisterSubsCubits.get(context);
        registerCubit.saveReceiptData(selectedPaymentMethod, selectedAmount);
        Constants.showToast(msg: 'Receipt data saved!');
        Navigator.pop(context);
      } catch (e) {
        // RegisterSubsCubits not available in context, try reading it
        try {
          final registerCubit = context.read<RegisterSubsCubits>();
          registerCubit.saveReceiptData(selectedPaymentMethod, selectedAmount);
          Constants.showToast(msg: 'Receipt data saved!');
          Navigator.pop(context);
        } catch (e2) {
          // If still not available, show error
          Constants.showErrorDialog(
            context: context,
            msg: 'Unable to save receipt data. Please try again.',
          );
        }
      }
      return;
    }
    // Normal flow: submit to server
    final userId = uId;
    if (userId == null ||
        selectedPaymentMethod == null ||
        selectedAmount == null) return;
    context.read<AgreementsCubit>().submitReceipt(
          userId,
          selectedPaymentMethod ?? '',
          selectedAmount ?? '',
        );
  }
}
