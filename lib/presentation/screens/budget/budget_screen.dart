import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/emoji_helper.dart';
import '../../../data/models/budget_model.dart';
import '../../../data/models/wallet_model.dart';
import '../../providers/budget_provider.dart';
import '../../providers/wallet_provider.dart';
import 'add_budget_modal.dart';

class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F17),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Kantong & Anggaran',
              style: GoogleFonts.plusJakartaSans(
                color: const Color(0xFFF8FAFC),
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            Text(
              'Bagi saldo rekening ke pos-pos keuangan',
              style: GoogleFonts.plusJakartaSans(
                color: const Color(0xFF94A3B8),
                fontSize: 12,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Text('🔄', style: TextStyle(fontSize: 18)),
            onPressed: () {
              ref.invalidate(budgetsProvider);
              ref.invalidate(walletsProvider);
            },
          ),
        ],
      ),
      body: const KantongView(),
    );
  }
}

class KantongView extends ConsumerStatefulWidget {
  const KantongView({super.key});

  @override
  ConsumerState<KantongView> createState() => _KantongViewState();
}

class _KantongViewState extends ConsumerState<KantongView> {
  final Set<String> _expandedWalletIds = {};

  void _toggleWallet(String walletId) {
    setState(() {
      if (_expandedWalletIds.contains(walletId)) {
        _expandedWalletIds.remove(walletId);
      } else {
        _expandedWalletIds.add(walletId);
      }
    });
  }

