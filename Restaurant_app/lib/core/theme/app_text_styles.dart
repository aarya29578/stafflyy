import 'package:flutter/material.dart';
import 'app_theme.dart';

/// Unified text styles for the Restaurant app.
/// Mirror of the Worker app's AppTextStyles — same scale, same weights.
/// Use these instead of hardcoded TextStyle literals throughout the app.
class AppTextStyles {
  AppTextStyles._();

  /// 26 / bold — screen titles (e.g. "Welcome Back")
  static const heading = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.bold,
    color: AppTheme.darkText,
  );

  /// 20 / bold — section headings
  static const subheading = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: AppTheme.darkText,
  );

  /// 18 / bold — card/sheet titles
  static const title = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppTheme.darkText,
  );

  /// 14 / normal — muted subtitles and descriptions
  static const subtitle = TextStyle(
    fontSize: 14,
    color: AppTheme.textGray,
  );

  /// 14 / normal — standard body copy
  static const body = TextStyle(
    fontSize: 14,
    color: AppTheme.darkText,
  );

  /// 12 / normal — supporting body copy
  static const bodySmall = TextStyle(
    fontSize: 12,
    color: AppTheme.textGray,
  );

  /// 11 / bold / spaced — form field labels (ALL-CAPS pattern)
  static const fieldLabel = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.bold,
    color: AppTheme.darkText,
    letterSpacing: 1.1,
  );

  /// 16 / semibold — primary button text
  static const buttonLabel = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );

  /// 14 / bold — card titles
  static const cardTitle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.bold,
    color: AppTheme.darkText,
  );

  /// 13 / normal — card secondary text
  static const cardSubtitle = TextStyle(
    fontSize: 13,
    color: AppTheme.gray400,
  );

  /// 12 / normal — muted card detail text
  static const cardDetail = TextStyle(
    fontSize: 12,
    color: AppTheme.textGray,
  );
}
