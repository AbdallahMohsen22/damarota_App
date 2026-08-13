import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/helpers/multi_select_bottom_sheet.dart';
import '../../../core/helpers/showFutureMultiSelectBottomSheet.dart';
import '../../../core/helpers/spacing.dart';
import '../../../core/theming/colors.dart';
import '../../../core/theming/gradientscolor.dart';
import '../../../core/theming/styles.dart';
import '../../../generated/l10n.dart';
import '../../carMake/carMake_model.dart';
import '../../carMake/carMake_service.dart';
import '../../carModel/carModel.dart';
import '../../carModel/carModel_service.dart';
import '../../carTrim/carTrim_model.dart';
import '../../carTrim/carTrim_service.dart';
import '../../share/currency_input.dart';
import '../../share/currency_type.dart';
import '../cubit/sorrting_cubit.dart';
import '../sort_filter_variable.dart';

class FilterrBrandInformation extends StatefulWidget {
  final bool? isrental;
  const FilterrBrandInformation({super.key, this.isrental = false});

  @override
  State<FilterrBrandInformation> createState() =>
      _FilterrBrandInformationState();
}

class _FilterrBrandInformationState extends State<FilterrBrandInformation> {
  /////////////

  double sortMinPrice = 0;
  double sortMaxPrice = 10000000;
  RangeValues _priceRangeValues = const RangeValues(0, 10000000);
  CurrencyType _selectedCurrency = CurrencyType.AED;
  final double exchangeRate = 3.67;

  late TextEditingController minPriceController;
  late TextEditingController maxPriceController;
  //////////////

  late final CarMakeService carMakeService;
  late Future<List<CarMake>> carMakesFuture;
  CarMake? selectedCarMake; // Selected car make

  late final CarModelService carModelService; // Car model service
  Future<List<CarModel>>? carModelsFuture; // Future to fetch car models
  CarModel? selectedCarModel; // Selected car model

  late final CarTrimService _carTrimService;
  Future<List<CarTrim>>? _carTrimsFuture;

