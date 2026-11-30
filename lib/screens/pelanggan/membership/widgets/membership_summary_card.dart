import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../models/membership_model.dart';
import '../../../../widgets/app_card.dart';
import '../../../../widgets/app_elements.dart';
import '../../../../widgets/brand_panel.dart';

class MembershipSummaryCard extends StatelessWidget {
  final MembershipModel? membership;
  final VoidCallback? onRegister;
  final bool isRegistering;

  const MembershipSummaryCard({
    super.key,
    required this.membership,
    this.onRegister,
    this.isRegistering = false,
  });

  @override
  Widget build(BuildContext context) {
    if (membership == null) return _buildUnregistered();

    final m = membership!;

    return BrandPanel(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.stars_rounded, color: Colors.amber, size: 24),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'SIMAUL MEMBER',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.6,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              AppPill(
                label: m.isActive ? 'Aktif' : m.status,
                icon: m.isActive ? Icons.check_circle_rounded : null,
                color: m.isActive ? AppColors.textPrimary : AppColors.textSecondary,
                background: m.isActive ? AppColors.successLight : AppColors.borderSubtle,
              ),
            ],
          ),
          const SizedBox(height: 36),
          const Text('Total Poin Loyalty', style: TextStyle(color: AppColors.softBlue, fontSize: 13)),
          const SizedBox(height: 2),
          Text(
            '${m.points} Pts',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 40,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 28),
          Divider(color: Colors.white.withValues(alpha: 0.16)),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 16,
            runSpacing: 4,
            children: [
              Text(
                'Kode: ${m.memberCode}',
                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
              ),
              if (m.joinedAt.isNotEmpty)
                Text(
                  'Sejak: ${m.joinedAt}',
                  style: const TextStyle(color: AppColors.softBlue, fontSize: 13),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUnregistered() {
    return AppCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: IconTile(icon: Icons.card_membership_rounded, size: 72)),
          const SizedBox(height: 18),
          const Text(
            'Belum Terdaftar Member',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Daftar member sekarang untuk mengumpulkan poin loyalty di setiap transaksi.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, height: 1.5, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 22),
          ElevatedButton(
            onPressed: isRegistering ? null : onRegister,
            child: isRegistering ? const ButtonLoader() : const Text('Daftar'),
          ),
        ],
      ),
    );
  }
}
