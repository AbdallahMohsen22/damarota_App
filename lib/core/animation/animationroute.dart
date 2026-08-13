import 'package:flutter/material.dart';
class SliderRight extends PageRouteBuilder {
  final page;
  SliderRight({required this.page})
      : super(
            pageBuilder: (context, animation, animationTwo) => page,
            transitionsBuilder: (context, animation, animationTwo, child) {
              var begin =Offset(1, 0);
              var end =Offset(0, 0);
              var tween =Tween(begin: begin , end:end,);
              var offsetAnimation = animation.drive(tween);
              return SlideTransition(
                  position: offsetAnimation,child: child,
              );


            }
  );
}
