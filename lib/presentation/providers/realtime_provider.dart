import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'wallet_provider.dart';
import 'transaction_provider.dart';
import 'budget_provider.dart';
import 'stats_provider.dart';
import 'auth_provider.dart';

/// Provider ini bertugas mendengarkan perubahan dari Supabase secara Realtime (WebSockets)
/// Jika ada data berubah di HP lain, provider ini akan otomatis merefresh data di HP ini.
final realtimeProvider = Provider<void>((ref) {
  ref.keepAlive();

  final user = ref.watch(currentUserProvider);
  if (user == null) return;

  final client = Supabase.instance.client;
  final channelName = 'user_${user.id}_changes';

  client.channel(channelName)
    .onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'wallets',
      callback: (payload) {
        ref.invalidate(walletsProvider);
        ref.invalidate(totalBalanceProvider);
      },
    )
    .onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'transactions',
      callback: (payload) {
        ref.invalidate(transactionsProvider);
        ref.invalidate(walletsProvider);
        ref.invalidate(totalBalanceProvider);
        ref.invalidate(monthlyStatsProvider);
        ref.invalidate(categoryStatsProvider);
        ref.invalidate(budgetsProvider);
      },
    )
    .onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'budgets',
      callback: (payload) {
        ref.invalidate(budgetsProvider);
      },
    )
    .subscribe();

  ref.onDispose(() {
    client.removeChannel(client.channel(channelName));
  });
});
