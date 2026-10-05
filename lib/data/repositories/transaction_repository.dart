import '../datasources/supabase_datasource.dart';
import '../models/transaction_model.dart';

class TransactionRepository {
  final _dataSource = SupabaseDataSource.instance;

  Future<List<TransactionModel>> getTransactions(
    String userId, {
    DateTime? startDate,
    DateTime? endDate,
    String? type,
    String? walletId,
    String? categoryId,
    int limit = 50,
    int offset = 0,
  }) {
    return _dataSource.getTransactions(
      userId,
      startDate: startDate,
      endDate: endDate,
      type: type,
      walletId: walletId,
      categoryId: categoryId,
      limit: limit,
      offset: offset,
    );
  }

  Future<TransactionModel> addTransaction(TransactionModel transaction) {
    return _dataSource.addTransaction(transaction);
  }

  Future<TransactionModel> updateTransaction(TransactionModel transaction) {
    return _dataSource.updateTransaction(transaction);
  }

  Future<void> deleteTransaction(String transactionId) {
    return _dataSource.deleteTransaction(transactionId);
  }

  Future<Map<String, double>> getMonthlyStats(String userId, int month, int year) {
    return _dataSource.getMonthlyStats(userId, month, year);
  }

  Future<List<Map<String, dynamic>>> getCategoryStats(String userId, int month, int year) {
    return _dataSource.getCategoryStats(userId, month, year);
  }

  Future<List<Map<String, double>>> getWeeklyStats(String userId, int month, int year) {
    return _dataSource.getWeeklyStats(userId, month, year);
  }
}
