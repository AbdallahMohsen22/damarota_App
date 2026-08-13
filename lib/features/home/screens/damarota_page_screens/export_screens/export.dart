import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/core/widgets/damarota_logo.dart';
import 'package:flutter/material.dart';

import '../../../cubit/app_cubit/app_cubit.dart';

class ExportCityScreen extends StatelessWidget {
  const ExportCityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    AppCubit cubit = AppCubit.get(context);
    return Scaffold(
      appBar: AppBar(
        title: const DamarotaAppBarLogo(),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              'Export',
              style: TextStyles.font18BlackBold(context)
              ),
          )
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          controller: cubit.scrollController,
          child: Column(
            children: [

            ],
          )
        ),
      ),
    );
  }
}