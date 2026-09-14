import 'package:flutter/services.dart';

class GhanaPostUtils {
  /// Normalizes any GhanaPost GPS input into the standard format (e.g. GA-183-9024).
  /// Handles dashless inputs ("ga1839024" -> "GA-183-9024"), spaced inputs ("GA 183 9024" -> "GA-183-9024"),
  /// partial hyphens, and mixed casing.
  static String? normalize(String? input) {
    if (input == null || input.trim().isEmpty) return null;

    final trimmed = input.trim();
    final directMatch = RegExp(r'^([A-Za-z]{2})-(\d{3,5})-(\d{4})$').firstMatch(trimmed);
    if (directMatch != null) {
      return '${directMatch.group(1)!.toUpperCase()}-${directMatch.group(2)}-${directMatch.group(3)}';
    }

    final raw = trimmed.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    final match = RegExp(r'^([A-Z]{2})(\d{7,9})$').firstMatch(raw);
    if (match == null) return null;

    final prefix = match.group(1)!;
    final digits = match.group(2)!;
    final property = digits.substring(digits.length - 4);
    final district = digits.substring(0, digits.length - 4);

    if (district.length < 3 || district.length > 5) return null;
    return '$prefix-$district-$property';
  }

  /// Checks if the input is a valid GhanaPost GPS code (standard, dashless, or spaced).
  static bool isValid(String? input) => normalize(input) != null;
}

/// A TextInputFormatter that automatically uppercases and formats GhanaPost GPS addresses
class GhanaPostInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.toUpperCase();
    if (newValue.text.length < oldValue.text.length) {
      return newValue.copyWith(text: text);
    }

    final normalized = GhanaPostUtils.normalize(text);
    if (normalized != null && text.replaceAll(RegExp(r'[^A-Z0-9]'), '').length >= 9) {
      return TextEditingValue(
        text: normalized,
        selection: TextSelection.collapsed(offset: normalized.length),
      );
    }

    return newValue.copyWith(text: text);
  }
}
