import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class DemoAccountSelector extends StatelessWidget {
  final void Function(String email, String password) onSelect;

  const DemoAccountSelector({super.key, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Row(
          children: [
            Expanded(child: Divider()),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'Pilih Akun Demo Cepat',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
              ),
            ),
            Expanded(child: Divider()),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _buildAccount(
                icon: Icons.person_outline_rounded,
                label: 'Pelanggan',
                onPressed: () => onSelect('pelanggan@simaul.com', 'password123'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildAccount(
                icon: Icons.badge_outlined,
                label: 'Karyawan',
                onPressed: () => onSelect('karyawan@simaul.com', 'password123'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAccount({required IconData icon, required String label, required VoidCallback onPressed}) {
    return OutlinedButton.icon(
      icon: Icon(icon, size: 18),
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
    );
  }
}
