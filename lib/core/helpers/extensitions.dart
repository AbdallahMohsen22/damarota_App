import 'package:damarota_new/core/helpers/dimensions.dart';
import 'package:flutter/material.dart';

extension Navigation on BuildContext {
  Future<dynamic> pushNamed(String routeName, {Object? arguments}) {
    return Navigator.of(this).pushNamed(routeName, arguments: arguments);
  }

  Future<dynamic> pushWithAnimation(Widget screen, {Object? arguments}) {
    return Navigator.of(this).push(SlideRightTransition(page: screen));
  }

  Future<dynamic> pushReplacementNamed(String routeName, {Object? arguments}) {
    return Navigator.of(this)
        .pushReplacementNamed(routeName, arguments: arguments);
  }

  Future<dynamic> pushNamedAndRemoveUntil(String routeName,
      {Object? arguments, required RoutePredicate predicate}) {
    return Navigator.of(this)
        .pushNamedAndRemoveUntil(routeName, predicate, arguments: arguments);
  }

  void pop() => Navigator.of(this).pop();
}

extension DeviceType on BuildContext {
  /// Check if the current device is a tablet
  bool get isTablet => Dimensions.isTablet(this);

  /// Check if the current device is a phone
  bool get isPhone => !Dimensions.isTablet(this);

  /// Get device type as string ('tablet' or 'phone')
  String get deviceType => Dimensions.getDeviceType(this);
}

class SlideRightTransition extends PageRouteBuilder {
  final Widget page;
  //final Object? arguments;

  SlideRightTransition({required this.page})
      : super(
          transitionDuration: const Duration(milliseconds: 500),
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SlideTransition(
              position: animation.drive(
                Tween(begin: const Offset(1.0, 0.0), end: Offset.zero).chain(
                  CurveTween(curve: Curves.ease),
                ),
              ),
              child: child,
            );
          },
        );
}
