import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';

import '../theming/colors.dart';

class DropDownWidget<T> extends StatelessWidget {
  List<T>? data;
  Function(T?)? onChanged;
  T? selectedItem;
  bool? isNationality;
  String? hint;
  bool withoutName;

  DropDownWidget({
    this.data,
    this.onChanged,
    this.selectedItem,
    this.isNationality = false,
    this.withoutName = false,
    this.hint,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is T && runtimeType == other.runtimeType && selectedItem == other;

  @override
  int get hashCode => selectedItem.hashCode;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        // color: AppColors.white,
        // color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: selectedItem == null
              ? Colors.grey
              : ColorsManager.mainBlue(context),
        ),
      ),
      // height: 55,
      child: Center(
        child: Padding(
          padding: const EdgeInsetsDirectional.only(
            end: 19,
            start: 19,
          ),
          child: DropdownButton2<T>(
            iconStyleData: IconStyleData(
                icon: Icon(
                  Icons.arrow_drop_down_outlined,
                  color: selectedItem == null
                      ? Colors.grey
                      : ColorsManager.mainBlue(context),
                  size: 24,
                ),
                iconEnabledColor: ColorsManager.mainBlue(context)),
            hint: Padding(
              padding: const EdgeInsetsDirectional.only(bottom: 8),
              child: Icon(
                Icons.arrow_back_ios,
                color: selectedItem == null
                    ? Colors.grey
                    : ColorsManager.mainBlue(context),
                size: 0,
              ),
            ),
            isExpanded: true,
            isDense: false,
            // dropdownDecoration: BoxDecoration(
            //   borderRadius: BorderRadius.circular(15),
            // ),
            // offset: const Offset(-10, 0),
            // dropdownFullScreen: false,
            // dropdownOverButton: false,
            // dropdownElevation: 3,
            // dropdownMaxHeight: AppDimens.screenHeight * 0.5,
            // hint: AppText(
            //   title: selectedItem == null
            //       ? hint ?? LocaleKeys.choose_option.localize()
            //       : isNationality == false
            //           ? withoutName == false
            //               ? (selectedItem as dynamic).name
            //               : selectedItem
            //           : (selectedItem as dynamic).nationalityName,
            //   style: TextStyle(
            //     color: selectedItem == null
            //         ? AppColors.borderGrey
            //         : AppColors.primary,
            //   ),
            // ),
            value: selectedItem,
            // elevation: 16,
            style: Theme.of(context).textTheme.titleMedium,
            underline: Container(
              height: 0,
              color: Colors.grey,
            ),
            onChanged: onChanged,
            items: (data ?? []).map((T value) {
              return DropdownMenuItem<T>(
                value: value,
                child: value != selectedItem
                    ? Text(
                        (isNationality == false
                                ? withoutName == false
                                    ? (value as dynamic).name
                                    : value
                                : (value as dynamic).nationalityName) ??
                            "",
                      )
                    : Text(
                        (isNationality == false
                                ? withoutName == false
                                    ? (value as dynamic).name
                                    : value
                                : (value as dynamic).nationalityName) ??
                            "",
                        style: TextStyle(
                          color:
                              Theme.of(context).textTheme.headlineMedium!.color,
                        ),
                      ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
