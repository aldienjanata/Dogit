import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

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
  int _selectedTypeIndex = 0; // 0: Pengeluaran, 1: Pemasukan, 2: Transfer
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  final List<String> _categories = [
    'Makanan', 'Belanja', 'Transport', 'Tagihan', 
    'Hiburan', 'Kesehatan', 'Keluarga', 'Lainnya'
  ];
  String? _selectedCategory;

  @override
  Widget build(BuildContext context) {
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
      body: SingleChildScrollView(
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
            _buildWalletSelector(),
            const SizedBox(height: 24),
            _buildCategoryGrid(),
            const SizedBox(height: 24),
            _buildDateTimePicker(),
            const SizedBox(height: 24),
            _buildNoteField(),
            const SizedBox(height: 24),
            _buildReceiptButton(),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => context.pop(),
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
        onTap: () => setState(() => _selectedTypeIndex = index),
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
          style: GoogleFonts.plusJakartaSans(
            color: const Color(0xFFF8FAFC),
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
          decoration: InputDecoration(
            prefixText: 'Rp ',
            prefixStyle: GoogleFonts.plusJakartaSans(
              color: const Color(0xFFF8FAFC),
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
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
          _buildQuickAmountBtn('+10rb'),
          _buildQuickAmountBtn('+20rb'),
          _buildQuickAmountBtn('+50rb'),
          _buildQuickAmountBtn('+100rb'),
          _buildQuickAmountBtn('+500rb'),
        ],
      ),
    );
  }

  Widget _buildQuickAmountBtn(String label) {
    return Container(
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
    );
  }

  Widget _buildWalletSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF131B2A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: 'Dompet Utama',
          isExpanded: true,
          dropdownColor: const Color(0xFF1E293B),
          icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF94A3B8)),
          style: GoogleFonts.plusJakartaSans(color: const Color(0xFFF8FAFC), fontSize: 16),
          items: ['Dompet Utama', 'BCA', 'Gopay'].map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Row(
                children: [
                  const Icon(Icons.account_balance_wallet, color: Color(0xFF38BDF8), size: 20),
                  const SizedBox(width: 12),
                  Text(value),
                ],
              ),
            );
          }).toList(),
          onChanged: (_) {},
        ),
      ),
    );
  }

  Widget _buildCategoryGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Kategori',
          style: GoogleFonts.plusJakartaSans(
            color: const Color(0xFFF8FAFC),
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 0.8,
          ),
          itemCount: _categories.length,
          itemBuilder: (context, index) {
            final cat = _categories[index];
            final isSelected = _selectedCategory == cat;
            return GestureDetector(
              onTap: () => setState(() => _selectedCategory = cat),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF38BDF8) : const Color(0xFF131B2A),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? Colors.transparent : const Color(0xFF1E293B),
                      ),
                    ),
                    child: Icon(
                      Icons.category,
                      color: isSelected ? const Color(0xFF0B0F17) : const Color(0xFF94A3B8),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    cat,
                    style: GoogleFonts.plusJakartaSans(
                      color: isSelected ? const Color(0xFF38BDF8) : const Color(0xFF94A3B8),
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildDateTimePicker() {
    return Row(
      children: [
        Expanded(
          child: _buildPickerField(Icons.calendar_today, 'Hari ini'),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildPickerField(Icons.access_time, '10:30'),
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

  Widget _buildReceiptButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF131B2A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF38BDF8).withValues(alpha: 0.5),
          style: BorderStyle.solid,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.camera_alt, color: Color(0xFF38BDF8)),
          const SizedBox(width: 12),
          Text(
            'Lampirkan Struk',
            style: GoogleFonts.plusJakartaSans(
              color: const Color(0xFF38BDF8),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
