import 'dart:async';
import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/widgets/app_text_form_field.dart';
import 'package:damarota_new/features/post/post_view.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../features/filtering_sorting/sort_filter_variable.dart';
import '../../features/home/screens/damarota_page_screens/trade_screens/trade_zone_screens/motor_zone/price_budget/search_price_cubit.dart';
import '../../features/post/model/post_model.dart';
import '../../features/share/currency_input.dart';
import '../../features/share/currency_type.dart';
import '../shared_constants.dart';
import '../theming/colors.dart';
import 'package:intl/intl.dart';

import '../theming/gradientscolor.dart';
import 'package:damarota_new/generated/l10n.dart';

enum RentType { Daily, Weekly, Monthly, Yearly }

class BudgetIndicator extends StatefulWidget {
  const BudgetIndicator({super.key});

  @override
  State<BudgetIndicator> createState() => _BudgetIndicatorState();
}

class _BudgetIndicatorState extends State<BudgetIndicator> {
  final TextEditingController _minPriceController = TextEditingController();
  final TextEditingController _maxPriceController = TextEditingController();
  double _minPrice = 0;
  double _maxPrice = 10000000;
  RangeValues _currentRange = const RangeValues(0, 10000000);
  Timer? _debounce;
  int resultCount = 0;
  bool _hasSearched = false;

  List<RentType> _selectedRentTypes = [];

  // 💸 متغير جديد لتحديد العملة
  CurrencyType _selectedCurrency = CurrencyType.AED;
  final double exchangeRate = 3.6;

  @override
  void initState() {
    super.initState();

    _minPriceController.text = formatValueForDisplay(_minPrice);
    _maxPriceController.text = formatValueForDisplay(_maxPrice);

    final searchCubit = context.read<SearchPriceCubit>();
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   _updatePostCount(searchCubit);
    // });
    _selectedRentTypes = [RentType.Daily]; // Default is Daily
  }

  @override
  void dispose() {
    resetFilters();
    _debounce?.cancel();
    _minPriceController.dispose();
    _maxPriceController.dispose();
    super.dispose();
  }

  String _translateRentType(BuildContext context, RentType type) {
    switch (type) {
      case RentType.Daily:
        return S.of(context).rentTypeDaily;
      case RentType.Weekly:
        return S.of(context).rentTypeWeekly;
      case RentType.Monthly:
        return S.of(context).rentTypeMonthly;
      case RentType.Yearly:
        return S.of(context).rentTypeYearly;
    }
  }

