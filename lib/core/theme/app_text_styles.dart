import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static TextStyle get _base => GoogleFonts.plusJakartaSans(
        color: AppColors.textPrimary,
      );

  // === Display ===
  static TextStyle get displayLg => _base.copyWith(
        fontSize: 36,
        fontWeight: FontWeight.w700,
        height: 44 / 36,
        letterSpacing: -0.03 * 36,
      );

  static TextStyle get displayLgMobile => _base.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 36 / 28,
        letterSpacing: -0.02 * 28,
      );

  // === Headline ===
  static TextStyle get headlineLg => _base.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 32 / 24,
        letterSpacing: -0.02 * 24,
      );

  static TextStyle get headlineMd => _base.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 28 / 20,
        letterSpacing: -0.01 * 20,
      );

  static TextStyle get headlineSm => _base.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 24 / 18,
      );

  // === Title ===
  static TextStyle get titleMd => _base.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 22 / 16,
      );

  static TextStyle get titleSm => _base.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 20 / 14,
      );

  // === Body ===
  static TextStyle get bodyLg => _base.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 24 / 16,
      );

  static TextStyle get bodyMd => _base.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 20 / 14,
      );

  static TextStyle get bodySm => _base.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 18 / 12,
      );

  // === Label ===
  static TextStyle get labelMd => _base.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 16 / 12,
        letterSpacing: 0.04 * 12,
      );

  static TextStyle get labelSm => _base.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        height: 14 / 11,
        letterSpacing: 0.02 * 11,
      );

  // === Currency ===
  static TextStyle get currencyHero => _base.copyWith(
        fontSize: 36,
        fontWeight: FontWeight.w800,
        height: 44 / 36,
        letterSpacing: -0.03 * 36,
        fontFeatures: [const FontFeature.tabularFigures()],
      );

  static TextStyle get currencyLg => _base.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 32 / 24,
        fontFeatures: [const FontFeature.tabularFigures()],
      );

  static TextStyle get currencyMd => _base.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        height: 24 / 18,
        fontFeatures: [const FontFeature.tabularFigures()],
      );

  static TextStyle get currencySm => _base.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 20 / 14,
        fontFeatures: [const FontFeature.tabularFigures()],
      );

  // === Variants by color ===
  static TextStyle get secondary => bodyMd.copyWith(
        color: AppColors.textSecondary,
      );

  static TextStyle get tertiary => bodySm.copyWith(
        color: AppColors.textTertiary,
      );

  static TextStyle get primary => bodyMd.copyWith(
        color: AppColors.primary,
      );

  static TextStyle get income => bodyMd.copyWith(
        color: AppColors.income,
        fontWeight: FontWeight.w600,
        fontFeatures: [const FontFeature.tabularFigures()],
      );

  static TextStyle get expense => bodyMd.copyWith(
        color: AppColors.expense,
        fontWeight: FontWeight.w600,
        fontFeatures: [const FontFeature.tabularFigures()],
      );
}
