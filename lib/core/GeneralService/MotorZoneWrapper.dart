import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/carMake/carMake_service.dart';
import '../../features/home/screens/damarota_page_screens/trade_screens/trade_zone_screens/motor_zone.dart';
import '../../features/home/screens/damarota_page_screens/trade_screens/trade_zone_screens/motor_zone/cubit/motor_zone_cubit.dart';
import '../../features/sub_categories/sub_category_screen.dart';

class MotorZoneWrapper extends StatelessWidget {
  final int mainCategoryId;
  final int subCategoryId;

  const MotorZoneWrapper({
    super.key,
    required this.mainCategoryId,
    required this.subCategoryId,
  });
  @override
  Widget build(BuildContext context) {

    return BlocProvider(

      key: ValueKey('motorZoneWrapper-$mainCategoryId-$subCategoryId'), // 👈 إضافة Key مميزة
      create: (context) => MotorZoneCubit(dio)
        ..setCategory(mainCategoryId, subCategoryId),
      child: MotorZoneScreen(
        mainCategoryId: mainCategoryId,
        subCategoryId: subCategoryId,
        key: ValueKey('motorZoneScreen-$mainCategoryId-$subCategoryId'), // 👈 أيضًا Key للشاشة
      ),
    );
  }
}