  @override
  void initState() {
    super.initState();
    ////////////////
    minPriceController = TextEditingController();
    maxPriceController = TextEditingController();

    sortMinPrice = globalsortminprice ?? 0;
    sortMaxPrice = globalsortmaxprice ?? 10000000;
    _priceRangeValues = RangeValues(sortMinPrice, sortMaxPrice);

    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   if (_selectedCurrency == CurrencyType.USD) {
    //     setState(() {
    //       sortMinPrice = 0;
    //       sortMaxPrice = 10000000 / exchangeRate;
    //       _priceRangeValues = RangeValues(0, sortMaxPrice);
    //     });
    //   }
    //
    //   // minPriceController.text = formatPriceForDisplay(sortMinPrice);
    //   // maxPriceController.text = formatPriceForDisplay(sortMaxPrice);
    //   minPriceController.text = formatNumberWithCommas(sortMinPrice);
    //   maxPriceController.text = formatNumberWithCommas(sortMaxPrice);
    // });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_selectedCurrency == CurrencyType.USD) {
        setState(() {
          sortMinPrice = 0;
          sortMaxPrice = 10000000 / exchangeRate;
          _priceRangeValues = RangeValues(0, sortMaxPrice);
        });
      }

      // تحديث الحقول بالفواصل عند الإنشاء
      minPriceController.text = formatNumberWithCommas(sortMinPrice);
      maxPriceController.text = formatNumberWithCommas(sortMaxPrice);
    });
    ////////////////
    carMakeService = CarMakeService(Dio());
    carMakesFuture = carMakeService.getCarMakes();

    carModelService = CarModelService();
    _carTrimService = CarTrimService(Dio());

    carMakesFuture.then((carMakes) {
      if (carMakes.isNotEmpty) {
        final firstMakeId = carMakes[0].id!;
        setState(() {
          selectedCarMake = carMakes[0];
          carModelsFuture = carModelService.getCarModelsByMakeId(firstMakeId);
        });

        carModelService.getCarModelsByMakeId(firstMakeId).then((carModels) {
          if (carModels.isNotEmpty) {
            final firstModelId = carModels[0].id!;
            setState(() {
              selectedCarModel = carModels[0];
              _carTrimsFuture = _carTrimService.getCarTrims(firstModelId);
            });
          }
        });
      }
    });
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
  void dispose() {
    minPriceController.dispose();
    maxPriceController.dispose();
    selectedCarMake = null;
    selectedCarModel = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SortingCubits sortCubit = SortingCubits.get(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 2.0.w),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(7),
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
              FutureBuilder<List<CarMake>>(
                future: carMakesFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CupertinoActivityIndicator());
                  } else if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text("No car makes available."));
                  }

                  final carMakes = snapshot.data!;
                  List<String> carMakeOptions = carMakes
                      .map((make) => make.name ?? "Unknown")
                      .toList();
                  List<String> selectedCarMakes = sortCarMake ?? [];

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () {
                          //showMultiSelectBottomSheet(
                          showFutureMultiSelectBottomSheet(
                            context: context,
                            label: 'Car Make',
                            //options: carMakeOptions,
                            futureOptions: carMakesFuture.then(
                              (data) =>
                                  data.map((e) => e.name ?? 'Unknown').toList(),
                            ),
                            selectedValues: selectedCarMakes,
                            onChanged: (List<String> selected) {
                              setState(() {
                                sortCarMake = selected;

                                // Find the corresponding CarMake object for the first selected make
                                if (selected.isNotEmpty &&
                                    selected[0] != 'All') {
                                  selectedCarMake = carMakes.firstWhereOrNull(
                                    (make) => make.name == selected[0],
                                  );

                                  // If we found a match, fetch the models
                                  if (selectedCarMake != null &&
                                      selectedCarMake!.id != null) {
                                    _fetchCarModels(selectedCarMake!.id!);
                                  }
                                } else {
                                  selectedCarMake = null;
                                  selectedCarModel = null;
                                }

                                sortCubit.sortFilterAllField();
                              });
                            },
                          );
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 12.h,
                          ),
                          decoration: BoxDecoration(
                            color: ColorsManager.moreLightGray(context),
                            borderRadius: BorderRadius.circular(7.r),
                            border: Border.all(
                              color: ColorsManager.lighterGray(context),
                              width: 1.3,
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(
                                'Car Make',
                                style: TextStyles.font14LightGrayRegular(
                                  context,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                selectedCarMakes.isEmpty
                                    ? 'Select Options'
                                    : '${_getSelectedCount(selectedCarMakes, carMakeOptions)} Selected',
                                style: TextStyles.font14GrayRegular(context),
                              ),
                              // Text(
                              //   selectedCarMakes
                              //           .isEmpty
                              //       ? 'Select Options'
                              //       : '${selectedCarMakes.contains('All') ? carMakeOptions.length - 1 : selectedCarMakes.length} Selected',
                              //   style: TextStyles
                              //       .font14GrayRegular,
                              // ),
                              const Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              verticalSpace(6),
              FutureBuilder<List<CarModel>>(
                future: carModelsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CupertinoActivityIndicator());
                  } else if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(
                      child: Text("No car models available."),
                    );
                  }

                  final carModels = snapshot.data!;
                  List<String> carModelOptions = carModels
                      .map((model) => model.name ?? "Unknown")
                      .toList();
                  List<String> selectedCarModels = sortCarModel ?? [];

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Text(
                      //   'Car Model',
                      //   style: TextStyles
                      //       .font14DarkBlueMedium,
                      // ),
                      // const SizedBox(height: 8),
                      InkWell(
                        onTap: () {
                          showFutureMultiSelectBottomSheet(
                            context: context,
                            label: 'Car Model',
                            futureOptions: carModelsFuture!.then(
                              (data) =>
                                  data.map((e) => e.name ?? 'Unknown').toList(),
                            ),
                            selectedValues: selectedCarModels,
                            onChanged: (List<String> selected) {
                              setState(() {
                                sortCarModel = selected;

                                // Find the corresponding CarModel object for the first selected model
                                if (selected.isNotEmpty &&
                                    selected[0] != 'All') {
                                  selectedCarModel = carModels.firstWhereOrNull(
                                    (model) => model.name == selected[0],
                                  );

                                  // If we found a match, fetch the trims
                                  if (selectedCarModel != null &&
                                      selectedCarModel!.id != null) {
                                    _fetchCarTrim(selectedCarModel!.id!);
                                  }
                                } else {
                                  selectedCarModel = null;
                                }

                                sortCubit.sortFilterAllField();
                              });
                            },
                          );
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 12.h,
                          ),
                          decoration: BoxDecoration(
                            color: ColorsManager.moreLightGray(context),
                            borderRadius: BorderRadius.circular(7),
                            border: Border.all(
                              color: ColorsManager.lighterGray(context),
                              width: 1.3,
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(
                                'Car Model',
                                style: TextStyles.font14LightGrayRegular(
                                  context,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                selectedCarModels.isEmpty
                                    ? 'Select Options'
                                    : '${_getSelectedCount(selectedCarModels, carModelOptions)} Selected',
                                style: TextStyles.font14GrayRegular(context),
                              ),
                              const Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              verticalSpace(6),
              FutureBuilder<List<CarTrim>>(
                future: _carTrimsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CupertinoActivityIndicator());
                  } else if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text("No car trims available."));
                  }

                  final carTrims = snapshot.data!;
                  List<String> carTrimOptions = carTrims
                      .map((trim) => trim.name ?? "Unknown")
                      .toList();
                  List<String> selectedCarTrims = sortCarTrim ?? [];

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Text(
                      //   'Car Trim',
                      //   style: TextStyles
                      //       .font14DarkBlueMedium,
                      // ),
                      // const SizedBox(height: 8),
                      InkWell(
                        onTap: () {
                          showFutureMultiSelectBottomSheet(
                            context: context,
                            label: 'Car Trim',
                            futureOptions: _carTrimsFuture!.then(
                              (data) =>
                                  data.map((e) => e.name ?? 'Unknown').toList(),
                            ),
                            // options: carTrimOptions,
                            selectedValues: selectedCarTrims,
                            onChanged: (List<String> selected) {
                              setState(() {
                                sortCarTrim = selected;

                                // Find the corresponding CarTrim object for the first selected trim
                                sortCubit.sortFilterAllField();
                              });
                            },
                          );
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 12.h,
                          ),
                          decoration: BoxDecoration(
                            color: ColorsManager.moreLightGray(context),
                            borderRadius: BorderRadius.circular(7),
                            border: Border.all(
                              color: ColorsManager.lighterGray(context),
                              width: 1.3,
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(
                                'Car Trim',
                                style: TextStyles.font14LightGrayRegular(
                                  context,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                selectedCarTrims.isEmpty
                                    ? 'Select Options'
                                    : '${_getSelectedCount(selectedCarTrims, carTrimOptions)} Selected',
                                style: TextStyles.font14GrayRegular(context),
                              ),
                              const Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              verticalSpace(6),
              InkWell(
                onTap: () {
                  showMultiSelectBottomSheet(
                    context: context,
                    label: 'Model Year',
                    options: sortCubit.modelYearList,
                    selectedValues: sortmodelyear!,
                    enableYearRange: true,
                    onChanged: (List<String> selected) {
                      setState(() {
                        sortmodelyear = selected;
                        //sortYear = true;
                        print(
                          "......sortmodelyear...............${sortmodelyear}",
                        );
                      });
                      sortCubit.sortFilterAllField();
                    },
                  );
                },
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 12.h,
                  ),
                  decoration: BoxDecoration(
                    color: ColorsManager.moreLightGray(context),
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(
                      color: ColorsManager.lighterGray(context),
                      width: 1.3,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        'Model Year',
                        style: TextStyles.font14LightGrayRegular(context),
                      ),
                      const Spacer(),
                      Text(
                        sortmodelyear!.isEmpty
                            ? 'Select Options'
                            : '${sortmodelyear!.contains('All') ? sortCubit.modelYearList.length - 1 : sortmodelyear!.length} Selected',
                        style: TextStyles.font14GrayRegular(context),
                      ),
                      const Icon(Icons.arrow_drop_down),
                    ],
                  ),
                ),
              ),
              verticalSpace(6),
              InkWell(
                onTap: () => _showPriceRangeBottomSheet(sortCubit),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 12.h,
                  ),
                  decoration: BoxDecoration(
                    color: ColorsManager.moreLightGray(context),
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(
                      color: ColorsManager.lighterGray(context),
                      width: 1.3,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        'Price Range',
                        style: TextStyles.font14LightGrayRegular(context),
                      ),
                      const Spacer(),
                      if (sortMinPrice > 0 || sortMaxPrice < 10000000)
                        Text(
                          '${formatPriceForDisplay(sortMinPrice)} - ${formatPriceForDisplay(sortMaxPrice)} ${_selectedCurrency.name}',
                          style: TextStyles.font14GrayRegular(context),
                        )
                      else
                        Text(
                          '${_selectedCurrency.name} Range',
                          style: TextStyles.font14GrayRegular(context),
                        ),
                      const Icon(Icons.arrow_drop_down),
                    ],
                  ),
                ),
              ),
              verticalSpace(6),
              if (sortConditionMotor != "New" && !widget.isrental!)
                InkWell(
                  onTap: () =>
                      _showKilometersRangeBottomSheet(sortCubit, context),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 12.h,
                    ),
                    decoration: BoxDecoration(
                      color: ColorsManager.moreLightGray(context),
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(
                        color: ColorsManager.lighterGray(context),
                        width: 1.3,
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(
                          'Kilometers Range',
                          style: TextStyles.font14LightGrayRegular(context),
                        ),
                        const Spacer(),
                        if (sortminkillo != null &&
                            sortmaxkillo != null &&
                            sortminkillo!.isNotEmpty &&
                            sortmaxkillo!.isNotEmpty)
                          Text(
                            '$sortminkillo - $sortmaxkillo km',
                            style: TextStyles.font14GrayRegular(context),
                          )
                        else
                          Text(
                            'Min - Max',
                            style: TextStyles.font14GrayRegular(context),
                          ),
                        const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                ),
              if (!widget.isrental!) verticalSpace(6),
              if (!widget.isrental!)
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          showMultiSelectBottomSheet(
                            context: context,
                            label: 'Millage Km Or Mile',
                            options: sortCubit.kilometresList,
                            selectedValues: sortMillageKm!,
                            onChanged: (List<String> selected) {
                              setState(() {
                                sortMillageKm = selected;
                              });
                              sortCubit.sortFilterAllField();
                            },
                          );
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 12.h,
                          ),
                          decoration: BoxDecoration(
                            color: ColorsManager.moreLightGray(context),
                            borderRadius: BorderRadius.circular(7),
                            border: Border.all(
                              color: ColorsManager.lighterGray(context),
                              width: 1.3,
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(
                                'Millage Km Or Mile',
                                style: TextStyles.font14LightGrayRegular(
                                  context,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                sortMillageKm!.isEmpty
                                    ? 'Select Options'
                                    : '${sortMillageKm!.contains('All') ? sortCubit.kilometresList.length - 1 : sortMillageKm!.length} Selected',
                                style: TextStyles.font14GrayRegular(context),
                              ),
                              const Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Show Number of KM/Mille dropdown only for add screen
                  ],
                ),
              verticalSpace(6),
            ],
          ),
        ),
      ),
    );
  }

  void _showKilometersRangeBottomSheet(
    SortingCubits cubit,
    BuildContext context,
  ) {
    const double minKilometers = 0;
    const double maxKilometers = 1000000;

    final double initialMin =
        (double.tryParse(sortminkillo ?? '') ?? minKilometers).clamp(
          minKilometers,
          maxKilometers,
        );
    final double initialMax =
        (double.tryParse(sortmaxkillo ?? '') ?? maxKilometers).clamp(
          initialMin,
          maxKilometers,
        );

    RangeValues kilometerRange = RangeValues(initialMin, initialMax);
    final TextEditingController minController = TextEditingController(
      text: formatNumberWithCommas(initialMin),
    );
    final TextEditingController maxController = TextEditingController(
      text: formatNumberWithCommas(initialMax),
    );
    String? kilometerRangeErrorMessage;

    double _calculateCoverage() {
      final double totalSpan = (maxKilometers - minKilometers).clamp(
        1,
        double.infinity,
      );
      return ((kilometerRange.end - kilometerRange.start) / totalSpan).clamp(
        0,
        1,
      );
    }

    void _setError(StateSetter setModalState, String message) {
      setModalState(() {
        kilometerRangeErrorMessage = message;
      });
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            double? _parseKilometerInput(String value) {
              final sanitized = value.replaceAll(',', '').trim();
              if (sanitized.isEmpty) return null;
              return double.tryParse(sanitized);
            }

            void _setControllerValue(
              TextEditingController controller,
              double value,
            ) {
              final formatted = formatNumberWithCommas(value);
              controller.value = TextEditingValue(
                text: formatted,
                selection: TextSelection.collapsed(offset: formatted.length),
              );
            }

            void _handleTextChanged(
              TextEditingController controller,
              bool isMin,
              String value,
            ) {
              final double? parsed = _parseKilometerInput(value);
              if (parsed == null) {
                setModalState(() => kilometerRangeErrorMessage = null);
                return;
              }
              final double clamped = parsed
                  .clamp(minKilometers, maxKilometers)
                  .toDouble();

              setModalState(() {
                double start = kilometerRange.start;
                double end = kilometerRange.end;

                if (isMin) {
                  start = clamped;
                  if (start > end) {
                    end = start;
                    _setControllerValue(maxController, end);
                  }
                } else {
                  end = clamped;
                  if (end < start) {
                    start = end;
                    _setControllerValue(minController, start);
                  }
                }

                kilometerRange = RangeValues(start, end);
                kilometerRangeErrorMessage = null;
              });

              _setControllerValue(controller, clamped);
            }

            void _syncFromSlider(RangeValues values) {
              setModalState(() {
                final double clampedStart = values.start.clamp(
                  minKilometers,
                  values.end,
                );
                final double clampedEnd = values.end.clamp(
                  clampedStart,
                  maxKilometers,
                );
                kilometerRange = RangeValues(clampedStart, clampedEnd);
                _setControllerValue(minController, clampedStart);
                _setControllerValue(maxController, clampedEnd);
                kilometerRangeErrorMessage = null;
              });
            }

            void _clearInputs() {
              setModalState(() {
                kilometerRange = const RangeValues(
                  minKilometers,
                  maxKilometers,
                );
                _setControllerValue(minController, minKilometers);
                _setControllerValue(maxController, maxKilometers);
                kilometerRangeErrorMessage = null;
              });
            }

            void _handleConfirm() {
              final double? parsedMin = _parseKilometerInput(
                minController.text,
              );
              final double? parsedMax = _parseKilometerInput(
                maxController.text,
              );

              if (parsedMin == null || parsedMax == null) {
                _setError(
                  setModalState,
                  'Please enter numeric kilometer values.',
                );
                return;
              }

              if (parsedMin < minKilometers || parsedMin > maxKilometers) {
                _setError(
                  setModalState,
                  'Min must be between ${minKilometers.toInt()} and ${maxKilometers.toInt()} km.',
                );
                return;
              }

              if (parsedMax < minKilometers || parsedMax > maxKilometers) {
                _setError(
                  setModalState,
                  'Max must be between ${minKilometers.toInt()} and ${maxKilometers.toInt()} km.',
                );
                return;
              }

              if (parsedMin > parsedMax) {
                _setError(setModalState, 'Min must be ≤ Max.');
                return;
              }

              setModalState(() {
                kilometerRange = RangeValues(
                  parsedMin.toDouble(),
                  parsedMax.toDouble(),
                );
                kilometerRangeErrorMessage = null;
              });

              setState(() {
                sortminkillo = parsedMin == minKilometers
                    ? null
                    : parsedMin.toStringAsFixed(0);
                sortmaxkillo = parsedMax == maxKilometers
                    ? null
                    : parsedMax.toStringAsFixed(0);
                cubit.sortFilterAllField();
              });

              Navigator.pop(context);
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 16.w,
                right: 16.w,
              ),
              child: Container(
                width: MediaQuery.of(context).size.width,
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12.r),
                    topRight: Radius.circular(12.r),
                  ),
                ),
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.w),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Select Kilometers Range',
                        style: TextStyles.font16BlackBold(context),
                      ),
                      verticalSpace(8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: minController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: 'Min Kilometers',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(7),
                                ),
                              ),
                              onChanged: (value) => _handleTextChanged(
                                minController,
                                true,
                                value,
                              ),
                            ),
                          ),
                          horizontalSpace(12),
                          Expanded(
                            child: TextField(
                              controller: maxController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: 'Max Kilometers',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(7),
                                ),
                              ),
                              onChanged: (value) => _handleTextChanged(
                                maxController,
                                false,
                                value,
                              ),
                            ),
                          ),
                        ],
                      ),
                      verticalSpace(16),
                      RangeSlider(
                        values: kilometerRange,
                        min: minKilometers,
                        max: maxKilometers,
                        // divisions: 100,
                        divisions: ((maxKilometers - minKilometers) / 1000)
                            .round(),
                        labels: RangeLabels(
                          kilometerRange.start.round().toString(),
                          kilometerRange.end.round().toString(),
                        ),
                        onChanged: _syncFromSlider,
                        activeColor: ColorsManager.deepGold(context),
                        inactiveColor: ColorsManager.lightGray(context),
                      ),
                      verticalSpace(8),
                      LinearProgressIndicator(
                        value: _calculateCoverage(),
                        color: ColorsManager.deepGold(context),
                        backgroundColor: ColorsManager.moreLightGray(context),
                        minHeight: 6,
                      ),
                      verticalSpace(8),
                      Text(
                        'Coverage ${(100 * _calculateCoverage()).toStringAsFixed(0)}%',
                        style: TextStyles.font14GrayRegular(context),
                      ),
                      verticalSpace(16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _clearInputs,
                              style: OutlinedButton.styleFrom(
                                padding: EdgeInsets.symmetric(vertical: 12.w),
                                side: BorderSide(
                                  color: ColorsManager.deepGold(context),
                                ),
                              ),
                              child: Text(
                                S.of(context).clear,
                                style: TextStyle(
                                  // color: ColorsManager.deepGold(context),
                                  foreground: ColorsManager.deepGoldPaint(
                                    context,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          horizontalSpace(12),
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: GradientsManager.mainGoldGradient(
                                  context,
                                ),
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: ElevatedButton(
                                onPressed: _handleConfirm,
                                style: ButtonStyle(
                                  backgroundColor:
                                      WidgetStateProperty.all<Color>(
                                        Colors.transparent,
                                      ),
                                  padding: WidgetStateProperty.all(
                                    const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                  ),
                                  shape:
                                      WidgetStateProperty.all<
                                        RoundedRectangleBorder
                                      >(
                                        RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            7,
                                          ),
                                        ),
                                      ),
                                ),
                                child: const Text(
                                  'Confirm',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (kilometerRangeErrorMessage != null) ...[
                        verticalSpace(10),
                        Text(
                          kilometerRangeErrorMessage!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  int _getSelectedCount(List<String> selected, List<String> allOptions) {
    if (selected.contains('All')) {
      return allOptions.length;
    }
    return selected.length;
  }

  // String formatPriceForDisplay(double value) {
  //   return value.toInt().toString(); // لا تحويل هنا
  // }

  String formatPriceForDisplay(double value) {
    return formatNumberWithCommas(value);
  }

  double parseDisplayedValueToAED(String input) {
    double parsed = double.tryParse(input) ?? 0;
    if (_selectedCurrency == CurrencyType.USD) {
      parsed *= exchangeRate; // هذا صحيح
    }
    return parsed;
  }

  String formatNumberWithCommas(double value) {
    return value.toInt().toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (match) => '${match.group(1)},',
    );
  }

  void _showPriceRangeBottomSheet(SortingCubits cubit) {
    final TextEditingController minCtrl = TextEditingController(
      text: formatPriceForDisplay(sortMinPrice),
    );
    final TextEditingController maxCtrl = TextEditingController(
      text: formatPriceForDisplay(sortMaxPrice),
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateModal) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                width: MediaQuery.of(
                  context,
                ).size.width, // يضمن عرض كامل الشاشة
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).scaffoldBackgroundColor, // خلفية بيضاء
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(7),
                    topRight: Radius.circular(77),
                  ),
                ),
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.w),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Select Price Range',
                        style: TextStyles.font16BlackBold(context),
                      ),
                      verticalSpace(8),

                      // Currency Radio
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Expanded(
                            child: RadioListTile<CurrencyType>(
                              title: const Text('AED'),
                              value: CurrencyType.AED,
                              groupValue: _selectedCurrency,
                              onChanged: (CurrencyType? value) {
                                setStateModal(() {
                                  _selectedCurrency = value!;
                                  double convertedMin = 0;
                                  double convertedMax = 10000000;

                                  sortMinPrice = convertedMin;
                                  sortMaxPrice = convertedMax;
                                  _priceRangeValues = RangeValues(
                                    convertedMin,
                                    convertedMax,
                                  );
                                  minCtrl.text = formatPriceForDisplay(
                                    convertedMin,
                                  );
                                  maxCtrl.text = formatPriceForDisplay(
                                    convertedMax,
                                  );
                                });
                              },
                            ),
                          ),
                          Expanded(
                            child: RadioListTile<CurrencyType>(
                              title: const Text('USD'),
                              value: CurrencyType.USD,
                              groupValue: _selectedCurrency,
                              onChanged: (CurrencyType? value) {
                                setStateModal(() {
                                  _selectedCurrency = value!;
                                  double convertedMin = 0;
                                  double convertedMax = 10000000 / exchangeRate;

                                  sortMinPrice = convertedMin;
                                  sortMaxPrice = convertedMax;
                                  _priceRangeValues = RangeValues(
                                    convertedMin,
                                    convertedMax,
                                  );
                                  minCtrl.text = formatPriceForDisplay(
                                    convertedMin,
                                  );
                                  maxCtrl.text = formatPriceForDisplay(
                                    convertedMax,
                                  );
                                });
                              },
                            ),
                          ),
                        ],
                      ),

                      verticalSpace(16),

                      // Min/Max Fields
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: minCtrl,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              decoration: InputDecoration(
                                labelText: 'Min Price',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(7),
                                ),
                              ),
                              onChanged: (value) {
                                if (value.isEmpty) {
                                  setStateModal(() {
                                    sortMinPrice = 0;
                                    final double safeEnd =
                                        _priceRangeValues.end < 0
                                        ? 0.0
                                        : _priceRangeValues.end;
                                    _priceRangeValues = RangeValues(
                                      0.0,
                                      safeEnd,
                                    );
                                  });
                                  return;
                                }

                                final raw =
                                    double.tryParse(
                                      value.replaceAll(',', ''),
                                    ) ??
                                    0;
                                double parsed = raw;
                                if (_selectedCurrency == CurrencyType.USD) {
                                  parsed *= exchangeRate;
                                }

                                setStateModal(() {
                                  sortMinPrice = parsed;
                                  final clampedStart = parsed
                                      .clamp(0, 10000000)
                                      .toDouble();
                                  final double ensuredEnd =
                                      _priceRangeValues.end < clampedStart
                                      ? clampedStart
                                      : _priceRangeValues.end;
                                  _priceRangeValues = RangeValues(
                                    clampedStart,
                                    ensuredEnd,
                                  );
                                });
                              },
                            ),
                          ),
                          horizontalSpace(12),
                          Expanded(
                            child: TextFormField(
                              controller: maxCtrl,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              decoration: InputDecoration(
                                labelText: 'Max Price',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(7),
                                ),
                              ),
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                CurrencyTextInputFormatter(
                                  maxValue: 10000000,
                                  currencyType: _selectedCurrency,
                                  exchangeRate: exchangeRate,
                                ),
                              ],
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Enter price';
                                }
                                final parsed = double.tryParse(value);
                                if (parsed == null) return 'Invalid number';
                                final valueInAED =
                                    _selectedCurrency == CurrencyType.USD
                                    ? parsed * exchangeRate
                                    : parsed;
                                if (valueInAED < sortMinPrice) {
                                  return 'Must be ≥ ${formatPriceForDisplay(sortMinPrice)}';
                                }
                                if (valueInAED > 10000000) {
                                  return 'Must be ≤ ${formatPriceForDisplay(10000000)}';
                                }
                                return null;
                              },
                              onChanged: (value) {
                                if (value.isEmpty) {
                                  setStateModal(() {
                                    sortMaxPrice = sortMinPrice;
                                    _priceRangeValues = RangeValues(
                                      _priceRangeValues.start,
                                      _priceRangeValues.start,
                                    );
                                  });
                                  return;
                                }

                                final raw =
                                    double.tryParse(
                                      value.replaceAll(',', ''),
                                    ) ??
                                    sortMinPrice;
                                double parsed = raw;
                                if (_selectedCurrency == CurrencyType.USD) {
                                  parsed *= exchangeRate;
                                }

                                setStateModal(() {
                                  sortMaxPrice = parsed;
                                  final safeEnd = parsed < sortMinPrice
                                      ? sortMinPrice
                                      : parsed;
                                  final clampedEnd = safeEnd.clamp(0, 10000000);
                                  _priceRangeValues = RangeValues(
                                    _priceRangeValues.start,
                                    clampedEnd.toDouble(),
                                  );
                                });
                              },
                            ),
                          ),
                        ],
                      ),

                      verticalSpace(16),

                      // RangeSlider
                      RangeSlider(
                        activeColor: ColorsManager.deepGold(context),
                        inactiveColor: ColorsManager.lightGray(context),
                        values: _priceRangeValues,
                        min: 0,
                        max: _selectedCurrency == CurrencyType.USD
                            ? 10000000 / exchangeRate
                            : 10000000,
                        divisions: 100,
                        labels: RangeLabels(
                          '${formatPriceForDisplay(_priceRangeValues.start)}',
                          '${formatPriceForDisplay(_priceRangeValues.end)}',
                        ),
                        onChanged: (values) {
                          setStateModal(() {
                            _priceRangeValues = values;
                            sortMinPrice = values.start;
                            sortMaxPrice = values.end;
                            minCtrl.text = formatPriceForDisplay(values.start);
                            maxCtrl.text = formatPriceForDisplay(values.end);
                          });
                        },
                      ),

                      verticalSpace(10),

                      // Actions
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                setStateModal(() {
                                  if (_selectedCurrency == CurrencyType.AED) {
                                    sortMinPrice = 0;
                                    sortMaxPrice = 10000000;
                                  } else {
                                    sortMinPrice = 0;
                                    sortMaxPrice = 10000000 / exchangeRate;
                                  }
                                  _priceRangeValues = RangeValues(
                                    sortMinPrice,
                                    sortMaxPrice,
                                  );
                                  minCtrl.text = formatPriceForDisplay(
                                    sortMinPrice,
                                  );
                                  maxCtrl.text = formatPriceForDisplay(
                                    sortMaxPrice,
                                  );
                                });
                              },
                              style: OutlinedButton.styleFrom(
                                padding: EdgeInsets.all(7.w),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(7),
                                ),
                                side: BorderSide(
                                  color: ColorsManager.deepGold(
                                    context,
                                  ), // ✅ لون البوردر
                                  width: 1, // يمكنك تغيير السماكة حسب الحاجة
                                ),
                              ),
                              child: const Text(
                                'Clear',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                          horizontalSpace(12),
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: GradientsManager.mainGoldGradient(
                                  context,
                                ),
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: ElevatedButton(
                                onPressed: () {
                                  setState(() {
                                    sortMinPrice = _priceRangeValues.start;
                                    sortMaxPrice = _priceRangeValues.end;
                                    double min = _priceRangeValues.start;
                                    double max = _priceRangeValues.end;

                                    if (_selectedCurrency == CurrencyType.USD) {
                                      globalsortminprice = min * exchangeRate;
                                      globalsortmaxprice = max * exchangeRate;
                                    } else {
                                      globalsortminprice = min;
                                      globalsortmaxprice = max;
                                    }

                                    cubit.sortFilterAllField();
                                  });

                                  Navigator.pop(context);
                                },
                                style: ButtonStyle(
                                  elevation: WidgetStateProperty.all(0),
                                  backgroundColor: WidgetStateProperty.all(
                                    Colors.transparent,
                                  ),
                                  padding: WidgetStateProperty.all(
                                    const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                  ),
                                  shape:
                                      WidgetStateProperty.all<
                                        RoundedRectangleBorder
                                      >(
                                        RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            7,
                                          ),
                                        ),
                                      ),
                                ),
                                child: const Text(
                                  'Confirm',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ),

                            // ElevatedButton(
                            //   onPressed: () {
                            //     setState(() {
                            //       sortMinPrice = _priceRangeValues.start;
                            //       sortMaxPrice = _priceRangeValues.end;
                            //       double min = _priceRangeValues.start;
                            //       double max = _priceRangeValues.end;
                            //
                            //       if (_selectedCurrency == CurrencyType.USD) {
                            //         // التحويل في الخلفية قبل الإرسال
                            //         globalsortminprice = min * exchangeRate;
                            //         globalsortmaxprice = max * exchangeRate;
                            //       } else {
                            //         globalsortminprice = min;
                            //         globalsortmaxprice = max;
                            //       }
                            //
                            //       cubit.sortFilterAllField();  // إرسال الفلاتر
                            //     });
                            //
                            //     Navigator.pop(context);
                            //   },
                            //   style: ButtonStyle(
                            //
                            //     backgroundColor: WidgetStateProperty.all<Color>(
                            //         ColorsManager.deepGold(context)),
                            //     padding: WidgetStateProperty.all(
                            //       const EdgeInsets.symmetric(
                            //           horizontal: 16, vertical: 8),
                            //     ),
                            //     shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                            //       RoundedRectangleBorder(
                            //           borderRadius: BorderRadius.circular(8)),
                            //     ),
                            //   ),
                            //   child: const Text('Confirm', style: TextStyle(color: Colors.white),),
                            // ),
                          ),
                        ],
                      ),

                      verticalSpace(10),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// import 'package:dio/dio.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:get/get.dart';
