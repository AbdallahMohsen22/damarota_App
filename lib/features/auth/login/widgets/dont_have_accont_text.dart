import 'package:damarota_new/core/helpers/extensitions.dart';
import 'package:damarota_new/core/routing/routes.dart';
import 'package:damarota_new/features/auth/register/screens/phone_auth.dart';
import 'package:damarota_new/features/auth/register/screens/subscriber_register_screen.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theming/styles.dart';

class DontHaveAccountText extends StatelessWidget {
  const DontHaveAccountText({super.key});

  @override
  Widget build(BuildContext context) {
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        children: [
          TextSpan(
            text: 'Are you not a member?',
            style: TextStyles.font13DarkBlueRegular(context),
          ),
          TextSpan(
            text: ' Become a subscriber member',
            style: TextStyles.font13BlueSemiBold(context),
            recognizer: TapGestureRecognizer()
              ..onTap = () {
              Navigator.pop(context);
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return Dialog(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 5,
                      backgroundColor: Colors.white,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                            vertical: 8.0.h, horizontal: 15.0.w),
                        child:  SingleChildScrollView(
                          child: Column(
                            children: [
                             PhoneAuth(subscriber: true,
                             follower:false,)
                            ],
                          ),
                        ),
                      ));
                },
              );
              },
          ),
        ],
      ),
    );
  }
}
