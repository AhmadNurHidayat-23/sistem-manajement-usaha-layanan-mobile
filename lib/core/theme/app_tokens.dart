import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Token bentuk & kedalaman. Seluruh warna diturunkan dari [AppColors].
class AppRadius {
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 20;
  static const double xl = 32;
}

class AppShadows {
  static List<BoxShadow> get soft => [
        BoxShadow(
          color: AppColors.darkNavy.withValues(alpha: 0.05),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> get raised => [
        BoxShadow(
          color: AppColors.primaryNavy.withValues(alpha: 0.22),
          blurRadius: 28,
          offset: const Offset(0, 14),
        ),
      ];

  static List<BoxShadow> get bar => [
        BoxShadow(
          color: AppColors.darkNavy.withValues(alpha: 0.06),
          blurRadius: 20,
          offset: const Offset(0, -6),
        ),
      ];
}

class AppGradients {
  static const LinearGradient brand = LinearGradient(
    colors: [AppColors.darkNavy, AppColors.primaryNavy, AppColors.accentBlue],
    stops: [0, 0.5, 1],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
