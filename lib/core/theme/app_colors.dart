import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // === Canvas & Background ===
  static const Color background = Color(0xFF0B0F17);
  static const Color surface = Color(0xFF131B2A);
  static const Color surfaceRaised = Color(0xFF1E293B);
  static const Color surfaceHighest = Color(0xFF263147);
  static const Color surfaceTint = Color(0xFF0D1422);

  // === Borders ===
  static const Color borderSubtle = Color(0x14FFFFFF);  // rgba(255,255,255,0.08)
  static const Color borderSheen = Color(0x3338BDF8);   // rgba(56,189,248,0.20)
  static const Color borderActive = Color(0xFF38BDF8);

  // === Primary — Electric Cyan / Blue ===
  static const Color primary = Color(0xFF38BDF8);
  static const Color primaryDark = Color(0xFF2563EB);
  static const Color primaryMuted = Color(0xFF1D4ED8);
  static const Color primaryGlow = Color(0x5938BDF8);  // glow effect
  static const Color onPrimary = Color(0xFF0B0F17);

  // === Secondary — Emerald Green (Income) ===
  static const Color income = Color(0xFF10B981);
  static const Color incomeDark = Color(0xFF059669);
  static const Color incomeGlow = Color(0x3310B981);

  // === Tertiary — Coral Red (Expense) ===
  static const Color expense = Color(0xFFF43F5E);
  static const Color expenseDark = Color(0xFFE11D48);
  static const Color expenseGlow = Color(0x33F43F5E);

  // === Warning — Amber ===
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningGlow = Color(0x33F59E0B);

  // === Purple — Shared/Collaborative ===
  static const Color purple = Color(0xFF8B5CF6);
  static const Color purpleGlow = Color(0x338B5CF6);

  // === Text ===
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textTertiary = Color(0xFF64748B);
  static const Color textDisabled = Color(0xFF475569);

  // === Category Colors ===
  static const Color catFood = Color(0xFFF43F5E);
  static const Color catShopping = Color(0xFF38BDF8);
  static const Color catTransport = Color(0xFF10B981);
  static const Color catBill = Color(0xFFF59E0B);
  static const Color catEntertainment = Color(0xFF8B5CF6);
  static const Color catHealth = Color(0xFFEC4899);
  static const Color catEducation = Color(0xFF06B6D4);
  static const Color catHome = Color(0xFFF97316);
  static const Color catClothing = Color(0xFFA855F7);
  static const Color catOther = Color(0xFF64748B);

  // === Gradients ===
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryDark],
  );

  static const LinearGradient incomeGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [income, incomeDark],
  );

  static const LinearGradient expenseGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [expense, expenseDark],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [surface, surfaceRaised],
  );

  static const LinearGradient heroCardGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF1A2744),
      Color(0xFF131B2A),
    ],
  );

  // === Background gradient for screens ===
  static const LinearGradient screenGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF0D1422),
      Color(0xFF0B0F17),
      Color(0xFF0F172A),
    ],
    stops: [0.0, 0.5, 1.0],
  );

  // === Semantic colors ===
  static Color budgetSafe = income;
  static Color budgetWarning = warning;
  static Color budgetDanger = expense;
}
