import 'package:flutter/cupertino.dart';

import '../theming/colors.dart';

class Loader extends StatelessWidget {
  const Loader({super.key});

  @override
  Widget build(BuildContext context) {
    return  CupertinoActivityIndicator(
      color: ColorsManager.darkBlue(context),
    );
  }
}
