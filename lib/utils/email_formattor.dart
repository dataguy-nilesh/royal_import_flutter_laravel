import 'package:flutter/services.dart';

class EmailFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    // Use a regular expression to validate the email format.
    final emailRegex =
        RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    final isEmailValid = emailRegex.hasMatch(newValue.text);

    // If the email format is valid, return the updated value as is.
    if (isEmailValid) {
      return newValue;
    }

    // If the email format is invalid, revert back to the old value.
    return oldValue;
  }
}
