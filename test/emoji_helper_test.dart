import 'package:flutter_test/flutter_test.dart';
import 'package:dogit_dompet_digital/core/utils/emoji_helper.dart';

void main() {
  group('EmojiHelper', () {
    test('maps legacy Material icon strings to emojis', () {
      expect(EmojiHelper.toEmoji('account_balance_wallet'), '👛');
      expect(EmojiHelper.toEmoji('account_balance'), '🏦');
      expect(EmojiHelper.toEmoji('credit_card'), '💳');
      expect(EmojiHelper.toEmoji('more_horiz'), '📌');
    });

    test('falls back cleanly for unknown ASCII identifiers and null/empty', () {
      expect(EmojiHelper.toEmoji(null, fallback: '🏦'), '🏦');
      expect(EmojiHelper.toEmoji('', fallback: '📌'), '📌');
      expect(EmojiHelper.toEmoji('unknown_icon_name', fallback: '📌'), '📌');
    });

    test('preserves valid emoji strings', () {
      expect(EmojiHelper.toEmoji('🏦'), '🏦');
      expect(EmojiHelper.toEmoji('📚'), '📚');
      expect(EmojiHelper.toEmoji('🍽️'), '🍽️');
    });
  });
}
