import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/wallet_model.dart';
import '../../data/repositories/wallet_repository.dart';
import 'auth_provider.dart';

final walletRepositoryProvider = Provider<WalletRepository>((ref) {
  return WalletRepository();
});

// List of wallets for current user
final walletsProvider = FutureProvider<List<WalletModel>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  return ref.read(walletRepositoryProvider).getWallets(user.id);
});

// Total balance
final totalBalanceProvider = FutureProvider<double>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return 0.0;
  return ref.read(walletRepositoryProvider).getTotalBalance(user.id);
});

// Wallet actions notifier
class WalletNotifier extends StateNotifier<AsyncValue<void>> {
  final WalletRepository _repository;
  final Ref _ref;

  WalletNotifier(this._repository, this._ref)
      : super(const AsyncValue.data(null));

  Future<void> addWallet(WalletModel wallet) async {
    state = const AsyncValue.loading();
    try {
      await _repository.addWallet(wallet);
      _ref.invalidate(walletsProvider);
      _ref.invalidate(totalBalanceProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateWallet(WalletModel wallet) async {
    state = const AsyncValue.loading();
    try {
      await _repository.updateWallet(wallet);
      _ref.invalidate(walletsProvider);
      _ref.invalidate(totalBalanceProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteWallet(String walletId) async {
    state = const AsyncValue.loading();
    try {
      await _repository.deleteWallet(walletId);
      _ref.invalidate(walletsProvider);
      _ref.invalidate(totalBalanceProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final walletNotifierProvider =
    StateNotifierProvider<WalletNotifier, AsyncValue<void>>((ref) {
  return WalletNotifier(ref.watch(walletRepositoryProvider), ref);
});
