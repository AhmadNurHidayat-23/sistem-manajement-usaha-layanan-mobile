import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import 'brand_panel.dart';

/// Kepala halaman profil.
class ProfileHeader extends StatelessWidget {
  final String name;
  final String initial;
  final List<String> lines;
  final String? tag;

  const ProfileHeader({
    super.key,
    required this.name,
    required this.initial,
    this.lines = const [],
    this.tag,
  });

  @override
  Widget build(BuildContext context) {
    return BrandPanel(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 26),
      child: Column(
        children: [
          BrandAvatar(initial: initial, size: 80),
          const SizedBox(height: 14),
          Text(
            name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              color: Colors.white,
            ),
          ),
          for (final line in lines)
            if (line.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                line,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: AppColors.softBlue),
              ),
            ],
          if (tag != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                tag!,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Tombol keluar akun.
class LogoutButton extends StatelessWidget {
  final VoidCallback onPressed;

  const LogoutButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      icon: const Icon(Icons.logout_rounded, size: 20),
      label: const Text('Keluar'),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.error,
        side: BorderSide(color: AppColors.error.withValues(alpha: 0.4)),
      ),
      onPressed: onPressed,
    );
  }
}
