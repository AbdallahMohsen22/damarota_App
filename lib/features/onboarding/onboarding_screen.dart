import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/core/widgets/damarota_logo.dart';
import 'package:damarota_new/features/onboarding/widgets/get_started_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.only(
                top: 30.h,
                bottom: 30.h,
              
              ),
              child: Padding(
                padding:  EdgeInsets.symmetric(
                  horizontal: 30.w
                ),
                child: Column(
                  children: [
                     SizedBox(
                      height: 30.h,
                    ),
                    const DamarotaLogo(),
                    SizedBox(
                      height: 30.h,
                    ),
                    Text(
                      'Welcome to Damarota \n You can now advertise your own store \n browse and see stores and offers ',
                      style: TextStyles.font13GrayRegular(context),
                      textAlign: TextAlign.center,
                      ),
                    SizedBox(
                      height: 30.h,
                    ),
                    GetStartedButton(),
                    
                    
                  ],
                ),
              ),
            ),
          ),
        )
      ),
    );
  }
}