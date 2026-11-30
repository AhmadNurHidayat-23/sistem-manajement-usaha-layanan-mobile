import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/business_name_formatter.dart';
import '../../../../models/booking_model.dart';
import '../../../../widgets/status_badge.dart';
import '../../../../widgets/app_card.dart';
import '../../../../widgets/app_elements.dart';

class BookingOrderCard extends StatelessWidget {
  final BookingModel item;
  final VoidCallback onTap;

  const BookingOrderCard({super.key, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final hasDuration = item.durationFormatted != null && item.durationFormatted!.isNotEmpty;

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.calendar_today_rounded, size: 14, color: AppColors.textSecondary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  item.date,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge(status: item.status, label: item.statusLabel),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              IconTile(icon: businessIcon(item.branchName), size: 50),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.serviceName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Unit: ${BusinessNameFormatter.format(item.branchName)}',
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: AppColors.borderSubtle),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  item.quantity != null
                      ? '${currencyFormatter.format(item.price)} (${item.quantity} ${item.unit ?? ''})'
                      : currencyFormatter.format(item.price),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryNavy,
                    fontSize: 16,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              if (hasDuration) ...[
                const SizedBox(width: 8),
                AppPill(label: item.durationFormatted!, icon: Icons.schedule_rounded),
              ],
              const SizedBox(width: 6),
              const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 22),
            ],
          ),
        ],
      ),
    );
  }
}
