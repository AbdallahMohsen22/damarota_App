import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/helpers/app_regs.dart';
import '../../../../core/helpers/dimensions.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/theming/colors.dart';
import '../../../../core/theming/styles.dart';
import '../../../../core/widgets/app_text_form_field.dart';
import '../cubit/login_cubit.dart';

class EmailAndPassword extends StatefulWidget {
  const EmailAndPassword({super.key});

  @override
  State<EmailAndPassword> createState() => _EmailAndPasswordState();
}

class _EmailAndPasswordState extends State<EmailAndPassword> {
  bool isObscureText = true;

  bool hasLowercase = false;
  bool hasUppercase = false;
  bool hasSpecialCharacters = false;
  bool hasNumber = false;
  bool hasMinLength = false;

  @override
  void initState() {
    super.initState();
    // passwordController = context.read<LoginCubit>().passwordController;
    // setupPasswordControllerListener();
  }

  // void setupPasswordControllerListener() {
  //   LoginCubit.get(context)!.passwordController.addListener(() {
  //     setState(() {
  //       hasLowercase = AppRegex.hasLowerCase(LoginCubit.get(context)!.passwordController.text);
  //       hasUppercase = AppRegex.hasUpperCase(LoginCubit.get(context)!.passwordController.text);
  //       hasSpecialCharacters =
  //           AppRegex.hasSpecialCharacter(LoginCubit.get(context)!.passwordController.text);
  //       hasNumber = AppRegex.hasNumber(LoginCubit.get(context)!.passwordController.text);
  //       hasMinLength = AppRegex.hasMinLength(LoginCubit.get(context)!.passwordController.text);
  //     });
  //   });
  // }

  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LoginCubit, LoginState>(
      listener: (context, state) {
        // TODO: implement listener
      },
      builder: (context, state) {
        return Column(
          children: [
            AppTextFormField(
              hintText: 'Enter your UserName  ',
              inputTextStyle: TextStyles.font14DarkBlueMedium(context).copyWith(
                  color: ColorsManager.deepGold(context), fontSize: 14.sp),
              hintStyle: TextStyles.font14LightGrayRegular(context)
                  .copyWith(fontSize: 10.sp),
              suffixIcon: Padding(
                padding: EdgeInsets.only(top: 12.h, right: 10.w, left: 10.w),
                child: Text(
                  '@damarota.com',
                  style: TextStyles.font14DarkBlueMedium(context).copyWith(
                      // color: ColorsManager.deepGold(context),
                      foreground: ColorsManager.deepGoldPaint(context),
                      fontSize: Dimensions.isTablet(context) ? 14.sp : 10.sp),
                ),
              ),
              validator: (value) {
                if (value!.isEmpty) {
                  return "please enter your email";
                }
              },
              controller: LoginCubit.get(context)!.emailController,
            ),
            verticalSpace(18),
            AppTextFormField(
              controller: LoginCubit.get(context)!.passwordController,
              hintText: 'Password',
              isObscureText: isObscureText,
              suffixIcon: GestureDetector(
                onTap: () {
                  setState(() {
                    isObscureText = !isObscureText;
                  });
                },
                child: Icon(
                  isObscureText ? Icons.visibility_off : Icons.visibility,
                ),
              ),
              validator: (value) {
                if (value!.isEmpty) {
                  return "please enter your password";
                }
              },
            ),
            verticalSpace(24),

            // PasswordValidations(
            //   hasLowerCase: hasLowercase,
            //   hasUpperCase: hasUppercase,
            //   hasSpecialCharacters: hasSpecialCharacters,
            //   hasNumber: hasNumber,
            //   hasMinLength: hasMinLength,
            // ),
          ],
        );
      },
    );
  }

// @override
// void dispose() {
//   passwordController.dispose();
//   super.dispose();
// }
}
