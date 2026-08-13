import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/core/widgets/app_text_booton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/helpers/app_regs.dart';
import '../../../../core/shared_constants.dart';
import '../cubit/resetpassword_cubit.dart';
import '../cubit/resetpassword_state.dart';
import '../../../../core/widgets/app_text_form_field.dart';

class ResetPasswordRequestDialog extends StatefulWidget {
  final String phoneNumber;

  const ResetPasswordRequestDialog({super.key, required this.phoneNumber});

  @override
  State<ResetPasswordRequestDialog> createState() =>
      _ResetPasswordRequestDialogState();
}

class _ResetPasswordRequestDialogState
    extends State<ResetPasswordRequestDialog> {
  final _formKey = GlobalKey<FormState>();

  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool isLoading = true;
  bool isAccountFound = false;
  String? errorMessage;

  bool isObscurePassword = true;
  bool isObscureConfirm = true;

  bool hasLowercase = false;
  bool hasUppercase = false;
  bool hasSpecial = false;
  bool hasNumber = false;
  bool hasMinLength = false;
  String? userName;

  @override
  void initState() {
    super.initState();

    passwordController.addListener(_updatePasswordValidation);

    // التحقق من الحساب عند فتح الديالوج
    Future.delayed(Duration.zero, () {
      context
          .read<ResetPasswordCubit>()
          .checkAccountByPhone(widget.phoneNumber);
    });
  }

  void _updatePasswordValidation() {
    final value = passwordController.text;
    setState(() {
      hasLowercase = AppRegex.hasLowerCase(value);
      hasUppercase = AppRegex.hasUpperCase(value);
      hasSpecial = AppRegex.hasSpecialCharacter(value);
      hasNumber = AppRegex.hasNumber(value);
      hasMinLength = AppRegex.hasMinLength(value);
    });
  }

  @override
  void dispose() {
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ResetPasswordCubit, ResetPasswordState>(
      listener: (context, state) {
        if (state is ResetPasswordCheckSuccess) {
          setState(() {
            isLoading = false;
            isAccountFound = true;
            userName = state.userName;
          });
        } else if (state is ResetPasswordCheckFailure) {
          setState(() {
            isLoading = false;
            isAccountFound = false;
            errorMessage = state.message;
          });
        } else if (state is ResetPasswordUpdateSuccess) {
          Navigator.pop(context);
          Constants.showToast(msg: 'Password updated successfully');
        } else if (state is ResetPasswordUpdateFailure) {
          Constants.showToast(msg: state.message);
        }
      },
      child: Dialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : isAccountFound
                  ? _buildPasswordForm()
                  : _buildErrorContent(),
        ),
      ),
    );
  }

  Widget _buildPasswordForm() {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Reset Password",
                    style: TextStyles.font12DarkBlueBold(context)),
                IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context)),
              ],
            ),
            verticalSpace(10),
            Text(
              "Hello ${userName ?? ''}, please enter a new password.",
              style: TextStyles.font14GrayRegular(context),
            ),
            verticalSpace(20),

            /// Password field
            AppTextFormField(
              controller: passwordController,
              hintText: 'New Password',
              isObscureText: isObscurePassword,
              suffixIcon: GestureDetector(
                onTap: () {
                  setState(() => isObscurePassword = !isObscurePassword);
                },
                child: Icon(
                  isObscurePassword ? Icons.visibility_off : Icons.visibility,
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) return 'Enter password';
                if (!hasMinLength)
                  return 'Password must be at least 8 characters';
                if (!(hasLowercase &&
                    hasUppercase &&
                    hasNumber &&
                    hasSpecial)) {
                  return 'Use upper, lower, number & symbol';
                }
                return null;
              },
            ),
            verticalSpace(16),

            /// Confirm Password
            AppTextFormField(
              controller: confirmPasswordController,
              hintText: 'Confirm Password',
              isObscureText: isObscureConfirm,
              suffixIcon: GestureDetector(
                onTap: () {
                  setState(() => isObscureConfirm = !isObscureConfirm);
                },
                child: Icon(
                  isObscureConfirm ? Icons.visibility_off : Icons.visibility,
                ),
              ),
              validator: (value) {
                if (value != passwordController.text) {
                  return 'Passwords do not match';
                }
                return null;
              },
            ),
            verticalSpace(16),

            /// Password Rules
            _buildPasswordRequirements(),

            verticalSpace(20),

            AppTextButton(
              buttonText: 'Submit',
              textStyle: TextStyles.font16WhiteSemiBold(context),
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  context.read<ResetPasswordCubit>().submitNewPassword(
                        phone: widget.phoneNumber,
                        newPassword: passwordController.text,
                        confirmPassword: confirmPasswordController.text,
                      );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPasswordRequirements() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildValidationRow('At least 8 characters', hasMinLength),
        _buildValidationRow('Contains lowercase', hasLowercase),
        _buildValidationRow('Contains uppercase', hasUppercase),
        _buildValidationRow('Contains number', hasNumber),
        _buildValidationRow('Contains special character', hasSpecial),
      ],
    );
  }

  Widget _buildValidationRow(String label, bool isValid) {
    return Row(
      children: [
        Icon(
          isValid ? Icons.check_circle : Icons.cancel,
          color: isValid ? Colors.green : Colors.red,
          size: 16.r,
        ),
        horizontalSpace(8),
        Text(
          label,
          style: TextStyles.font12GrayRegular(context).copyWith(
            color: isValid ? Colors.green : Colors.red,
          ),
        )
      ],
    );
  }

  Widget _buildErrorContent() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.warning_amber_rounded, color: Colors.red, size: 48.r),
        verticalSpace(16),
        Text(
          errorMessage ?? 'No account found.',
          style: TextStyles.font14RedRegular(context),
          textAlign: TextAlign.center,
        ),
        verticalSpace(20),
        AppTextButton(
          buttonText: 'Close',
          textStyle: TextStyles.font16WhiteSemiBold(context),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}
