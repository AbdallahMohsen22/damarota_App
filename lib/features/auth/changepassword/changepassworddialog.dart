import 'package:damarota_new/generated/l10n.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/helpers/app_regs.dart';
import '../../../core/helpers/spacing.dart';
import '../../../core/shared_constants.dart';
import '../../../core/theming/styles.dart';
import '../../../core/widgets/app_text_booton.dart';
import '../../../core/widgets/app_text_form_field.dart';
import 'cubit/changepassword_cubit.dart';

class ChangePasswordDialog extends StatefulWidget {
  const ChangePasswordDialog({super.key});

  @override
  State<ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();

  final currentPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool isObscureCurrent = true;
  bool isObscureNew = true;
  bool isObscureConfirm = true;
  bool showPasswordStrength = false;

  @override
  void initState() {
    super.initState();
    newPasswordController.addListener(() {
      setState(() {
        showPasswordStrength = newPasswordController.text.isNotEmpty;
      });
    });
  }

  bool get isPasswordValid =>
      AppRegex.hasLowerCase(newPasswordController.text) &&
      AppRegex.hasUpperCase(newPasswordController.text) &&
      AppRegex.hasNumber(newPasswordController.text) &&
      AppRegex.hasSpecialCharacter(newPasswordController.text) &&
      AppRegex.hasMinLength(newPasswordController.text);

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return BlocListener<ChangePasswordCubit, ChangePasswordState>(
      listener: (context, state) {
        if (state is ChangePasswordSuccess) {
          Navigator.pop(context);
          Constants.showToast(msg: state.message);
        } else if (state is ChangePasswordFailure) {
          String message;

          switch (state.code) {
            case "WRONG_OLD_PASSWORD":
              message = s.changePasswordWrongOldPassword;
              break;
            case "MISMATCH":
              message = s.changePasswordMismatch;
              break;
            case "USER_NOT_FOUND":
              message = s.changePasswordUserNotFound;
              break;
            case "FAILED_CHANGE":
              message = s.changePasswordFailed;
              break;
            default:
              message = state.message;
              break;
          }

          Constants.showToast(msg: message);
        }
      },
      child: Dialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  /// Title
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(s.changePasswordTitle,
                          style: TextStyles.font12DarkBlueBold(context)),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      )
                    ],
                  ),
                  verticalSpace(20),

                  /// Current Password
                  AppTextFormField(
                    controller: currentPasswordController,
                    hintText: s.changePasswordCurrentHint,
                    isObscureText: isObscureCurrent,
                    suffixIcon: GestureDetector(
                      onTap: () =>
                          setState(() => isObscureCurrent = !isObscureCurrent),
                      child: Icon(isObscureCurrent
                          ? Icons.visibility_off
                          : Icons.visibility),
                    ),
                    validator: (value) {
                      if (value!.isEmpty) return s.changePasswordCurrentEmpty;
                      return null;
                    },
                  ),
                  verticalSpace(16),

                  /// New Password
                  AppTextFormField(
                    controller: newPasswordController,
                    hintText: s.changePasswordNewHint,
                    isObscureText: isObscureNew,
                    suffixIcon: GestureDetector(
                      onTap: () => setState(() => isObscureNew = !isObscureNew),
                      child: Icon(isObscureNew
                          ? Icons.visibility_off
                          : Icons.visibility),
                    ),
                    validator: (value) {
                      if (value!.isEmpty) return s.changePasswordNewEmpty;
                      if (!isPasswordValid) return s.changePasswordWeak;
                      return null;
                    },
                  ),
                  verticalSpace(8),

                  /// Password Strength
                  if (showPasswordStrength)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        isPasswordValid
                            ? s.changePasswordStrong
                            : s.changePasswordWeakIndicator,
                        style: TextStyle(
                          color: isPasswordValid ? Colors.green : Colors.red,
                          fontSize: 12.sp,
                        ),
                      ),
                    ),
                  verticalSpace(16),

                  /// Confirm Password
                  AppTextFormField(
                    controller: confirmPasswordController,
                    hintText: s.changePasswordConfirmHint,
                    isObscureText: isObscureConfirm,
                    suffixIcon: GestureDetector(
                      onTap: () =>
                          setState(() => isObscureConfirm = !isObscureConfirm),
                      child: Icon(isObscureConfirm
                          ? Icons.visibility_off
                          : Icons.visibility),
                    ),
                    validator: (value) {
                      if (value != newPasswordController.text) {
                        return s.changePasswordNoMatch;
                      }
                      return null;
                    },
                  ),
                  verticalSpace(24),

                  /// Submit
                  AppTextButton(
                    buttonText: s.changePasswordButton,
                    textStyle: TextStyles.font16WhiteSemiBold(context),
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        context.read<ChangePasswordCubit>().changePassword(
                              useremail: useremail!,
                              currentPassword: currentPasswordController.text,
                              newPassword: newPasswordController.text,
                              confirmPassword: confirmPasswordController.text,
                            );
                      }
                    },
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
