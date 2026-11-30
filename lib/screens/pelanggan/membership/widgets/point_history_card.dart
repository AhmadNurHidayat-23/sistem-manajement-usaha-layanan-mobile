import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../models/membership_model.dart';
import '../../../../widgets/app_card.dart';
import '../../../../widgets/app_elements.dart';

class PointHistoryCard extends StatelessWidget {
  final LoyaltyTransactionModel transaction;

  const PointHistoryCard({
    super.key,
    required this.transaction,
  });

  @override
  Widget build(BuildContext context) {
    final isEarned = transaction.isEarned;
    final color = isEarned ? AppColors.success : AppColors.error;

    return AppMenuRow(
      leading: IconTile(
        icon: isEarned ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
        color: color,
        background: isEarned ? AppColors.successLight : AppColors.errorLight,
      ),
      title: transaction.description.isNotEmpty
          ? transaction.description
          : (isEarned ? 'Poin Masuk' : 'Poin Ditukar'),
      subtitle: transaction.createdAt,
      trailing: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Text(
          '${transaction.pointsBadge} Poin',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: color),
        ),
      ),
    );
  }
}
