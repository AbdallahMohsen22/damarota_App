import 'dart:math';

import 'package:damarota_new/core/helpers/extensitions.dart';
import 'package:damarota_new/core/routing/routes.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/theming/colors.dart';
import '../../core/theming/styles.dart';
import '../../core/widgets/damarota_logo.dart';
import '../../core/widgets/sliver_grid_with_height.dart';
import '../home/screens/damarota_page_screens/trade_screens/trade_zone_screens/motor_zone.dart';
import '../home/screens/damarota_page_screens/trade_screens/trade_zone_screens/motor_zone/cubit/motor_zone_cubit.dart';
import '../home/widgets/main_grid_widget.dart';
import '../main_category/cuibt/main_category_cuibt.dart';
import '../main_category/cuibt/main_category_state.dart';

class SubcategoriesScreen extends StatefulWidget {
  final int mainCategoryId;
  final String mainCategoryName;

  const SubcategoriesScreen({
    Key? key,
    required this.mainCategoryId,
    required this.mainCategoryName,
  }) : super(key: key);

  @override
  State<SubcategoriesScreen> createState() => _SubcategoriesScreenState();
}
final Dio dio = Dio();
class _SubcategoriesScreenState extends State<SubcategoriesScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      //   // backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
      //   // foregroundColor: Theme.of(context).appBarTheme.foregroundColor,
      //   title: const DamarotaAppBarLogo(),
      //   centerTitle: true,
      //   leading: IconButton(
      //     icon: const Icon(Icons.arrow_back_ios_new),
      //     onPressed: () => Navigator.pop(context),
      //   ),
      //   actions: [
      //     Padding(
      //       padding: const EdgeInsets.all(8.0),
      //       child: Text(
      //         widget.mainCategoryName,
      //         style: TextStyles.font18BlackBold(context),
      //       ),
      //     )
      //   ],
      // ),
      appBar:  AppBar(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          leading: InkWell(
            onTap: () {
              Navigator.pop(context);
              //Navigator.pop(context);
            },
            child:  Icon(
              Icons.arrow_back_ios_new,
              color: ColorsManager
                  .deepGold(context),
            ),
          ),
          titleSpacing: -5,
          title: const DamarotaAppBarLogo(),
          actions:[
            Padding(
              padding: EdgeInsets.only(right: 20.w),
              child: Center(child: Text('${widget.mainCategoryName}',style: TextStyles
                  .font13BlackBold(context))),
            ),
          ]
      ),
      body: BlocProvider(
        create: (context) =>
            CategoryCubit()..fetchSubcategories(widget.mainCategoryId),
        child: BlocBuilder<CategoryCubit, CategoryState>(
          builder: (context, state) {
            if (state is SubCategoryLoading) {
              return const Center(child: CupertinoActivityIndicator());
            } else if (state is SubCategoryError) {
              return Center(
                child: Text(
                  'Error: ${state.error}',
                  style: const TextStyle(color: Colors.red, fontSize: 16),
                ),
              );
            } else if (state is SubCategoryLoaded) {
              final subcategories = state.subCategories.where((subcategory) => !subcategory.isHide)
                  .toList();
              return InkWell(
                onTap: () {
                  context.pushNamed(Routes.motorZoneScreen);
                },
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate:
                      SliverGridDelegateWithFixedCrossAxisCountAndFixedHeight(
                    crossAxisCount: 1, // Adjust as needed
                    crossAxisSpacing: 10.w,
                    mainAxisSpacing: 4.h,
                    height: 32.h,
                  ),
                  itemCount: subcategories.length,
                  itemBuilder: (_, index) {
                    final subcategory = subcategories[index];
                    return GestureDetector(
                      onTap: () {},
                      child: MainGridItems(
                        index: index,
                       // title: subcategory.name,
                        title: subcategory.name.replaceAll('Zone', '').trim(), // ← هذا هو التعديل
                        icons: subcategory.image, // Adjust as needed
                        screens: subcategory.id.toString(),
                        count: "${subcategory.count}", // Adjust as needed
                        onTap: () {
                          print("mainCategoryId.............${widget.mainCategoryId}");
                          print("subCategoryId.............${subcategory.id.toString()}");
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BlocProvider(
                                create: (context) => MotorZoneCubit(dio)..setCategory(widget.mainCategoryId,subcategory.id),
                                child:  MotorZoneScreen( mainCategoryId:  widget.mainCategoryId,subCategoryId:  subcategory.id,),
                              ),
                            ),
                          );

                          // Navigator.push(
                          //   context,
                          //   MaterialPageRoute(
                          //     builder: (context) => MotorZoneScreen(
                          //       mainCategoryId:  widget.mainCategoryId,
                          //       subCategoryId: subcategory.id,
                          //     ),
                          //   ),
                          // );

                        },
                      ),
                    );
                  },
                ),
              );
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }
}
