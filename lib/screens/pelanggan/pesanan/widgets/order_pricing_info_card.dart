import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../models/service_model.dart';
import '../../../../widgets/service_image.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../widgets/app_elements.dart';

class OrderPricingInfoCard extends StatelessWidget {
  final ServiceModel service;

  const OrderPricingInfoCard({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final hasDuration = service.durationFormatted != null && service.durationFormatted!.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ServiceImage(imageUrl: service.primaryImageUrl, width: 60, height: 60),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.name,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      service.isWeightBased
                          ? 'Tarif: ${currency.format(service.price)} / ${service.unit}'
                          : '${currency.format(service.price)} / ${service.unit}',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primaryNavy),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (service.isWeightBased) ...[
            const SizedBox(height: 12),
            const Text(
              'Berat akan ditimbang oleh petugas saat barang diterima di cabang. Total akhir menunggu hasil penimbangan.',
              style: TextStyle(fontSize: 12, height: 1.45, color: AppColors.textSecondary),
            ),
          ],
          if (hasDuration) ...[
            const SizedBox(height: 12),
            AppPill(
              label: 'Estimasi Pengerjaan: ${service.durationFormatted}',
              icon: Icons.schedule_rounded,
            ),
          ],
        ],
      ),
    );
  }
}
