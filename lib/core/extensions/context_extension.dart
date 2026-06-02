import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

extension BuildContextX on BuildContext {
  // ── Theme Shortcuts ──────────────────────────────────────
  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => Theme.of(this).textTheme;
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  // ── MediaQuery Shortcuts ─────────────────────────────────
  MediaQueryData get mq => MediaQuery.of(this);
  double get screenWidth => MediaQuery.of(this).size.width;
  double get screenHeight => MediaQuery.of(this).size.height;
  EdgeInsets get padding => MediaQuery.of(this).padding;
  double get bottomPadding => MediaQuery.of(this).padding.bottom;
  double get topPadding => MediaQuery.of(this).padding.top;
  bool get isKeyboardVisible => MediaQuery.of(this).viewInsets.bottom > 0;

  // ── Spacing Shortcuts ────────────────────────────────────
  SizedBox get hSmall => const SizedBox(height: 8);
  SizedBox get hMedium => const SizedBox(height: 16);
  SizedBox get hLarge => const SizedBox(height: 24);
  SizedBox get wSmall => const SizedBox(width: 8);
  SizedBox get wMedium => const SizedBox(width: 16);

  // ── Snackbar ─────────────────────────────────────────────
  void showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void showErrorSnackBar(String message) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void showInfoSnackBar(String message) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  // ── Focus ────────────────────────────────────────────────
  void unfocus() => FocusScope.of(this).unfocus();
}
