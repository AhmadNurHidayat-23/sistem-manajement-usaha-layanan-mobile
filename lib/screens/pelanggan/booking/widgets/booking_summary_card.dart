import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/business_name_formatter.dart';
import '../../../../models/service_model.dart';
import '../../../../widgets/service_image.dart';
import '../../../../widgets/app_card.dart';
import '../../../../widgets/app_elements.dart';

class BookingSummaryCard extends StatelessWidget {
  final ServiceModel? service;
  final String dateFormatted;
  final String timeFormatted;

  const BookingSummaryCard({
    super.key,
    required this.service,
    required this.dateFormatted,
    required this.timeFormatted,
  });

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    if (service == null) return const SizedBox.shrink();

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CardTitle('Ringkasan Janji Temu'),
          const SizedBox(height: 16),
          Row(
            children: [
              ServiceImage(
                imageUrl: service!.primaryImageUrl,
                width: 60,
                height: 60,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service!.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (service!.branchName != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        BusinessNameFormatter.format(service!.branchName),
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          DetailList(
            rows: [
              if (service!.durationFormatted != null && service!.durationFormatted!.isNotEmpty)
                DetailRow(label: 'Estimasi Durasi', value: service!.durationFormatted!),
              DetailRow(label: 'Jadwal', value: '$dateFormatted • $timeFormatted'),
              DetailRow(
                label: 'Total Biaya Layanan',
                value: currency.format(service!.price),
                emphasize: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
