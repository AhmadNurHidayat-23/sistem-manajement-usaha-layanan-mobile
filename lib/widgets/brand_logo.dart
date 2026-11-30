import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

/// Logo lengkap SIMAUL (lambang + tulisan), sama dengan logo di SIMAUL Web.
class BrandLogo extends StatelessWidget {
  final double height;

  /// Versi putih untuk latar navy.
  final bool onDark;

  const BrandLogo({super.key, this.height = 52, this.onDark = true});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo_full.png',
      height: height,
      fit: BoxFit.contain,
      color: onDark ? Colors.white : null,
      colorBlendMode: onDark ? BlendMode.srcIn : null,
      filterQuality: FilterQuality.medium,
      semanticLabel: 'SIMAUL - Sistem Informasi Manajemen Usaha Layanan',
    );
  }
}

/// Lambang SIMAUL di dalam kotak putih.
class BrandMark extends StatelessWidget {
  final double size;
  final bool elevated;

  const BrandMark({super.key, this.size = 44, this.elevated = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.28),
        border: elevated ? null : Border.all(color: AppColors.border),
        boxShadow: elevated
            ? [
                BoxShadow(
                  color: AppColors.darkNavy.withValues(alpha: 0.4),
                  blurRadius: 40,
                  offset: const Offset(0, 18),
                ),
              ]
            : null,
      ),
      child: Image.asset(
        'assets/images/logo_mark.png',
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        semanticLabel: 'Logo SIMAUL',
      ),
    );
  }
}
