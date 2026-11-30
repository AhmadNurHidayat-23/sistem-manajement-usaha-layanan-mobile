import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../models/branch_model.dart';
import '../../../../widgets/app_card.dart';
import '../../../../widgets/app_elements.dart';

class BranchCard extends StatelessWidget {
  final BranchModel branch;
  final VoidCallback? onTap;

  const BranchCard({super.key, required this.branch, this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconTile(icon: businessIcon(branch.name), size: 50),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  branch.displayName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    letterSpacing: -0.1,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (branch.address != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    branch.address!,
                    style: const TextStyle(fontSize: 12, height: 1.4, color: AppColors.textSecondary),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          if (onTap != null) const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 22),
        ],
      ),
    );
  }
}
