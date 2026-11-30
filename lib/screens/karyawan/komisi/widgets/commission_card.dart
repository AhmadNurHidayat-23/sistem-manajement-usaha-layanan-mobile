import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../widgets/app_card.dart';
import '../../../../widgets/app_elements.dart';

class CommissionCard extends StatelessWidget {
  final Map<String, dynamic>? performance;

  const CommissionCard({super.key, required this.performance});

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final commissionRaw = performance?['total_commission'];
    final commissionVal = (commissionRaw is num) ? commissionRaw.toDouble() : 0.0;
    final attendanceRaw = performance?['attendance_rate'];
    final attendanceVal = (attendanceRaw is num) ? attendanceRaw.toDouble() : 100.0;

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              IconTile(icon: Icons.monetization_on_outlined),
              SizedBox(width: 12),
              Expanded(child: CardTitle('Estimasi Komisi & Performa')),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'Total Estimasi Komisi Diterima',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 2),
          Text(
            currency.format(commissionVal),
            style: const TextStyle(
              color: AppColors.primaryNavy,
              fontSize: 30,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.7,
            ),
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: (attendanceVal / 100).clamp(0.0, 1.0),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Hadir ${attendanceVal.toStringAsFixed(0)}%',
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
