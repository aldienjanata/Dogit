import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AmountDisplay extends StatelessWidget {
  final double amount;
  final double fontSize;
  final Color? color;

  const AmountDisplay({
    super.key,
    required this.amount,
    this.fontSize = 16.0,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final formattedAmount = 'Rp ${amount.toStringAsFixed(0)}';
    return Text(
      formattedAmount,
      style: GoogleFonts.plusJakartaSans(
        color: color ?? const Color(0xFFF8FAFC),
        fontSize: fontSize,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
