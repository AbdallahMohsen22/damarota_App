// ignore_for_file: must_be_immutable
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:damarota_new/generated/l10n.dart';

class DropDownButtonList extends StatefulWidget {
  String listValue;
  final List<String> list;
  final EdgeInsetsGeometry? contentPadding;
  final InputBorder? focusedBorder;
  final InputBorder? enabledBorder;
  final TextStyle? inputTextStyle;
  final TextStyle? lableStyle;
  final String lableText;
  final bool? isObscureText;
  final Widget? suffixIcon;
  final Color? backgroundColor;
  final TextEditingController? controller;

  DropDownButtonList({
    super.key,
    required this.list,
    required this.listValue,
    this.contentPadding,
    this.focusedBorder,
    this.enabledBorder,
    this.inputTextStyle,
    this.lableStyle,
    required this.lableText,
    this.isObscureText,
    this.suffixIcon,
    this.backgroundColor,
    this.controller,
  });

  @override
  State<DropDownButtonList> createState() => _DropDownButtonListState();
}

class _DropDownButtonListState extends State<DropDownButtonList> {
  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField(
      style: TextStyles.font14DarkBlueMedium(context),
      decoration: InputDecoration(
        isDense: true,
        contentPadding:
            widget.contentPadding ??
            EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
        focusedBorder:
            widget.focusedBorder ??
            OutlineInputBorder(
              borderSide: BorderSide(
                color: ColorsManager.deepGold(context),
                width: 1.3,
              ),
              borderRadius: BorderRadius.circular(16.0),
            ),
        enabledBorder:
            widget.enabledBorder ??
            OutlineInputBorder(
              borderSide: BorderSide(
                color: ColorsManager.lighterGray(context),
                width: 1.3,
              ),
              borderRadius: BorderRadius.circular(16.0),
            ),
        errorBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.red, width: 1.3),
          borderRadius: BorderRadius.circular(16.0),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.red, width: 1.3),
          borderRadius: BorderRadius.circular(16.0),
        ),
        labelStyle:
            widget.lableStyle ?? TextStyles.font14LightGrayRegular(context),
        labelText: widget.lableText,
        suffixIcon: widget.suffixIcon,
        fillColor:
            widget.backgroundColor ?? ColorsManager.moreLightGray(context),
        filled: true,
      ),
      initialValue: widget.listValue,
      items: widget.list.map((String items) {
        return DropdownMenuItem(
          value: items,
          child: Row(
            children: [
              Image.asset(
                'assets/car_logos/$items.png',
                width: 30.w,
                height: 30.h,
                errorBuilder: (context, error, stackTrace) => Container(),
              ),
              SizedBox(width: 8.w),
              Text(items),
            ],
          ),
        );
      }).toList(),
      onChanged: (String? newValue) {
        setState(() {
          widget.listValue = newValue!;
        });
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Shared text-splitting helpers (used by CustomDropdown's field
// display AND its bottom-sheet option rows) so both stay consistent.
// ─────────────────────────────────────────────────────────────────

String _cdCleanText(String text) {
  return text
      .replaceAll('(free)', '')
      .replaceAll('1 AED (Unlimited)', '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

String _cdGetDisplayText(String text) {
  if (text.trim() == 'Owner') {
    return 'Owner (free)';
  }
  return text.replaceAll(RegExp(r'\s+'), ' ').trim();
}

(String title, String? trailing) _cdSplitOptionText(String text) {
  final normalizedText = _cdGetDisplayText(text);
  final separatorIndex = normalizedText.indexOf(' - ');

  if (separatorIndex != -1) {
    final title = normalizedText.substring(0, separatorIndex).trim();
    final trailing = normalizedText.substring(separatorIndex + 3).trim();
    return (title, trailing.isEmpty ? null : trailing);
  }

  final parenthesizedSuffix = RegExp(
    r'^(.*)\s+\(([^)]+)\)$',
  ).firstMatch(normalizedText);
  if (parenthesizedSuffix != null) {
    final title = parenthesizedSuffix.group(1)?.trim() ?? normalizedText;
    final trailing = parenthesizedSuffix.group(2)?.trim();
    return (title, trailing?.isEmpty == true ? null : trailing);
  }

  return (normalizedText, null);
}

class CustomDropdown extends StatelessWidget {
  String? selectedValue;
  final String label;
  final List<String> options;
  bool? fill;
  bool enable = true;
  ValueChanged<String?> onChanged;
  final FormFieldValidator<String>? validator;
  final bool? isReadOnly;
  final String? hintText;
  final bool? isExpanded;

  /// OPTIONAL: translates a raw option value to a display-only localized
  /// string. The raw value keeps being used as the option's identity
  /// (business logic / matching / onChanged untouched).
  final String Function(BuildContext context, String rawValue)?
  optionLabelBuilder;

  CustomDropdown({
    super.key,
    required this.selectedValue,
    required this.label,
    required this.options,
    required this.onChanged,
    this.fill,
    this.enable = true,
    this.validator,
    this.isReadOnly = false,
    this.hintText,
    this.isExpanded = false,
    this.optionLabelBuilder,
  });

  String? _resolveOriginalValue(List<String> uniqueOptions) {
    if (selectedValue == null) return null;
    if (uniqueOptions.contains(selectedValue)) return selectedValue;
    try {
      return uniqueOptions.firstWhere(
        (option) => _cdCleanText(option) == selectedValue,
      );
    } catch (e) {
      try {
        final cleanedSelected = _cdCleanText(selectedValue!);
        return uniqueOptions.firstWhere(
          (option) => _cdCleanText(option) == cleanedSelected,
        );
      } catch (e2) {
        return null;
      }
    }
  }

  void _openBottomSheet(
    BuildContext context,
    List<String> uniqueOptions,
    String? currentValue,
    ValueChanged<String?> applySelection,
  ) {
    if (isReadOnly == true || enable == false) return;

    final bottomPadding = MediaQuery.of(context).padding.bottom;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      builder: (ctx) {
        return _SingleSelectBottomSheet(
          label: label,
          options: uniqueOptions,
          selectedValue: currentValue,
          optionLabelBuilder: optionLabelBuilder,
          bottomPadding: bottomPadding,
          onSelected: (value) {
            applySelection(value);
            Navigator.of(ctx).pop();
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final uniqueOptions = options.toSet().toList();
    final originalValue = _resolveOriginalValue(uniqueOptions);
    final isInteractive = !(isReadOnly == true || enable == false);

    return FormField<String>(
      initialValue: originalValue,
      validator:
          validator ??
          (value) {
            if (value == null || value.isEmpty) {
              return S.of(context).mustEnterField(label);
            }
            return null;
          },
      builder: (field) {
        final currentValue = field.value;
        String? displayTitle;
        if (currentValue != null) {
          final displayText =
              optionLabelBuilder?.call(context, currentValue) ?? currentValue;
          final (title, _) = _cdSplitOptionText(displayText);
          displayTitle = title;
        }

        return InkWell(
          borderRadius: BorderRadius.circular(7.0),
          onTap: () =>
              _openBottomSheet(context, uniqueOptions, currentValue, (value) {
                field.didChange(value);
                onChanged(value);
              }),
          child: InputDecorator(
            isEmpty: displayTitle == null,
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
              fillColor: fill == null
                  ? ColorsManager.moreLightGray(context)
                  : Colors.transparent,
              filled: fill ?? true,
              errorText: field.errorText,
              errorStyle: TextStyles.font13BlackBold(context),
              suffixIcon: Icon(
                Icons.arrow_drop_down,
                color: isInteractive
                    ? ColorsManager.deepGold(context)
                    : ColorsManager.softGold(context),
              ),
            ),
            child: displayTitle != null
                ? Text(
                    displayTitle,
                    style: TextStyles.font13DarkBlueMedium(context),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  )
                : (hintText != null
                      ? Text(
                          hintText!,
                          style: TextStyles.font14LightGrayRegular(context),
                        )
                      : null),
          ),
        );
      },
    );
  }
}

/// Single-select bottom sheet — same visual language as the filter page's
/// multi-select bottom sheet (handle bar, title header, divider, list),
/// but tapping an option selects it and closes immediately since only
/// one value can be picked (no Select all / Clear all / Confirm button).
class _SingleSelectBottomSheet extends StatelessWidget {
  final String label;
  final List<String> options;
  final String? selectedValue;
  final String Function(BuildContext context, String rawValue)?
  optionLabelBuilder;
  final double bottomPadding;
  final ValueChanged<String?> onSelected;

  const _SingleSelectBottomSheet({
    required this.label,
    required this.options,
    required this.selectedValue,
    required this.optionLabelBuilder,
    required this.bottomPadding,
    required this.onSelected,
  });

  Widget _buildOptionContent(BuildContext context, String option) {
    final displayText = optionLabelBuilder?.call(context, option) ?? option;
    final (title, trailing) = _cdSplitOptionText(displayText);

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyles.font14DarkBlueMedium(context),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
        if (trailing != null) ...[
          SizedBox(width: 12.w),
          Text(
            trailing,
            textAlign: TextAlign.right,
            style: TextStyles.font13BlackBold(context),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.65,
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 10),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[400],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Title
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Text(label, style: TextStyles.font14BlackBold(context)),
          ),
          Divider(height: 1, color: Colors.grey[300]),
          // Options list
          Expanded(
            child: ListView.builder(
              itemCount: options.length,
              itemBuilder: (context, index) {
                final option = options[index];
                final isSelected = option == selectedValue;
                return InkWell(
                  onTap: () => onSelected(option),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 10.h,
                    ),
                    child: Row(
                      children: [
                        Expanded(child: _buildOptionContent(context, option)),
                        SizedBox(width: 8.w),
                        if (isSelected)
                          Icon(
                            Icons.check,
                            color: ColorsManager.deepGold(context),
                            size: 20,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: bottomPadding + 8.h),
        ],
      ),
    );
  }
}

/// A generic option for [showAppSingleSelectBottomSheet].
class AppSingleSelectSheetOption<T> {
  final T value;
  final String label;
  final bool isSelected;

  const AppSingleSelectSheetOption({
    required this.value,
    required this.label,
    this.isSelected = false,
  });
}

/// Same bottom-sheet UI as [CustomDropdown]'s, but works with any value
/// type [T] (e.g. CarModel, CarTrim) via caller-supplied labels. Returns
/// the selected value, or null if dismissed without picking anything.
Future<T?> showAppSingleSelectBottomSheet<T>({
  required BuildContext context,
  required String label,
  required List<AppSingleSelectSheetOption<T>> options,
}) {
  final bottomPadding = MediaQuery.of(context).padding.bottom;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    builder: (ctx) {
      return _GenericSingleSelectBottomSheet<T>(
        label: label,
        options: options,
        bottomPadding: bottomPadding,
      );
    },
  );
}

class _GenericSingleSelectBottomSheet<T> extends StatelessWidget {
  final String label;
  final List<AppSingleSelectSheetOption<T>> options;
  final double bottomPadding;

  const _GenericSingleSelectBottomSheet({
    required this.label,
    required this.options,
    required this.bottomPadding,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.65,
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 10),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[400],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Text(label, style: TextStyles.font14BlackBold(context)),
          ),
          Divider(height: 1, color: Colors.grey[300]),
          Expanded(
            child: ListView.builder(
              itemCount: options.length,
              itemBuilder: (context, index) {
                final option = options[index];
                return InkWell(
                  onTap: () => Navigator.of(context).pop(option.value),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 10.h,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            option.label,
                            style: TextStyles.font14DarkBlueMedium(context),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                        if (option.isSelected) ...[
                          SizedBox(width: 8.w),
                          Icon(
                            Icons.check,
                            color: ColorsManager.deepGold(context),
                            size: 20,
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: bottomPadding + 8.h),
        ],
      ),
    );
  }
}
