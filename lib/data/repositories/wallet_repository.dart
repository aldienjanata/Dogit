import '../datasources/supabase_datasource.dart';
import '../models/wallet_model.dart';

class WalletRepository {
  final _dataSource = SupabaseDataSource.instance;

  Future<List<WalletModel>> getWallets(String userId) {
    return _dataSource.getWallets(userId);
  }

  Future<WalletModel> addWallet(WalletModel wallet) {
    return _dataSource.addWallet(wallet);
  }

  Future<WalletModel> updateWallet(WalletModel wallet) {
    return _dataSource.updateWallet(wallet);
  }

  Future<void> deleteWallet(String walletId) {
    return _dataSource.deleteWallet(walletId);
  }

  Future<double> getTotalBalance(String userId) {
    return _dataSource.getTotalBalance(userId);
  }
}
