import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static String formatRupiah(double amount) {
    final formatCurrency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatCurrency.format(amount);
  }

  static String formatNumber(num amount) {
    final format = NumberFormat('#,##0', 'id_ID');
    return format.format(amount.round());
  }

  static String formatCompact(double amount) {
    final formatCurrency = NumberFormat.compactCurrency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    );
    return formatCurrency.format(amount);
  }
}

/// Automatically inserts dot (`.`) thousand separators every 3 digits while typing.
class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final rawText = newValue.text;
    final digitsOnly = rawText.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isEmpty) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    final cleanDigits = (BigInt.tryParse(digitsOnly) ?? BigInt.zero).toString();
    final formatted = _addDots(cleanDigits);

    final selectionEnd = newValue.selection.end.clamp(0, rawText.length);
    final rightSlice = rawText.substring(selectionEnd);
    final digitsToRight = rightSlice.replaceAll(RegExp(r'[^0-9]'), '').length;

    int newOffset = formatted.length;
    if (digitsToRight > 0) {
      int count = 0;
      for (int i = formatted.length - 1; i >= 0; i--) {
        if (formatted[i] != '.') {
          count++;
          if (count == digitsToRight) {
            newOffset = i;
            break;
          }
        }
      }
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: newOffset),
    );
  }

  String _addDots(String digits) {
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}
