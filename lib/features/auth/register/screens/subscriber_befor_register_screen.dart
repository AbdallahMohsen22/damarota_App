import 'dart:developer';
import 'package:damarota_new/core/cache_helper.dart';
import 'package:damarota_new/generated/l10n.dart';
import 'package:damarota_new/features/auth/register/cubit/register_cubit.dart';
import 'package:damarota_new/features/auth/register/screens/subscriber_register_screen.dart';
import 'package:damarota_new/features/home/widgets/become_member_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/helpers/spacing.dart';
import '../../../../core/shared_constants.dart';
import '../../../../core/theming/colors.dart';
import '../../../../core/theming/styles.dart';
import '../../../../core/widgets/app_text_booton.dart';
import '../../../../core/widgets/drop_down_button_list.dart';
import '../cubit/register_subsc_cuibt.dart';

class SubscriberBeforeRegisterScreen extends StatefulWidget {
  const SubscriberBeforeRegisterScreen({
    Key? key,
    required this.personal,
    required this.dealer,
  }) : super(key: key);

  final bool? dealer;
  final bool? personal;

  @override
  State<SubscriberBeforeRegisterScreen> createState() =>
      _SubscriberBeforeRegisterScreenState();
}

class _SubscriberBeforeRegisterScreenState
    extends State<SubscriberBeforeRegisterScreen> {
  List<String> filteredSubscriberList = [];
  List<String> filteredBusinessConditionList = [];
  bool hideBusinessFields = false;
  bool _isLoadingCities = true;

  static const List<String> _rentalSubscriberOptions = [
    'Company - 1 AED (Unlimited)',
    'Office - 1 AED (Unlimited)',
    'Broker - Free',
  ];

  // [
  //     'Company     1 AED (Unlimited)',
  //     'Office      1 AED (Unlimited)',
  //     'Broker      (free) ',
  //   ];

  String displayText(String value) {
    if (value.trim() == 'Owner') return 'Owner (free)';
    return value.trim();
  }

  // String normalizeSubscriberType(String value) {
  //   return value.split('-').first.trim();
  // }

  String normalizeSubscriberType(String value) {
    final type = value.split('-').first.trim();
    return type == 'Freelancer'
        ? 'Dealer'
        : type; // نرجع القيمة الأصلية اللي الباك اند متوقعها
  }

  @override
  void initState() {
    super.initState();
    _resetFormFields();
    if (widget.personal == true) {
      filteredSubscriberList = RegisterSubsCubits.get(
        context,
      ).subscriberPersonalList;
    } else {
      filteredSubscriberList = RegisterSubsCubits.get(context).subscriberList;
    }
    RegisterSubsCubits.get(context).fetchBusinessCities();
  }

  void _resetFormFields() {
    var cubit = RegisterSubsCubits.get(context);
    cubit.subscriberValueController.text = '';
    // cubit?.subscriberPersonalValue = null;
    cubit.BusinessCityController.text = '';
    cubit.BusinessZoneController.text = '';
    cubit.BusinessGateController.text = '';
    // cubit?.businessGatepersonalValue = null;
    cubit.BusinessActivityController.text = '';
    cubit.OtherBusinessActivityController.text = '';
    cubit.MotoGateController.text = '';
    cubit.CityController.text = '';
    context.read<RegisterSubsCubits>().businessCityValue = null;
    context.read<RegisterSubsCubits>().subscriberValue = null;
    context.read<RegisterSubsCubits>().businessZoneValue = null;
    context.read<RegisterSubsCubits>().businessGateValue = null;
    context.read<RegisterSubsCubits>().businessActivityValue = null;
    context.read<RegisterSubsCubits>().otherBusinessActivityValue = null;
    context.read<RegisterSubsCubits>().motorWorldValue = [];
    context.read<RegisterSubsCubits>().cityValue = null;
    phone = null;
    subType = null;
    businessCity = null;
    businessZone = null;
    businessGate = null;
    businessActivity = null;
    otherBusinessActivity = null;
    GlobalCacheHelper.removeData('subType');
    GlobalCacheHelper.removeData('businessCity');
    GlobalCacheHelper.removeData('businessZone');
    GlobalCacheHelper.removeData('businessGate');
    GlobalCacheHelper.removeData('businessActivity');
    GlobalCacheHelper.removeData('otherBusinessActivity');
    GlobalCacheHelper.removeData('motorWorld');
    GlobalCacheHelper.removeData('city');
  }

  void _handleBusinessCityChange(String value, RegisterSubsCubits cubit) {
    setState(() {
      businessCity = value;
      // التحقق من 'Rental' بشكل case-insensitive
      final normalizedValue = value.toLowerCase();
      hideBusinessFields = normalizedValue.contains('rental');
      cubit.businessCityValue = value;
      cubit.BusinessCityController.text = value;
      businessZone = null;
      businessGate = null;
      subType = null;
      businessActivity = null;
      otherBusinessActivity = null;
      cubit.businessZoneList = cubit.businessZoneMapping[value] ?? [];
      cubit.businessZoneValue = null;
      cubit.businessGateValue = null;
      cubit.subscriberValue = null;
      cubit.businessActivityValue = null;
      cubit.otherBusinessActivityValue = null;
      filteredSubscriberList = widget.personal == true
          ? List<String>.from(cubit.subscriberPersonalList)
          : List<String>.from(cubit.subscriberList);
      if (hideBusinessFields) {
        //if rental set default values for business gate, business activity, other business activity
        businessGate = 'Sell';
        businessActivity = 'Used';
        otherBusinessActivity = 'Local';
        cubit.businessGateValue = 'Sell';
        cubit.businessActivityValue = 'Used';
        cubit.otherBusinessActivityValue = 'Local';
        cubit.BusinessGateController.text = 'Sell';
        cubit.BusinessActivityController.text = 'Used';
        cubit.OtherBusinessActivityController.text = 'Local';
        filteredBusinessConditionList = ['Used'];
        filteredSubscriberList = (!isPersonal)
            ? List<String>.from(_rentalSubscriberOptions)
            : ['Owner (free)'];
      } else {
        filteredBusinessConditionList = List<String>.from(
          cubit.businessActivityList,
        );
        cubit.BusinessGateController.clear();
        cubit.BusinessActivityController.clear();
        cubit.OtherBusinessActivityController.clear();
      }
      if (cubit.businessZoneList.isNotEmpty) {
        cubit.businessZoneValue = cubit.businessZoneList.first;
      }
      cubit.BusinessZoneController.text = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RegisterSubsCubits, RegisterStates>(
      listener: (context, state) {
        // ✅ لما الداتا توصل (نجاح أو فشل) نفك القفل عن الفيلد
        if (state is RegisterFollowerSuccessState ||
            state is RegisterFollowerFailedState) {
          if (_isLoadingCities) {
            setState(() {
              _isLoadingCities = false;
            });
          }
        }
      },
      buildWhen: (previous, current) => previous != current,
      builder: (context, state) {
        final cubit = RegisterSubsCubits.get(context);
        return Padding(
          padding: const EdgeInsets.all(18.0),
          child: Form(
            key: cubit.formKey,
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: Column(
                children: [
                  verticalSpace(10.h),
                  AbsorbPointer(
                    absorbing: _isLoadingCities,
                    child: Opacity(
                      opacity: _isLoadingCities ? 0.5 : 1.0,
                      child: CustomDropdown(
                        label: _isLoadingCities
                            ? "${S.of(context).businessCity} (${S.of(context).loadingDots})"
                            : S.of(context).businessCity,
                        options: cubit.businessCityNamesList,
                        selectedValue: businessCity,
                        onChanged: (value) {
                          if (value != null) {
                            _handleBusinessCityChange(value, cubit);
                          }
                        },
                      ),
                    ),
                  ),
                  verticalSpace(10.h),
                  if (businessCity == "Jobs") ...[
                    CustomDropdown(
                      label: S.of(context).businessSubscriber,
                      options: ["Company - 1 AED (Unlimited)", "Broker - Free"],
                      selectedValue: subType,
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            subType = normalizeSubscriberType(value);
                            // Filter Business Condition options based on Subscriber Type
                            if (value == 'Showroom') {
                              filteredBusinessConditionList = cubit
                                  .businessActivityList
                                  .where(
                                    (condition) => !condition
                                        .toLowerCase()
                                        .contains('damage'),
                                  )
                                  .toList();
                            } else {
                              filteredBusinessConditionList =
                                  cubit.businessActivityList;
                            }
                          });
                        }
                      },
                    ),
                  ],
                  if (businessCity != "Jobs") ...[
                    CustomDropdown(
                      label: S.of(context).businessZone,
                      options: businessCity == "Trade" ? ['Motor'] : ['Motor'],
                      selectedValue: businessZone,
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            businessZone = value;
                            // Reset dependent fields
                            businessGate = null;
                            subType = null;
                            businessActivity = null;
                            // Reset cubit values
                            cubit.businessGateValue = null;
                            cubit.subscriberValue = null;
                            cubit.businessActivityValue = null;
                            // Update business activity list for new zone
                            var activityList =
                                cubit.businessActivityMapping[value];
                            if (activityList != null) {
                              cubit.businessActivityList = activityList
                                  .toSet()
                                  .toList();
                            } else {
                              cubit.businessActivityList = [];
                            }
                            filteredSubscriberList = hideBusinessFields
                                ? widget.personal == true
                                      ? ['Owner  ']
                                      // ['Owner   (free)']
                                      : List<String>.from(
                                          _rentalSubscriberOptions,
                                        )
                                : widget.personal == true
                                ? List<String>.from(
                                    cubit.subscriberPersonalList,
                                  )
                                : List<String>.from(cubit.subscriberList);
                          });
                        }
                      },
                    ),
                    verticalSpace(10.h),
                    if (!hideBusinessFields) ...[
                      CustomDropdown(
                        label: S.of(context).businessGate,
                        options: hideBusinessFields
                            ? ['Sell']
                            : widget.dealer!
                            ? cubit.businessGateList
                            : cubit.businessGatepersonalList,
                        selectedValue: businessGate,
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              businessGate = value;
                              subType = null;
                              businessActivity = null;
                              otherBusinessActivity = null;
                              cubit.businessGateValue = value;
                              cubit.subscriberValue = null;
                              cubit.businessActivityValue = null;
                              cubit.otherBusinessActivityValue = null;
                              cubit.subscriberValueController.clear();
                              cubit.BusinessActivityController.clear();
                              cubit.OtherBusinessActivityController.clear();
                              if (value == 'Sell') {
                                filteredSubscriberList = widget.personal == true
                                    ? cubit.subscriberPersonalList
                                          .where(
                                            (sub) => sub.trim() != 'Auction',
                                          )
                                          .toList()
                                    : cubit.subscriberList
                                          .where(
                                            (sub) => sub.trim() != 'Auction',
                                          )
                                          .toList();
                              } else if (value == 'Auction') {
                                filteredSubscriberList = [
                                  'Company - 1 AED (Unlimited)',
                                ];
                              } else {
                                filteredSubscriberList = widget.personal == true
                                    ? List<String>.from(
                                        cubit.subscriberPersonalList,
                                      )
                                    : List<String>.from(cubit.subscriberList);
                              }
                              cubit.updateBusinessActivityList();
                              filteredBusinessConditionList = List<String>.from(
                                cubit.businessActivityList,
                              );
                            });
                          }
                        },
                      ),
                      verticalSpace(10.h),
                    ],
                    CustomDropdown(
                      key: ValueKey(
                        '${businessGate}_${businessZone}_${businessCity}',
                      ),
                      label: S.of(context).businessSubscriber,
                      options: filteredSubscriberList,
                      selectedValue:
                          filteredSubscriberList.contains(cubit.subscriberValue)
                          ? cubit.subscriberValue
                          : null,
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            cubit.subscriberValue =
                                value; // القيمة الأصلية الكاملة
                            subType = normalizeSubscriberType(
                              value,
                            ); // للوجيك فقط
                            if (subType == 'Showroom') {
                              filteredBusinessConditionList = cubit
                                  .businessActivityList
                                  .where(
                                    (condition) =>
                                        condition == 'Used' ||
                                        condition == 'New' ||
                                        condition == 'Used-New',
                                  )
                                  .toList();
                            } else {
                              filteredBusinessConditionList = List<String>.from(
                                cubit.businessActivityList,
                              );
                            }
                            if (!filteredBusinessConditionList.contains(
                              businessActivity,
                            )) {
                              businessActivity =
                                  filteredBusinessConditionList.isNotEmpty
                                  ? filteredBusinessConditionList.first
                                  : null;
                            }
                          });
                        }
                      },
                    ),
                    verticalSpace(10.h),
                    if (!hideBusinessFields) ...[
                      ///Business Activity
                      InkWell(
                        onTap: () {
                          if (RegisterSubsCubits.get(
                                context,
                              ).businessGateValue ==
                              null) {
                            log(
                              RegisterSubsCubits.get(
                                context,
                              ).businessCityValue.toString(),
                            );
                            Constants.showToast(
                              msg: S.of(context).pleaseSelectBusinessGate,
                            );
                          }
                        },
                        child: CustomDropdown(
                          label: S.of(context).businessActivity,
                          options: filteredBusinessConditionList,
                          selectedValue: businessActivity,
                          onChanged: (value) {
                            setState(() {
                              businessActivity = value!;
                            });
                          },
                        ),
                      ),
                      verticalSpace(10.h),

                      ///Other Business Activity
                      CustomDropdown(
                        label: S.of(context).businessCountries,
                        options: cubit.otherBusinessActivityList,
                        selectedValue: otherBusinessActivity,
                        onChanged: (value) {
                          setState(() {
                            otherBusinessActivity = value!;
                          });
                        },
                      ),
                      verticalSpace(10.h),
                    ],

                    ///Motor world
                    GestureDetector(
                      onTap: () => _showMotorWorldDialog(context),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: S.of(context).businessMotorWorld,
                          labelStyle: TextStyles.font14LightGrayRegular(
                            context,
                          ),
                          floatingLabelBehavior: FloatingLabelBehavior.always,
                          // ✅ FIX: Theme-aware fill color
                          fillColor: ColorsManager.moreLightGray(context),
                          filled: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 8.h,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(7.r),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(7.r),
                            borderSide: BorderSide(
                              color: ColorsManager.lighterGray(context),
                              width: 1.5,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(7.r),
                            borderSide: BorderSide(
                              color: Theme.of(context).primaryColor,
                              width: 2.0,
                            ),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 30.h,
                                child: motorWorld.isEmpty
                                    ? Text(
                                        '',
                                        style: TextStyles.font14DarkBlueMedium(
                                          context,
                                        ),
                                      )
                                    : SingleChildScrollView(
                                        scrollDirection: Axis.horizontal,
                                        child: Wrap(
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          children: motorWorld
                                              .map(
                                                (text) => Container(
                                                  margin: const EdgeInsets.only(
                                                    right: 4,
                                                  ),
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 6,
                                                        vertical: 2,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          7,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    text,
                                                    style:
                                                        TextStyles.font13DarkBlueMedium(
                                                          context,
                                                        ),
                                                  ),
                                                ),
                                              )
                                              .toList(),
                                        ),
                                      ),
                              ),
                            ),
                            const Icon(Icons.arrow_drop_down),
                          ],
                        ),
                      ),
                    ),
                  ],
                  verticalSpace(10.h),

                  ///City
                  CustomDropdown(
                    label: S.of(context).businessEmirate,
                    options: RegisterSubsCubits.get(context).cityList,
                    selectedValue: city,
                    onChanged: (value) {
                      setState(() {
                        city = value!;
                      });
                    },
                  ),
                  verticalSpace(10.h),
                  AppTextButton(
                    buttonText: S.of(context).next,
                    textStyle: TextStyles.font16WhiteSemiBold(context),
                    onPressed: () {
                      if (businessCity == null) {
                        Constants.showToast(
                          msg: S.of(context).pleaseSelectBusinessCity,
                        );
                        return;
                      }
                      if (motorWorld.isEmpty) {
                        Constants.showToast(
                          msg: S.of(context).pleaseSelectAtLeastOneMotorWorld,
                        );
                        return;
                      }
                      if (cubit.formKey.currentState!.validate()) {
                        validateThenDoRegister(
                          context,
                          widget.dealer!,
                          widget.personal!,
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showMotorWorldDialog(BuildContext context) {
    final cubit = RegisterSubsCubits.get(context);
    List<String> selectedItems = [...motorWorld];
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              // ✅ FIX: Theme-aware dialog background
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              title: Text(S.of(context).selectMotorWorld),
              content: IntrinsicWidth(
                child: SizedBox(
                  width: double.maxFinite,
                  height: 250.h, // ضبط الارتفاع ليكون مشابهًا لباقي القوائم
                  child: ListView(
                    shrinkWrap: true,
                    children: cubit.motorWorldList.map((item) {
                      return CheckboxListTile(
                        title: Text(item),
                        value: selectedItems.contains(item),
                        onChanged: (bool? val) {
                          setStateDialog(() {
                            if (val == true) {
                              if (!selectedItems.contains(item)) {
                                selectedItems.add(item);
                              }
                            } else {
                              selectedItems.remove(item);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: Navigator.of(context).pop,
                  child: Text(S.of(context).cancel),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      motorWorld = selectedItems.isEmpty
                          ? ['Heigh Performance']
                          : selectedItems;
                      cubit.updateMotorWorld(
                        selectedItems.isEmpty
                            ? ['Heigh Performance']
                            : selectedItems,
                      );
                    });
                    String savedValue = selectedItems.isEmpty
                        ? 'Heigh Performance'
                        : selectedItems.join(',');
                    GlobalCacheHelper.SaveData(
                      key: 'motorWorld',
                      value: savedValue,
                    );
                    cubit.updateMotorWorld(
                      selectedItems.isEmpty
                          ? ['Heigh Performance']
                          : selectedItems,
                    );
                    Navigator.pop(context);
                  },
                  child: Text(S.of(context).confirm),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void validateThenDoRegister(
    BuildContext context,
    bool dealer,
    bool personal,
  ) {
    // Navigator.pop(context);
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          // ✅ FIX: Theme-aware dialog background
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 5,
          child: BlocProvider(
            create: (context) => RegisterSubsCubits(),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0.h, horizontal: 0.0.w),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    SubscriberRegisterScreen(
                      dealer: widget.dealer,
                      personal: widget.personal,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
