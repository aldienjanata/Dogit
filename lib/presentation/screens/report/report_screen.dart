import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

class ReportScreen extends ConsumerWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F17),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          'Laporan Keuangan',
          style: GoogleFonts.plusJakartaSans(color: const Color(0xFFF8FAFC)),
        ),
        elevation: 0,
      ),
      body: Center(
        child: Text(
          'Report Screen',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}
