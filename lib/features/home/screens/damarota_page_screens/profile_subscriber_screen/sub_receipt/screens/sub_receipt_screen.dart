import 'package:damarota_new/core/theming/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/shared_constants.dart';
import '../../../../../../../core/widgets/damarota_logo.dart';
import '../../../profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
import '../../profile.dart';
import '../../sub_contract/cubit/agreements_cubit.dart';
import '../../sub_contract/enum/agreement_enum.dart';

class SubscriberReceiptScreen extends StatefulWidget {
  const SubscriberReceiptScreen({super.key});

  @override
  State<SubscriberReceiptScreen> createState() =>
      _SubscriberReceiptScreenState();
}

class _SubscriberReceiptScreenState extends State<SubscriberReceiptScreen> {
  String? selectedPaymentMethod;
  String? selectedAmount;

  @override
  void initState() {
    super.initState();
    // Note: fetchAgreementsStatus is now called when creating BlocProvider
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                  title: const Text("Notice"),
                  content: const Text(
                    "Receipt has already been submitted and is awaiting admin approval. You cannot return to this page.",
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
                      child: const Text("OK"),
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
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    "Loading...",
                    style: TextStyle(
                      fontSize: 14.sp,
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
              return const Center(
                child: Text("Receipt already submitted. Awaiting approval."),
              );
            }
          }

          return const Center(child: Text("Failed to load agreement data."));
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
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
                  backgroundColor: Theme.of(context).colorScheme.primary,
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
                    color: Colors.black,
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
            title: Text(
              option,
              style: TextStyle(
                fontSize: 14.sp,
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







// class SubscriberReceiptScreen extends StatefulWidget {
//   const SubscriberReceiptScreen({super.key});
//
//   @override
//   State<SubscriberReceiptScreen> createState() => _SubscriberReceiptScreenState();
// }
//
// class _SubscriberReceiptScreenState extends State<SubscriberReceiptScreen> {
//   String? selectedPaymentMethod;
//   String? selectedAmount;
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Theme.of(context).scaffoldBackgroundColor,
//       appBar: AppBar(
//         backgroundColor: Theme.of(context).scaffoldBackgroundColor,
//         elevation: 0,
//         titleSpacing: 0,
//         automaticallyImplyLeading: false,
//         title: Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             // الجهة اليسرى: زر الرجوع + اللوجو
//             Row(
//               children: [
//                 IconButton(
//                   icon: const Icon(Icons.arrow_back_ios_new,),
//                   color: Theme.of(context).colorScheme.primary,
//                   onPressed: () => Navigator.pop(context),
//                 ),
//                 const DamarotaAppBarLogo(), // تأكد أن حجمه مناسب
//               ],
//             ),
//
//             // الجهة اليمنى: العنوان مع قليل من البُعد عن الحافة
//             Padding(
//               padding: EdgeInsets.only(right: 18.w),
//               child: Text(
//                 'Initial Receipt',
//                 style: TextStyle(
//                   color: Theme.of(context).colorScheme.primary,
//                   fontSize: 12.sp,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//
//
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _buildSectionTitle('Payment Method'),
//               verticalSpace(10.h),
//               _buildRadioGroup(
//                 options: ['Cash', 'Visa', 'Cheque'],
//                 selectedValue: selectedPaymentMethod,
//                 onChanged: (val) => setState(() => selectedPaymentMethod = val),
//               ),
//               verticalSpace(30.h),
//               _buildSectionTitle('Select Amount'),
//               verticalSpace(10.h),
//               _buildRadioGroup(
//                 options: [
//                   '365 + 47 Charge = 412 AED',
//                   '365 + 365 + 47 Charge = 777 AED'
//                 ],
//                 selectedValue: selectedAmount,
//                 onChanged: (val) => setState(() => selectedAmount = val),
//               ),
//               verticalSpace(40.h),
//               Center(
//                 child: ElevatedButton(
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Theme.of(context).colorScheme.primary,
//                     foregroundColor: Theme.of(context).scaffoldBackgroundColor,
//                     padding: EdgeInsets.symmetric(horizontal: 50.w, vertical: 14.h),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12.r),
//                     ),
//                   ),
//                   onPressed: (selectedPaymentMethod != null && selectedAmount != null)
//                       ? _submitReceipt
//                       : null,
//                   child: Text(
//                     'Confirm',
//                     style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold,color: Colors.black,),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSectionTitle(String title) {
//     return Text(
//       title,
//       style: TextStyle(
//         color: Theme.of(context).textTheme.bodyLarge!.color,
//         fontSize: 16.5.sp,
//         fontWeight: FontWeight.w600,
//         letterSpacing: 0.5,
//       ),
//     );
//   }
//
//   Widget _buildRadioGroup({
//     required List<String> options,
//     required String? selectedValue,
//     required Function(String?) onChanged,
//   }) {
//     return Column(
//       children: options.map((option) {
//         return Container(
//           margin: EdgeInsets.symmetric(vertical: 6.h),
//           decoration: BoxDecoration(
//             color: ColorsManager.softGold(context),
//             borderRadius: BorderRadius.circular(10.r),
//             border: Border.all(color: Theme.of(context).colorScheme.primary.withOpacity(0.4), width: 1),
//           ),
//           child: RadioListTile<String>(
//             contentPadding: EdgeInsets.symmetric(horizontal: 12.w),
//             activeColor: Theme.of(context).colorScheme.primary,
//             fillColor: MaterialStateProperty.resolveWith<Color>((states) {
//               if (states.contains(MaterialState.selected)) {
//                 return Theme.of(context).colorScheme.primary;
//               }
//               if (states.contains(MaterialState.disabled)) {
//                 return Colors.grey.shade700;
//               }
//               return Colors.white;
//             }),
//             title: Text(
//               option,
//               style: TextStyle(
//                 color: Theme.of(context).textTheme.bodyLarge!.color,
//                 fontSize: 14.sp,
//               ),
//             ),
//             value: option,
//             groupValue: selectedValue,
//             // ❌ اجعلها null إذا كانت Visa أو Cheque
//             onChanged: (option == 'Visa' || option == 'Cheque') ? null : onChanged,
//           ),
//
//
//
//
//           // child: RadioListTile<String>(
//           //   contentPadding: EdgeInsets.symmetric(horizontal: 12.w),
//           //   activeColor: Theme.of(context).colorScheme.primary, // للدوائر المحددة
//           //   fillColor: MaterialStateProperty.resolveWith<Color>((states) {
//           //     if (states.contains(MaterialState.selected)) {
//           //       return Theme.of(context).colorScheme.primary; // لون التحديد (الذهبي)
//           //     }
//           //     if (states.contains(MaterialState.disabled)) {
//           //       return Colors.grey.shade700; // لون غير نشط (اختياري)
//           //     }
//           //     return Colors.white; // لون الدائرة غير المحددة (بيضاء واضحة)
//           //   }),
//           //   title: Text(
//           //     option,
//           //     style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color, fontSize: 14.sp),
//           //   ),
//           //   value: option,
//           //   groupValue: selectedValue,
//           //   onChanged: onChanged,
//           // ),
//
//
//
//         );
//       }).toList(),
//     );
//   }
//
//   void _submitReceipt() {
//     // Logic to submit receipt
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text('Receipt submitted successfully!')),
//     );
//   }
//
//   Widget verticalSpace(double height) => SizedBox(height: height);
// }