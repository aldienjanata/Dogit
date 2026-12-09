import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dogit_dompet_digital/core/utils/currency_formatter.dart';

void main() {
  group('CurrencyFormatter', () {
    test('formatNumber formats integers with dot thousand separator', () {
      expect(CurrencyFormatter.formatNumber(0), '0');
      expect(CurrencyFormatter.formatNumber(500), '500');
      expect(CurrencyFormatter.formatNumber(1000), '1.000');
      expect(CurrencyFormatter.formatNumber(1000000), '1.000.000');
      expect(CurrencyFormatter.formatNumber(10500000), '10.500.000');
    });
  });

  group('ThousandsSeparatorInputFormatter', () {
    final formatter = ThousandsSeparatorInputFormatter();

    TextEditingValue applyEdit(String oldText, String newText, {int? cursorEnd}) {
      return formatter.formatEditUpdate(
        TextEditingValue(text: oldText),
        TextEditingValue(
          text: newText,
          selection: TextSelection.collapsed(offset: cursorEnd ?? newText.length),
        ),
      );
    }

    test('formats 4+ digits with dots automatically', () {
      expect(applyEdit('', '1').text, '1');
      expect(applyEdit('100', '1000').text, '1.000');
      expect(applyEdit('100.000', '100.0000').text, '1.000.000');
      expect(applyEdit('', '10000000').text, '10.000.000');
    });

    test('strips non-numeric characters and leading zeros', () {
      expect(applyEdit('', 'abc').text, '');
      expect(applyEdit('0', '05').text, '5');
      expect(applyEdit('0', '000').text, '0');
    });

    test('preserves cursor position when inserting in the middle', () {
      // "1.000.000" -> insert '5' after '1' => "15.000.000", 6 digits to right
      final res = applyEdit('1.000.000', '15.000.000', cursorEnd: 2);
      expect(res.text, '15.000.000');
      expect(res.selection.end, 3); // right after '.' / before '000'
    });
  });
}
