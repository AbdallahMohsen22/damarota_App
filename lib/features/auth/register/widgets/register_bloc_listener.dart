import 'package:damarota_new/core/helpers/extensitions.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/routing/routes.dart';
import '../../../../core/theming/colors.dart';
import '../../../../core/theming/styles.dart';
import '../../../../core/shared_constants.dart';
import '../../cubit/auth_state.dart';
import '../../cubit/register_cubit.dart';

class RegisterBlocListener extends StatelessWidget {
  const RegisterBlocListener({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<RegisterCubit, AuthState>(
      listenWhen: (previous, current) =>
          current is Loading || current is Success || current is Error,
      listener: (context, state) {
        state.whenOrNull(
          loading: () {
            showDialog(
              context: context,
              builder: (context) =>  Center(
                child: CupertinoActivityIndicator(
                  color: ColorsManager.mainBlue(context),
                ),
              ),
            );
          },
          success: (registerResponse) async {
            var prefs = await SharedPreferences.getInstance();
            prefs.setString('uId', registerResponse.id);
            prefs.setBool('isSignIn', true);
            uId = registerResponse.id;
            context.pop();
            context.pushNamed(Routes.homeScreen);
          },
          error: (error) {
            setupErrorState(context, error);
          },
        );
      },
      child: const SizedBox.shrink(),
    );
  }

  void setupErrorState(BuildContext context, String error) {
    context.pop();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(
          Icons.error,
          color: Colors.red,
          size: 32,
        ),
        content: Text(
          "Something went wrong \n please try again later",
          style: TextStyles.font15DarkBlueMedium(context),
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () {
              context.pop();
            },
            child: Text(
              'Got it',
              style: TextStyles.font14BlueSemiBold(context),
            ),
          ),
        ],
      ),
    );
  }
}