//
// import '../../../core/helpers/multi_select_bottom_sheet.dart';
// import '../../../core/helpers/showFutureMultiSelectBottomSheet.dart';
// import '../../../core/helpers/spacing.dart';
// import '../../../core/theming/colors.dart';
// import '../../../core/theming/styles.dart';
// import '../../carMake/carMake_model.dart';
// import '../../carMake/carMake_service.dart';
// import '../../carModel/carModel.dart';
// import '../../carModel/carModel_service.dart';
// import '../../carTrim/carTrim_model.dart';
// import '../../carTrim/carTrim_service.dart';
// import '../cubit/sorrting_cubit.dart';
// import '../sort_filter_variable.dart';
//
//
//
//
// enum CurrencyType { AED, USD }
//
// class FilterrBrandInformation extends StatefulWidget {
//   final bool? isrental;
//   const FilterrBrandInformation({super.key,this.isrental = false});
//
//   @override
//   State<FilterrBrandInformation> createState() => _FilterrBrandInformationState();
// }
//
// class _FilterrBrandInformationState extends State<FilterrBrandInformation> {
//
//   /////////////
//
//   double sortMinPrice = 0;
//   double sortMaxPrice = 10000000;
//   RangeValues _priceRangeValues = const RangeValues(0, 10000000);
//   CurrencyType _selectedCurrency = CurrencyType.AED;
//   final double exchangeRate = 3.67;
//
//   late TextEditingController minPriceController;
//   late TextEditingController maxPriceController;
//   //////////////
//
//   late final CarMakeService carMakeService;
//   late Future<List<CarMake>> carMakesFuture;
//   CarMake? selectedCarMake; // Selected car make
//
//   late final CarModelService carModelService; // Car model service
//   Future<List<CarModel>>? carModelsFuture; // Future to fetch car models
//   CarModel? selectedCarModel; // Selected car model
//
//   late final CarTrimService _carTrimService;
//   Future<List<CarTrim>>? _carTrimsFuture;
//   CarTrim? _selectedCarTrim;
//
//
//
//   @override
//   void initState() {
//     super.initState();
//     ////////////////
//     minPriceController = TextEditingController();
//     maxPriceController = TextEditingController();
//
//     sortMinPrice = 0;
//     sortMaxPrice = 10000000;
//     _priceRangeValues = const RangeValues(0, 10000000);
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (_selectedCurrency == CurrencyType.USD) {
//         setState(() {
//           sortMinPrice = 0;
//           sortMaxPrice = 10000000 / exchangeRate;
//           _priceRangeValues = RangeValues(0, sortMaxPrice);
//         });
//       }
//
//       minPriceController.text = formatPriceForDisplay(sortMinPrice);
//       maxPriceController.text = formatPriceForDisplay(sortMaxPrice);
//     });
//     ////////////////
//     carMakeService = CarMakeService(Dio());
//     carMakesFuture = carMakeService.getCarMakes();
//
//     carModelService = CarModelService();
//     _carTrimService = CarTrimService(Dio());
//
//
//     carMakesFuture.then((carMakes) {
//       if (carMakes.isNotEmpty) {
//         final firstMakeId = carMakes[0].id!;
//         setState(() {
//           selectedCarMake = carMakes[0];
//           carModelsFuture = carModelService.getCarModelsByMakeId(firstMakeId);
//         });
//
//         carModelService.getCarModelsByMakeId(firstMakeId).then((carModels) {
//           if (carModels.isNotEmpty) {
//             final firstModelId = carModels[0].id!;
//             setState(() {
//               selectedCarModel = carModels[0];
//               _carTrimsFuture = _carTrimService.getCarTrims(firstModelId);
//             });
//           }
//         });
//       }
//     });
//
//   }
//
//   void _fetchCarModels(int carMakeId) {
//     setState(() {
//       carModelsFuture = carModelService.getCarModelsByMakeId(carMakeId);
//       selectedCarModel = null; // Reset selected car model
//     });
//   }
//
//   void _fetchCarTrim(int carModelId) {
//     setState(() {
//       _carTrimsFuture = _carTrimService.getCarTrims(carModelId);
//     });
//   }
//
//
//   @override
//   void dispose() {
//     minPriceController.dispose();
//     maxPriceController.dispose();
//     selectedCarMake = null;
//     selectedCarModel = null;
//     _selectedCarTrim = null;
//     sortMinPrice = 0;
//     sortMaxPrice = 10000000;
//     _priceRangeValues = const RangeValues(0, 10000000);
//     _selectedCurrency = CurrencyType.AED;
//     //resetFilters();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     SortingCubits sortCubit = SortingCubits.get(context);
//     return  Padding(
//       padding: EdgeInsets.symmetric(horizontal: 2.0.w),
//       child: Container(
//         decoration: BoxDecoration(
//           color: Colors.grey[100],
//           borderRadius: BorderRadius.circular(10),
//         ),
//         child: Padding(padding:EdgeInsets.symmetric(horizontal: 4.0.w, vertical: 4.0.h,
//         ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 "Brand Information",
//                 style: TextStyles.font14BlackBold,
//               ),
//               FutureBuilder<List<CarMake>>(
//                 future: carMakesFuture,
//                 builder: (context, snapshot) {
//                   if (snapshot.connectionState ==
//                       ConnectionState.waiting) {
//                     return const Center(
//                         child:
//                             CupertinoActivityIndicator());
//                   } else if (snapshot.hasError) {
//                     return Center(
//                         child: Text(
//                             'Error: ${snapshot.error}'));
//                   } else if (!snapshot.hasData ||
//                       snapshot.data!.isEmpty) {
//                     return const Center(
//                         child: Text(
//                             "No car makes available."));
//                   }
//
//                   final carMakes = snapshot.data!;
//                   List<String> carMakeOptions =
//                       carMakes
//                           .map((make) =>
//                               make.name ?? "Unknown")
//                           .toList();
//                   List<String> selectedCarMakes =
//                       sortCarMake ?? [];
//
//                   return Column(
//                     crossAxisAlignment:
//                         CrossAxisAlignment.start,
//                     children: [
//                       InkWell(
//                         onTap: () {
//                           //showMultiSelectBottomSheet(
//                           showFutureMultiSelectBottomSheet(
//                           context: context,
//                             label: 'Car Make',
//                             //options: carMakeOptions,
//                             futureOptions: carMakesFuture.then(
//                           (data) => data.map((e) => e.name ?? 'Unknown').toList(),
//                           ),
//                             selectedValues:
//                                 selectedCarMakes,
//                             onChanged: (List<String>
//                                 selected) {
//                               setState(() {
//                                 sortCarMake =
//                                     selected;
//
//                                 // Find the corresponding CarMake object for the first selected make
//                                 if (selected
//                                         .isNotEmpty &&
//                                     selected[0] !=
//                                         'All') {
//                                   selectedCarMake =
//                                       carMakes
//                                           .firstWhereOrNull(
//                                     (make) =>
//                                         make.name ==
//                                         selected[0],
//                                   );
//
//                                   // If we found a match, fetch the models
//                                   if (selectedCarMake !=
//                                           null &&
//                                       selectedCarMake!
//                                               .id !=
//                                           null) {
//                                     _fetchCarModels(
//                                         selectedCarMake!
//                                             .id!);
//                                   }
//                                 } else {
//                                   selectedCarMake =
//                                       null;
//                                   selectedCarModel =
//                                       null;
//                                   _selectedCarTrim =
//                                       null;
//                                 }
//
//                                 sortCubit.sortFilterAllField();
//                               });
//                             },
//                           );
//                         },
//                         child: Container(
//                           padding:
//                               EdgeInsets.symmetric(
//                                   horizontal: 16.w,
//                                   vertical: 12.h),
//                           decoration: BoxDecoration(
//                             color: ColorsManager
//                                 .moreLightGray,
//                             borderRadius:
//                                 BorderRadius.circular(
//                                     16.r),
//                             border: Border.all(
//                               color: ColorsManager
//                                   .lighterGray,
//                               width: 1.3,
//                             ),
//                           ),
//                           child: Row(
//                             children: [
//                               Text(
//                                 'Car Make',
//                                 style: TextStyles
//                                     .font14LightGrayRegular,
//                               ),
//                               const Spacer(),
//                               Text(
//                                 selectedCarMakes.isEmpty
//                                     ? 'Select Options'
//                                     : '${_getSelectedCount(selectedCarMakes, carMakeOptions)} Selected',
//                                 style: TextStyles.font14GrayRegular,
//                               ),
//                               // Text(
//                               //   selectedCarMakes
//                               //           .isEmpty
//                               //       ? 'Select Options'
//                               //       : '${selectedCarMakes.contains('All') ? carMakeOptions.length - 1 : selectedCarMakes.length} Selected',
//                               //   style: TextStyles
//                               //       .font14GrayRegular,
//                               // ),
//                               const Icon(Icons
//                                   .arrow_drop_down),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ],
//                   );
//                 },
//               ),
//               verticalSpace(6),
//               FutureBuilder<List<CarModel>>(
//                   future: carModelsFuture,
//                   builder: (context, snapshot) {
//                     if (snapshot.connectionState ==
//                         ConnectionState.waiting) {
//                       return const Center(
//                           child:
//                               CupertinoActivityIndicator());
//                     } else if (snapshot.hasError) {
//                       return Center(
//                           child: Text(
//                               'Error: ${snapshot.error}'));
//                     } else if (!snapshot.hasData ||
//                         snapshot.data!.isEmpty) {
//                       return const Center(
//                           child: Text(
//                               "No car models available."));
//                     }
//
//                     final carModels = snapshot.data!;
//                     List<String> carModelOptions =
//                         carModels
//                             .map((model) =>
//                                 model.name ??
//                                 "Unknown")
//                             .toList();
//                     List<String> selectedCarModels =
//                         sortCarModel ?? [];
//
//                     return Column(
//                       crossAxisAlignment:
//                           CrossAxisAlignment.start,
//                       children: [
//                         // Text(
//                         //   'Car Model',
//                         //   style: TextStyles
//                         //       .font14DarkBlueMedium,
//                         // ),
//                         // const SizedBox(height: 8),
//                         InkWell(
//                           onTap: () {
//                             showFutureMultiSelectBottomSheet(
//                               context: context,
//                               label: 'Car Model',
//                               futureOptions:  carModelsFuture!.then(
//                                     (data) => data.map((e) => e.name ?? 'Unknown').toList(),
//                               ),
//                               selectedValues:
//                                   selectedCarModels,
//                               onChanged: (List<String>
//                                   selected) {
//                                 setState(() {
//                                   sortCarModel =
//                                       selected;
//
//                                   // Find the corresponding CarModel object for the first selected model
//                                   if (selected
//                                           .isNotEmpty &&
//                                       selected[0] !=
//                                           'All') {
//                                     selectedCarModel =
//                                         carModels
//                                             .firstWhereOrNull(
//                                       (model) =>
//                                           model
//                                               .name ==
//                                           selected[0],
//                                     );
//
//                                     // If we found a match, fetch the trims
//                                     if (selectedCarModel !=
//                                             null &&
//                                         selectedCarModel!
//                                                 .id !=
//                                             null) {
//                                       _fetchCarTrim(
//                                           selectedCarModel!
//                                               .id!);
//                                     }
//                                   } else {
//                                     selectedCarModel =
//                                         null;
//                                     _selectedCarTrim =
//                                         null;
//                                   }
//
//                                   sortCubit.sortFilterAllField();
//                                 });
//                               },
//                             );
//                           },
//                           child: Container(
//                             padding:
//                                 EdgeInsets.symmetric(
//                                     horizontal: 16.w,
//                                     vertical: 12.h),
//                             decoration: BoxDecoration(
//                               color: ColorsManager
//                                   .moreLightGray,
//                               borderRadius:
//                                   BorderRadius
//                                       .circular(16.r),
//                               border: Border.all(
//                                 color: ColorsManager
//                                     .lighterGray,
//                                 width: 1.3,
//                               ),
//                             ),
//                             child: Row(
//                               children: [
//                                 Text(
//                                   'Car Model',
//                                   style: TextStyles
//                                       .font14LightGrayRegular,
//                                 ),
//                                 const Spacer(),
//                                 Text(
//                                   selectedCarModels.isEmpty
//                                       ? 'Select Options'
//                                       : '${_getSelectedCount(selectedCarModels, carModelOptions)} Selected',
//                                   style: TextStyles.font14GrayRegular,
//                                 ),
//                                 const Icon(Icons
//                                     .arrow_drop_down),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ],
//                     );
//                   },
//                 ),
//               verticalSpace(6),
//               FutureBuilder<List<CarTrim>>(
//                   future: _carTrimsFuture,
//                   builder: (context, snapshot) {
//                     if (snapshot.connectionState ==
//                         ConnectionState.waiting) {
//                       return const Center(
//                           child:
//                               CupertinoActivityIndicator());
//                     } else if (snapshot.hasError) {
//                       return Center(
//                           child: Text(
//                               'Error: ${snapshot.error}'));
//                     } else if (!snapshot.hasData ||
//                         snapshot.data!.isEmpty) {
//                       return const Center(
//                           child: Text(
//                               "No car trims available."));
//                     }
//
//                     final carTrims = snapshot.data!;
//                     List<String> carTrimOptions =
//                         carTrims
//                             .map((trim) =>
//                                 trim.name ??
//                                 "Unknown")
//                             .toList();
//                     List<String> selectedCarTrims =
//                         sortCarTrim ?? [];
//
//                     return Column(
//                       crossAxisAlignment:
//                           CrossAxisAlignment.start,
//                       children: [
//                         // Text(
//                         //   'Car Trim',
//                         //   style: TextStyles
//                         //       .font14DarkBlueMedium,
//                         // ),
//                         // const SizedBox(height: 8),
//                         InkWell(
//                           onTap: () {
//                             showFutureMultiSelectBottomSheet(
//                               context: context,
//                               label: 'Car Trim',
//                               futureOptions:  _carTrimsFuture!.then(
//                                     (data) => data.map((e) => e.name ?? 'Unknown').toList(),
//                               ),
//                               // options: carTrimOptions,
//                               selectedValues:
//                                   selectedCarTrims,
//                               onChanged: (List<String>
//                                   selected) {
//                                 setState(() {
//                                   sortCarTrim =
//                                       selected;
//
//                                   // Find the corresponding CarTrim object for the first selected trim
//                                   if (selected
//                                           .isNotEmpty &&
//                                       selected[0] !=
//                                           'All') {
//                                     _selectedCarTrim =
//                                         carTrims
//                                             .firstWhereOrNull(
//                                       (trim) =>
//                                           trim.name ==
//                                           selected[0],
//                                     );
//                                   } else {
//                                     _selectedCarTrim =
//                                         null;
//                                   }
//
//                                   sortCubit.sortFilterAllField();
//                                 });
//                               },
//                             );
//                           },
//                           child: Container(
//                             padding:
//                                 EdgeInsets.symmetric(
//                                     horizontal: 16.w,
//                                     vertical: 12.h),
//                             decoration: BoxDecoration(
//                               color: ColorsManager
//                                   .moreLightGray,
//                               borderRadius:
//                                   BorderRadius
//                                       .circular(16.r),
//                               border: Border.all(
//                                 color: ColorsManager
//                                     .lighterGray,
//                                 width: 1.3,
//                               ),
//                             ),
//                             child: Row(
//                               children: [
//                                 Text(
//                                   'Car Trim',
//                                   style: TextStyles
//                                       .font14LightGrayRegular,
//                                 ),
//                                 const Spacer(),
//                                 Text(
//                                   selectedCarTrims.isEmpty
//                                       ? 'Select Options'
//                                       : '${_getSelectedCount(selectedCarTrims, carTrimOptions)} Selected',
//                                   style: TextStyles.font14GrayRegular,
//                                 ),
//
//                                 const Icon(Icons
//                                     .arrow_drop_down),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ],
//                     );
//                   },
//                 ),
//               verticalSpace(6),
//               InkWell(
//                 onTap: () {
//                   showMultiSelectBottomSheet(
//                     context: context,
//                     label: 'Model Year',
//                     options: sortCubit.modelYearList,
//                     selectedValues: sortmodelyear!,
//                     onChanged: (List<String> selected) {
//                       setState(() {
//                         sortmodelyear =  selected;
//                         //sortYear = true;
//                         print("......sortmodelyear...............${sortmodelyear}");
//
//                       });
//                       sortCubit.sortFilterAllField();
//
//
//                     },
//                   );
//                 },
//                 child: Container(
//                   padding: EdgeInsets.symmetric(
//                       horizontal: 16.w, vertical: 12.h),
//                   decoration: BoxDecoration(
//                     color: ColorsManager.moreLightGray,
//                     borderRadius: BorderRadius.circular(16.r),
//                     border: Border.all(
//                       color: ColorsManager.lighterGray,
//                       width: 1.3,
//                     ),
//                   ),
//                   child: Row(
//                     children: [
//                       Text(
//                         'Model Year',
//                         style: TextStyles.font14LightGrayRegular,
//                       ),
//                       const Spacer(),
//                       Text(
//                         sortmodelyear!.isEmpty
//                             ? 'Select Options'
//                             : '${sortmodelyear!.contains('All') ? sortCubit.modelYearList.length - 1 : sortmodelyear!.length} Selected',
//                         style: TextStyles.font14GrayRegular,
//                       ),
//                       const Icon(Icons.arrow_drop_down),
//                     ],
//                   ),
//                 ),
//               ),
//               verticalSpace(6),
//               InkWell(
//                 onTap: ()=> _showPriceRangeBottomSheet(sortCubit),
//                 child: Container(
//                   padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
//                   decoration: BoxDecoration(
//                     color: ColorsManager.moreLightGray,
//                     borderRadius: BorderRadius.circular(16.r),
//                     border: Border.all(
//                       color: ColorsManager.lighterGray,
//                       width: 1.3,
//                     ),
//                   ),
//                   child: Row(
//                     children: [
//                       Text(
//                         'Price Range',
//                         style: TextStyles.font14LightGrayRegular,
//                       ),
//                       const Spacer(),
//                       if (sortMinPrice > 0 || sortMaxPrice < 10000000)
//                         Text(
//                           '${formatPriceForDisplay(sortMinPrice)} - ${formatPriceForDisplay(sortMaxPrice)} ${_selectedCurrency.name}',
//                           style: TextStyles.font14GrayRegular,
//                         )
//                       else
//                         Text(
//                           '${_selectedCurrency.name} Range',
//                           style: TextStyles.font14GrayRegular,
//                         ),
//                       const Icon(Icons.arrow_drop_down),
//                     ],
//                   ),
//                 ),
//               ),
//               verticalSpace(6),
//               if(sortConditionMotor != "New" && !widget.isrental!)
//               InkWell(
//                 onTap: () => _showKilometersRangeBottomSheet(sortCubit),
//                 child: Container(
//                   padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
//                   decoration: BoxDecoration(
//                     color: ColorsManager.moreLightGray,
//                     borderRadius: BorderRadius.circular(16.r),
//                     border: Border.all(
//                       color: ColorsManager.lighterGray,
//                       width: 1.3,
//                     ),
//                   ),
//                   child: Row(
//                     children: [
//                       Text(
//                         'Kilometers Range',
//                         style: TextStyles.font14LightGrayRegular,
//                       ),
//                       const Spacer(),
//                       if (sortminkillo != null && sortmaxkillo != null &&
//                           sortminkillo!.isNotEmpty && sortmaxkillo!.isNotEmpty)
//                         Text(
//                           '$sortminkillo - $sortmaxkillo km',
//                           style: TextStyles.font14GrayRegular,
//                         )
//                       else
//                         Text(
//                           'Min - Max',
//                           style: TextStyles.font14GrayRegular,
//                         ),
//                       const Icon(Icons.arrow_drop_down),
//                     ],
//                   ),
//                 ),
//               ),
//
//             ],
//           ),
//       ),
//       ),
//
//
//     );
//   }
//
//   void _showKilometersRangeBottomSheet(SortingCubits cubit) {
//     final TextEditingController minController =
//     TextEditingController(text: sortminkillo);
//     final TextEditingController maxController =
//     TextEditingController(text: sortmaxkillo);
//
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       builder: (context) {
//         return Padding(
//           padding: EdgeInsets.only(
//             bottom: MediaQuery.of(context).viewInsets.bottom,
//           ),
//           child: Container(
//             padding: EdgeInsets.all(16.w),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Text(
//                   'Enter Kilometers Range',
//                   style: TextStyles.font16BlackBold,
//                 ),
//                 verticalSpace(8),
//                 TextFormField(
//                   controller: minController,
//                   keyboardType: TextInputType.number,
//                   decoration: InputDecoration(
//                     labelText: 'Min Kilometers',
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                   ),
//                 ),
//                 verticalSpace(8),
//                 TextFormField(
//                   controller: maxController,
//                   keyboardType: TextInputType.number,
//                   decoration: InputDecoration(
//                     labelText: 'Max Kilometers',
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                   ),
//                 ),
//                 verticalSpace(10),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                   children: [
//                     Expanded(
//                       child: ElevatedButton(
//                         onPressed: () {
//                           setState(() {
//                             sortminkillo = null;
//                             sortmaxkillo = null;
//                             minController.clear();
//                             maxController.clear();
//                             //cubit.sortFilterAllField();
//                           });
//                           //Navigator.pop(context);
//                         },
//                         style: ButtonStyle(
//                           backgroundColor:
//                           WidgetStateProperty.all<Color>(Colors.grey),
//                           padding: WidgetStateProperty.all(
//                             const EdgeInsets.symmetric(
//                                 horizontal: 16, vertical: 8),
//                           ),
//                           shape:
//                           WidgetStateProperty.all<RoundedRectangleBorder>(
//                             RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(8)),
//                           ),
//                         ),
//                         child: const Text('Clear',style: TextStyle(color:  Colors.white),),
//                       ),
//                     ),
//                     horizontalSpace(12),
//                     Expanded(
//                       child: ElevatedButton(
//                         onPressed: () {
//                           setState(() {
//                             sortminkillo = minController.text.isNotEmpty
//                                 ? minController.text
//                                 : null;
//                             sortmaxkillo = maxController.text.isNotEmpty
//                                 ? maxController.text
//                                 : null;
//                             // _updateFilterCount(cubit);
//                             cubit.sortFilterAllField();
//
//                           });
//                           Navigator.pop(context);
//                         },
//                         style: ButtonStyle(
//                           backgroundColor: WidgetStateProperty.all<Color>(
//                               ColorsManager.mainBlue),
//                           padding: WidgetStateProperty.all(
//                             const EdgeInsets.symmetric(
//                                 horizontal: 16, vertical: 8),
//                           ),
//                           shape: WidgetStateProperty.all<RoundedRectangleBorder>(
//                             RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(8)),
//                           ),
//                         ),
//
//                         child: const  Text('Confirm',style: TextStyle(color:  Colors.white),),
//                       ),
//                     ),
//                   ],
//                 ),
//                 verticalSpace(10),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
//   int _getSelectedCount(List<String> selected, List<String> allOptions) {
//     if (selected.contains('All')) {
//       return allOptions.length;
//     }
//     return selected.length;
//   }
//
//   String formatPriceForDisplay(double value) {
//     return value.toInt().toString(); // لا تحويل هنا
//   }
//
//   double parseDisplayedValueToAED(String input) {
//     double parsed = double.tryParse(input) ?? 0;
//     if (_selectedCurrency == CurrencyType.USD) {
//       parsed *= exchangeRate; // هذا صحيح
//     }
//     return parsed;
//   }
//
//
//   void _showPriceRangeBottomSheet(SortingCubits cubit) {
//     final TextEditingController minCtrl = TextEditingController(
//         text: formatPriceForDisplay(sortMinPrice));
//     final TextEditingController maxCtrl = TextEditingController(
//         text: formatPriceForDisplay(sortMaxPrice));
//
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setStateModal) {
//             return Padding(
//               padding: EdgeInsets.only(
//                 bottom: MediaQuery.of(context).viewInsets.bottom,
//               ),
//               child: Container(
//                 width: MediaQuery.of(context).size.width, // يضمن عرض كامل الشاشة
//                 decoration: BoxDecoration(
//                   color: Colors.white, // خلفية بيضاء
//                   borderRadius: BorderRadius.only(
//                     topLeft: Radius.circular(20.r),
//                     topRight: Radius.circular(20.r),
//                   ),
//                 ),
//                 padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.w),
//                 child: SingleChildScrollView(
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Text(
//                         'Select Price Range',
//                         style: TextStyles.font16BlackBold,
//                       ),
//                       verticalSpace(8),
//
//                       // Currency Radio
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: <Widget>[
//                           Expanded(
//                             child: RadioListTile<CurrencyType>(
//                               title: const Text('AED'),
//                               value: CurrencyType.AED,
//                               groupValue: _selectedCurrency,
//                               onChanged: (CurrencyType? value) {
//                                 setStateModal(() {
//                                   _selectedCurrency = value!;
//                                   double convertedMin = 0;
//                                   double convertedMax = 10000000;
//
//                                   sortMinPrice = convertedMin;
//                                   sortMaxPrice = convertedMax;
//                                   _priceRangeValues =
//                                       RangeValues(convertedMin, convertedMax);
//                                   minCtrl.text =
//                                       formatPriceForDisplay(convertedMin);
//                                   maxCtrl.text =
//                                       formatPriceForDisplay(convertedMax);
//                                 });
//                               },
//                             ),
//                           ),
//                           Expanded(
//                             child: RadioListTile<CurrencyType>(
//                               title: const Text('USD'),
//                               value: CurrencyType.USD,
//                               groupValue: _selectedCurrency,
//                               onChanged: (CurrencyType? value) {
//                                 setStateModal(() {
//                                   _selectedCurrency = value!;
//                                   double convertedMin = 0;
//                                   double convertedMax =
//                                       10000000 / exchangeRate;
//
//                                   sortMinPrice = convertedMin;
//                                   sortMaxPrice = convertedMax;
//                                   _priceRangeValues =
//                                       RangeValues(convertedMin, convertedMax);
//                                   minCtrl.text =
//                                       formatPriceForDisplay(convertedMin);
//                                   maxCtrl.text =
//                                       formatPriceForDisplay(convertedMax);
//                                 });
//                               },
//                             ),
//                           ),
//                         ],
//                       ),
//
//                       verticalSpace(16),
//
//                       // Min/Max Fields
//                       Row(
//                         children: [
//                           Expanded(
//                             child: TextFormField(
//                               controller: minCtrl,
//                               keyboardType: TextInputType.number,
//                               textAlign: TextAlign.center,
//                               decoration: InputDecoration(
//                                 labelText: 'Min Price',
//                                 border: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(10.r),
//                                 ),
//                               ),
//                               // onChanged: (value) {
//                               //   double parsed =
//                               //   parseDisplayedValueToAED(value);
//                               //   parsed = parsed.clamp(0, sortMaxPrice);
//                               //
//                               //   setStateModal(() {
//                               //     sortMinPrice = parsed;
//                               //     _priceRangeValues = RangeValues(
//                               //         parsed, _priceRangeValues.end);
//                               //     minCtrl.text =
//                               //         formatPriceForDisplay(parsed);
//                               //   });
//                               // },
//                               onChanged: (value) {
//                                 double parsed = double.tryParse(value.replaceAll(',', '')) ?? 0;
//                                 parsed = parsed.clamp(0, sortMaxPrice);
//
//                                 setStateModal(() {
//                                   sortMinPrice = parsed;
//                                   _priceRangeValues = RangeValues(parsed, _priceRangeValues.end);
//                                 });
//                               },
//
//                             ),
//                           ),
//                           horizontalSpace(12),
//                           Expanded(
//                             child: TextFormField(
//                               controller: maxCtrl,
//                               keyboardType: TextInputType.number,
//                               textAlign: TextAlign.center,
//                               decoration: InputDecoration(
//                                 labelText: 'Max Price',
//                                 border: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(10.r),
//                                 ),
//                               ),
//                               // onChanged: (value) {
//                               //   double parsed =
//                               //   parseDisplayedValueToAED(value);
//                               //   parsed = parsed.clamp(sortMinPrice, 10000000);
//                               //
//                               //   setStateModal(() {
//                               //     sortMaxPrice = parsed;
//                               //     _priceRangeValues = RangeValues(
//                               //         _priceRangeValues.start, parsed);
//                               //     maxCtrl.text =
//                               //         formatPriceForDisplay(parsed);
//                               //   });
//                               // },
//                               onChanged: (value) {
//                                 double parsed = double.tryParse(value.replaceAll(',', '')) ?? sortMinPrice;
//                                 parsed = parsed.clamp(sortMinPrice, 10000000);
//
//                                 setStateModal(() {
//                                   sortMaxPrice = parsed;
//                                   _priceRangeValues = RangeValues(_priceRangeValues.start, parsed);
//                                 });
//                               },
//
//                             ),
//                           ),
//                         ],
//                       ),
//
//                       verticalSpace(16),
//
//                       // RangeSlider
//                       RangeSlider(
//                         activeColor: ColorsManager.mainBlue,
//                         inactiveColor: ColorsManager.lightGray,
//                         values: _priceRangeValues,
//                         min: 0,
//                         max: _selectedCurrency == CurrencyType.USD
//                             ? 10000000 / exchangeRate
//                             : 10000000,
//                         divisions: 100,
//                         labels: RangeLabels(
//                           '${formatPriceForDisplay(_priceRangeValues.start)}',
//                           '${formatPriceForDisplay(_priceRangeValues.end)}',
//                         ),
//                         onChanged: (values) {
//                           setStateModal(() {
//                             _priceRangeValues = values;
//                             sortMinPrice = values.start;
//                             sortMaxPrice = values.end;
//                             minCtrl.text =
//                                 formatPriceForDisplay(values.start);
//                             maxCtrl.text =
//                                 formatPriceForDisplay(values.end);
//                           });
//                         },
//                       ),
//
//                       verticalSpace(10),
//
//                       // Actions
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                         children: [
//                           Expanded(
//                             child: OutlinedButton(
//                               onPressed: () {
//                                 setStateModal(() {
//                                   if (_selectedCurrency == CurrencyType.AED) {
//                                     sortMinPrice = 0;
//                                     sortMaxPrice = 10000000;
//                                   } else {
//                                     sortMinPrice = 0;
//                                     sortMaxPrice = 10000000 / exchangeRate;
//                                   }
//                                   _priceRangeValues = RangeValues(
//                                       sortMinPrice, sortMaxPrice);
//                                   minCtrl.text =
//                                       formatPriceForDisplay(sortMinPrice);
//                                   maxCtrl.text =
//                                       formatPriceForDisplay(sortMaxPrice);
//                                 });
//                               },
//                               style: ButtonStyle(
//                                 backgroundColor:
//                                 WidgetStateProperty.all<Color>(Colors.grey),
//                                 padding: WidgetStateProperty.all(
//                                   const EdgeInsets.symmetric(
//                                       horizontal: 16, vertical: 8),
//                                 ),
//                                 shape:
//                                 WidgetStateProperty.all<RoundedRectangleBorder>(
//                                   RoundedRectangleBorder(
//                                       borderRadius: BorderRadius.circular(8)),
//                                 ),
//                               ),
//                               child: const Text('Clear', style: TextStyle(color: Colors.white),),
//                             ),
//                           ),
//                           horizontalSpace(12),
//                           Expanded(
//                             child: ElevatedButton(
//                               onPressed: () {
//                                 setState(() {
//                                   sortMinPrice = _priceRangeValues.start;
//                                   sortMaxPrice = _priceRangeValues.end;
//                                   double min = _priceRangeValues.start;
//                                   double max = _priceRangeValues.end;
//
//                                   if (_selectedCurrency == CurrencyType.USD) {
//                                     // التحويل في الخلفية قبل الإرسال
//                                     globalsortminprice = min * exchangeRate;
//                                     globalsortmaxprice = max * exchangeRate;
//                                   } else {
//                                     globalsortminprice = min;
//                                     globalsortmaxprice = max;
//                                   }
//
//                                   cubit.sortFilterAllField();  // إرسال الفلاتر
//                                 });
//
//                                 Navigator.pop(context);
//                               },
//
//                               // onPressed: () {
//                               //   setState(() {
//                               //     sortMinPrice = _priceRangeValues.start;
//                               //     sortMaxPrice = _priceRangeValues.end;
//                               //     globalsortminprice = sortMinPrice;
//                               //     globalsortmaxprice = sortMaxPrice;
//                               //     cubit.sortFilterAllField();
//                               //   });
//                               //   Navigator.pop(context);
//                               // },
//                               style: ButtonStyle(
//                                 backgroundColor: WidgetStateProperty.all<Color>(
//                                     ColorsManager.mainBlue),
//                                 padding: WidgetStateProperty.all(
//                                   const EdgeInsets.symmetric(
//                                       horizontal: 16, vertical: 8),
//                                 ),
//                                 shape: WidgetStateProperty.all<RoundedRectangleBorder>(
//                                   RoundedRectangleBorder(
//                                       borderRadius: BorderRadius.circular(8)),
//                                 ),
//                               ),
//                               child: const Text('Confirm', style: TextStyle(color: Colors.white),),
//                             ),
//                           ),
//                         ],
//                       ),
//
//                       verticalSpace(10),
//                     ],
//                   ),
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
//
//
// }
