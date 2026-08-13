import 'package:cached_network_image/cached_network_image.dart';
import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/add_screen/cubit/add_post_cubit.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/networking/api_constants.dart';
import '../../../../../../../core/theming/colors.dart';
import '../../../../../../../core/theming/styles.dart';
import '../../../../../../carMake/carMake_model.dart';
import '../../../../../../carMake/carMake_service.dart';
import '../../../../../../carModel/carModel.dart';
import '../../../../../../carModel/carModel_service.dart';
import '../../../../../../carTrim/carTrim_model.dart';
import '../../../../../../carTrim/carTrim_service.dart';
import '../../../../../../posts/variable/add&update.dart';

class BrandInformationWidget extends StatefulWidget {
  const BrandInformationWidget({super.key});

  @override
  State<BrandInformationWidget> createState() => _BrandInformationWidgetState();
}

class _BrandInformationWidgetState extends State<BrandInformationWidget> {
  late final CarMakeService carMakeService;
  late Future<List<CarMake>> carMakesFuture;
  CarMake? selectedCarMake; // Selected car make

  late final CarModelService carModelService; // Car model service
  Future<List<CarModel>>? carModelsFuture; // Future to fetch car models
  CarModel? selectedCarModel; // Selected car model

  late final CarTrimService _carTrimService;
  Future<List<CarTrim>>? _carTrimsFuture;
  CarTrim? _selectedCarTrim;

  @override
  void initState() {
    super.initState();
    carMakeService = CarMakeService(Dio());
    carMakesFuture = carMakeService.getCarMakes();

    carModelService = CarModelService();
    _carTrimService = CarTrimService(Dio());
  }

  void _fetchCarModels(int carMakeId) {
    setState(() {
      carModelsFuture = carModelService.getCarModelsByMakeId(carMakeId);
      selectedCarModel = null; // Reset selected car model
    });
  }

  void _fetchCarTrim(int carModelId) {
    setState(() {
      _carTrimsFuture = _carTrimService.getCarTrims(carModelId);
    });
  }

