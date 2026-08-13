import 'package:damarota_new/core/helpers/extensitions.dart';
import 'package:damarota_new/core/routing/routes.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/core/widgets/app_text_booton.dart';
import 'package:damarota_new/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/services/guest_auth_service.dart';
import 'package:damarota_new/core/cache_helper.dart';

void showGuestLoginDialog(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(25.r)),
    ),
    builder: (context) => GuestLoginSheet(),
  );
}

class GuestLoginSheet extends StatefulWidget {
  @override
  State<GuestLoginSheet> createState() => _GuestLoginSheetState();
}

class _GuestLoginSheetState extends State<GuestLoginSheet> {
  final formKey = GlobalKey<FormState>();
  final phoneNumberController = TextEditingController();
  final guestAuthService = GuestAuthService();
  bool isLoading = false;
  String? fullPhoneNumber;

  @override
  void dispose() {
    phoneNumberController.dispose();
    super.dispose();
  }

  Future<void> _handleGuestLogin() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    if (fullPhoneNumber == null || fullPhoneNumber!.isEmpty) {
      Constants.showToast(
        msg: S.of(context).phoneAuthPleaseEnterValidWhatsPhone,
        gravity: ToastGravity.BOTTOM,
        color: Colors.orange,
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await guestAuthService.guestLogin(
        phoneNumber: fullPhoneNumber!,
      );

      // Extract guest token and ID from response
      final token = response['token'] as String?;
      final role = response['role'] as String?;

      if (token != null && role == 'Guest') {
        // Save guest session
        await CacheHelper.saveData(key: 'guestToken', value: token);
        await CacheHelper.saveData(key: 'guestUserId', value: fullPhoneNumber!);

        // Set global guest user ID for tracking
        guestUserId = fullPhoneNumber!;

        Constants.showToast(
          msg: 'Welcome as Guest User',
          gravity: ToastGravity.BOTTOM,
          // color: Colors.green,
        );

        // Close dialog and navigate to home
        if (mounted) {
          Navigator.pop(context);
          context.pushReplacementNamed(Routes.homeScreen, arguments: false);
        }
      } else {
        throw Exception('Invalid guest login response');
      }
    } catch (e) {
      Constants.showToast(
        msg: 'Guest login failed: ${e.toString()}',
        gravity: ToastGravity.BOTTOM,
        color: Colors.red,
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  List<Country> _getGuestCountries() {
    // Remove Syria and Israel for guest users
    return countries
        .where((country) => country.code != 'SY' && country.code != 'IL')
        .toList();
  }

  OutlineInputBorder outlineBorder(Color color) {
    return OutlineInputBorder(
      borderSide: BorderSide(color: color),
      borderRadius: BorderRadius.circular(12.r),
    );
  }

  @override
  Widget build(BuildContext context) {
    const gradientColors = [
      Color(0xFFD2B095),
      Color(0xFFB49076),
      Color(0xFFA67F62),
    ];

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 24.w,
        right: 24.w,
        top: 32.h,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ✅ Handle indicator
          Container(
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: gradientColors),
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(height: 24.h),

          // ✅ Icon
          Container(
            height: 64.h,
            width: 64.h,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: gradientColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFA67F62).withValues(alpha: 0.35),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              color: Colors.black,
              size: 30,
            ),
          ),
          SizedBox(height: 20.h),

          // ✅ Title
          Text(
            'Browse as Guest',
            style: GoogleFonts.cairo(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
          SizedBox(height: 8.h),

          // ✅ Subtitle
          Text(
            'Enter your Whatsapp number to continue as a guest user',
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(
              fontSize: 13.sp,
              color: ColorsManager.secondaryText(context),
            ),
          ),
          SizedBox(height: 24.h),

          // ✅ Form
          Form(
            key: formKey,
            child: Column(
              children: [
                // Phone number field with country code
                IntlPhoneField(
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                  controller: phoneNumberController,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) {
                    if (value == null || value.number.isEmpty) {
                      return S.of(context).phoneAuthPleaseEnterValidWhatsPhone;
                    }
                    if (value.number.length < 6) {
                      return S.of(context).phoneAuthPleaseEnterValidWhatsPhone;
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    errorBorder: outlineBorder(Colors.red),
                    focusedErrorBorder: outlineBorder(Colors.red),
                    disabledBorder: outlineBorder(
                      ColorsManager.lighterGray(context),
                    ),
                    enabledBorder: outlineBorder(
                      ColorsManager.lighterGray(context),
                    ),
                    focusedBorder: outlineBorder(
                      ColorsManager.deepGold(context),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).scaffoldBackgroundColor,
                    hintText: 'Whatsapp Number',
                    hintStyle: TextStyle(
                      fontSize: 12.sp,
                      color: ColorsManager.secondaryText(context),
                    ),
                    border: outlineBorder(ColorsManager.deepGold(context)),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 12.h,
                    ),
                  ),
                  initialCountryCode: 'AE', // UAE default
                  countries: _getGuestCountries(),
                  onChanged: (phone) {
                    fullPhoneNumber = phone.completeNumber;
                  },
                ),
                SizedBox(height: 20.h),

                // Login button
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: gradientColors,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(10.r),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFA67F62).withValues(alpha: 0.4),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _handleGuestLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      elevation: 0,
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      disabledBackgroundColor: Colors.grey.withValues(
                        alpha: 0.5,
                      ),
                    ),
                    child: isLoading
                        ? SizedBox(
                            height: 20.h,
                            width: 20.w,
                            child: const CircularProgressIndicator(
                              color: Colors.black,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            'Continue as Guest',
                            style: GoogleFonts.cairo(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 24.h),

          // ✅ Info text
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: ColorsManager.softGold(context).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                color: ColorsManager.deepGold(context).withValues(alpha: 0.3),
              ),
            ),
            child: Text(
              'As a guest, you can browse posts and view ads. For full access, please register.',
              style: TextStyle(
                fontSize: 11.sp,
                color: ColorsManager.secondaryText(context),
              ),
              textAlign: TextAlign.center,
            ),
          ),

          SizedBox(height: 24.h),
        ],
      ),
    );
  }
}
