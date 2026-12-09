import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/emoji_helper.dart';
import '../../providers/transaction_provider.dart';
import '../../../data/models/transaction_model.dart';

class TransactionListScreen extends ConsumerWidget {
  const TransactionListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(transactionsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0B0F17),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFF8FAFC)),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Riwayat Transaksi',
          style: GoogleFonts.plusJakartaSans(
            color: const Color(0xFFF8FAFC),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: transactionsAsync.when(
        data: (transactions) {
          if (transactions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🧾', style: TextStyle(fontSize: 64)),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada transaksi',
                    style: GoogleFonts.plusJakartaSans(color: const Color(0xFF94A3B8), fontSize: 16),
                  ),
                ],
              ),
            );
          }

          // Group by date
          final Map<String, List<TransactionModel>> grouped = {};
          for (final tx in transactions) {
            final dateKey = '${tx.date.year}-${tx.date.month.toString().padLeft(2,'0')}-${tx.date.day.toString().padLeft(2,'0')}';
            grouped.putIfAbsent(dateKey, () => []).add(tx);
          }

          final sortedKeys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(transactionsProvider),
            color: const Color(0xFF38BDF8),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: sortedKeys.length,
              itemBuilder: (context, groupIndex) {
                final dateKey = sortedKeys[groupIndex];
                final dayTxs = grouped[dateKey]!;
                final date = DateTime.parse(dateKey);
                final now = DateTime.now();
                final today = DateTime(now.year, now.month, now.day);
                final yesterday = today.subtract(const Duration(days: 1));
                final txDay = DateTime(date.year, date.month, date.day);

                String dateLabel;
                if (txDay == today) {
                  dateLabel = 'Hari ini';
                } else if (txDay == yesterday) {
                  dateLabel = 'Kemarin';
                } else {
                  dateLabel = '${date.day}/${date.month}/${date.year}';
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        dateLabel,
                        style: GoogleFonts.plusJakartaSans(
                          color: const Color(0xFF94A3B8),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    ...dayTxs.map((tx) => _buildTxItem(context, ref, tx)),
                  ],
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF38BDF8))),
        error: (err, _) => Center(child: Text('Error: $err', style: const TextStyle(color: Colors.red))),
      ),
    );
  }

  Widget _buildTxItem(BuildContext context, WidgetRef ref, TransactionModel tx) {
    final isIncome = tx.type == 'income';
    final isTransfer = tx.type == 'transfer';
    final amountStr = '${isIncome ? '+' : (isTransfer ? '↔' : '-')}${CurrencyFormatter.formatRupiah(tx.amount)}';
    final color = isIncome ? const Color(0xFF10B981) : (isTransfer ? const Color(0xFF38BDF8) : const Color(0xFFF43F5E));
    final emoji = EmojiHelper.toEmoji(tx.categoryIcon, fallback: isIncome ? '📥' : (isTransfer ? '🔄' : '📤'));

    return Dismissible(
      key: Key(tx.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF43F5E),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.delete_outline, color: Colors.white),
            Text('Hapus', style: TextStyle(color: Colors.white, fontSize: 11)),
          ],
        ),
      ),
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF131B2A),
            title: Text('Hapus Transaksi?', style: GoogleFonts.plusJakartaSans(color: Colors.white)),
            content: Text('Transaksi ini akan dihapus permanen.', style: GoogleFonts.plusJakartaSans(color: const Color(0xFF94A3B8))),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Hapus', style: TextStyle(color: Color(0xFFF43F5E))),
              ),
            ],
          ),
        ) ?? false;
      },
      onDismissed: (_) {
        ref.read(transactionNotifierProvider.notifier).deleteTransaction(tx.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Transaksi dihapus'), backgroundColor: Color(0xFFF43F5E)),
        );
      },
      child: GestureDetector(
        onTap: () => context.push('/transaction/detail/${tx.id}'),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF131B2A),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(emoji, style: const TextStyle(fontSize: 20)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tx.note ?? (tx.categoryName ?? (isIncome ? 'Pemasukan' : (isTransfer ? 'Transfer' : 'Transaksi'))),
                      style: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFFF8FAFC),
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      tx.categoryName ?? (isIncome ? 'Pemasukan' : (isTransfer ? 'Transfer' : 'Lainnya')),
                      style: GoogleFonts.plusJakartaSans(color: const Color(0xFF94A3B8), fontSize: 12),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    amountStr,
                    style: GoogleFonts.plusJakartaSans(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    '${tx.date.day}/${tx.date.month}',
                    style: GoogleFonts.plusJakartaSans(color: const Color(0xFF64748B), fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
