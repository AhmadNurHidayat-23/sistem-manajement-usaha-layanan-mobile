import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class PaymentTimerBadge extends StatelessWidget {
  final String status;
  final String statusLabel;
  final String? expiredAt;

  const PaymentTimerBadge({
    super.key,
    required this.status,
    required this.statusLabel,
    this.expiredAt,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;

    switch (status.toLowerCase()) {
      case 'paid':
      case 'settlement':
      case 'capture':
        bg = AppColors.successLight;
        fg = AppColors.success;
        break;
      case 'expire':
      case 'expired':
        bg = AppColors.errorLight;
        fg = AppColors.error;
        break;
      case 'cancel':
      case 'deny':
        bg = AppColors.borderSubtle;
        fg = AppColors.textSecondary;
        break;
      default:
        bg = AppColors.warningLight;
        fg = AppColors.warning;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            status.toLowerCase() == 'paid' || status.toLowerCase() == 'settlement'
                ? Icons.check_circle_rounded
                : Icons.access_time_rounded,
            size: 18,
            color: fg,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              statusLabel,
              style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
