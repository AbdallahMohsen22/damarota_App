import 'package:damarota_new/core/widgets/damarota_logo.dart';
import 'package:damarota_new/features/app_bar/widget/app_bar_icon.dart';
import 'package:flutter/material.dart';

import '../../generated/assets.dart';

PreferredSizeWidget CustomeAppBar({bool? isReload=false }){
  return AppBar(
    flexibleSpace: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        isReload! ? appBarIcon(image: Assets.reloadIcon,onTap: (){}):Container(),
        const DamarotaAppBarLogo(),
      ],
    ),
  );
}
