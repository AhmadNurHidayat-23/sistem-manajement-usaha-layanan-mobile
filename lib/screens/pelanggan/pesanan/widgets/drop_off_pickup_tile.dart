import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../widgets/app_card.dart';
import '../../../../widgets/app_elements.dart';

class DropOffPickupTile extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const DropOffPickupTile({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: SwitchListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        secondary: const IconTile(icon: Icons.local_shipping_rounded),
        title: const Text(
          'Opsi Antar-Jemput (Pickup)',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        ),
        subtitle: const Padding(
          padding: EdgeInsets.only(top: 4),
          child: Text(
            'Petugas mengambil atau mengantar cucian/barang ke lokasi Anda.',
            style: TextStyle(fontSize: 12, height: 1.4, color: AppColors.textSecondary),
          ),
        ),
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}
