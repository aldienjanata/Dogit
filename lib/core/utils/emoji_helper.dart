class EmojiHelper {
  EmojiHelper._();

  static const Map<String, String> _legacyIconMap = {
    'account_balance': '🏦',
    'account_balance_wallet': '👛',
    'credit_card': '💳',
    'wallet': '👛',
    'payments': '💵',
    'attach_money': '💰',
    'savings': '🐷',
    'trending_up': '📈',
    'smartphone': '📱',
    'restaurant': '🍽️',
    'fastfood': '🍽️',
    'shopping_bag': '🛍️',
    'shopping_cart': '🛒',
    'directions_car': '🚗',
    'receipt': '🧾',
    'receipt_long': '🧾',
    'movie': '🎬',
    'medical_services': '💊',
    'local_hospital': '💊',
    'school': '📚',
    'menu_book': '📚',
    'home': '🏠',
    'checkroom': '👗',
    'work': '💼',
    'card_giftcard': '🎁',
    'flight': '✈️',
    'sports_esports': '🎮',
    'coffee': '☕',
    'star': '⭐',
    'more_horiz': '📌',
    'category': '📌',
  };

  /// Converts legacy Material Icon identifiers (e.g. `account_balance_wallet`)
  /// into safe emojis, and ensures non-emoji ASCII strings fall back cleanly.
  static String toEmoji(String? rawIcon, {String fallback = '🏦'}) {
    if (rawIcon == null) return fallback;
    final trimmed = rawIcon.trim();
    if (trimmed.isEmpty) return fallback;

    final mapped = _legacyIconMap[trimmed.toLowerCase()];
    if (mapped != null) return mapped;

    // Reject plain ASCII identifiers (like old Material icon names)
    if (RegExp(r'^[a-zA-Z0-9_\s-]+$').hasMatch(trimmed)) {
      return fallback;
    }

    return trimmed;
  }
}
