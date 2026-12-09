import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/emoji_helper.dart';
import '../../../data/models/budget_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/budget_provider.dart';
import '../../providers/wallet_provider.dart';

class AddBudgetModal extends ConsumerStatefulWidget {
  final String? initialWalletId;

  const AddBudgetModal({
    super.key,
    this.initialWalletId,
  });

  @override
  ConsumerState<AddBudgetModal> createState() => _AddBudgetModalState();
}

class _AddBudgetModalState extends ConsumerState<AddBudgetModal> {
  final _amountController = TextEditingController();
  String? _selectedWalletId;
  final _categoryNameController = TextEditingController();
  String _selectedCategoryEmoji = '💼';

  final List<Map<String, String>> _templates = [
    {'emoji': '🚗', 'name': 'Dana Jalan-jalan'},
    {'emoji': '🍽️', 'name': 'Dana Kebutuhan'},
    {'emoji': '💍', 'name': 'Uang Istri'},
    {'emoji': '📚', 'name': 'Pendidikan Anak'},
    {'emoji': '🛡️', 'name': 'Dana Darurat'},
    {'emoji': '🎁', 'name': 'Tabungan / Wishlist'},
    {'emoji': '⚡', 'name': 'Tagihan & Utilitas'},
    {'emoji': '💊', 'name': 'Kesehatan'},
  ];

  final List<String> _emojis = [
    '💼', '🚗', '🍽️', '💍', '📚', '🛡️', '🎁', '⚡', 
    '💊', '🏠', '🛒', '🛍️', '🎬', '☕', '✈️', '🎮', 
    '📱', '📈', '💰', '📌'
  ];

