import 'package:damarota_new/core/helpers/extensitions.dart';
import 'package:damarota_new/core/routing/routes.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:flutter/material.dart';

import '../../../generated/l10n.dart';

class GetStartedButton extends StatelessWidget {
  const GetStartedButton({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      style: ButtonStyle(
        backgroundColor: MaterialStateProperty.all(
          ColorsManager.mainBlue(context),
        ),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        minimumSize: MaterialStateProperty.all(const Size(double.infinity, 50)),
        shape: MaterialStateProperty.all(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      onPressed: () {
        context.pushReplacementNamed(Routes.loginScreen);
      },
      child: Text(
        S.of(context).getStarted,
        style: TextStyles.font16WhiteSemiBold(context),
      ),
    );
  }
}
