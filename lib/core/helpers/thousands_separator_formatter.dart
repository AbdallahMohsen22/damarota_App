import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Formats digits typed into a price field with thousands separators
/// (e.g. 10000 -> 10,000) live, while the user types, keeping the
/// cursor in the correct position.
///
/// IMPORTANT: the `value` your onChanged callback receives will include
/// commas (since that's the visible text). Strip them with
/// `value.replaceAll(',', '')` before parsing/sending the number.
class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  ThousandsSeparatorInputFormatter({this.maxDigits = 11});

  final int maxDigits;
  static final NumberFormat _formatter = NumberFormat.decimalPattern();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String digitsOnly = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    if (digitsOnly.length > maxDigits) {
      digitsOnly = digitsOnly.substring(0, maxDigits);
    }

    if (digitsOnly.isEmpty) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    final int number = int.parse(digitsOnly);
    final String newText = _formatter.format(number);

    final int selectionIndexFromTheRight =
        (newValue.text.length - newValue.selection.end).clamp(
          0,
          newText.length,
        );

    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(
        offset: (newText.length - selectionIndexFromTheRight).clamp(
          0,
          newText.length,
        ),
      ),
    );
  }
}
