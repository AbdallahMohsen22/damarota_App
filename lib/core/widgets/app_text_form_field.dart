// ignore_for_file: must_be_immutable

import 'package:damarota_new/core/theming/styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../theming/colors.dart';
import 'package:flutter/services.dart';

class AppTextFormField extends StatelessWidget {
  final EdgeInsetsGeometry? contentPadding;
  final InputBorder? focusedBorder;
  final InputBorder? enabledBorder;
  final TextStyle? inputTextStyle;
  final TextStyle? hintStyle;
  final String hintText;
  final String? labelText;
  final bool? isObscureText;
  final Widget? suffixIcon;
  final Color? backgroundColor;
  final TextEditingController? controller;
  final Function(String?) validator;
  final TextInputType? keyboardType;
  final bool readOnly;
  final bool isEnabled;
  final List<TextInputFormatter>? inputFormatters;
  final bool? isArabic;
  final double? hintsize;

  Function(String)? onChange;

  AppTextFormField({
    super.key,
    this.contentPadding,
    this.focusedBorder,
    this.enabledBorder,
    this.inputTextStyle,
    this.hintStyle,
    required this.hintText,
    this.labelText,
    this.isObscureText,
    this.suffixIcon,
    this.backgroundColor,
    this.controller,
    this.isEnabled = true,
    this.readOnly = false,
    required this.validator,
    this.keyboardType,
    this.onChange,
    this.isArabic,
    this.hintsize,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      enabled: isEnabled,
      onChanged: onChange,
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters ??
          [
            // Default input formatters
            isArabic != null
                ? isArabic!
                    ? FilteringTextInputFormatter.allow(
                        RegExp(r'^[\u0600-\u06FF\s]+$'))
                    : FilteringTextInputFormatter.allow(
                        RegExp(r'^[a-zA-Z\s]+$'))
                : FilteringTextInputFormatter.allow(RegExp(r'^.*$')),
          ],
      decoration: InputDecoration(
          isDense: true,
          contentPadding: contentPadding ??
              EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
          focusedBorder: focusedBorder ??
              OutlineInputBorder(
                borderSide:  BorderSide(
                  color: ColorsManager.deepGold(context),
                  width: 1.3,
                ),
                borderRadius: BorderRadius.circular(7.0),
              ),
          enabledBorder: enabledBorder ??
              OutlineInputBorder(
                borderSide:  BorderSide(
                  color: ColorsManager.lighterGray(context),
                  width: 1.3,
                ),
                borderRadius: BorderRadius.circular(7.0),
              ),
          disabledBorder: OutlineInputBorder(
            borderSide:  BorderSide(
              color: ColorsManager.lighterGray(context),
              width: 1.3,
            ),
            borderRadius: BorderRadius.circular(7.0),
          ),
          errorBorder: OutlineInputBorder(
            borderSide: const BorderSide(
              color: Colors.red,
              width: 1.3,
            ),
            borderRadius: BorderRadius.circular(7.0),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderSide: const BorderSide(
              color: Colors.red,
              width: 1.3,
            ),
            borderRadius: BorderRadius.circular(7.0),
          ),
          hintStyle: hintStyle ?? TextStyles.font14LightGrayRegular(context),
          hintText: labelText == null ? hintText : null,
          labelText: labelText,
          labelStyle: hintStyle ?? TextStyles.font14LightGrayRegular(context),
          floatingLabelBehavior: labelText != null 
              ? FloatingLabelBehavior.always 
              : FloatingLabelBehavior.auto,
          suffixIcon: suffixIcon,
          fillColor: isEnabled
              ? ColorsManager.moreLightGray(context)
              : ColorsManager.moreLightGray(context),
          filled: true,
          errorStyle: TextStyle(fontSize: 9.w)),
      obscureText: isObscureText ?? false,
      style: TextStyles.font14DarkBlueMedium(context),
      validator: (value) {
        return validator(value);
      },
    );
  }
}

InputBorder outlineBorder(Color color) {
  return OutlineInputBorder(
    borderSide: BorderSide(
      color: color,
      width: 1.3,
    ),
    borderRadius: BorderRadius.circular(7.0),
  );
}
