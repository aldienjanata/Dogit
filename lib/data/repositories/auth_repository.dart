import 'package:supabase_flutter/supabase_flutter.dart';
import '../datasources/supabase_datasource.dart';
import '../models/user_model.dart';

class AuthRepository {
  final _dataSource = SupabaseDataSource.instance;

  Future<AuthResponse> signIn(String email, String password) {
    return _dataSource.signIn(email, password);
  }

  Future<AuthResponse> signUp(String email, String password, String name) {
    return _dataSource.signUp(email, password, name);
  }

  Future<void> signOut() {
    return _dataSource.signOut();
  }

  UserModel? getCurrentUser() {
    return _dataSource.getCurrentUserModel();
  }

  Stream<AuthState> get authStateChanges {
    return Supabase.instance.client.auth.onAuthStateChange;
  }
}
