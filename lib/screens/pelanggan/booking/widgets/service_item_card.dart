import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/business_name_formatter.dart';
import '../../../../models/service_model.dart';
import '../../../../widgets/service_image.dart';
import '../../../../widgets/app_card.dart';
import '../../../../widgets/app_elements.dart';

class ServiceItemCard extends StatelessWidget {
  final ServiceModel service;
  final VoidCallback? onBookTap;
  final VoidCallback? onTap;

  const ServiceItemCard({
    super.key,
    required this.service,
    this.onBookTap,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: ServiceImage(
              imageUrl: service.primaryImageUrl,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
              borderRadius: BorderRadius.zero,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.name,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (service.description != null && service.description!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    service.description!,
                    style: const TextStyle(fontSize: 13, height: 1.45, color: AppColors.textSecondary),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (service.durationFormatted != null)
                      AppPill(label: service.durationFormatted!, icon: Icons.schedule_rounded),
                    if (service.branchName != null)
                      AppPill(
                        label: BusinessNameFormatter.format(service.branchName),
                        color: AppColors.textSecondary,
                        background: AppColors.borderSubtle,
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(color: AppColors.borderSubtle),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          text: currencyFormatter.format(service.price),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                            color: AppColors.primaryNavy,
                          ),
                          children: [
                            if (service.unit.isNotEmpty)
                              TextSpan(
                                text: ' / ${service.unit}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 0,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (onBookTap != null) ...[
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: onBookTap,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(64, 42),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                        child: Text(service.serviceType == 'drop_off' ? 'Drop-off' : 'Booking'),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
