import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/budget_model.dart';
import '../../data/models/category_model.dart';
import '../../data/datasources/supabase_datasource.dart';
import '../../data/repositories/budget_repository.dart';
import 'auth_provider.dart';

final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  return BudgetRepository();
});

final budgetsProvider = FutureProvider<List<BudgetModel>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  return ref.read(budgetRepositoryProvider).getBudgets(user.id);
});

class BudgetNotifier extends StateNotifier<AsyncValue<void>> {
  final BudgetRepository _repository;
  final Ref _ref;

  BudgetNotifier(this._repository, this._ref) : super(const AsyncValue.data(null));

  Future<void> addBudget(BudgetModel budget) async {
    state = const AsyncValue.loading();
    try {
      await _repository.addBudget(budget);
      _ref.invalidate(budgetsProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addBudgetWithCategory({
    required BudgetModel budget,
    required String categoryName,
    required String categoryIcon,
    required String categoryColor,
  }) async {
    state = const AsyncValue.loading();
    try {
      // Create category first (include userId to satisfy Supabase RLS policy)
      final cat = await SupabaseDataSource.instance.addCategory(CategoryModel(
        id: '',
        userId: budget.userId,
        name: categoryName,
        icon: categoryIcon,
        color: categoryColor,
        type: 'expense',
      ));

      // Use new category id
      final b = budget.copyWith(categoryId: cat.id);
      await _repository.addBudget(b);
      
      _ref.invalidate(budgetsProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateBudget(BudgetModel budget) async {
    state = const AsyncValue.loading();
    try {
      await _repository.updateBudget(budget);
      _ref.invalidate(budgetsProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> adjustBudgetAmount({
    required BudgetModel budget,
    required double delta, // positive to add funds, negative to withdraw
  }) async {
    state = const AsyncValue.loading();
    try {
      final newAmount = (budget.amount + delta).clamp(0.0, double.infinity);
      final updatedBudget = budget.copyWith(amount: newAmount);
      await _repository.updateBudget(updatedBudget);
      _ref.invalidate(budgetsProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateBudgetDetails({
    required BudgetModel budget,
    required String categoryName,
    required String categoryIcon,
    required double newAmount,
  }) async {
    state = const AsyncValue.loading();
    try {
      if (budget.categoryId.isNotEmpty) {
        await SupabaseDataSource.instance.updateCategory(CategoryModel(
          id: budget.categoryId,
          userId: budget.userId,
          name: categoryName,
          icon: categoryIcon,
          color: budget.categoryColor ?? '#F43F5E',
          type: 'expense',
        ));
      }
      final updatedBudget = budget.copyWith(
        amount: newAmount,
        categoryName: categoryName,
        categoryIcon: categoryIcon,
      );
      await _repository.updateBudget(updatedBudget);
      _ref.invalidate(budgetsProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteBudget(String budgetId) async {
    state = const AsyncValue.loading();
    try {
      await SupabaseDataSource.instance.deleteBudget(budgetId);
      _ref.invalidate(budgetsProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final budgetNotifierProvider = StateNotifierProvider<BudgetNotifier, AsyncValue<void>>((ref) {
  return BudgetNotifier(ref.watch(budgetRepositoryProvider), ref);
});
