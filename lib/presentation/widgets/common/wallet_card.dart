import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class WalletCard extends StatelessWidget {
  final String name;
  final double balance;
  final String type;

  const WalletCard({
    super.key,
    required this.name,
    required this.balance,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.account_balance_wallet, color: Color(0xFF38BDF8)),
              const SizedBox(width: 8),
              Text(
                name,
                style: GoogleFonts.plusJakartaSans(
                  color: const Color(0xFFF8FAFC),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            type,
            style: GoogleFonts.plusJakartaSans(
              color: const Color(0xFF94A3B8),
              fontSize: 12,
            ),
          ),
          Text(
            'Rp ${balance.toStringAsFixed(0)}',
            style: GoogleFonts.plusJakartaSans(
              color: const Color(0xFFF8FAFC),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