  @override
  Widget build(BuildContext context) {
    AddPostCubit cubit = AddPostCubit.get(context)!;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 2.0.w),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.0.w, vertical: 4.0.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Brand Information",
                style: TextStyles.font14BlackBold(context),
              ),
              verticalSpace(6),

              // FutureBuilder for Car Make Dropdown
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 2.0.w),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: 4.0.w, vertical: 4.0.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Car Make Dropdown
                        FutureBuilder<List<CarMake>>(
                          future: carMakesFuture,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Center(
                                  child: CupertinoActivityIndicator());
                            } else if (snapshot.hasError) {
                              return Center(
                                  child: Text('Error: ${snapshot.error}'));
                            } else if (!snapshot.hasData ||
                                snapshot.data!.isEmpty) {
                              return const Center(
                                  child: Text("No car makes available."));
                            }

                            final carMakes = snapshot.data!;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Car Make',
                                  style: TextStyles.font14DarkBlueMedium(context),
                                ),
                                const SizedBox(height: 8),
                                DropdownButtonFormField<CarMake>(
                                  decoration: InputDecoration(
                                    isDense: true,
                                    contentPadding: EdgeInsets.symmetric(
                                        horizontal: 20.w, vertical: 12.h),
                                    focusedBorder: OutlineInputBorder(
                                      borderSide:  BorderSide(
                                        color: ColorsManager.mainBlue(context),
                                        width: 1.3,
                                      ),
                                      borderRadius: BorderRadius.circular(16.0),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderSide:  BorderSide(
                                        color: ColorsManager.lighterGray(context),
                                        width: 1.3,
                                      ),
                                      borderRadius: BorderRadius.circular(16.0),
                                    ),
                                    labelStyle:
                                        TextStyles.font14LightGrayRegular(context),
                                    labelText: "Car Make",
                                    fillColor: ColorsManager.moreLightGray(context),
                                    filled: true,
                                  ),
                                  style: TextStyles.font14DarkBlueMedium(context),
                                  value: selectedCarMake,
                                  isExpanded: true,
                                  items: carMakes.map((carMake) {
                                    return DropdownMenuItem<CarMake>(
                                      value: carMake,
                                      child: Row(
                                        children: [
                                          // Display car image if available
                                          carMake.image != null &&
                                                  carMake.image!.isNotEmpty
                                              ? CachedNetworkImage(
                                                  imageUrl: '${ApiConstants.imageApi}${carMake.image}',
                                                  width: 24,
                                                  height: 24,
                                                  fit: BoxFit.cover,
                                                  placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                                                  errorWidget: (context, url, error) => const Icon(Icons.error),
                                                )
                                              : const Icon(Icons.car_repair,
                                                  size: 24),
                                          const SizedBox(width: 8),
                                          // Display car make name
                                          Text(carMake.name ?? "Unknown"),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (CarMake? value) {
                                    setState(() {
                                      selectedCarMake = value;
                                      //selectedCarModel = null; // Reset selected car model
                                    });
                                    // Fetch car models for selected car make
                                    if (selectedCarMake != null) {
                                      _fetchCarModels(selectedCarMake!.id!);
                                      // _fetchCarTrim(selectedCarModel!.id!);
                                    }
                                    carMakeValue = selectedCarMake!.name;
                                    print(
                                        "cubit.carMakeValue<<${carMakeValue}");
                                  },
                                ),
                              ],
                            );
                          },
                        ),
                        verticalSpace(6),

                        // Car Model Dropdown
                        if (selectedCarMake != null)
                          FutureBuilder<List<CarModel>>(
                            future: carModelsFuture,
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const Center(
                                    child: CupertinoActivityIndicator());
                              } else if (snapshot.hasError) {
                                return Center(
                                    child: Text('Error: ${snapshot.error}'));
                              } else if (!snapshot.hasData ||
                                  snapshot.data!.isEmpty) {
                                return const Center(
                                    child: Text("No car models available."));
                              }

                              final carModels = snapshot.data!;

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Car Model',
                                    style: TextStyles.font14DarkBlueMedium(context),
                                  ),
                                  const SizedBox(height: 8),
                                  DropdownButtonFormField<CarModel>(
                                    decoration: InputDecoration(
                                      isDense: true,
                                      contentPadding: EdgeInsets.symmetric(
                                          horizontal: 20.w, vertical: 12.h),
                                      focusedBorder: OutlineInputBorder(
                                        borderSide:  BorderSide(
                                          color: ColorsManager.mainBlue(context),
                                          width: 1.3,
                                        ),
                                        borderRadius:
                                            BorderRadius.circular(16.0),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderSide:  BorderSide(
                                          color: ColorsManager.lighterGray(context),
                                          width: 1.3,
                                        ),
                                        borderRadius:
                                            BorderRadius.circular(16.0),
                                      ),
                                      labelStyle:
                                          TextStyles.font14LightGrayRegular(context),
                                      labelText: "Car Model",
                                      fillColor: ColorsManager.moreLightGray(context),
                                      filled: true,
                                    ),
                                    style: TextStyles.font14DarkBlueMedium(context),
                                    value: selectedCarModel,
                                    isExpanded: true,
                                    items: carModels.map((carModel) {
                                      return DropdownMenuItem<CarModel>(
                                        value:
                                            carModel, // Ensure `carModel` is unique
                                        child: Text(carModel.name ?? "Unknown"),
                                      );
                                    }).toList(),
                                    onChanged: (CarModel? value) {
                                      setState(() {
                                        selectedCarModel = value;
                                        _fetchCarTrim(selectedCarModel!.id!);
                                      });
                                      carModelValue =
                                          selectedCarModel!.name;
                                      print(
                                          "Selected Car Model: ${carModelValue}");
                                    },
                                  ),
                                ],
                              );
                            },
                          ),

                        verticalSpace(6),
                        //car model drop down
                        if (selectedCarModel != null)
                          FutureBuilder<List<CarTrim>>(
                            future: _carTrimsFuture,
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const Center(
                                    child: CupertinoActivityIndicator());
                              } else if (snapshot.hasError) {
                                return Center(
                                    child: Text('Error: ${snapshot.error}'));
                              } else if (!snapshot.hasData ||
                                  snapshot.data!.isEmpty) {
                                return const Center(
                                    child: Text("No car trims available."));
                              }

                              final carTrims = snapshot.data!;
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Car Trim',
                                    style: TextStyles.font14DarkBlueMedium(context),
                                  ),
                                  DropdownButtonFormField<CarTrim>(
                                    decoration: InputDecoration(
                                      isDense: true,
                                      contentPadding: EdgeInsets.symmetric(
                                          horizontal: 20.w, vertical: 12.h),
                                      focusedBorder: OutlineInputBorder(
                                        borderSide:  BorderSide(
                                          color: ColorsManager.mainBlue(context),
                                          width: 1.3,
                                        ),
                                        borderRadius:
                                            BorderRadius.circular(16.0),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderSide:  BorderSide(
                                          color: ColorsManager.lighterGray(context),
                                          width: 1.3,
                                        ),
                                        borderRadius:
                                            BorderRadius.circular(16.0),
                                      ),
                                      labelStyle:
                                          TextStyles.font14LightGrayRegular(context),
                                      labelText: "Car Trim",
                                      fillColor: ColorsManager.moreLightGray(context),
                                      filled: true,
                                    ),
                                    style: TextStyles.font14DarkBlueMedium(context),
                                    value: _selectedCarTrim,
                                    isExpanded: true,
                                    //hint: Text('Select Car Trim'),
                                    items: carTrims.map((carTrim) {
                                      return DropdownMenuItem<CarTrim>(
                                        value: carTrim,
                                        child: Text(carTrim.name!),
                                      );
                                    }).toList(),
                                    onChanged: (CarTrim? value) {
                                      setState(() {
                                        _selectedCarTrim = value;
                                      });
                                      carTrimValue =
                                          _selectedCarTrim!.name;
                                      print(
                                          "Selected Car Trim: ${carTrimValue}");
                                    },
                                  ),
                                ],
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              verticalSpace(6),

              /// Model Year Dropdown
              DropdownButtonFormField<String>(
                value:  modelYearValue?? null,
                onChanged: (String? newValue) {
                  // Update the selected value
                  modelYearValue = newValue ?? '';
                },
                items: cubit.modelYearList
                    .map<DropdownMenuItem<String>>((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                style: TextStyles.font14DarkBlueMedium(context),
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                  focusedBorder: OutlineInputBorder(
                    borderSide:  BorderSide(
                      color: ColorsManager.mainBlue(context),
                      width: 1.3,
                    ),
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide:  BorderSide(
                      color: ColorsManager.lighterGray(context),
                      width: 1.3,
                    ),
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderSide: const BorderSide(
                      color: Colors.red,
                      width: 1.3,
                    ),
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderSide: const BorderSide(
                      color: Colors.red,
                      width: 1.3,
                    ),
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                  labelStyle: TextStyles.font14LightGrayRegular(context),
                  labelText: 'Model Year',
                  fillColor: ColorsManager.moreLightGray(context),
                  filled: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
