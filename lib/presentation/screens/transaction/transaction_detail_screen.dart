import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/emoji_helper.dart';
import '../../../data/models/transaction_model.dart';
import '../../providers/transaction_provider.dart';

class TransactionDetailScreen extends ConsumerStatefulWidget {
  final String transactionId;

  const TransactionDetailScreen({
    super.key,
    required this.transactionId,
  });

  @override
  ConsumerState<TransactionDetailScreen> createState() => _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends ConsumerState<TransactionDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final transactionsAsync = ref.watch(transactionsProvider);
    final txState = ref.watch(transactionNotifierProvider);

    ref.listen<AsyncValue<void>>(transactionNotifierProvider, (prev, next) {
      next.whenOrNull(
        data: (_) {
          if (prev?.isLoading == true) {
            context.pop();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Transaksi dihapus'), backgroundColor: Color(0xFFF43F5E)),
            );
          }
        },
        error: (err, _) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal: $err'), backgroundColor: Colors.red),
          );
        },
      );
    });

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
          'Detail Transaksi',
          style: GoogleFonts.plusJakartaSans(
            color: const Color(0xFFF8FAFC),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: transactionsAsync.when(
        data: (transactions) {
          final tx = transactions.where((t) => t.id == widget.transactionId).firstOrNull;
          if (tx == null) {
            return Center(
              child: Text(
                'Transaksi tidak ditemukan',
                style: GoogleFonts.plusJakartaSans(color: const Color(0xFF94A3B8)),
              ),
            );
          }
          return _buildDetail(context, tx, txState);
        },
        loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF38BDF8))),
        error: (e, _) => Center(child: Text('Error: $e', style: const TextStyle(color: Colors.red))),
      ),
    );
  }

  Widget _buildDetail(BuildContext context, TransactionModel tx, AsyncValue<void> txState) {
    final isIncome = tx.type == 'income';
    final isTransfer = tx.type == 'transfer';
    final color = isIncome
        ? const Color(0xFF10B981)
        : (isTransfer ? const Color(0xFF38BDF8) : const Color(0xFFF43F5E));
    final typeLabel = isIncome ? 'Pemasukan' : (isTransfer ? 'Transfer' : 'Pengeluaran');
    final emoji = EmojiHelper.toEmoji(tx.categoryIcon, fallback: isIncome ? '📥' : (isTransfer ? '🔄' : '📤'));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Hero amount card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: color.withValues(alpha: 0.3)),
            ),
            child: Column(
              children: [
                Text(emoji, style: const TextStyle(fontSize: 48)),
                const SizedBox(height: 12),
                Text(
                  typeLabel,
                  style: GoogleFonts.plusJakartaSans(color: color, fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Text(
                  '${isIncome ? '+' : (isTransfer ? '↔' : '-')}${CurrencyFormatter.formatRupiah(tx.amount)}',
                  style: GoogleFonts.plusJakartaSans(
                    color: color,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Detail fields
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF131B2A),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF1E293B)),
            ),
            child: Column(
              children: [
                _buildRow('Kategori', tx.categoryName ?? (isIncome ? 'Pemasukan' : (isTransfer ? 'Transfer' : 'Lainnya'))),
                _buildDivider(),
                _buildRow('Dompet', tx.walletName ?? '-'),
                _buildDivider(),
                _buildRow('Tanggal', '${tx.date.day}/${tx.date.month}/${tx.date.year}'),
                _buildDivider(),
                _buildRow('Waktu', '${tx.date.hour.toString().padLeft(2,'0')}:${tx.date.minute.toString().padLeft(2,'0')}'),
                if (tx.note != null && tx.note!.isNotEmpty) ...[
                  _buildDivider(),
                  _buildRow('Catatan', tx.note!),
                ],
                if (isTransfer) ...[
                  _buildDivider(),
                  _buildRow('Tipe', 'Transfer antar dompet'),
                ],
              ],
            ),
          ),

          const SizedBox(height: 32),

          // Delete button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: txState.isLoading
                  ? null
                  : () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          backgroundColor: const Color(0xFF131B2A),
                          title: Text(
                            'Hapus Transaksi?',
                            style: GoogleFonts.plusJakartaSans(color: Colors.white),
                          ),
                          content: Text(
                            'Transaksi ini akan dihapus secara permanen dan tidak bisa dikembalikan.',
                            style: GoogleFonts.plusJakartaSans(color: const Color(0xFF94A3B8)),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Batal'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Hapus', style: TextStyle(color: Color(0xFFF43F5E))),
                            ),
                          ],
                        ),
                      );
                      if (confirm == true) {
                        ref.read(transactionNotifierProvider.notifier).deleteTransaction(tx.id);
                      }
                    },
              icon: txState.isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFF43F5E)),
                    )
                  : const Icon(Icons.delete_outline, color: Color(0xFFF43F5E)),
              label: Text(
                'Hapus Transaksi',
                style: GoogleFonts.plusJakartaSans(color: const Color(0xFFF43F5E), fontWeight: FontWeight.w600),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: const BorderSide(color: Color(0xFFF43F5E)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
              ),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(color: const Color(0xFF94A3B8), fontSize: 14),
          ),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: GoogleFonts.plusJakartaSans(
                color: const Color(0xFFF8FAFC),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(color: Color(0xFF1E293B), height: 1);
  }
}
