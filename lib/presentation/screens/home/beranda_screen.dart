import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/emoji_helper.dart';
import '../../providers/auth_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../../data/models/transaction_model.dart';

class BerandaScreen extends ConsumerWidget {
  const BerandaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F17),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(ref),
              const SizedBox(height: 24),
              _buildBalanceCard(ref),
              const SizedBox(height: 28),
              _buildRecentTransactions(context, ref),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final userName = user?.name.isNotEmpty == true ? user!.name : 'Pengguna';

    return Row(
      children: [
        const CircleAvatar(
          radius: 20,
          backgroundColor: Color(0xFF1E293B),
          child: Icon(Icons.person, color: Color(0xFF38BDF8)),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Halo, $userName',
              style: GoogleFonts.plusJakartaSans(
                color: const Color(0xFF94A3B8),
                fontSize: 14,
              ),
            ),
            Text(
              'Ringkasan Keuangan',
              style: GoogleFonts.plusJakartaSans(
                color: const Color(0xFFF8FAFC),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBalanceCard(WidgetRef ref) {
    final balanceAsync = ref.watch(totalBalanceProvider);

    return Container(
      padding: const EdgeInsets.all(24),
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF131B2A),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF1E293B)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF38BDF8).withValues(alpha: 0.1),
            blurRadius: 20,
            spreadRadius: -5,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total Saldo',
            style: GoogleFonts.plusJakartaSans(
              color: const Color(0xFF94A3B8),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          balanceAsync.when(
            data: (balance) => Text(
              CurrencyFormatter.formatRupiah(balance),
              style: GoogleFonts.plusJakartaSans(
                color: const Color(0xFFF8FAFC),
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            loading: () => const SizedBox(
              height: 38,
              width: 38,
              child: CircularProgressIndicator(color: Color(0xFF38BDF8)),
            ),
            error: (err, _) => Text(
              'Rp 0',
              style: GoogleFonts.plusJakartaSans(
                color: const Color(0xFFF43F5E),
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentTransactions(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(transactionsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Transaksi Terbaru',
              style: GoogleFonts.plusJakartaSans(
                color: const Color(0xFFF8FAFC),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () => context.push('/transactions'),
              child: Text(
                'Lihat Semua',
                style: GoogleFonts.plusJakartaSans(color: const Color(0xFF38BDF8), fontSize: 13),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        transactionsAsync.when(
          data: (transactions) {
            if (transactions.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Text(
                    'Belum ada transaksi',
                    style: GoogleFonts.plusJakartaSans(color: const Color(0xFF94A3B8)),
                  ),
                ),
              );
            }
            return Column(
              children: transactions.take(5).map((t) => _buildTransactionItem(context, t)).toList(),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF38BDF8))),
          error: (err, _) => Center(
            child: Text('Gagal memuat: $err', style: const TextStyle(color: Colors.red)),
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionItem(BuildContext context, TransactionModel t) {
    final isIncome = t.type == 'income';
    final isTransfer = t.type == 'transfer';
    final amountText = '${isIncome ? '+' : (isTransfer ? '↔' : '-')}${CurrencyFormatter.formatRupiah(t.amount)}';
    final emoji = EmojiHelper.toEmoji(t.categoryIcon, fallback: isIncome ? '📥' : (isTransfer ? '🔄' : '📤'));

    return GestureDetector(
      onTap: () => context.push('/transaction/detail/${t.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF131B2A),
          borderRadius: BorderRadius.circular(16),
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
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.note ?? (t.categoryName ?? (isIncome ? 'Pemasukan' : (isTransfer ? 'Transfer' : 'Transaksi'))),
                    style: GoogleFonts.plusJakartaSans(
                      color: const Color(0xFFF8FAFC),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    t.categoryName ?? (isIncome ? 'Pemasukan' : (isTransfer ? 'Transfer' : 'Lainnya')),
                    style: GoogleFonts.plusJakartaSans(
                      color: const Color(0xFF94A3B8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              amountText,
              style: GoogleFonts.plusJakartaSans(
                color: isIncome ? const Color(0xFF10B981) : (isTransfer ? const Color(0xFF38BDF8) : const Color(0xFFF43F5E)),
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
