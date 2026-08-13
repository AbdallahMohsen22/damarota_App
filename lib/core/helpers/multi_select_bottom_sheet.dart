import 'package:flutter/material.dart';
import '../theming/colors.dart';
import '../theming/gradientscolor.dart';
import '../theming/styles.dart';
import '../../generated/l10n.dart';

void showMultiSelectBottomSheet({
  required BuildContext context,
  required String label,
  required List<String> options,
  required List<String> selectedValues,
  required Function(List<String>) onChanged,
  bool enableYearRange = false,
  String Function(BuildContext context, String rawValue)? optionLabelBuilder,
}) {
  List<String> tempSelected = List.from(selectedValues);
  bool showErrorMessage = false;
  String? yearRangeErrorMessage;

  final List<int> numericYearOptions =
      options.map((option) => int.tryParse(option)).whereType<int>().toList()
        ..sort();
  final bool useYearRangeUi =
      enableYearRange && numericYearOptions.isNotEmpty && options.length > 1;

  final double minAvailableYear = useYearRangeUi
      ? numericYearOptions.first.toDouble()
      : 0;
  final double maxAvailableYear = useYearRangeUi
      ? numericYearOptions.last.toDouble()
      : 0;

  List<int> selectedNumericYears = selectedValues
      .map((value) => int.tryParse(value))
      .whereType<int>()
      .toList();

  if (selectedValues.contains('All') ||
      selectedNumericYears.isEmpty && useYearRangeUi) {
    selectedNumericYears = List<int>.from(numericYearOptions);
  }

  RangeValues yearRangeValues = RangeValues(
    useYearRangeUi
        ? (selectedNumericYears.isNotEmpty
              ? selectedNumericYears.reduce((a, b) => a < b ? a : b).toDouble()
              : minAvailableYear)
        : 0,
    useYearRangeUi
        ? (selectedNumericYears.isNotEmpty
              ? selectedNumericYears.reduce((a, b) => a > b ? a : b).toDouble()
              : maxAvailableYear)
        : 0,
  );

  final TextEditingController minYearController = TextEditingController(
    text: useYearRangeUi ? yearRangeValues.start.round().toString() : '',
  );
  final TextEditingController maxYearController = TextEditingController(
    text: useYearRangeUi ? yearRangeValues.end.round().toString() : '',
  );

  showModalBottomSheet(
    isScrollControlled: true,
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setBottomSheetState) {
          if (useYearRangeUi) {
            double _calculateCoverage() {
              final totalSpan = (maxAvailableYear - minAvailableYear)
                  .abs()
                  .clamp(1, double.infinity);
              return ((yearRangeValues.end - yearRangeValues.start) / totalSpan)
                  .clamp(0, 1);
            }

            void _updateRange(RangeValues values) {
              setBottomSheetState(() {
                final double clampedStart = values.start.clamp(
                  minAvailableYear,
                  values.end,
                );
                final double clampedEnd = values.end.clamp(
                  clampedStart,
                  maxAvailableYear,
                );
                yearRangeValues = RangeValues(clampedStart, clampedEnd);
                minYearController.text = yearRangeValues.start
                    .round()
                    .toString();
                maxYearController.text = yearRangeValues.end.round().toString();
                yearRangeErrorMessage = null;
              });
            }

            void _handleConfirm() {
              void setError(String message) {
                setBottomSheetState(() {
                  yearRangeErrorMessage = message;
                });
              }

              final int? parsedMin = int.tryParse(
                minYearController.text.trim(),
              );
              final int? parsedMax = int.tryParse(
                maxYearController.text.trim(),
              );

              if (parsedMin == null || parsedMax == null) {
                setError(S.of(context).pleaseEnterNumericYears);
                return;
              }

              if (parsedMin < minAvailableYear ||
                  parsedMin > maxAvailableYear) {
                setError(
                  S
                      .of(context)
                      .fromYearMustBeBetween(
                        minAvailableYear.toInt().toString(),
                        maxAvailableYear.toInt().toString(),
                      ),
                );
                return;
              }

              if (parsedMax < minAvailableYear ||
                  parsedMax > maxAvailableYear) {
                setError(
                  S
                      .of(context)
                      .toYearMustBeBetween(
                        minAvailableYear.toInt().toString(),
                        maxAvailableYear.toInt().toString(),
                      ),
                );
                return;
              }

              if (parsedMin > parsedMax) {
                setError(S.of(context).fromYearLessOrEqualToYear);
                return;
              }

              setBottomSheetState(() {
                yearRangeValues = RangeValues(
                  parsedMin.toDouble(),
                  parsedMax.toDouble(),
                );
                yearRangeErrorMessage = null;
              });

              final List<String> generatedSelection = <String>[];
              final bool coversAll =
                  yearRangeValues.start <= minAvailableYear &&
                  yearRangeValues.end >= maxAvailableYear;

              if (coversAll) {
                generatedSelection.addAll(options);
              } else {
                for (final option in options) {
                  if (option == 'All') continue;
                  final int? year = int.tryParse(option);
                  if (year == null) continue;
                  if (year >= yearRangeValues.start.round() &&
                      year <= yearRangeValues.end.round()) {
                    generatedSelection.add(option);
                  }
                }
              }

              if (generatedSelection.isEmpty) {
                setError(S.of(context).unableToDetectYearsInRange);
                return;
              }

              onChanged(generatedSelection);
              Navigator.pop(context);
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(label, style: TextStyles.font18BlackBold(context)),
                    const SizedBox(height: 12),
                    Text(
                      S.of(context).selectYearRangeHint,
                      style: TextStyles.font14GrayRegular(context),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: minYearController,
                            decoration: InputDecoration(
                              labelText: S.of(context).fromLabel,
                              border: const OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                            onChanged: (_) {
                              setBottomSheetState(
                                () => yearRangeErrorMessage = null,
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextField(
                            controller: maxYearController,
                            decoration: InputDecoration(
                              labelText: S.of(context).toLabel,
                              border: const OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                            onChanged: (_) {
                              setBottomSheetState(
                                () => yearRangeErrorMessage = null,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    RangeSlider(
                      values: yearRangeValues,
                      min: minAvailableYear,
                      max: maxAvailableYear,
                      divisions: (maxAvailableYear - minAvailableYear).abs() < 1
                          ? null
                          : (maxAvailableYear - minAvailableYear).round(),
                      labels: RangeLabels(
                        yearRangeValues.start.round().toString(),
                        yearRangeValues.end.round().toString(),
                      ),
                      onChanged: _updateRange,
                      activeColor: ColorsManager.deepGold(context),
                      inactiveColor: ColorsManager.lightGray(context),
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: _calculateCoverage(),
                      color: ColorsManager.deepGold(context),
                      backgroundColor: ColorsManager.moreLightGray(context),
                      minHeight: 6,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      S
                          .of(context)
                          .coverageLabel(
                            (100 * _calculateCoverage()).toStringAsFixed(0),
                          ),
                      style: TextStyles.font14GrayRegular(context),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setBottomSheetState(() {
                                yearRangeValues = RangeValues(
                                  minAvailableYear,
                                  maxAvailableYear,
                                );
                                minYearController.text = minAvailableYear
                                    .round()
                                    .toString();
                                maxYearController.text = maxAvailableYear
                                    .round()
                                    .toString();
                                yearRangeErrorMessage = null;
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              side: BorderSide(
                                color: ColorsManager.deepGold(context),
                              ),
                            ),
                            child: Text(
                              S.of(context).clear,
                              style: TextStyle(
                                color: ColorsManager.deepGold(context),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: GradientsManager.mainGoldGradient(
                                context,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: ElevatedButton(
                              style: ButtonStyle(
                                backgroundColor: WidgetStateProperty.all(
                                  Colors.transparent,
                                ),
                                padding: WidgetStateProperty.all(
                                  const EdgeInsets.symmetric(vertical: 12),
                                ),
                                elevation: WidgetStateProperty.all(0),
                                shape:
                                    WidgetStateProperty.all<
                                      RoundedRectangleBorder
                                    >(
                                      RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                              ),
                              onPressed: _handleConfirm,
                              child: Text(
                                S.of(context).confirmButton,
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (yearRangeErrorMessage != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        yearRangeErrorMessage!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }

          return Container(
            height: MediaQuery.of(context).size.height * 0.6,
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, style: TextStyles.font18BlackBold(context)),
                const Divider(),
                if (showErrorMessage)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 16),
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            S.of(context).selectAtLeastOneOption,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: options.length,
                    itemBuilder: (context, index) {
                      final option = options[index];
                      final isSelected = tempSelected.contains(option);
                      final displayText =
                          optionLabelBuilder?.call(context, option) ?? option;

                      return CheckboxListTile(
                        title: Text(displayText),
                        value: isSelected,
                        onChanged: (bool? value) {
                          setBottomSheetState(() {
                            showErrorMessage = false;
                            if (option == 'All') {
                              if (value == true) {
                                tempSelected = List.from(options);
                              } else {
                                tempSelected = [];
                              }
                            } else {
                              if (value == true) {
                                tempSelected.add(option);
                                bool allRegularOptionsSelected = true;
                                for (var opt in options) {
                                  if (opt != 'All' &&
                                      !tempSelected.contains(opt)) {
                                    allRegularOptionsSelected = false;
                                    break;
                                  }
                                }
                                if (allRegularOptionsSelected &&
                                    !tempSelected.contains('All')) {
                                  tempSelected.add('All');
                                }
                              } else {
                                tempSelected.remove(option);
                                tempSelected.remove('All');
                              }
                            }
                          });
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      style: ButtonStyle(
                        backgroundColor: WidgetStateProperty.all<Color>(
                          Colors.grey,
                        ),
                        padding: WidgetStateProperty.all(
                          const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                        ),
                        shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        S.of(context).cancelButton,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      decoration: BoxDecoration(
                        gradient: GradientsManager.mainGoldGradient(context),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ElevatedButton(
                        style: ButtonStyle(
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
                              WidgetStateProperty.all<RoundedRectangleBorder>(
                                RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                        ),
                        onPressed: () {
                          if (tempSelected.isEmpty) {
                            setBottomSheetState(() => showErrorMessage = true);
                          } else {
                            onChanged(tempSelected);
                            Navigator.pop(context);
                          }
                        },
                        child: Text(
                          S.of(context).confirmButton,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
    },
  );
}
