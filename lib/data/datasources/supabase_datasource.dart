import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import '../models/wallet_model.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';
import '../models/budget_model.dart';

class SupabaseDataSource {
  SupabaseDataSource._();
  static final SupabaseDataSource instance = SupabaseDataSource._();

  SupabaseClient get _client => Supabase.instance.client;

  // ============ AUTH ============

  Future<AuthResponse> signIn(String email, String password) async {
    return await _client.auth.signInWithPassword(email: email, password: password);
  }

  Future<AuthResponse> signUp(String email, String password, String name) async {
    return await _client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': name},
    );
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  User? getCurrentUser() {
    return _client.auth.currentUser;
  }

  UserModel? getCurrentUserModel() {
    final user = _client.auth.currentUser;
    if (user == null) return null;
    return UserModel(
      id: user.id,
      email: user.email ?? '',
      name: user.userMetadata?['full_name'] as String? ?? '',
      avatarUrl: user.userMetadata?['avatar_url'] as String?,
      createdAt: DateTime.parse(user.createdAt),
    );
  }

  // ============ WALLETS ============

  Future<List<WalletModel>> getWallets(String userId) async {
    final response = await _client
        .from('wallets')
        .select()
        .eq('user_id', userId)
        .order('is_default', ascending: false)
        .order('created_at');

    return (response as List)
        .map((json) => WalletModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<WalletModel> addWallet(WalletModel wallet) async {
    final data = wallet.toJson()..remove('id')..remove('created_at');
    final response = await _client.from('wallets').insert(data).select().single();
    return WalletModel.fromJson(response as Map<String, dynamic>);
  }

  Future<WalletModel> updateWallet(WalletModel wallet) async {
    final data = wallet.toJson()..remove('id')..remove('created_at')..remove('user_id');
    final response = await _client
        .from('wallets')
        .update(data)
        .eq('id', wallet.id)
        .select()
        .single();
    return WalletModel.fromJson(response as Map<String, dynamic>);
  }

  Future<void> deleteWallet(String walletId) async {
    await _client.from('wallets').delete().eq('id', walletId);
  }

  // ============ TRANSACTIONS ============

  Future<List<TransactionModel>> getTransactions(
    String userId, {
    DateTime? startDate,
    DateTime? endDate,
    String? type,
    String? walletId,
    String? categoryId,
    int limit = 50,
    int offset = 0,
  }) async {
    var query = _client
        .from('transactions')
        .select('*, wallets(name), categories(name,icon,color)')
        .eq('user_id', userId);

    if (startDate != null) {
      query = query.gte('date', startDate.toIso8601String());
    }
    if (endDate != null) {
      query = query.lte('date', endDate.toIso8601String());
    }
    if (type != null) {
      query = query.eq('type', type);
    }
    if (walletId != null) {
      query = query.eq('wallet_id', walletId);
    }
    if (categoryId != null) {
      query = query.eq('category_id', categoryId);
    }

    final response = await query
        .order('date', ascending: false)
        .range(offset, offset + limit - 1);

    return (response as List)
        .map((json) => TransactionModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<TransactionModel> addTransaction(TransactionModel transaction) async {
    final data = transaction.toJson()..remove('id')..remove('created_at');
    final response = await _client
        .from('transactions')
        .insert(data)
        .select('*, wallets(name), categories(name,icon,color)')
        .single();
    return TransactionModel.fromJson(response as Map<String, dynamic>);
  }

  Future<TransactionModel> updateTransaction(TransactionModel transaction) async {
    final data = transaction.toJson()
      ..remove('id')
      ..remove('created_at')
      ..remove('user_id');
    final response = await _client
        .from('transactions')
        .update(data)
        .eq('id', transaction.id)
        .select('*, wallets(name), categories(name,icon,color)')
        .single();
    return TransactionModel.fromJson(response as Map<String, dynamic>);
  }

  Future<void> deleteTransaction(String transactionId) async {
    await _client.from('transactions').delete().eq('id', transactionId);
  }

  // ============ CATEGORIES ============

  Future<List<CategoryModel>> getCategories({String? type, String? userId}) async {
    var query = _client.from('categories').select();

    if (userId != null) {
      // Get defaults + user's own categories
      query = query.or('user_id.is.null,user_id.eq.$userId');
    } else {
      query = query.isFilter('user_id', null);
    }

    if (type != null) {
      query = query.eq('type', type);
    }

    final response = await query.order('is_default', ascending: false).order('name');
    return (response as List)
        .map((json) => CategoryModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<CategoryModel> addCategory(CategoryModel category) async {
    final data = category.toJson()..remove('id');
    final response = await _client.from('categories').insert(data).select().single();
    return CategoryModel.fromJson(response as Map<String, dynamic>);
  }

  // ============ BUDGETS ============

  Future<List<BudgetModel>> getBudgets(String userId, {DateTime? month}) async {
    var query = _client
        .from('budgets')
        .select('*, categories(name,icon,color)')
        .eq('user_id', userId);

    if (month != null) {
      final start = DateTime(month.year, month.month, 1);
      final end = DateTime(month.year, month.month + 1, 0);
      query = query
          .lte('start_date', end.toIso8601String().split('T').first)
          .gte('end_date', start.toIso8601String().split('T').first);
    }

    final response = await query.order('created_at');
    return (response as List)
        .map((json) => BudgetModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<BudgetModel> addBudget(BudgetModel budget) async {
    final data = budget.toJson()..remove('id')..remove('created_at')..remove('spent');
    final response = await _client
        .from('budgets')
        .insert(data)
        .select('*, categories(name,icon,color)')
        .single();
    return BudgetModel.fromJson(response as Map<String, dynamic>);
  }

  Future<BudgetModel> updateBudget(BudgetModel budget) async {
    final data = budget.toJson()
      ..remove('id')
      ..remove('created_at')
      ..remove('user_id')
      ..remove('spent');
    final response = await _client
        .from('budgets')
        .update(data)
        .eq('id', budget.id)
        .select('*, categories(name,icon,color)')
        .single();
    return BudgetModel.fromJson(response as Map<String, dynamic>);
  }

  Future<void> deleteBudget(String budgetId) async {
    await _client.from('budgets').delete().eq('id', budgetId);
  }

  // ============ STATS ============

  Future<double> getTotalBalance(String userId) async {
    final wallets = await getWallets(userId);
    return wallets.fold<double>(0.0, (sum, w) => sum + w.balance);
  }

  Future<Map<String, double>> getMonthlyStats(String userId, int month, int year) async {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 0, 23, 59, 59);

    final transactions = await getTransactions(
      userId,
      startDate: start,
      endDate: end,
    );

    double income = 0;
    double expense = 0;

    for (final t in transactions) {
      if (t.type == 'income') {
        income += t.amount;
      } else if (t.type == 'expense') {
        expense += t.amount;
      }
    }

    return {'income': income, 'expense': expense, 'net': income - expense};
  }

  Future<List<Map<String, dynamic>>> getCategoryStats(
      String userId, int month, int year) async {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 0, 23, 59, 59);

    final transactions = await getTransactions(
      userId,
      startDate: start,
      endDate: end,
      type: 'expense',
    );

    // Group by category
    final Map<String, Map<String, dynamic>> grouped = {};
    for (final t in transactions) {
      final catId = t.categoryId ?? 'other';
      if (!grouped.containsKey(catId)) {
        grouped[catId] = {
          'categoryId': catId,
          'categoryName': t.categoryName ?? 'Lainnya',
          'categoryIcon': t.categoryIcon ?? 'more_horiz',
          'categoryColor': t.categoryColor ?? '#64748B',
          'total': 0.0,
          'count': 0,
        };
      }
      grouped[catId]!['total'] = (grouped[catId]!['total'] as double) + t.amount;
      grouped[catId]!['count'] = (grouped[catId]!['count'] as int) + 1;
    }

    final result = grouped.values.toList();
    result.sort((a, b) => (b['total'] as double).compareTo(a['total'] as double));
    return result;
  }

  // Weekly stats for chart
  Future<List<Map<String, double>>> getWeeklyStats(String userId, int month, int year) async {
    final List<Map<String, double>> weeklyData = [];

    for (int week = 1; week <= 4; week++) {
      final startDay = (week - 1) * 7 + 1;
      final endDay = week == 4 ? DateTime(year, month + 1, 0).day : startDay + 6;
      final start = DateTime(year, month, startDay);
      final end = DateTime(year, month, endDay, 23, 59, 59);

      final transactions = await getTransactions(userId, startDate: start, endDate: end);

      double income = 0;
      double expense = 0;
      for (final t in transactions) {
        if (t.type == 'income') income += t.amount;
        if (t.type == 'expense') expense += t.amount;
      }

      weeklyData.add({'income': income, 'expense': expense});
    }

    return weeklyData;
  }
}
