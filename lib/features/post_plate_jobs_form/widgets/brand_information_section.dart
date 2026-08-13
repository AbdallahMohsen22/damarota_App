import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/helpers/car_make_arabic_names.dart';
import '../../../generated/l10n.dart';
import '../../../core/helpers/spacing.dart';
import '../../../core/networking/api_constants.dart';
import '../../../core/theming/colors.dart';
import '../../../core/theming/styles.dart';
import '../../../core/widgets/drop_down_button_list.dart';
import '../../carMake/carMake_model.dart';
import '../../carModel/carModel.dart';
import '../../carTrim/carTrim_model.dart';
import '../cubit/base_post_form_cubit.dart';
import '../data/post_form_constants.dart';

/// Brand Information section (Car Make, Car Model, Car Trim, Model Year).
/// Used by BOTH Add and Edit Post screens.
class BrandInformationSection extends StatefulWidget {
  const BrandInformationSection({
    super.key,
    required this.carMakesFuture,
    required this.onCarMakeSelected,
    required this.carModelsFuture,
    required this.onCarModelSelected,
    required this.carTrimsFuture,
    required this.onCarTrimSelected,
    this.selectedCarMake,
    this.selectedCarModel,
    this.selectedCarTrim,
    required this.onShowCarMakeSheet,
  });

  final Future<List<CarMake>> carMakesFuture;
  final ValueChanged<CarMake> onCarMakeSelected;
  final Future<List<CarModel>>? carModelsFuture;
  final ValueChanged<CarModel> onCarModelSelected;
  final Future<List<CarTrim>>? carTrimsFuture;
  final ValueChanged<CarTrim> onCarTrimSelected;
  final CarMake? selectedCarMake;
  final CarModel? selectedCarModel;
  final CarTrim? selectedCarTrim;
  final VoidCallback onShowCarMakeSheet;

  @override
  State<BrandInformationSection> createState() =>
      _BrandInformationSectionState();
}

