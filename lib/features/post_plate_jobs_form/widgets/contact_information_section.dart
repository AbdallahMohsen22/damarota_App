import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../generated/l10n.dart';
import '../../../core/cache_helper.dart';
import '../../../core/helpers/spacing.dart';
import '../../../core/theming/colors.dart';
import '../../../core/theming/styles.dart';
import '../../../core/widgets/app_text_form_field.dart';
import '../cubit/base_post_form_cubit.dart';

/// Contact Information section widget used by BOTH Add and Edit Post.
/// Uses global controllers for phone and whatsApp for backward compatibility.
class ContactInformationSection extends StatefulWidget {
  const ContactInformationSection({super.key});

  @override
  State<ContactInformationSection> createState() =>
      _ContactInformationSectionState();
}

class _ContactInformationSectionState extends State<ContactInformationSection> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<BasePostFormCubit>();

    // Helper to strip +971
    String sanitize(String? val) {
      if (val == null) return '';
      String clean = val.trim();
      if (clean.startsWith('+971')) return clean.substring(4).trim();
      if (clean.startsWith('971')) return clean.substring(3).trim();
      return clean;
    }

    // Only set from cache if controllers are empty
    // (edit flow already populates them via initializeDataFromPost)
    if (cubit.phoneController?.text.isEmpty ?? true) {
      String? cachedPhone = GlobalCacheHelper.getData('phone');
      if (cachedPhone != null) {
        final phone = sanitize(cachedPhone);
        cubit.phoneController?.text = phone;
        cubit.updatePhone(phone);
      }
    } else {
      // Re-sanitize just in case (for edit flow)
      cubit.phoneController?.text = sanitize(cubit.phoneController?.text);
    }

    if (cubit.whatsAppController?.text.isEmpty ?? true) {
      String? cachedWhatsApp = GlobalCacheHelper.getData('whatsApp');
      if (cachedWhatsApp != null) {
        final whatsApp = sanitize(cachedWhatsApp);
        cubit.whatsAppController?.text = whatsApp;
        cubit.updateWhatsApp(whatsApp);
      }
    } else {
      // Re-sanitize just in case (for edit flow)
      cubit.whatsAppController?.text = sanitize(cubit.whatsAppController?.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<BasePostFormCubit>();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 2.0.w),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.0.w, vertical: 4.0.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                S.of(context).contactInformation,
                style: TextStyles.font14BlackBold(context),
              ),
              verticalSpace(6),

              // Phone
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: ColorsManager.moreLightGray(context),
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(
                          color: ColorsManager.lighterGray(context),
                          width: 1.3,
                        ),
                      ),
                      child: Text(
                        '+971',
                        style: TextStyles.font14DarkBlueMedium(context),
                      ),
                    ),
                    horizontalSpace(8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            S.of(context).phone,
                            style: TextStyles.font14BlackBold(context),
                          ),
                          verticalSpace(8),
                          AppTextFormField(
                            hintText: S.of(context).phoneNumber,
                            keyboardType: TextInputType.phone,
                            controller: cubit.phoneController,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                // return 'Please enter phone number';
                                return S
                                    .of(context)
                                    .profilePleaseEnterPhoneNumber;
                              }
                              return null;
                            },
                            onChange: (value) {
                              cubit.updatePhone(value);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              verticalSpace(16),

              // WhatsApp
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: ColorsManager.moreLightGray(context),
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(
                          color: ColorsManager.lighterGray(context),
                          width: 1.3,
                        ),
                      ),
                      child: Text(
                        '+971',
                        style: TextStyles.font14DarkBlueMedium(context),
                      ),
                    ),
                    horizontalSpace(8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            S.of(context).whatsApp,
                            style: TextStyles.font14BlackBold(context),
                          ),
                          verticalSpace(8),
                          AppTextFormField(
                            hintText: S.of(context).whatsAppNumber,
                            keyboardType: TextInputType.phone,
                            controller: cubit.whatsAppController,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                // return 'Please enter WhatsApp number';
                                return S
                                    .of(context)
                                    .profilePleaseEnterWhatsAppNumber;
                              }
                              return null;
                            },
                            onChange: (value) {
                              cubit.updateWhatsApp(value);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
