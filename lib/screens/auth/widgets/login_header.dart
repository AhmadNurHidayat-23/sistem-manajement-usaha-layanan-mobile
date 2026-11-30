import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../widgets/brand_logo.dart';

class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BrandLogo(height: 54),
        SizedBox(height: 32),
        Text(
          'Masuk ke SIMAUL',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            height: 1.2,
            color: Colors.white,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Aplikasi Mobile Layanan & Tugas Petugas',
          style: TextStyle(fontSize: 14, height: 1.5, color: AppColors.softBlue),
        ),
      ],
    );
  }
}
