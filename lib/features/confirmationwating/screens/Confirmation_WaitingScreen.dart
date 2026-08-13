import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';

import '../../../../core/cache_helper.dart';
import '../../../core/shared_constants.dart';
import '../../home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
import '../../home/screens/damarota_page_screens/profile_follower_screen/profile_follower_screen.dart';
import '../../home/screens/damarota_page_screens/profile_subscriber_screen/profile.dart';
import '../cubit/confirmation_waiting_cubit.dart';
import '../cubit/confirmation_waiting_state.dart';

class ConfirmationWaitingScreen extends StatefulWidget {
  const ConfirmationWaitingScreen({super.key});

  @override
  State<ConfirmationWaitingScreen> createState() =>
      _ConfirmationWaitingScreenState();
}

class _ConfirmationWaitingScreenState extends State<ConfirmationWaitingScreen> {
  late ConfirmationWaitingCubit cubit;

  @override
  void initState() {
    super.initState();
    cubit = ConfirmationWaitingCubit();
    cubit.startCheckingPeriodically();
  }

  @override
  void dispose() {
    cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor; // ذهبي ترابي
    final secondaryColor = theme.colorScheme.secondary; // أزرق مخضر
    final bgColor = theme.scaffoldBackgroundColor;
    final errorColor = theme.colorScheme.error;
    final textStyleBody = theme.textTheme.bodyLarge;
    final textStyleCaption = theme.textTheme.bodyMedium;

    return WillPopScope(
      onWillPop: () async => false,
      child: BlocProvider.value(
        value: cubit,
        child: Scaffold(
          backgroundColor: bgColor,
          body: SafeArea(
            child: Center(
              child: BlocConsumer<ConfirmationWaitingCubit,
                  ConfirmationWaitingState>(
                listener: (context, state) {
                  if (state is ConfirmationEmailConfirmed) {
                    final role = GlobalCacheHelper.getData("Roles");
                    final profileCubit = GetProfileCubit()..getProfile(uId!);
                    final targetScreen = (role == "User")
                        ? const ProfileFollowerScreen()
                        : const ProfileScreen();

                    Navigator.pushReplacement(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (context, animation, secondaryAnimation) =>
                            BlocProvider.value(
                          value: profileCubit,
                          child: targetScreen,
                        ),
                        transitionsBuilder:
                            (context, animation, secondaryAnimation, child) {
                          const begin = Offset(1.0, 0.0);
                          const end = Offset.zero;
                          final tween = Tween(begin: begin, end: end);
                          final curvedAnimation = CurvedAnimation(
                              parent: animation, curve: Curves.easeInOut);
                          return SlideTransition(
                            position: tween.animate(curvedAnimation),
                            child: child,
                          );
                        },
                        transitionDuration: const Duration(milliseconds: 450),
                      ),
                    );
                  }
                },
                builder: (context, state) {
                  String message = "جاري التحقق من تأكيد البريد الإلكتروني...";
                  Color borderColor = primaryColor;
                  Color backgroundColor = primaryColor.withOpacity(0.15);
                  Color iconAndTextColor = primaryColor;

                  if (state is ConfirmationEmailUnconfirmed) {
                    message =
                        "Your email has not been verified yet.\nPlease wait while it gets activated.\nIf it takes too long, contact us at: 00971526712812";
                    borderColor = secondaryColor;
                    backgroundColor = secondaryColor.withOpacity(0.15);
                    iconAndTextColor = secondaryColor;
                  } else if (state is ConfirmationError) {
                    message =
                        state.message ?? "حدث خطأ غير متوقع أثناء التحقق.";
                    borderColor = errorColor;
                    backgroundColor = errorColor.withOpacity(0.15);
                    iconAndTextColor = errorColor;
                  }

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Logo with soft shadow
                        Container(
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                color: primaryColor.withOpacity(0.3),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Image.asset(
                            'assets/images/logofinal.png',
                            height: 110,
                          ),
                        ),
                        const SizedBox(height: 48),

                        AnimatedContainer(
                          duration: const Duration(milliseconds: 350),
                          padding: const EdgeInsets.symmetric(
                              vertical: 26, horizontal: 24),
                          decoration: BoxDecoration(
                            color: backgroundColor,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: borderColor, width: 2.3),
                            boxShadow: [
                              BoxShadow(
                                color: borderColor.withOpacity(0.25),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              )
                            ],
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.info_outline,
                                  color: iconAndTextColor, size: 30),
                              const SizedBox(width: 18),
                              Expanded(
                                child: Text(
                                  message,
                                  style: textStyleBody?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: iconAndTextColor,
                                    height: 1.4,
                                  ),
                                  textAlign: TextAlign.start,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 58),

                        // Lottie with rounded container and subtle shadow
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: primaryColor.withOpacity(0.22),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: Lottie.asset(
                              'assets/animations/Animation.json',
                              height: 180,
                              repeat: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
