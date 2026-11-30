import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/business_name_formatter.dart';
import '../../../../models/user_model.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../widgets/brand_panel.dart';

class ShiftInfoCard extends StatelessWidget {
  final UserModel? user;
  final Map<String, dynamic>? todayShift;

  const ShiftInfoCard({super.key, required this.user, required this.todayShift});

  @override
  Widget build(BuildContext context) {
    final branchFormatted = BusinessNameFormatter.format(user?.branchName);
    final name = user?.name ?? 'Petugas';

    return BrandPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              BrandAvatar(initial: name.isNotEmpty ? name[0].toUpperCase() : 'P'),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Area Petugas / Karyawan', style: TextStyle(color: AppColors.softBlue, fontSize: 13)),
                    const SizedBox(height: 2),
                    Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (branchFormatted.isNotEmpty) ...[
            const SizedBox(height: 18),
            Row(
              children: [
                const Icon(Icons.storefront_rounded, color: AppColors.softBlue, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    branchFormatted,
                    style: const TextStyle(color: AppColors.softBlue, fontSize: 13, fontWeight: FontWeight.w500),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(
              children: [
                const Icon(Icons.schedule_rounded, color: Colors.amber, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    todayShift != null
                        ? 'Shift Hari Ini: ${todayShift!['start_time'] ?? '-'} - ${todayShift!['end_time'] ?? '-'}'
                        : 'Tidak ada jadwal shift hari ini.',
                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
