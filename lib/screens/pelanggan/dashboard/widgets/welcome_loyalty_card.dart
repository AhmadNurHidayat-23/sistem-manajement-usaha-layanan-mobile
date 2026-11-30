import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../models/user_model.dart';
import '../../../../widgets/brand_panel.dart';

class WelcomeLoyaltyCard extends StatelessWidget {
  final UserModel? user;
  final VoidCallback? onTap;

  const WelcomeLoyaltyCard({super.key, required this.user, this.onTap});

  @override
  Widget build(BuildContext context) {
    final name = user?.name ?? 'Pelanggan';

    return BrandPanel(
      onTap: onTap,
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
                    const Text('Selamat Datang,', style: TextStyle(color: AppColors.softBlue, fontSize: 13)),
                    const SizedBox(height: 2),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(Icons.stars_rounded, color: Colors.amber, size: 30),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${user?.points ?? 0} Poin',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                  ),
                ),
              ),
              if (onTap != null) const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 22),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: Colors.white.withValues(alpha: 0.16)),
          const SizedBox(height: 14),
          const Text(
            'Layanan perawatan kendaraan, laundry, dan servis terbaik di SIMAUL.',
            style: TextStyle(color: AppColors.softBlue, fontSize: 12, height: 1.45),
          ),
        ],
      ),
    );
  }
}
