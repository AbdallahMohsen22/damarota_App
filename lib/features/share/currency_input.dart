import 'package:flutter/services.dart';

import 'currency_type.dart';
import '../../core/shared_constants.dart';

class CurrencyTextInputFormatter extends TextInputFormatter {
  final double maxValue;
  final CurrencyType currencyType;
  final double exchangeRate;


  CurrencyTextInputFormatter({
    required this.maxValue,
    required this.currencyType,
    required this.exchangeRate,
  });

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    if (newValue.text.isEmpty) return newValue;

    final num? parsed = num.tryParse(newValue.text);
    if (parsed == null) return oldValue;

    double valueInAED = currencyType == CurrencyType.USD
        ? parsed * exchangeRate
        : parsed.toDouble();

    // if (valueInAED > maxValue) {
    //   return oldValue; // لا تسمح بتجاوز الحد الأقصى
    // }

    if (valueInAED > maxValue ) {
      Constants.showToast(msg: "Exceeded value");
      return oldValue; // لا تسمح بتجاوز الحد الأقصى
    }

    return newValue;
  }
}