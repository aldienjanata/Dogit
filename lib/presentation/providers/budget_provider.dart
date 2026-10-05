import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/budget_model.dart';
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
}

final budgetNotifierProvider = StateNotifierProvider<BudgetNotifier, AsyncValue<void>>((ref) {
  return BudgetNotifier(ref.watch(budgetRepositoryProvider), ref);
});