  Future<void> _openAddBudgetModal() async {
    final createdForWalletId = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddBudgetModal(),
    );
    if (createdForWalletId != null && mounted) {
      setState(() => _expandedWalletIds.add(createdForWalletId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final walletsAsync = ref.watch(walletsProvider);
    final budgetsAsync = ref.watch(budgetsProvider);

    return walletsAsync.when(
      data: (wallets) {
        if (wallets.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('👛', style: TextStyle(fontSize: 64)),
                  const SizedBox(height: 16),
                  Text(
                    'Belum Ada Dompet',
                    style: GoogleFonts.plusJakartaSans(
                      color: const Color(0xFFF8FAFC),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tambahkan rekening/dompet utama dulu di tab Rekening.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(color: const Color(0xFF94A3B8)),
                  ),
                ],
              ),
            ),
          );
        }

        return budgetsAsync.when(
          data: (budgets) {
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              itemCount: wallets.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Ketuk bank untuk lihat / sembunyikan kantong',
                            style: GoogleFonts.plusJakartaSans(
                              color: const Color(0xFF94A3B8),
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          onPressed: _openAddBudgetModal,
                          icon: const Icon(Icons.add, size: 16, color: Color(0xFF0B0F17)),
                          label: Text(
                            'Buat Kantong',
                            style: GoogleFonts.plusJakartaSans(
                              color: const Color(0xFF0B0F17),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF38BDF8),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            shape: const StadiumBorder(),
                          ),
                        ),
                      ],
                    ),
                  );
                }
                final wallet = wallets[index - 1];
                final walletBudgets = budgets.where((b) => b.walletId == wallet.id).toList();
                return _buildWalletSection(context, ref, wallet, walletBudgets);
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF38BDF8))),
          error: (err, st) => Center(child: Text('Error: $err', style: const TextStyle(color: Colors.red))),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF38BDF8))),
      error: (err, st) => Center(child: Text('Error: $err', style: const TextStyle(color: Colors.red))),
    );
  }

  Widget _buildWalletSection(
    BuildContext context,
    WidgetRef ref,
    WalletModel wallet,
    List<BudgetModel> walletBudgets,
  ) {
    final totalAllocated = walletBudgets.fold<double>(0, (sum, b) => sum + b.amount);
    final unallocated = wallet.balance - totalAllocated;
    final isOverAllocated = unallocated < 0;
    final allocationPercent = wallet.balance > 0 ? (totalAllocated / wallet.balance).clamp(0.0, 1.0) : 0.0;
    final isExpanded = _expandedWalletIds.contains(wallet.id);
    final hasBudgets = walletBudgets.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF131B2A),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isExpanded ? const Color(0xFF38BDF8).withValues(alpha: 0.4) : const Color(0xFF1E293B),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Wallet Header Card (tappable to expand/collapse pockets)
          InkWell(
            onTap: hasBudgets ? () => _toggleWallet(wallet.id) : null,
            borderRadius: isExpanded
                ? const BorderRadius.vertical(top: Radius.circular(20))
                : BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B).withValues(alpha: 0.5),
                borderRadius: (isExpanded && hasBudgets)
                    ? const BorderRadius.vertical(top: Radius.circular(20))
                    : BorderRadius.circular(20),
              ),
              child: Column(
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
                        child: Text(
                          EmojiHelper.toEmoji(wallet.icon, fallback: '🏦'),
                          style: const TextStyle(fontSize: 20),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    wallet.name,
                                    style: GoogleFonts.plusJakartaSans(
                                      color: const Color(0xFFF8FAFC),
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF0B0F17),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    wallet.type.toUpperCase(),
                                    style: GoogleFonts.plusJakartaSans(
                                      color: const Color(0xFF94A3B8),
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Saldo Rekening: ${CurrencyFormatter.formatRupiah(wallet.balance)}',
                              style: GoogleFonts.plusJakartaSans(
                                color: const Color(0xFF38BDF8),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Allocation Status Pill
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0B0F17),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Teralokasi ke Kantong',
                              style: GoogleFonts.plusJakartaSans(color: const Color(0xFF94A3B8), fontSize: 11),
                            ),
                            Text(
                              CurrencyFormatter.formatRupiah(totalAllocated),
                              style: GoogleFonts.plusJakartaSans(
                                color: const Color(0xFFF8FAFC),
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          height: 24,
                          width: 1,
                          color: const Color(0xFF1E293B),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              isOverAllocated ? 'Melebihi Saldo' : 'Sisa Belum Dibagi',
                              style: GoogleFonts.plusJakartaSans(
                                color: isOverAllocated ? const Color(0xFFF43F5E) : const Color(0xFF94A3B8),
                                fontSize: 11,
                              ),
                            ),
                            Text(
                              CurrencyFormatter.formatRupiah(unallocated.abs()),
                              style: GoogleFonts.plusJakartaSans(
                                color: isOverAllocated
                                    ? const Color(0xFFF43F5E)
                                    : (unallocated > 0 ? const Color(0xFF10B981) : const Color(0xFF94A3B8)),
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: allocationPercent,
                      backgroundColor: const Color(0xFF0B0F17),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isOverAllocated ? const Color(0xFFF43F5E) : const Color(0xFF38BDF8),
                      ),
                      minHeight: 4,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Expand / Collapse status bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        hasBudgets
                            ? '💼 ${walletBudgets.length} Kantong tersimpan'
                            : '📭 Belum ada kantong',
                        style: GoogleFonts.plusJakartaSans(
                          color: hasBudgets ? const Color(0xFFF8FAFC) : const Color(0xFF64748B),
                          fontSize: 12,
                          fontWeight: hasBudgets ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                      if (hasBudgets)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF38BDF8).withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                isExpanded ? 'Sembunyikan' : 'Lihat Kantong',
                                style: GoogleFonts.plusJakartaSans(
                                  color: const Color(0xFF38BDF8),
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 4),
                              AnimatedRotation(
                                turns: isExpanded ? 0.5 : 0.0,
                                duration: const Duration(milliseconds: 200),
                                child: const Icon(
                                  Icons.keyboard_arrow_down,
                                  color: Color(0xFF38BDF8),
                                  size: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Collapsible pockets list inside this wallet
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeInOut,
            child: (isExpanded && hasBudgets)
                ? Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: walletBudgets
                          .map((budget) => _buildPocketCard(context, ref, budget, wallet))
                          .toList(),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildPocketCard(BuildContext context, WidgetRef ref, BudgetModel budget, WalletModel wallet) {
    final progress = budget.percentUsed;
    final Color progressColor = budget.isDanger
        ? const Color(0xFFF43F5E)
        : (budget.isWarning ? const Color(0xFFF59E0B) : const Color(0xFF10B981));
    final emoji = EmojiHelper.toEmoji(budget.categoryIcon, fallback: '📌');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF0B0F17),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: Emoji, Name, Menu
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(emoji, style: const TextStyle(fontSize: 20)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      budget.categoryName ?? 'Kantong',
                      style: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFFF8FAFC),
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Alokasi: ${CurrencyFormatter.formatRupiah(budget.amount)}',
                      style: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFF94A3B8),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              // Percentage Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: progressColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  '${(progress * 100).toStringAsFixed(0)}% dipakai',
                  style: GoogleFonts.plusJakartaSans(
                    color: progressColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
              // Menu Popup
              PopupMenuButton<String>(
                icon: const Text('⋮', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 20, fontWeight: FontWeight.bold)),
                color: const Color(0xFF1E293B),
                onSelected: (value) {
                  if (value == 'edit') {
                    _showEditPocketDialog(context, ref, budget);
                  } else if (value == 'delete') {
                    _confirmDeleteBudget(context, ref, budget);
                  }
                },
                itemBuilder: (ctx) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Text('✏️', style: TextStyle(fontSize: 14)),
                        SizedBox(width: 8),
                        Text('Ubah / Edit Kantong', style: TextStyle(color: Colors.white)),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Text('🗑️', style: TextStyle(fontSize: 14)),
                        SizedBox(width: 8),
                        Text('Hapus Kantong', style: TextStyle(color: Color(0xFFF43F5E))),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: const Color(0xFF1E293B),
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 8),

          // Stats: Terpakai & Sisa
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Terpakai: ${CurrencyFormatter.formatRupiah(budget.spent ?? 0)}',
                style: GoogleFonts.plusJakartaSans(color: const Color(0xFF94A3B8), fontSize: 12),
              ),
              Row(
                children: [
                  Text('Sisa Dana: ', style: GoogleFonts.plusJakartaSans(color: const Color(0xFF94A3B8), fontSize: 12)),
                  Text(
                    CurrencyFormatter.formatRupiah(budget.remaining),
                    style: GoogleFonts.plusJakartaSans(
                      color: progressColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Action Buttons: + Isi Dana / - Ambil Dana
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _showAddFundsDialog(context, ref, budget, wallet),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.3)),
                    ),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('➕', style: TextStyle(fontSize: 12)),
                        const SizedBox(width: 6),
                        Text(
                          'Isi / Tambah',
                          style: GoogleFonts.plusJakartaSans(
                            color: const Color(0xFF10B981),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: InkWell(
                  onTap: () => _showWithdrawFundsDialog(context, ref, budget),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF43F5E).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFF43F5E).withValues(alpha: 0.3)),
                    ),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('➖', style: TextStyle(fontSize: 12)),
                        const SizedBox(width: 6),
                        Text(
                          'Ambil Dana',
                          style: GoogleFonts.plusJakartaSans(
                            color: const Color(0xFFF43F5E),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Dialog: Tambah Dana ke Kantong
  void _showAddFundsDialog(BuildContext context, WidgetRef ref, BudgetModel budget, WalletModel wallet) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            final added = double.tryParse(controller.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
            final previewAmount = budget.amount + added;

            return AlertDialog(
              backgroundColor: const Color(0xFF131B2A),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Row(
                children: [
                  Text(EmojiHelper.toEmoji(budget.categoryIcon, fallback: '💼'), style: const TextStyle(fontSize: 24)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Isi Dana: ${budget.categoryName}',
                      style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tambah alokasi dana dari saldo rekening ${wallet.name} ke kantong ini.',
                      style: GoogleFonts.plusJakartaSans(color: const Color(0xFF94A3B8), fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0B0F17),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Alokasi Saat Ini', style: GoogleFonts.plusJakartaSans(color: const Color(0xFF94A3B8), fontSize: 12)),
                          Text(CurrencyFormatter.formatRupiah(budget.amount), style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('Nominal Tambahan (Rp)', style: GoogleFonts.plusJakartaSans(color: const Color(0xFF94A3B8), fontSize: 12)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: controller,
                      keyboardType: TextInputType.number,
                      inputFormatters: [ThousandsSeparatorInputFormatter()],
                      autofocus: true,
                      onChanged: (_) => setState(() {}),
                      style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                        prefixText: 'Rp ',
                        prefixStyle: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 20),
                        hintText: '0',
                        hintStyle: const TextStyle(color: Color(0xFF64748B)),
                        filled: true,
                        fillColor: const Color(0xFF0B0F17),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Quick chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [100000, 500000, 1000000, 2000000].map((val) {
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                controller.text = CurrencyFormatter.formatNumber(val);
                              });
                            },
                            child: Container(
                              margin: const EdgeInsets.only(right: 6),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E293B),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '+${CurrencyFormatter.formatRupiah(val.toDouble())}',
                                style: const TextStyle(color: Color(0xFF38BDF8), fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (added > 0)
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Alokasi Baru:', style: GoogleFonts.plusJakartaSans(color: const Color(0xFF10B981), fontSize: 12)),
                            Text(
                              CurrencyFormatter.formatRupiah(previewAmount),
                              style: GoogleFonts.plusJakartaSans(color: const Color(0xFF10B981), fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Batal', style: TextStyle(color: Color(0xFF94A3B8))),
                ),
                ElevatedButton(
                  onPressed: added <= 0
                      ? null
                      : () {
                          ref.read(budgetNotifierProvider.notifier).adjustBudgetAmount(
                                budget: budget,
                                delta: added,
                              );
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('✅ Berhasil menambah ${CurrencyFormatter.formatRupiah(added)} ke ${budget.categoryName}'),
                              backgroundColor: const Color(0xFF10B981),
                            ),
                          );
                        },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF10B981)),
                  child: const Text('Simpan', style: TextStyle(color: Color(0xFF0B0F17), fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Dialog: Ambil / Tarik Dana dari Kantong
  void _showWithdrawFundsDialog(BuildContext context, WidgetRef ref, BudgetModel budget) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            final withdrawn = double.tryParse(controller.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
            final remainingAfter = (budget.amount - withdrawn);

            return AlertDialog(
              backgroundColor: const Color(0xFF131B2A),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Row(
                children: [
                  Text(EmojiHelper.toEmoji(budget.categoryIcon, fallback: '💼'), style: const TextStyle(fontSize: 24)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Tarik Dana: ${budget.categoryName}',
                      style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tarik dana dari kantong ini kembali ke saldo bebas rekening utama.',
                      style: GoogleFonts.plusJakartaSans(color: const Color(0xFF94A3B8), fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0B0F17),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Sisa Dana Tersedia', style: GoogleFonts.plusJakartaSans(color: const Color(0xFF94A3B8), fontSize: 12)),
                          Text(CurrencyFormatter.formatRupiah(budget.remaining), style: GoogleFonts.plusJakartaSans(color: const Color(0xFF10B981), fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('Nominal yang Ditarik (Rp)', style: GoogleFonts.plusJakartaSans(color: const Color(0xFF94A3B8), fontSize: 12)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: controller,
                      keyboardType: TextInputType.number,
                      inputFormatters: [ThousandsSeparatorInputFormatter()],
                      autofocus: true,
                      onChanged: (_) => setState(() {}),
                      style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                        prefixText: 'Rp ',
                        prefixStyle: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 20),
                        hintText: '0',
                        hintStyle: const TextStyle(color: Color(0xFF64748B)),
                        filled: true,
                        fillColor: const Color(0xFF0B0F17),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Quick chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          if (budget.remaining > 0)
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  controller.text = CurrencyFormatter.formatNumber(budget.remaining);
                                });
                              },
                              child: Container(
                                margin: const EdgeInsets.only(right: 6),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF43F5E).withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: const Color(0xFFF43F5E)),
                                ),
                                child: const Text(
                                  'Tarik Semua',
                                  style: TextStyle(color: Color(0xFFF43F5E), fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ...[50000, 100000, 500000].map((val) {
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  controller.text = CurrencyFormatter.formatNumber(val);
                                });
                              },
                              child: Container(
                                margin: const EdgeInsets.only(right: 6),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1E293B),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  CurrencyFormatter.formatRupiah(val.toDouble()),
                                  style: const TextStyle(color: Color(0xFF38BDF8), fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (withdrawn > 0)
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF43F5E).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Sisa Alokasi:', style: GoogleFonts.plusJakartaSans(color: const Color(0xFFF43F5E), fontSize: 12)),
                            Text(
                              CurrencyFormatter.formatRupiah(remainingAfter >= 0 ? remainingAfter : 0),
                              style: GoogleFonts.plusJakartaSans(color: const Color(0xFFF43F5E), fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Batal', style: TextStyle(color: Color(0xFF94A3B8))),
                ),
                ElevatedButton(
                  onPressed: withdrawn <= 0
                      ? null
                      : () {
                          ref.read(budgetNotifierProvider.notifier).adjustBudgetAmount(
                                budget: budget,
                                delta: -withdrawn,
                              );
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('✅ Berhasil menarik ${CurrencyFormatter.formatRupiah(withdrawn)} dari ${budget.categoryName}'),
                              backgroundColor: const Color(0xFFF43F5E),
                            ),
                          );
                        },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF43F5E)),
                  child: const Text('Tarik', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Dialog: Edit Nama & Ikon Kantong
  void _showEditPocketDialog(BuildContext context, WidgetRef ref, BudgetModel budget) {
    final nameController = TextEditingController(text: budget.categoryName ?? '');
    final amountController = TextEditingController(text: CurrencyFormatter.formatNumber(budget.amount));
    String selectedEmoji = EmojiHelper.toEmoji(budget.categoryIcon, fallback: '📌');
    final emojis = ['💼', '🚗', '🍽️', '💍', '📚', '🛡️', '🎁', '⚡', '💊', '🏠', '🛒', '🛍️', '🎬', '☕', '📌'];

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF131B2A),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text('Edit Kantong', style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Nama Kantong', style: GoogleFonts.plusJakartaSans(color: const Color(0xFF94A3B8), fontSize: 12)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: nameController,
                      style: GoogleFonts.plusJakartaSans(color: Colors.white),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFF0B0F17),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text('Pilih Ikon', style: GoogleFonts.plusJakartaSans(color: const Color(0xFF94A3B8), fontSize: 12)),
                    const SizedBox(height: 6),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: emojis.map((e) {
                          final isSel = selectedEmoji == e;
                          return GestureDetector(
                            onTap: () => setState(() => selectedEmoji = e),
                            child: Container(
                              margin: const EdgeInsets.only(right: 6),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isSel ? const Color(0xFF38BDF8).withValues(alpha: 0.3) : const Color(0xFF0B0F17),
                                shape: BoxShape.circle,
                                border: Border.all(color: isSel ? const Color(0xFF38BDF8) : Colors.transparent),
                              ),
                              child: Text(e, style: const TextStyle(fontSize: 18)),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text('Batas Alokasi (Rp)', style: GoogleFonts.plusJakartaSans(color: const Color(0xFF94A3B8), fontSize: 12)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [ThousandsSeparatorInputFormatter()],
                      style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                        prefixText: 'Rp ',
                        prefixStyle: const TextStyle(color: Colors.white),
                        filled: true,
                        fillColor: const Color(0xFF0B0F17),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Batal', style: TextStyle(color: Color(0xFF94A3B8))),
                ),
                ElevatedButton(
                  onPressed: () {
                    final newName = nameController.text.trim();
                    final newAmt = double.tryParse(amountController.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? budget.amount;
                    if (newName.isNotEmpty) {
                      ref.read(budgetNotifierProvider.notifier).updateBudgetDetails(
                            budget: budget,
                            categoryName: newName,
                            categoryIcon: selectedEmoji,
                            newAmount: newAmt,
                          );
                      Navigator.pop(ctx);
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF38BDF8)),
                  child: const Text('Simpan', style: TextStyle(color: Color(0xFF0B0F17), fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Konfirmasi Hapus Kantong
  void _confirmDeleteBudget(BuildContext context, WidgetRef ref, BudgetModel budget) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF131B2A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Hapus Kantong?', style: GoogleFonts.plusJakartaSans(color: Colors.white)),
        content: Text(
          'Kantong "${budget.categoryName ?? ''}" akan dihapus. Dana yang tersisa akan otomatis kembali ke saldo bebas dompet.',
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
    );

    if (confirm == true) {
      if (!context.mounted) return;
      ref.read(budgetNotifierProvider.notifier).deleteBudget(budget.id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kantong berhasil dihapus'), backgroundColor: Color(0xFFF43F5E)),
      );
    }
  }
}
