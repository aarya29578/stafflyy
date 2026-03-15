import 'package:flutter/material.dart';
import 'app_theme.dart';

/// Unified text styles for the Worker app.
/// Use these instead of hardcoded TextStyle literals throughout the app.
class AppTextStyles {
  AppTextStyles._();

  /// 26 / bold — screen titles (e.g. "Welcome Back")
  static const heading = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.bold,
    color: AppColors.secondary,
    fontFamily: 'Inter',
  );

  /// 20 / bold — section headings
  static const subheading = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: AppColors.secondary,
    fontFamily: 'Inter',
  );

  /// 18 / bold — card/sheet titles
  static const title = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: AppColors.secondary,
    fontFamily: 'Inter',
  );

  /// 14 / normal — muted subtitles and descriptions
  static const subtitle = TextStyle(
    fontSize: 14,
    color: AppColors.subtle,
    fontFamily: 'Inter',
  );

  /// 14 / normal — standard body copy
  static const body = TextStyle(
    fontSize: 14,
    color: AppColors.secondary,
    fontFamily: 'Inter',
  );

  /// 12 / normal — supporting body copy
  static const bodySmall = TextStyle(
    fontSize: 12,
    color: AppColors.subtle,
    fontFamily: 'Inter',
  );

  /// 11 / bold / spaced — form field labels (ALL-CAPS pattern)
  static const fieldLabel = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.bold,
    color: AppColors.secondary,
    letterSpacing: 1.1,
    fontFamily: 'Inter',
  );

  /// 16 / bold — primary button text
  static const buttonLabel = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: Colors.white,
    fontFamily: 'Inter',
  );

  /// 14 / bold — card titles
  static const cardTitle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.bold,
    color: AppColors.secondary,
    fontFamily: 'Inter',
  );

  /// 13 / normal — card secondary text
  static const cardSubtitle = TextStyle(
    fontSize: 13,
    color: AppColors.gray400,
    fontFamily: 'Inter',
  );

  /// 12 / normal — muted card detail text
  static const cardDetail = TextStyle(
    fontSize: 12,
    color: AppColors.subtle,
    fontFamily: 'Inter',
  );
}
