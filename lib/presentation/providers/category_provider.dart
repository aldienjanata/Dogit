import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/category_model.dart';
import '../../data/datasources/supabase_datasource.dart';
import 'auth_provider.dart';

final categoriesProvider = FutureProvider.family<List<CategoryModel>, String?>((ref, type) async {
  final user = ref.watch(currentUserProvider);
  return SupabaseDataSource.instance.getCategories(type: type, userId: user?.id);
});
