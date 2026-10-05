import '../datasources/supabase_datasource.dart';
import '../models/budget_model.dart';

class BudgetRepository {
  final _dataSource = SupabaseDataSource.instance;

  Future<List<BudgetModel>> getBudgets(String userId, {DateTime? month}) {
    return _dataSource.getBudgets(userId, month: month);
  }

  Future<BudgetModel> addBudget(BudgetModel budget) {
    return _dataSource.addBudget(budget);
  }

  Future<BudgetModel> updateBudget(BudgetModel budget) {
    return _dataSource.updateBudget(budget);
  }

  Future<void> deleteBudget(String budgetId) {
    return _dataSource.deleteBudget(budgetId);
  }
}
