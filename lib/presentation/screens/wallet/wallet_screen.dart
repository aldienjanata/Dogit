import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/emoji_helper.dart';
import '../../../data/models/wallet_model.dart';
import '../../providers/budget_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../widgets/common/wallet_card.dart';
import '../budget/budget_screen.dart';

class WalletScreen extends ConsumerStatefulWidget {
  const WalletScreen({super.key});

  @override
  ConsumerState<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends ConsumerState<WalletScreen> {
  int _selectedTab = 0; // 0: Rekening, 1: Kantong & Anggaran

  @override
  Widget build(BuildContext context) {
    final walletsAsync = ref.watch(walletsProvider);
    final totalBalanceAsync = ref.watch(totalBalanceProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          'Dompet & Kantong',
          style: GoogleFonts.plusJakartaSans(
              color: AppColors.textPrimary, fontWeight: FontWeight.bold),
        ),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Segmented Tab Switcher: Rekening | Kantong & Anggaran
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFF131B2A),
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: const Color(0xFF1E293B)),
              ),
              child: Row(
                children: [
                  _buildSegmentTab(0, '🏦 Rekening'),
                  _buildSegmentTab(1, '💼 Kantong & Anggaran'),
                ],
              ),
            ),
          ),
          Expanded(
            child: _selectedTab == 0
                ? _buildRekeningBody(context, walletsAsync, totalBalanceAsync)
                : const KantongView(),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentTab(int index, String label) {
    final isSelected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF38BDF8) : Colors.transparent,
            borderRadius: BorderRadius.circular(100),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              color: isSelected ? const Color(0xFF0B0F17) : const Color(0xFF94A3B8),
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRekeningBody(
    BuildContext context,
    AsyncValue<List<WalletModel>> walletsAsync,
    AsyncValue<double> totalBalanceAsync,
  ) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Saldo Semua Rekening',
                  style: GoogleFonts.plusJakartaSans(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                totalBalanceAsync.when(
                  data: (balance) => Text(
                    CurrencyFormatter.formatRupiah(balance),
                    style: GoogleFonts.plusJakartaSans(
                      color: AppColors.textPrimary,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  loading: () => const CircularProgressIndicator(),
                  error: (e, _) => Text('Error: $e',
                      style: const TextStyle(color: AppColors.expense)),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Daftar Rekening',
                          style: GoogleFonts.plusJakartaSans(
                            color: AppColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Ketuk rekening untuk tambah atau ubah saldo',
                          style: GoogleFonts.plusJakartaSans(
                            color: AppColors.textTertiary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    TextButton.icon(
                      onPressed: () {
                        context.push('/wallet/add');
                      },
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Tambah'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        walletsAsync.when(
          data: (wallets) {
            if (wallets.isEmpty) {
              return SliverToBoxAdapter(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Text(
                      'Belum ada rekening. Tambahkan dompet pertama Anda.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ),
                ),
              );
            }
            return SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final wallet = wallets[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Dismissible(
                        key: Key(wallet.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF43F5E),
                            borderRadius: BorderRadius.circular(16),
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
                              title: Text('Hapus Rekening?', style: GoogleFonts.plusJakartaSans(color: Colors.white)),
                              content: Text(
                                'Rekening "${wallet.name}" akan dihapus permanen.',
                                style: GoogleFonts.plusJakartaSans(color: const Color(0xFF94A3B8)),
                              ),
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
                          ref.read(walletNotifierProvider.notifier).deleteWallet(wallet.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Rekening dihapus'), backgroundColor: Color(0xFFF43F5E)),
                          );
                        },
                        child: GestureDetector(
                          onTap: () => _showBalanceModal(context, ref, wallet),
                          child: WalletCard(
                            name: wallet.name,
                            balance: wallet.balance,
                            type: wallet.type,
                            icon: wallet.icon,
                            color: wallet.color,
                          ),
                        ),
                      ),
                    );
                  },
                  childCount: wallets.length,
                ),
              ),
            );
          },
          loading: () => const SliverToBoxAdapter(
              child: Center(child: CircularProgressIndicator())),
          error: (e, _) => SliverToBoxAdapter(
              child: Center(
                  child: Text('Error: $e',
                      style: const TextStyle(color: AppColors.expense)))),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 96)),
      ],
    );
  }

  void _showBalanceModal(BuildContext context, WidgetRef ref, WalletModel wallet) {
    final controller = TextEditingController();
    bool isAddMode = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            final inputAmount = double.tryParse(controller.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
            final newBalance = isAddMode ? (wallet.balance + inputAmount) : inputAmount;
            final emoji = EmojiHelper.toEmoji(wallet.icon, fallback: '🏦');

            return Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                left: 24,
                right: 24,
                top: 24,
              ),
              decoration: const BoxDecoration(
                color: Color(0xFF131B2A),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFF0B0F17),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(emoji, style: const TextStyle(fontSize: 22)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                wallet.name,
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Saldo saat ini: ${CurrencyFormatter.formatRupiah(wallet.balance)}',
                                style: GoogleFonts.plusJakartaSans(
                                  color: const Color(0xFF94A3B8),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Mode selector: Tambah Saldo vs Ubah Saldo
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                isAddMode = true;
                                controller.clear();
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: isAddMode
                                    ? const Color(0xFF10B981).withValues(alpha: 0.2)
                                    : const Color(0xFF0B0F17),
                                borderRadius: BorderRadius.circular(100),
                                border: Border.all(
                                  color: isAddMode ? const Color(0xFF10B981) : const Color(0xFF1E293B),
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '➕ Tambah Saldo',
                                style: GoogleFonts.plusJakartaSans(
                                  color: isAddMode ? const Color(0xFF10B981) : const Color(0xFF94A3B8),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                isAddMode = false;
                                controller.text = CurrencyFormatter.formatNumber(wallet.balance);
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: !isAddMode
                                    ? const Color(0xFF38BDF8).withValues(alpha: 0.2)
                                    : const Color(0xFF0B0F17),
                                borderRadius: BorderRadius.circular(100),
                                border: Border.all(
                                  color: !isAddMode ? const Color(0xFF38BDF8) : const Color(0xFF1E293B),
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '✏️ Atur Saldo Baru',
                                style: GoogleFonts.plusJakartaSans(
                                  color: !isAddMode ? const Color(0xFF38BDF8) : const Color(0xFF94A3B8),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    Text(
                      isAddMode ? 'Nominal Tambahan (Rp)' : 'Saldo Baru (Rp)',
                      style: GoogleFonts.plusJakartaSans(color: const Color(0xFF94A3B8), fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: controller,
                      keyboardType: TextInputType.number,
                      inputFormatters: [ThousandsSeparatorInputFormatter()],
                      autofocus: true,
                      onChanged: (_) => setState(() {}),
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: InputDecoration(
                        prefixIcon: Padding(
                          padding: const EdgeInsets.only(left: 16, right: 8),
                          child: Text(
                            'Rp',
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                        hintText: '0',
                        hintStyle: const TextStyle(color: Color(0xFF64748B)),
                        filled: true,
                        fillColor: const Color(0xFF0B0F17),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Quick chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [100000, 500000, 1000000, 5000000].map((val) {
                          return GestureDetector(
                            onTap: () {
                              final current = double.tryParse(controller.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
                              setState(() {
                                controller.text = CurrencyFormatter.formatNumber(isAddMode ? (current + val) : val);
                              });
                            },
                            child: Container(
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E293B),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                '${isAddMode ? '+' : ''}${CurrencyFormatter.formatRupiah(val.toDouble())}',
                                style: const TextStyle(
                                  color: Color(0xFF38BDF8),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 16),

                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0B0F17),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Saldo Akhir:',
                            style: GoogleFonts.plusJakartaSans(color: const Color(0xFF94A3B8), fontSize: 13),
                          ),
                          Text(
                            CurrencyFormatter.formatRupiah(newBalance),
                            style: GoogleFonts.plusJakartaSans(
                              color: const Color(0xFF10B981),
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: (isAddMode && inputAmount <= 0)
                            ? null
                            : () async {
                                await ref
                                    .read(walletNotifierProvider.notifier)
                                    .updateWallet(wallet.copyWith(balance: newBalance));
                                ref.invalidate(budgetsProvider);
                                if (ctx.mounted) Navigator.pop(ctx);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('✅ Saldo ${wallet.name} diperbarui menjadi ${CurrencyFormatter.formatRupiah(newBalance)}'),
                                      backgroundColor: const Color(0xFF10B981),
                                    ),
                                  );
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: const Color(0xFF38BDF8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
                        ),
                        child: Text(
                          'Simpan Saldo',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF0B0F17),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
