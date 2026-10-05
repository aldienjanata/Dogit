import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/supabase_datasource.dart';
import 'auth_provider.dart';

class MonthYear {
  final int month;
  final int year;

  MonthYear(this.month, this.year);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MonthYear &&
          runtimeType == other.runtimeType &&
          month == other.month &&
          year == other.year;

  @override
  int get hashCode => month.hashCode ^ year.hashCode;
}

final selectedMonthYearProvider = StateProvider<MonthYear>((ref) {
  final now = DateTime.now();
  return MonthYear(now.month, now.year);
});

final monthlyStatsProvider = FutureProvider<Map<String, double>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return {'income': 0, 'expense': 0, 'net': 0};
  
  final date = ref.watch(selectedMonthYearProvider);
  return SupabaseDataSource.instance.getMonthlyStats(user.id, date.month, date.year);
});

final categoryStatsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  
  final date = ref.watch(selectedMonthYearProvider);
  return SupabaseDataSource.instance.getCategoryStats(user.id, date.month, date.year);
});