  @override
  void initState() {
    super.initState();
    _selectedWalletId = widget.initialWalletId;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _categoryNameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_categoryNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Isi nama kantong/anggaran')));
      return;
    }
    if (_selectedWalletId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih rekening/dompet utama')));
      return;
    }
    final amountText = _amountController.text.replaceAll(RegExp(r'[^0-9]'), '');
    final amount = double.tryParse(amountText) ?? 0;
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nominal harus lebih dari 0')));
      return;
    }

    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final now = DateTime.now();
    final budget = BudgetModel(
      id: '',
      userId: user.id,
      walletId: _selectedWalletId!,
      categoryId: '', // will be set by notifier
      amount: amount,
      spent: 0,
      period: 'monthly',
      startDate: DateTime(now.year, now.month, 1),
      endDate: DateTime(now.year, now.month + 1, 0),
      createdAt: now,
    );

    ref.read(budgetNotifierProvider.notifier).addBudgetWithCategory(
      budget: budget,
      categoryName: _categoryNameController.text.trim(),
      categoryIcon: _selectedCategoryEmoji,
      categoryColor: '#38BDF8',
    );
  }

  @override
  Widget build(BuildContext context) {
    final walletsAsync = ref.watch(walletsProvider);
    final budgetsAsync = ref.watch(budgetsProvider);
    final budgetState = ref.watch(budgetNotifierProvider);

    ref.listen<AsyncValue<void>>(budgetNotifierProvider, (prev, next) {
      next.whenOrNull(
        data: (_) {
          if (prev?.isLoading == true) {
            Navigator.pop(context, _selectedWalletId);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('✅ Kantong berhasil dibuat!'), backgroundColor: Colors.green),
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

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Buat Kantong Baru',
                      style: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFFF8FAFC),
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Alokasikan uang dompet ke pos ini',
                      style: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFF94A3B8),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Text('✕', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 18, fontWeight: FontWeight.bold)),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Wallet Selector
            Text(
              'Pilih Rekening / Dompet Asal',
              style: GoogleFonts.plusJakartaSans(
                color: const Color(0xFF94A3B8),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            walletsAsync.when(
              data: (wallets) {
                if (wallets.isEmpty) {
                  return const Text('Belum ada dompet', style: TextStyle(color: Colors.white));
                }
                if (_selectedWalletId == null && wallets.isNotEmpty) {
                  _selectedWalletId = wallets.first.id;
                }

                final currentWallet = wallets.where((w) => w.id == _selectedWalletId).firstOrNull;
                final allBudgets = budgetsAsync.valueOrNull ?? [];
                final allocatedInWallet = allBudgets
                    .where((b) => b.walletId == _selectedWalletId)
                    .fold<double>(0.0, (sum, b) => sum + b.amount);
                final unallocated = (currentWallet?.balance ?? 0) - allocatedInWallet;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0B0F17),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFF1E293B)),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedWalletId,
                          isExpanded: true,
                          dropdownColor: const Color(0xFF1E293B),
                          icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF94A3B8)),
                          style: GoogleFonts.plusJakartaSans(color: const Color(0xFFF8FAFC), fontSize: 15),
                          items: wallets.map((wallet) {
                            return DropdownMenuItem<String>(
                              value: wallet.id,
                              child: Row(
                                children: [
                                  Text(EmojiHelper.toEmoji(wallet.icon, fallback: '💳'), style: const TextStyle(fontSize: 18)),
                                  const SizedBox(width: 10),
                                  Expanded(child: Text(wallet.name)),
                                  Text(
                                    CurrencyFormatter.formatRupiah(wallet.balance),
                                    style: const TextStyle(color: Color(0xFF38BDF8), fontSize: 13, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (val) => setState(() => _selectedWalletId = val),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Wallet Balance Info banner
                    if (currentWallet != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B).withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Saldo: ${CurrencyFormatter.formatRupiah(currentWallet.balance)}',
                              style: GoogleFonts.plusJakartaSans(color: const Color(0xFF94A3B8), fontSize: 12),
                            ),
                            Row(
                              children: [
                                Text(
                                  'Sisa bebas: ',
                                  style: GoogleFonts.plusJakartaSans(color: const Color(0xFF94A3B8), fontSize: 12),
                                ),
                                Text(
                                  CurrencyFormatter.formatRupiah(unallocated >= 0 ? unallocated : 0),
                                  style: GoogleFonts.plusJakartaSans(
                                    color: unallocated > 0 ? const Color(0xFF10B981) : const Color(0xFFF43F5E),
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (e, _) => Text('Error: $e'),
            ),
            const SizedBox(height: 16),

            // Quick Template Chips
            Text(
              'Pilihan Cepat Pos / Kantong',
              style: GoogleFonts.plusJakartaSans(
                color: const Color(0xFF94A3B8),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _templates.map((tpl) {
                  final isSelected = _categoryNameController.text == tpl['name'];
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _categoryNameController.text = tpl['name']!;
                        _selectedCategoryEmoji = tpl['emoji']!;
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFF38BDF8).withValues(alpha: 0.2) : const Color(0xFF0B0F17),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? const Color(0xFF38BDF8) : const Color(0xFF1E293B),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(tpl['emoji']!, style: const TextStyle(fontSize: 16)),
                          const SizedBox(width: 6),
                          Text(
                            tpl['name']!,
                            style: GoogleFonts.plusJakartaSans(
                              color: isSelected ? const Color(0xFF38BDF8) : const Color(0xFFF8FAFC),
                              fontSize: 12,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // Custom Category Name
            Text(
              'Nama Kantong',
              style: GoogleFonts.plusJakartaSans(
                color: const Color(0xFF94A3B8),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _categoryNameController,
              style: GoogleFonts.plusJakartaSans(color: const Color(0xFFF8FAFC)),
              decoration: InputDecoration(
                hintText: 'Misal: Dana Jalan-jalan, Uang Istri, dll.',
                hintStyle: GoogleFonts.plusJakartaSans(color: const Color(0xFF64748B)),
                filled: true,
                fillColor: const Color(0xFF0B0F17),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                prefixIcon: Container(
                  width: 40,
                  height: 40,
                  margin: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Color(0xFF1E293B),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(_selectedCategoryEmoji, style: const TextStyle(fontSize: 20)),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Emoji Picker
            Text(
              'Pilih Ikon Kantong',
              style: GoogleFonts.plusJakartaSans(color: const Color(0xFF94A3B8), fontSize: 13),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _emojis.map((emoji) {
                  final isSelected = _selectedCategoryEmoji == emoji;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategoryEmoji = emoji),
                    child: Container(
                      margin: const EdgeInsets.only(right: 10),
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFF38BDF8).withValues(alpha: 0.25) : const Color(0xFF0B0F17),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? const Color(0xFF38BDF8) : const Color(0xFF1E293B),
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(emoji, style: const TextStyle(fontSize: 18)),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 20),

            // Amount Input
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Alokasi Dana (Rp)',
                  style: GoogleFonts.plusJakartaSans(
                    color: const Color(0xFF94A3B8),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                // Quick chip to use all unallocated
                walletsAsync.maybeWhen(
                  data: (wallets) {
                    final currentWallet = wallets.where((w) => w.id == _selectedWalletId).firstOrNull;
                    final allBudgets = budgetsAsync.valueOrNull ?? [];
                    final allocated = allBudgets
                        .where((b) => b.walletId == _selectedWalletId)
                        .fold<double>(0.0, (sum, b) => sum + b.amount);
                    final unallocated = (currentWallet?.balance ?? 0) - allocated;
                    if (unallocated > 0) {
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _amountController.text = CurrencyFormatter.formatNumber(unallocated);
                          });
                        },
                        child: Text(
                          'Pakai Semua Sisa (${CurrencyFormatter.formatRupiah(unallocated)})',
                          style: GoogleFonts.plusJakartaSans(
                            color: const Color(0xFF38BDF8),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                  orElse: () => const SizedBox.shrink(),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              inputFormatters: [ThousandsSeparatorInputFormatter()],
              style: GoogleFonts.plusJakartaSans(
                color: const Color(0xFFF8FAFC),
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              decoration: InputDecoration(
                prefixText: 'Rp ',
                prefixStyle: GoogleFonts.plusJakartaSans(
                  color: const Color(0xFFF8FAFC),
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                hintText: '0',
                hintStyle: GoogleFonts.plusJakartaSans(color: const Color(0xFF64748B)),
                filled: true,
                fillColor: const Color(0xFF0B0F17),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Quick amount buttons
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [500000, 1000000, 2000000, 5000000].map((val) {
                  return GestureDetector(
                    onTap: () {
                      final current = double.tryParse(_amountController.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
                      setState(() {
                        _amountController.text = CurrencyFormatter.formatNumber(current + val);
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
                        '+${CurrencyFormatter.formatRupiah(val.toDouble())}',
                        style: GoogleFonts.plusJakartaSans(
                          color: const Color(0xFF38BDF8),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 28),

            // Submit Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: budgetState.isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: const Color(0xFF38BDF8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
                child: budgetState.isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(color: Color(0xFF0B0F17), strokeWidth: 2),
                      )
                    : Text(
                        'Simpan & Alokasikan',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF0B0F17),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