  void _updatePostCount(SearchPriceCubit cubit) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      final effectiveUserId = (uId != null && uId!.isNotEmpty)
          ? uId!
          : guestUserId;
      cubit.searchPostsByPrice(
        minPrice: _minPrice,
        maxPrice: _maxPrice,
        userId: effectiveUserId ?? "",
        businessGate: sortBusinessGate ?? '',
        conditionMotor: sortConditionMotor ?? '',
        isPreview: true,
        rentTypes: sortIsRent!
            ? _selectedRentTypes.map((e) => e.name).toList()
            : null,
      );
    });
  }

  void _handleMinPriceChange(String value, SearchPriceCubit cubit) {
    if (value.isEmpty) {
      setState(() => _minPrice = 0);
      _hasSearched = false;
      _updatePostCount(cubit);
      return;
    }

    double parsed = double.tryParse(value) ?? _minPrice;
    if (_selectedCurrency == CurrencyType.USD) {
      parsed *= exchangeRate;
    }

    /////////////////////
    if (parsed > _maxPrice) {
      // ✅ حماية الـ RangeSlider من الانهيار
      setState(() {
        _minPrice = _maxPrice; // إجبار القيم لتكون منطقية
        _currentRange = RangeValues(_maxPrice, _maxPrice);
      });

      return;
    }
    ///////////////////

    // التأكد من أن القيمة ضمن الحدود
    parsed = parsed.clamp(0, _maxPrice);

    setState(() {
      _minPrice = parsed;
      _currentRange = RangeValues(parsed, _currentRange.end);
      _minPriceController.text = formatValueForDisplay(parsed);
    });

    _updatePostCount(cubit);
  }

  void _handleMaxPriceChange(String value, SearchPriceCubit cubit) {
    if (value.isEmpty) {
      setState(() => _maxPrice = 10000000);
      _hasSearched = false;
      _updatePostCount(cubit);
      return;
    }

    double parsed = double.tryParse(value) ?? _maxPrice;
    if (_selectedCurrency == CurrencyType.USD) {
      parsed *= exchangeRate;
    }

    if (parsed < _minPrice) {
      // ✅ تعديل مؤقت لحماية الـ RangeValues من الانهيار
      setState(() {
        _maxPrice = _minPrice; // منع أي فرق غير منطقي
        _currentRange = RangeValues(_minPrice, _minPrice);
      });

      return;
    }

    // التأكد من أن القيمة أكبر من الحد الأدنى
    parsed = parsed.clamp(_minPrice, 10000000);

    setState(() {
      _maxPrice = parsed;
      _currentRange = RangeValues(_currentRange.start, parsed);
      _maxPriceController.text = formatValueForDisplay(parsed);
    });

    _updatePostCount(cubit);
  }

  String formatValueForDisplay(double value) {
    final formatter = NumberFormat('#,###');
    double displayValue = _selectedCurrency == CurrencyType.USD
        ? value / exchangeRate
        : value;

    return formatter.format(displayValue.toInt());
  }

  void _updateSliderAndFieldsFromCurrency() {
    setState(() {
      _minPriceController.text = formatValueForDisplay(_minPrice);
      _maxPriceController.text = formatValueForDisplay(_maxPrice);
      _currentRange = RangeValues(_minPrice, _maxPrice);
    });
  }

  @override
  Widget build(BuildContext context) {
    final searchCubit = context.read<SearchPriceCubit>();

    return SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16.w,
          right: 16.w,
          top: 16.h,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  S.of(context).budgetPrice,
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            verticalSpace(16),

            if (sortIsRent!) ...[
              _buildRentTypeSelector(searchCubit),
              verticalSpace(16),
            ],
            // 🔘 زر الاختيار بين AED و USD
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Expanded(
                  child: RadioListTile<CurrencyType>(
                    title: const Text('AED'),
                    value: CurrencyType.AED,
                    groupValue: _selectedCurrency,
                    onChanged: (CurrencyType? value) {
                      setState(() {
                        _selectedCurrency = value!;
                        _updateSliderAndFieldsFromCurrency();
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
                      setState(() {
                        _selectedCurrency = value!;
                        _updateSliderAndFieldsFromCurrency();
                      });
                    },
                  ),
                ),
              ],
            ),

            Row(
              children: [
                Expanded(
                  child: AppTextFormField(
                    controller: _minPriceController,
                    hintText: S.of(context).minPrice,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      CurrencyTextInputFormatter(
                        maxValue: _maxPrice,
                        currencyType: _selectedCurrency,
                        exchangeRate: exchangeRate,
                      ),
                    ],
                    validator: (value) {
                      if (value == null || value.isEmpty)
                        return S.of(context).enterPrice;

                      final parsed = double.tryParse(value);
                      if (parsed == null) return S.of(context).invalidNumber;

                      final valueInAED = _selectedCurrency == CurrencyType.USD
                          ? parsed * exchangeRate
                          : parsed;

                      if (valueInAED > _maxPrice) {
                        return S
                            .of(context)
                            .mustBeLessOrEqual(
                              formatValueForDisplay(_maxPrice),
                            );
                      }

                      if (valueInAED < _minPrice) {
                        return S
                            .of(context)
                            .mustBeGreaterOrEqual(
                              formatValueForDisplay(_minPrice),
                            );
                      }

                      return null;
                    },
                    onChange: (value) =>
                        _handleMinPriceChange(value, searchCubit),
                  ),
                ),
                horizontalSpace(10),
                Expanded(
                  child: AppTextFormField(
                    controller: _maxPriceController,
                    hintText: S.of(context).maxPrice,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      CurrencyTextInputFormatter(
                        maxValue: 10000000,
                        currencyType: _selectedCurrency,
                        exchangeRate: exchangeRate,
                      ),
                    ],
                    validator: (value) {
                      if (value == null || value.isEmpty)
                        return S.of(context).enterPrice;

                      final parsed = double.tryParse(value);
                      if (parsed == null) return S.of(context).invalidNumber;

                      final valueInAED = _selectedCurrency == CurrencyType.USD
                          ? parsed * exchangeRate
                          : parsed;

                      if (valueInAED > _maxPrice) {
                        return S
                            .of(context)
                            .mustBeLessOrEqual(
                              formatValueForDisplay(_maxPrice),
                            );
                      }

                      if (valueInAED < _minPrice) {
                        return S
                            .of(context)
                            .mustBeGreaterOrEqual(
                              formatValueForDisplay(_minPrice),
                            );
                      }

                      return null;
                    },
                    onChange: (value) =>
                        _handleMaxPriceChange(value, searchCubit),
                  ),
                ),
              ],
            ),
            verticalSpace(16),

            RangeSlider(
              activeColor: ColorsManager.deepGold(context),
              inactiveColor: ColorsManager.lightGray(context),
              values: _currentRange,
              min: 0,
              max: 10000000,
              divisions: 100,
              labels: RangeLabels(
                '${_formatCurrencyLabel(_currentRange.start)}',
                '${_formatCurrencyLabel(_currentRange.end)}',
              ),
              onChanged: (RangeValues values) {
                setState(() {
                  _currentRange = values;
                  _minPriceController.text = formatValueForDisplay(
                    values.start,
                  );
                  _maxPriceController.text = formatValueForDisplay(values.end);
                  _minPrice = values.start;
                  _maxPrice = values.end;
                });
                _updatePostCount(searchCubit);
              },
            ),
            verticalSpace(24),

            BlocConsumer<SearchPriceCubit, SearchPriceState>(
              listener: (context, state) {
                if (state is SearchPriceError) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(state.message)));
                } else if (state is SearchPriceSuccess) {
                  Navigator.pop(context, state.posts);

                  // Navigator.pop(context); // Close bottom sheet
                  // _navigateToResultsScreen(context, state.posts);
                } else if (state is SearchPricePreviewLoaded) {
                  setState(() {
                    resultCount = state.posts.length;
                    _hasSearched = true;
                  });
                }
              },
              builder: (context, state) {
                bool isLoading = state is SearchPriceLoading;
                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.all(8.w),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                            ),
                            onPressed: () {
                              setState(() {
                                _minPrice = 0;
                                _maxPrice = 10000000;
                                _currentRange = const RangeValues(0, 10000000);
                                _minPriceController.text = '0';
                                _maxPriceController.text = '10000000';
                              });
                              _updatePostCount(searchCubit);
                            },
                            child: Text(S.of(context).clear),
                          ),
                        ),
                        horizontalSpace(10),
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
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                              ),
                              // 🔽 FIX (Show Results re-running the API): the
                              // debounced preview call already fetched the
                              // exact matching posts (that's what produced
                              // the count shown on this very button). If we
                              // have that cached list, reuse it directly
                              // instead of calling searchPostsByPrice again.
                              // We only fall back to a fresh fetch if the
                              // person taps this button before any preview
                              // has run yet (e.g. they never touched the
                              // price fields/slider/rent type).
                              onPressed: isLoading
                                  ? null
                                  : () {
                                      if (_hasSearched) {
                                        Navigator.pop(
                                          context,
                                          searchCubit.previewPosts,
                                        );
                                        return;
                                      }

                                      final effectiveUserId =
                                          (uId != null && uId!.isNotEmpty)
                                          ? uId!
                                          : guestUserId;
                                      searchCubit.searchPostsByPrice(
                                        minPrice: _minPrice,
                                        maxPrice: _maxPrice,
                                        userId: effectiveUserId ?? "",
                                        businessGate: sortBusinessGate ?? '',
                                        conditionMotor:
                                            sortConditionMotor ?? '',
                                        isPreview: false,
                                        rentTypes: sortIsRent!
                                            ? _selectedRentTypes
                                                  .map((e) => e.name)
                                                  .toList()
                                            : null,
                                      );
                                    },
                              child: isLoading
                                  ? const CupertinoActivityIndicator()
                                  : Text(
                                      _hasSearched
                                          ? S
                                                .of(context)
                                                .showResultsWithCount(
                                                  resultCount,
                                                )
                                          : S.of(context).showResults,
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
            verticalSpace(8),
          ],
        ),
      ),
    );
  }

  String _formatCurrencyLabel(double value) {
    if (_selectedCurrency == CurrencyType.USD) {
      return 'USD ${(value / exchangeRate).toInt()}';
    }
    return 'AED ${value.toInt()}';
  }

  Widget _buildRentTypeSelector(SearchPriceCubit cubit) {
    List<RentType> types = RentType.values;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            S.of(context).rentType,
            style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold),
          ),
        ),
        verticalSpace(8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: types.map((type) {
            final bool isSelected = _selectedRentTypes.contains(type);

            return Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: InkWell(
                  onTap: () {
                    setState(() {
                      if (type == RentType.Daily) {
                        // إذا تم النقر على Daily، نمسح كل شيء ونختاره فقط
                        _selectedRentTypes = [type];
                      } else {
                        // لا يمكن أن يكون Daily موجودًا مع باقي الخيارات
                        if (_selectedRentTypes.contains(RentType.Daily)) {
                          _selectedRentTypes = [type];
                        } else {
                          // إضافة أو إزالة النوع المحدد
                          if (_selectedRentTypes.contains(type)) {
                            _selectedRentTypes.remove(type);
                          } else {
                            _selectedRentTypes.add(type);
                          }
                        }
                      }
                    });

                    _updatePostCount(cubit);
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 10.h),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? ColorsManager.deepGold(context)
                          : ColorsManager.lightGray(context),
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(
                        color: isSelected
                            ? ColorsManager.deepGold(context)
                            : ColorsManager.lightGray(context),
                        width: 1.2,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _translateRentType(context, type),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.black,
                        fontWeight: FontWeight.w500,
                        fontSize: 14.sp,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
