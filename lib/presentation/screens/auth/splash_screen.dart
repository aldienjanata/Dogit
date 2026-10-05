import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F17),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.account_balance_wallet, size: 80, color: const Color(0xFF38BDF8))
                .animate()
                .fade(duration: 800.ms)
                .scale(delay: 400.ms),
            const SizedBox(height: 24),
            Text(
              'Dogit',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: const Color(0xFFF8FAFC),
              ),
            ).animate().fade(delay: 600.ms),
            const SizedBox(height: 8),
            Text(
              'Dompet Digital Masa Kini',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                color: const Color(0xFF94A3B8),
              ),
            ).animate().fade(delay: 800.ms),
          ],
        ),
      ),
    );
  }
}
