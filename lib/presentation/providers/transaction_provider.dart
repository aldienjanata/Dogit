import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/budget_model.dart';
import '../../data/models/transaction_model.dart';
import '../../data/models/category_model.dart';
import '../../data/datasources/supabase_datasource.dart';
import '../../data/repositories/transaction_repository.dart';
import 'auth_provider.dart';
import 'wallet_provider.dart';
import 'stats_provider.dart';
import 'budget_provider.dart';

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepository();
});

class TransactionFilter {
  final DateTime? startDate;
  final DateTime? endDate;
  final String? categoryId;
  final String? walletId;

  TransactionFilter({this.startDate, this.endDate, this.categoryId, this.walletId});
}

final transactionFilterProvider = StateProvider<TransactionFilter>((ref) => TransactionFilter());

final transactionsProvider = FutureProvider<List<TransactionModel>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  
  final filter = ref.watch(transactionFilterProvider);
  return ref.read(transactionRepositoryProvider).getTransactions(
    user.id,
    startDate: filter.startDate,
    endDate: filter.endDate,
    categoryId: filter.categoryId,
    walletId: filter.walletId,
  );
});

class TransactionNotifier extends StateNotifier<AsyncValue<void>> {
  final TransactionRepository _repository;
  final Ref _ref;

  TransactionNotifier(this._repository, this._ref) : super(const AsyncValue.data(null));

  void _invalidateAll() {
    _ref.invalidate(transactionsProvider);
    _ref.invalidate(walletsProvider);
    _ref.invalidate(totalBalanceProvider);
    _ref.invalidate(monthlyStatsProvider);
    _ref.invalidate(categoryStatsProvider);
    _ref.invalidate(budgetsProvider);
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    state = const AsyncValue.loading();
    try {
      await _repository.addTransaction(transaction);
      _invalidateAll();
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addTransfer({
    required TransactionModel transaction,
    BudgetModel? fromBudget,
    BudgetModel? toBudget,
  }) async {
    state = const AsyncValue.loading();
    try {
      final txToSave = (fromBudget != null && transaction.categoryId == null)
          ? transaction.copyWith(categoryId: fromBudget.categoryId)
          : transaction;

      await _repository.addTransaction(txToSave);

      if (fromBudget != null) {
        final newAmount = (fromBudget.amount - transaction.amount).clamp(0.0, double.infinity);
        await SupabaseDataSource.instance.updateBudget(fromBudget.copyWith(amount: newAmount));
      }
      if (toBudget != null) {
        final newAmount = toBudget.amount + transaction.amount;
        await SupabaseDataSource.instance.updateBudget(toBudget.copyWith(amount: newAmount));
      }

      _invalidateAll();
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addTransactionWithCategory({
    required TransactionModel transaction,
    required String categoryName,
    required String categoryIcon,
    required String categoryColor,
  }) async {
    state = const AsyncValue.loading();
    try {
      // Create category first (include userId to satisfy Supabase RLS policy)
      final cat = await SupabaseDataSource.instance.addCategory(CategoryModel(
        id: '',
        userId: transaction.userId,
        name: categoryName,
        icon: categoryIcon,
        color: categoryColor,
        type: transaction.type,
      ));

      // Use new category id
      final tx = transaction.copyWith(categoryId: cat.id);
      await _repository.addTransaction(tx);

      _invalidateAll();
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    state = const AsyncValue.loading();
    try {
      await _repository.updateTransaction(transaction);
      _invalidateAll();
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteTransaction(String id) async {
    state = const AsyncValue.loading();
    try {
      await _repository.deleteTransaction(id);
      _invalidateAll();
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final transactionNotifierProvider = StateNotifierProvider<TransactionNotifier, AsyncValue<void>>((ref) {
  return TransactionNotifier(ref.watch(transactionRepositoryProvider), ref);
});
