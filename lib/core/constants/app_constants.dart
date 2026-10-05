class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'Dogit';
  static const String appFullName = 'Dogit - Dompet Digital';
  static const String appVersion = '1.0.0';

  // Supabase Config — Replace with your actual project credentials
  static const String supabaseUrl = 'https://mmxsoifujvmlujenctfj.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im1teHNvaWZ1anZtbHVqZW5jdGZqIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTExNjEwMTUsImV4cCI6MjEwNjczNzAxNX0.-5t6zGfOioglc3CW69te8YxceYbswuS1S_DpoX1pUW4';

  // Supabase Table Names
  static const String tableProfiles = 'profiles';
  static const String tableWallets = 'wallets';
  static const String tableTransactions = 'transactions';
  static const String tableCategories = 'categories';
  static const String tableBudgets = 'budgets';
  static const String tableKantong = 'kantong';

  // Storage Buckets
  static const String bucketReceipts = 'receipts';
  static const String bucketAvatars = 'avatars';

  // SharedPreferences Keys
  static const String keyOnboardingDone = 'onboarding_done';
  static const String keyLastSyncedAt = 'last_synced_at';
  static const String keySelectedPeriod = 'selected_period';
  static const String keyBiometricEnabled = 'biometric_enabled';

  // Transaction Types
  static const String typeIncome = 'income';
  static const String typeExpense = 'expense';
  static const String typeTransfer = 'transfer';

  // Wallet Types
  static const String walletTypeBank = 'bank';
  static const String walletTypeEmoney = 'emoney';
  static const String walletTypeCash = 'cash';
  static const String walletTypeInvestment = 'investment';

  // Budget Period Types
  static const String periodMonthly = 'monthly';
  static const String periodWeekly = 'weekly';

  // Currency
  static const String currencySymbol = 'Rp';
  static const String currencyLocale = 'id_ID';

  // Animation Durations
  static const Duration animFast = Duration(milliseconds: 200);
  static const Duration animMedium = Duration(milliseconds: 350);
  static const Duration animSlow = Duration(milliseconds: 500);

  // Default Categories
  static const List<Map<String, dynamic>> defaultExpenseCategories = [
    {'name': 'Makanan', 'icon': 'restaurant', 'color': 0xFFF43F5E},
    {'name': 'Belanja', 'icon': 'shopping_cart', 'color': 0xFF38BDF8},
    {'name': 'Transport', 'icon': 'directions_car', 'color': 0xFF10B981},
    {'name': 'Tagihan', 'icon': 'receipt_long', 'color': 0xFFF59E0B},
    {'name': 'Hiburan', 'icon': 'movie', 'color': 0xFF8B5CF6},
    {'name': 'Kesehatan', 'icon': 'medical_services', 'color': 0xFFEC4899},
    {'name': 'Pendidikan', 'icon': 'school', 'color': 0xFF06B6D4},
    {'name': 'Rumah', 'icon': 'home', 'color': 0xFFF97316},
    {'name': 'Pakaian', 'icon': 'checkroom', 'color': 0xFFA855F7},
    {'name': 'Lainnya', 'icon': 'more_horiz', 'color': 0xFF64748B},
  ];

  static const List<Map<String, dynamic>> defaultIncomeCategories = [
    {'name': 'Gaji', 'icon': 'payments', 'color': 0xFF10B981},
    {'name': 'Freelance', 'icon': 'work', 'color': 0xFF38BDF8},
    {'name': 'Investasi', 'icon': 'trending_up', 'color': 0xFF8B5CF6},
    {'name': 'Hadiah', 'icon': 'card_giftcard', 'color': 0xFFF59E0B},
    {'name': 'Bonus', 'icon': 'star', 'color': 0xFFF43F5E},
    {'name': 'Lainnya', 'icon': 'more_horiz', 'color': 0xFF64748B},
  ];
}
