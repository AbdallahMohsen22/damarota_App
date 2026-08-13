import 'dart:developer';
import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/widgets/app_text_form_field.dart';
import 'package:damarota_new/features/posts/variable/add&update.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import '../../../../../../../core/cache_helper.dart';
import '../../../../../../../core/theming/colors.dart';
import '../../../../../../../core/theming/styles.dart';

class ContactInformation extends StatelessWidget {
  const ContactInformation({super.key});

  @override
  Widget build(BuildContext context) {
    // Remove first 4 characters from phoneController before opening
    // if (phoneController != null && phoneController!.text.length > 4) {
    //   phoneController!.text = phoneController!.text.substring(4);
    // }
    TextEditingController? phoneWidgetController = TextEditingController();
    TextEditingController? whatsAppWidgetController = TextEditingController();

    String? cachedPhone = GlobalCacheHelper.getData('phone');
    String? cachedWhatsApp = GlobalCacheHelper.getData('whatsApp');

// الهاتف
    if (cachedPhone != null) {
      phoneWidgetController?.text = cachedPhone.startsWith('+971')
          ? cachedPhone.substring(4)
          : cachedPhone;
      print('phoneWidgetController?.text: ${phoneWidgetController?.text}');
    }

// الواتساب
    if (cachedWhatsApp != null) {
      whatsAppWidgetController?.text = cachedWhatsApp.startsWith('+971')
          ? cachedWhatsApp.substring(4)
          : cachedWhatsApp; // إزالة +971
      print('whatsAppController?.text: ${whatsAppController?.text}');
    }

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
                "Contact Information",
                style: TextStyles.font14BlackBold(context),
              ),
              verticalSpace(6),
              IntlPhoneField(
                style: TextStyles.font13DarkBlueMedium(context),
                controller: phoneWidgetController,
                decoration: InputDecoration(
                  errorBorder: outlineBorder(Colors.red),
                  focusedErrorBorder: outlineBorder(Colors.red),
                  disabledBorder:
                      outlineBorder(ColorsManager.lighterGray(context)),
                  enabledBorder: outlineBorder(ColorsManager.deepGold(context)),
                  focusedBorder: outlineBorder(ColorsManager.deepGold(context)),
                  counterText: '',
                  filled: true,
                  fillColor: ColorsManager.moreLightGray(context),
                  hintText: "Phone Number",
                  border: outlineBorder(ColorsManager.deepGold(context)),
                ),
                initialCountryCode: 'AE',
                countries: _getAEOnlyCountries(), // Only AE - fixed to AE
                validator: (value) {
                  return null; // Disables the validator
                },
                onChanged: (phone) async {
                  // Combine country code and local number
                  String fullNumber = phone.completeNumber; // Includes +971
                  await GlobalCacheHelper.SaveData(
                    key: 'phone',
                    value: fullNumber,
                  );
                  phoneController?.text =
                      phone.number; // Display local number only
                  log('Full Phone Number: $fullNumber');
                },
              ),
              verticalSpace(6),
              IntlPhoneField(
                style: TextStyles.font13DarkBlueMedium(context),
                controller: whatsAppWidgetController,
                decoration: InputDecoration(
                  errorBorder: outlineBorder(Colors.red),
                  focusedErrorBorder: outlineBorder(Colors.red),
                  disabledBorder:
                      outlineBorder(ColorsManager.lighterGray(context)),
                  enabledBorder: outlineBorder(ColorsManager.deepGold(context)),
                  focusedBorder: outlineBorder(ColorsManager.deepGold(context)),
                  counterText: '',
                  filled: true,
                  fillColor: ColorsManager.moreLightGray(context),
                  hintText: "WhatsApp Number",
                  border: outlineBorder(ColorsManager.deepGold(context)),
                ),
                initialCountryCode: 'AE',
                countries: _getAEOnlyCountries(), // Only AE - fixed to AE
                validator: (value) {
                  return null; // Disables the validator
                },
                onChanged: (phone) async {
                  // Combine country code and local number
                  String fullNumber = phone.completeNumber; // Includes +971
                  await GlobalCacheHelper.SaveData(
                    key: 'whatsApp',
                    value: fullNumber,
                  );
                  whatsAppController?.text =
                      phone.number; // Display local number only
                  log('Full WhatsApp Number: $fullNumber');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Country> _getAEOnlyCountries() {
    return countries.where((country) => country.code == 'AE').toList();
  }
}