class _BrandInformationSectionState extends State<BrandInformationSection> {
  /// Greyed-out, non-interactive field shown when the prerequisite step
  /// (e.g. Car Make for Car Model, Car Model for Car Trim) hasn't been
  /// completed yet.
  Widget _buildDisabledField(BuildContext context, String label) {
    return InputDecorator(
      decoration: InputDecoration(
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: ColorsManager.lighterGray(context).withValues(alpha: 0.6),
            width: 1.3,
          ),
          borderRadius: BorderRadius.circular(7.0),
        ),
        labelStyle: TextStyles.font14LightGrayRegular(
          context,
        ).copyWith(color: Colors.grey.shade400),
        labelText: label,
        fillColor: ColorsManager.moreLightGray(context).withValues(alpha: 0.55),
        filled: true,
        suffixIcon: Icon(
          Icons.arrow_drop_down,
          color: ColorsManager.lighterGray(context).withValues(alpha: 0.6),
        ),
      ),
    );
  }

  /// Tappable field that opens the shared single-select bottom sheet for
  /// any typed option list (CarModel, CarTrim, ...).
  Widget _buildBottomSheetField<T>({
    required BuildContext context,
    required String label,
    required T? currentValue,
    required String? currentLabel,
    required List<AppSingleSelectSheetOption<T>> options,
    required FormFieldValidator<T>? validator,
    required ValueChanged<T?> onSelected,
  }) {
    return FormField<T>(
      initialValue: currentValue,
      validator: validator,
      builder: (field) {
        return InkWell(
          borderRadius: BorderRadius.circular(7.0),
          onTap: () async {
            final selected = await showAppSingleSelectBottomSheet<T>(
              context: context,
              label: label,
              options: options,
            );
            if (selected != null) {
              field.didChange(selected);
              onSelected(selected);
            }
          },
          child: InputDecorator(
            isEmpty: currentLabel == null,
            decoration: InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 20.w,
                vertical: 12.h,
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color: ColorsManager.deepGold(context),
                  width: 1.3,
                ),
                borderRadius: BorderRadius.circular(7.0),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color: ColorsManager.lighterGray(context),
                  width: 1.3,
                ),
                borderRadius: BorderRadius.circular(7.0),
              ),
              labelStyle: TextStyles.font14LightGrayRegular(context),
              labelText: label,
              fillColor: ColorsManager.moreLightGray(context),
              filled: true,
              errorText: field.errorText,
              suffixIcon: Icon(
                Icons.arrow_drop_down,
                color: ColorsManager.deepGold(context),
              ),
            ),
            child: currentLabel != null
                ? Text(
                    currentLabel,
                    style: TextStyles.font14DarkBlueMedium(context),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  )
                : null,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<BasePostFormCubit>();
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
                S.of(context).brandInformation,
                style: TextStyles.font14BlackBold(context),
              ),
              verticalSpace(6),

              // ─── Car Make ───
              FutureBuilder<List<CarMake>>(
                future: widget.carMakesFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CupertinoActivityIndicator());
                  } else if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        S
                            .of(context)
                            .errorWithMessage(snapshot.error.toString()),
                      ),
                    );
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Center(
                      child: Text(S.of(context).noCarMakesAvailable),
                    );
                  }

                  return GestureDetector(
                    onTap: widget.onShowCarMakeSheet,
                    child: InputDecorator(
                      isEmpty: widget.selectedCarMake == null,
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 12.h,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: ColorsManager.deepGold(context),
                            width: 1.3,
                          ),
                          borderRadius: BorderRadius.circular(7.0),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: ColorsManager.lighterGray(context),
                            width: 1.3,
                          ),
                          borderRadius: BorderRadius.circular(7.0),
                        ),
                        labelStyle: TextStyles.font14LightGrayRegular(context),
                        labelText: S.of(context).carMake,
                        fillColor: ColorsManager.moreLightGray(context),
                        filled: true,
                        suffixIcon: Icon(
                          Icons.arrow_drop_down,
                          color: ColorsManager.deepGold(context),
                        ),
                      ),
                      child: widget.selectedCarMake != null
                          ? Row(
                              children: [
                                if (widget.selectedCarMake!.image != null &&
                                    widget.selectedCarMake!.image!.isNotEmpty)
                                  CachedNetworkImage(
                                    imageUrl:
                                        '${ApiConstants.imageApi}${widget.selectedCarMake!.image}',
                                    width: 24,
                                    height: 24,
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) => const Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                    errorWidget: (context, url, error) =>
                                        const Icon(
                                          Icons.directions_car,
                                          size: 24,
                                        ),
                                  )
                                else
                                  const Icon(Icons.car_repair, size: 24),
                                const SizedBox(width: 8),
                                Text(
                                  CarMakeArabicNames.display(
                                    context,
                                    widget.selectedCarMake!.name,
                                  ),
                                ),
                              ],
                            )
                          : null,
                    ),
                  );
                },
              ),
              verticalSpace(6),

              // ─── Car Model ───
              FutureBuilder<List<CarModel>>(
                future: widget.carModelsFuture,
                builder: (context, snapshot) {
                  final isMakeSelected = widget.selectedCarMake != null;

                  if (!isMakeSelected) {
                    return _buildDisabledField(context, S.of(context).carModel);
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CupertinoActivityIndicator());
                  } else if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        S
                            .of(context)
                            .errorWithMessage(snapshot.error.toString()),
                      ),
                    );
                  }

                  // De-duplicate models by (id + name) to avoid multiple
                  // equal values that break DropdownButton's assertion.
                  final rawModels = snapshot.data ?? [];
                  if (rawModels.isEmpty) {
                    return _buildDisabledField(context, S.of(context).carModel);
                  }

                  final Map<String, CarModel> uniqueModels = {};
                  for (final m in rawModels) {
                    final key = '${m.id ?? ''}-${m.name ?? ''}';
                    uniqueModels[key] = m;
                  }
                  final carModels = uniqueModels.values.toList();
                  debugPrint(
                    '🚗 CarModels for "${widget.selectedCarMake?.name}": ${carModels.map((m) => m.name).toList()}',
                  );

                  // Ensure the initial value is one of the items from this list
                  CarModel? initialModel;
                  if (widget.selectedCarModel != null) {
                    for (final m in carModels) {
                      if (m.id == widget.selectedCarModel!.id &&
                          m.name == widget.selectedCarModel!.name) {
                        initialModel = m;
                        break;
                      }
                    }
                  }

                  return _buildBottomSheetField<CarModel>(
                    context: context,
                    label: S.of(context).carModel,
                    currentValue: initialModel,
                    currentLabel: initialModel != null
                        ? (initialModel.name ?? S.of(context).unknownCarMake)
                        : null,
                    options: carModels
                        .map(
                          (carModel) => AppSingleSelectSheetOption<CarModel>(
                            value: carModel,
                            label:
                                carModel.name ?? S.of(context).unknownCarMake,
                            isSelected:
                                initialModel != null &&
                                carModel.id == initialModel.id &&
                                carModel.name == initialModel.name,
                          ),
                        )
                        .toList(),
                    validator: (value) {
                      if (value == null) {
                        return S.of(context).pleaseSelectCarModel;
                      }
                      return null;
                    },
                    onSelected: (value) {
                      if (value != null) widget.onCarModelSelected(value);
                    },
                  );
                },
              ),
              verticalSpace(6),

              // ─── Car Trim ───
              FutureBuilder<List<CarTrim>>(
                future: widget.carTrimsFuture,
                builder: (context, snapshot) {
                  final isModelSelected = widget.selectedCarModel != null;

                  if (!isModelSelected) {
                    return _buildDisabledField(context, S.of(context).carTrim);
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CupertinoActivityIndicator());
                  } else if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        S
                            .of(context)
                            .errorWithMessage(snapshot.error.toString()),
                      ),
                    );
                  }

                  // De-duplicate trims by (id + name) for the same reason.
                  final rawTrims = snapshot.data ?? [];
                  if (rawTrims.isEmpty) {
                    return _buildDisabledField(context, S.of(context).carTrim);
                  }

                  final Map<String, CarTrim> uniqueTrims = {};
                  for (final t in rawTrims) {
                    final key = '${t.id ?? ''}-${t.name ?? ''}';
                    uniqueTrims[key] = t;
                  }
                  final carTrims = uniqueTrims.values.toList();
                  debugPrint(
                    '🚗 CarTrims for "${widget.selectedCarModel?.name}": ${carTrims.map((t) => t.name).toList()}',
                  );

                  // Ensure the initial value is one of the items from this list
                  CarTrim? initialTrim;
                  if (widget.selectedCarTrim != null) {
                    for (final t in carTrims) {
                      if (t.id == widget.selectedCarTrim!.id &&
                          t.name == widget.selectedCarTrim!.name) {
                        initialTrim = t;
                        break;
                      }
                    }
                  }

                  return _buildBottomSheetField<CarTrim>(
                    context: context,
                    label: S.of(context).carTrim,
                    currentValue: initialTrim,
                    currentLabel: initialTrim != null
                        ? (initialTrim.name ?? 'Unknown')
                        : null,
                    options: carTrims
                        .map(
                          (carTrim) => AppSingleSelectSheetOption<CarTrim>(
                            value: carTrim,
                            label: carTrim.name ?? 'Unknown',
                            isSelected:
                                initialTrim != null &&
                                carTrim.id == initialTrim.id &&
                                carTrim.name == initialTrim.name,
                          ),
                        )
                        .toList(),
                    validator: (value) {
                      if (value == null) {
                        return S.of(context).pleaseSelectCarTrim;
                      }
                      return null;
                    },
                    onSelected: (value) {
                      if (value != null) widget.onCarTrimSelected(value);
                    },
                  );
                },
              ),
              verticalSpace(6),

              // ─── Model Year ───
              CustomDropdown(
                selectedValue: cubit.modelYearValue,
                label: S.of(context).modelYear,
                options: PostFormConstants.modelYearList,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return S.of(context).pleaseSelectModelYear;
                  }
                  return null;
                },
                onChanged: (value) {
                  cubit.updateModelYear(value);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
