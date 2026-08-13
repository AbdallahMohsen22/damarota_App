// ignore_for_file: must_be_immutable

import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomSearchableDropdown extends FormField<String> {
  CustomSearchableDropdown({
    super.key,
    String? selectedValue,
    required String label,
    required List<String> options,
    required ValueChanged<String?> onChanged,
    FormFieldValidator<String>? validator,
    bool isEnabled = true,
    bool fillBackground = true,
    bool isExpanded = false,
  }) : super(
    initialValue: selectedValue,
    validator: validator ??
            (value) {
          if (value == null || value.isEmpty) {
            return 'Please select a $label';
          }
          return null;
        },
    builder: (FormFieldState<String> field) {
      return _CustomSearchableDropdownBody(
        field: field,
        label: label,
        options: options,
        onChanged: onChanged,
        isEnabled: isEnabled,
        fillBackground: fillBackground,
        isExpanded: isExpanded,
      );
    },
  );
}

class _CustomSearchableDropdownBody extends StatelessWidget {
  final FormFieldState<String> field;
  final String label;
  final List<String> options;
  final ValueChanged<String?> onChanged;
  final bool isEnabled;
  final bool fillBackground;
  final bool isExpanded;

  const _CustomSearchableDropdownBody({
    required this.field,
    required this.label,
    required this.options,
    required this.onChanged,
    required this.isEnabled,
    required this.fillBackground,
    required this.isExpanded,
  });

  Future<void> _openSearchSheet(BuildContext context) async {
    String search = '';
    List<String> filteredOptions = List<String>.from(options);

    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            void filter(String value) {
              search = value;
              filteredOptions = options
                  .where(
                    (item) =>
                    item.toLowerCase().contains(search.toLowerCase()),
              )
                  .toList();
              setModalState(() {});
            }

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 16.w,
                  right: 16.w,
                  top: 16.h,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 16.h,
                ),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.65,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyles.font13BlackBold(context).copyWith(
                          fontSize: 16.sp,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      TextField(
                        autofocus: true,
                        onChanged: filter,
                        decoration: InputDecoration(
                          hintText: 'Search...',
                          prefixIcon: const Icon(Icons.search),
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 12.h,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: ColorsManager.deepGold(context),
                              width: 1.2,
                            ),
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: ColorsManager.lighterGray(context),
                              width: 1.2,
                            ),
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Expanded(
                        child: filteredOptions.isEmpty
                            ? const Center(
                          child: Text('No results found'),
                        )
                            : ListView.separated(
                          itemCount: filteredOptions.length,
                          separatorBuilder: (_, __) =>
                              SizedBox(height: 4.h),
                          itemBuilder: (context, index) {
                            final option = filteredOptions[index];
                            final isSelected = field.value == option;

                            return ListTile(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              tileColor: isSelected
                                  ? Colors.grey.shade200
                                  : Colors.transparent,
                              title: Text(
                                option,
                                style:
                                TextStyles.font13BlackBold(context),
                              ),
                              trailing: isSelected
                                  ? Icon(
                                Icons.check,
                                color:
                                ColorsManager.deepGold(context),
                              )
                                  : null,
                              onTap: () {
                                Navigator.pop(context, option);
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (result != null) {
      field.didChange(result);
      onChanged(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isEnabled ? () => _openSearchSheet(context) : null,
      borderRadius: BorderRadius.circular(7.r),
      child: InputDecorator(
        decoration: InputDecoration(
          isDense: true,
          contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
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
          errorBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: ColorsManager.deepGold(context),
              width: 1.3,
            ),
            borderRadius: BorderRadius.circular(7.0),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: ColorsManager.deepGold(context),
              width: 1.3,
            ),
            borderRadius: BorderRadius.circular(7.0),
          ),
          labelText: label,
          labelStyle: TextStyles.font14LightGrayRegular(context),
          fillColor: fillBackground
              ? ColorsManager.moreLightGray(context)
              : Colors.transparent,
          filled: fillBackground,
          errorText: field.errorText,
          errorStyle: TextStyles.font13BlackBold(context),
          suffixIcon: Icon(
            Icons.arrow_drop_down,
            color: ColorsManager.deepGold(context),
          ),
        ),
        child: Text(
          field.value?.isNotEmpty == true ? field.value! : '',
          style: TextStyles.font13DarkBlueMedium(context),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
      ),
    );
  }
}