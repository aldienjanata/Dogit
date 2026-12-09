import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/emoji_helper.dart';
import '../../../data/models/budget_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/models/wallet_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/budget_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../providers/transaction_provider.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  final String initialType;

  const AddTransactionScreen({
    super.key,
    this.initialType = 'expense',
  });

  @override
  ConsumerState<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  late int _selectedTypeIndex; // 0: Pengeluaran, 1: Pemasukan, 2: Transfer
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  String? _selectedWalletId;
  String? _selectedToWalletId; // For transfers
  String? _selectedFromBudgetId; // Optional source pocket for transfers
  String? _selectedToBudgetId; // Optional destination pocket for transfers
  
  // Manual Category
  final _categoryNameController = TextEditingController();
  String _selectedCategoryEmoji = '📌';
  
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _selectedTypeIndex = widget.initialType == 'income' ? 1 : (widget.initialType == 'transfer' ? 2 : 0);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    _categoryNameController.dispose();
    super.dispose();
  }
  
  String get _currentTypeStr {
    if (_selectedTypeIndex == 0) return 'expense';
    if (_selectedTypeIndex == 1) return 'income';
    return 'transfer';
  }

  void _submit() {
    final amountText = _amountController.text.replaceAll(RegExp(r'[^0-9]'), '');
    final amount = double.tryParse(amountText) ?? 0;
    
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Jumlah harus lebih dari 0')));
      return;
    }
    if (_selectedWalletId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih dompet asal')));
      return;
    }
    if (_selectedTypeIndex == 2 && _selectedToWalletId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih dompet tujuan transfer')));
      return;
    }
    if (_selectedTypeIndex == 2 &&
        _selectedToWalletId == _selectedWalletId &&
        _selectedFromBudgetId == _selectedToBudgetId) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Dompet atau kantong asal dan tujuan tidak boleh sama')));
      return;
    }
    if (_selectedTypeIndex == 0 && _categoryNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Isi nama kategori pengeluaran')));
      return;
    }

    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final allBudgets = ref.read(budgetsProvider).valueOrNull ?? [];
    final fromBudget = _selectedTypeIndex == 2 && _selectedFromBudgetId != null
        ? allBudgets.where((b) => b.id == _selectedFromBudgetId).firstOrNull
        : null;
    final toBudget = _selectedTypeIndex == 2 && _selectedToBudgetId != null
        ? allBudgets.where((b) => b.id == _selectedToBudgetId).firstOrNull
        : null;

    if (fromBudget != null && amount > fromBudget.remaining) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Nominal melebihi sisa dana di kantong ${fromBudget.categoryName ?? ''} (${CurrencyFormatter.formatRupiah(fromBudget.remaining)})',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    String? noteText = _noteController.text.trim().isEmpty ? null : _noteController.text.trim();
    if (_selectedTypeIndex == 2 && noteText == null && fromBudget != null) {
      noteText = toBudget != null
          ? 'Dari kantong ${fromBudget.categoryName ?? ''} ke ${toBudget.categoryName ?? ''}'
          : 'Dari kantong ${fromBudget.categoryName ?? ''}';
    }

    final transaction = TransactionModel(
      id: '',
      userId: user.id,
      walletId: _selectedWalletId,
      toWalletId: _selectedTypeIndex == 2 ? _selectedToWalletId : null,
      categoryId: null, // Will be set by notifier if category/budget provided
      type: _currentTypeStr,
      amount: amount,
      note: noteText,
      date: _selectedDate,
      createdAt: DateTime.now(),
    );

    final categoryText = _categoryNameController.text.trim();
    if (_selectedTypeIndex == 2) {
      ref.read(transactionNotifierProvider.notifier).addTransfer(
            transaction: transaction,
            fromBudget: fromBudget,
            toBudget: toBudget,
          );
    } else if (_selectedTypeIndex == 1 && categoryText.isEmpty) {
      ref.read(transactionNotifierProvider.notifier).addTransaction(transaction);
    } else {
      ref.read(transactionNotifierProvider.notifier).addTransactionWithCategory(
        transaction: transaction,
        categoryName: categoryText,
        categoryIcon: _selectedCategoryEmoji,
        categoryColor: _selectedTypeIndex == 0 ? '#F43F5E' : '#10B981', // red for expense, green for income
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final walletsAsync = ref.watch(walletsProvider);
    final txState = ref.watch(transactionNotifierProvider);

    ref.listen<AsyncValue<void>>(transactionNotifierProvider, (prev, next) {
      next.whenOrNull(
        data: (_) {
          if (prev?.isLoading == true) {
            // refresh balance and transactions
            ref.invalidate(totalBalanceProvider);
            ref.invalidate(transactionsProvider);
            context.pop();
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Transaksi tersimpan!'), backgroundColor: Colors.green));
          }
        },
        error: (err, st) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal: $err'), backgroundColor: Colors.red));
        }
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
          'Tambah Transaksi',
          style: GoogleFonts.plusJakartaSans(
            color: const Color(0xFFF8FAFC),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: txState.isLoading 
        ? const Center(child: CircularProgressIndicator(color: Color(0xFF38BDF8)))
        : SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTypeSelector(),
              const SizedBox(height: 32),
              _buildAmountInput(),
              const SizedBox(height: 16),
              _buildQuickAmountButtons(),
              const SizedBox(height: 32),
              walletsAsync.when(
                data: (wallets) {
                  if (_selectedWalletId == null && wallets.isNotEmpty) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      setState(() => _selectedWalletId = wallets.first.id);
                    });
                  }
                  return _buildWalletSelector(wallets);
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, st) => Text('Error: $e', style: const TextStyle(color: Colors.red)),
              ),
              const SizedBox(height: 24),
              if (_selectedTypeIndex != 2) _buildManualCategoryEntry(),
              const SizedBox(height: 24),
              _buildDateTimePicker(),
              const SizedBox(height: 24),
              _buildNoteField(),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: txState.isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: const Color(0xFF38BDF8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
                child: Text(
                  'Simpan',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF0B0F17),
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
    );
  }

  Widget _buildTypeSelector() {
    return Row(
      children: [
        _buildTypePill(0, 'Pengeluaran', const Color(0xFFF43F5E)),
        const SizedBox(width: 8),
        _buildTypePill(1, 'Pemasukan', const Color(0xFF10B981)),
        const SizedBox(width: 8),
        _buildTypePill(2, 'Transfer', const Color(0xFF38BDF8)),
      ],
    );
  }

  Widget _buildTypePill(int index, String label, Color activeColor) {
    final isSelected = _selectedTypeIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedTypeIndex = index;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? activeColor.withValues(alpha: 0.2) : const Color(0xFF131B2A),
            border: Border.all(
              color: isSelected ? activeColor : const Color(0xFF1E293B),
            ),
            borderRadius: BorderRadius.circular(100),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              color: isSelected ? activeColor : const Color(0xFF94A3B8),
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAmountInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Jumlah',
          style: GoogleFonts.plusJakartaSans(
            color: const Color(0xFF94A3B8),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _amountController,
          keyboardType: TextInputType.number,
          inputFormatters: [ThousandsSeparatorInputFormatter()],
          style: GoogleFonts.plusJakartaSans(
            color: const Color(0xFFF8FAFC),
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
          decoration: InputDecoration(
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 16, right: 8),
              child: Text(
                'Rp',
                style: GoogleFonts.plusJakartaSans(
                  color: const Color(0xFFF8FAFC),
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
            hintText: '0',
            hintStyle: GoogleFonts.plusJakartaSans(
              color: const Color(0xFF64748B),
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
            border: InputBorder.none,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickAmountButtons() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildQuickAmountBtn(10000, '+10rb'),
          _buildQuickAmountBtn(20000, '+20rb'),
          _buildQuickAmountBtn(50000, '+50rb'),
          _buildQuickAmountBtn(100000, '+100rb'),
          _buildQuickAmountBtn(500000, '+500rb'),
          _buildQuickAmountBtn(1000000, '+1jt'),
        ],
      ),
    );
  }

  Widget _buildQuickAmountBtn(double amountToAdd, String label) {
    return GestureDetector(
      onTap: () {
        final current = double.tryParse(_amountController.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
        final nextAmount = CurrencyFormatter.formatNumber(current + amountToAdd);
        setState(() {
          _amountController.text = nextAmount;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(100),
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            color: const Color(0xFF38BDF8),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildWalletSelector(List<WalletModel> wallets) {
    if (wallets.isEmpty) {
      return const Text('Tidak ada dompet. Silakan tambah dompet dulu.', style: TextStyle(color: Colors.red));
    }

    final allBudgets = ref.watch(budgetsProvider).valueOrNull ?? [];
    final fromWallet = wallets.where((w) => w.id == _selectedWalletId).firstOrNull;
    final toWallet = wallets.where((w) => w.id == _selectedToWalletId).firstOrNull;
    final fromWalletBudgets = _selectedWalletId == null
        ? <BudgetModel>[]
        : allBudgets.where((b) => b.walletId == _selectedWalletId).toList();
    final toWalletBudgets = _selectedToWalletId == null
        ? <BudgetModel>[]
        : allBudgets.where((b) => b.walletId == _selectedToWalletId).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_selectedTypeIndex == 2) ...[
          Text(
            'Dari Rekening / Dompet',
            style: GoogleFonts.plusJakartaSans(color: const Color(0xFF94A3B8), fontSize: 13),
          ),
          const SizedBox(height: 8),
        ],
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFF131B2A),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF1E293B)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedWalletId,
              isExpanded: true,
              dropdownColor: const Color(0xFF1E293B),
              icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF94A3B8)),
              style: GoogleFonts.plusJakartaSans(color: const Color(0xFFF8FAFC), fontSize: 16),
              items: wallets.map<DropdownMenuItem<String>>((wallet) {
                return DropdownMenuItem<String>(
                  value: wallet.id,
                  child: Row(
                    children: [
                      Text(EmojiHelper.toEmoji(wallet.icon, fallback: '💳'), style: const TextStyle(fontSize: 18)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(wallet.name, overflow: TextOverflow.ellipsis),
                      ),
                      Text(
                        CurrencyFormatter.formatRupiah(wallet.balance),
                        style: GoogleFonts.plusJakartaSans(
                          color: const Color(0xFF38BDF8),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (val) => setState(() {
                _selectedWalletId = val;
                _selectedFromBudgetId = null;
              }),
            ),
          ),
        ),
        if (_selectedTypeIndex == 2 && fromWallet != null && fromWalletBudgets.isNotEmpty) ...[
          const SizedBox(height: 12),
          _buildTransferBudgetPicker(
            title: 'Sumber Kantong / Anggaran (${fromWallet.name}):',
            wallet: fromWallet,
            budgets: fromWalletBudgets,
            selectedBudgetId: _selectedFromBudgetId,
            onSelect: (id) => setState(() => _selectedFromBudgetId = id),
          ),
        ],
        if (_selectedTypeIndex == 2) ...[
          const SizedBox(height: 16),
          const Text('⬇️', style: TextStyle(fontSize: 20)),
          const SizedBox(height: 12),
          Text(
            'Ke Rekening / Dompet Tujuan',
            style: GoogleFonts.plusJakartaSans(color: const Color(0xFF94A3B8), fontSize: 13),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF131B2A),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF1E293B)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedToWalletId,
                hint: const Text('Pilih Dompet Tujuan', style: TextStyle(color: Colors.grey)),
                isExpanded: true,
                dropdownColor: const Color(0xFF1E293B),
                icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF94A3B8)),
                style: GoogleFonts.plusJakartaSans(color: const Color(0xFFF8FAFC), fontSize: 16),
                items: wallets.map<DropdownMenuItem<String>>((wallet) {
                  return DropdownMenuItem<String>(
                    value: wallet.id,
                    child: Row(
                      children: [
                        Text(EmojiHelper.toEmoji(wallet.icon, fallback: '💳'), style: const TextStyle(fontSize: 18)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(wallet.name, overflow: TextOverflow.ellipsis),
                        ),
                        Text(
                          CurrencyFormatter.formatRupiah(wallet.balance),
                          style: GoogleFonts.plusJakartaSans(
                            color: const Color(0xFF10B981),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (val) => setState(() {
                  _selectedToWalletId = val;
                  _selectedToBudgetId = null;
                }),
              ),
            ),
          ),
          if (toWallet != null && toWalletBudgets.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildTransferBudgetPicker(
              title: 'Masukkan ke Kantong (${toWallet.name}) - Opsional:',
              wallet: toWallet,
              budgets: toWalletBudgets,
              selectedBudgetId: _selectedToBudgetId,
              onSelect: (id) => setState(() => _selectedToBudgetId = id),
            ),
          ],
        ]
      ],
    );
  }

  Widget _buildTransferBudgetPicker({
    required String title,
    required WalletModel wallet,
    required List<BudgetModel> budgets,
    required String? selectedBudgetId,
    required ValueChanged<String?> onSelect,
  }) {
    final totalAllocated = budgets.fold<double>(0, (sum, b) => sum + b.amount);
    final unallocated = (wallet.balance - totalAllocated).clamp(0.0, double.infinity);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            color: const Color(0xFF94A3B8),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              // Free/unallocated wallet balance option
              GestureDetector(
                onTap: () => onSelect(null),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: selectedBudgetId == null
                        ? const Color(0xFF38BDF8).withValues(alpha: 0.2)
                        : const Color(0xFF131B2A),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selectedBudgetId == null ? const Color(0xFF38BDF8) : const Color(0xFF1E293B),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '🏦 Saldo Bebas',
                        style: GoogleFonts.plusJakartaSans(
                          color: selectedBudgetId == null ? const Color(0xFF38BDF8) : const Color(0xFFF8FAFC),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        CurrencyFormatter.formatRupiah(unallocated),
                        style: GoogleFonts.plusJakartaSans(
                          color: const Color(0xFF94A3B8),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ...budgets.map((b) {
                final isSelected = selectedBudgetId == b.id;
                final emoji = EmojiHelper.toEmoji(b.categoryIcon, fallback: '📌');
                return GestureDetector(
                  onTap: () => onSelect(b.id),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF38BDF8).withValues(alpha: 0.2)
                          : const Color(0xFF131B2A),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected ? const Color(0xFF38BDF8) : const Color(0xFF1E293B),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$emoji ${b.categoryName ?? 'Kantong'}',
                          style: GoogleFonts.plusJakartaSans(
                            color: isSelected ? const Color(0xFF38BDF8) : const Color(0xFFF8FAFC),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Sisa: ${CurrencyFormatter.formatRupiah(b.remaining)}',
                          style: GoogleFonts.plusJakartaSans(
                            color: const Color(0xFF10B981),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildManualCategoryEntry() {
    final isIncome = _selectedTypeIndex == 1;
    final emojis = isIncome
        ? ['💰', '💵', '🎁', '💼', '📈', '🏦', '⭐', '📌']
        : ['🍽️', '🛍️', '🚗', '🧾', '🎬', '💊', '📚', '🏠', '👗', '💰', '💼', '📈', '🎁', '⭐', '📌', '☕', '🛒', '✈️', '📱', '🎮'];
    final incomePresets = [
      {'emoji': '💰', 'name': 'Gaji'},
      {'emoji': '💵', 'name': 'Top Up Saldo'},
      {'emoji': '🎁', 'name': 'Bonus'},
      {'emoji': '💼', 'name': 'Usaha'},
      {'emoji': '📈', 'name': 'Investasi'},
    ];
    final budgetsAsync = !isIncome ? ref.watch(budgetsProvider) : null;
    final walletBudgets = budgetsAsync?.valueOrNull
            ?.where((b) =>
                b.walletId == null ||
                _selectedWalletId == null ||
                b.walletId == _selectedWalletId)
            .toList() ??
        [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isIncome ? 'Sumber Pemasukan (Opsional)' : 'Kategori',
          style: GoogleFonts.plusJakartaSans(
            color: const Color(0xFFF8FAFC),
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (isIncome) ...[
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: incomePresets.map((preset) {
                final name = preset['name']!;
                final emoji = preset['emoji']!;
                final isSelected = _categoryNameController.text.trim().toLowerCase() == name.toLowerCase();
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      if (isSelected) {
                        _categoryNameController.clear();
                      } else {
                        _categoryNameController.text = name;
                        _selectedCategoryEmoji = emoji;
                      }
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF10B981).withValues(alpha: 0.2)
                          : const Color(0xFF131B2A),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected ? const Color(0xFF10B981) : const Color(0xFF1E293B),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(emoji, style: const TextStyle(fontSize: 15)),
                        const SizedBox(width: 6),
                        Text(
                          name,
                          style: GoogleFonts.plusJakartaSans(
                            color: isSelected ? const Color(0xFF10B981) : const Color(0xFFF8FAFC),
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
        ],
        if (!isIncome && walletBudgets.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            'Pilih dari Kantong / Anggaran:',
            style: GoogleFonts.plusJakartaSans(color: const Color(0xFF94A3B8), fontSize: 12),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: walletBudgets.map((b) {
                final name = b.categoryName ?? 'Kantong';
                final emoji = EmojiHelper.toEmoji(b.categoryIcon, fallback: '📌');
                final isSelected = _categoryNameController.text.trim().toLowerCase() == name.toLowerCase();
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _categoryNameController.text = name;
                      _selectedCategoryEmoji = emoji;
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF38BDF8).withValues(alpha: 0.2)
                          : const Color(0xFF131B2A),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected ? const Color(0xFF38BDF8) : const Color(0xFF1E293B),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(emoji, style: const TextStyle(fontSize: 15)),
                        const SizedBox(width: 6),
                        Text(
                          name,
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
        ],
        const SizedBox(height: 16),
        TextField(
          controller: _categoryNameController,
          style: GoogleFonts.plusJakartaSans(color: const Color(0xFFF8FAFC)),
          decoration: InputDecoration(
            hintText: isIncome
                ? 'Boleh dikosongkan, atau tulis sumber (misal: Gaji)'
                : 'Tulis nama kategori (misal: Makan Siang)',
            hintStyle: GoogleFonts.plusJakartaSans(color: const Color(0xFF64748B)),
            filled: true,
            fillColor: const Color(0xFF131B2A),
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
              child: Text(_selectedCategoryEmoji, style: const TextStyle(fontSize: 18)),
            ),
          ),
        ),
        if (!isIncome) ...[
          const SizedBox(height: 16),
          Text(
            'Pilih Ikon',
            style: GoogleFonts.plusJakartaSans(color: const Color(0xFF94A3B8), fontSize: 14),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 6,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
            ),
            itemCount: emojis.length,
            itemBuilder: (context, index) {
              final emoji = emojis[index];
              final isSelected = _selectedCategoryEmoji == emoji;
              return GestureDetector(
                onTap: () => setState(() => _selectedCategoryEmoji = emoji),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF38BDF8).withValues(alpha: 0.2) : const Color(0xFF131B2A),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? const Color(0xFF38BDF8) : const Color(0xFF1E293B),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(emoji, style: const TextStyle(fontSize: 20)),
                ),
              );
            },
          ),
        ],
      ],
    );
  }

  Widget _buildDateTimePicker() {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _selectedDate,
                firstDate: DateTime(2000),
                lastDate: DateTime.now(),
              );
              if (picked != null) {
                setState(() => _selectedDate = picked);
              }
            },
            child: _buildPickerField(Icons.calendar_today, '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}'),
          ),
        ),
      ],
    );
  }

  Widget _buildPickerField(IconData icon, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF131B2A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF94A3B8), size: 20),
          const SizedBox(width: 12),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(color: const Color(0xFFF8FAFC)),
          ),
        ],
      ),
    );
  }

  Widget _buildNoteField() {
    return TextField(
      controller: _noteController,
      style: const TextStyle(color: Color(0xFFF8FAFC)),
      decoration: InputDecoration(
        hintText: 'Catatan tambahan...',
        hintStyle: const TextStyle(color: Color(0xFF64748B)),
        prefixIcon: const Icon(Icons.edit, color: Color(0xFF64748B)),
        filled: true,
        fillColor: const Color(0xFF131B2A),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
