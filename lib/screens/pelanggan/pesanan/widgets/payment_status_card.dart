import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../widgets/app_card.dart';
import '../../../../widgets/app_elements.dart';

class PaymentStatusCard extends StatelessWidget {
  final String paymentStatus;
  final String paymentStatusLabel;
  final double totalAmount;
  final double discountAmount;
  final bool isInitiating;
  final VoidCallback? onPay;

  const PaymentStatusCard({
    super.key,
    required this.paymentStatus,
    required this.paymentStatusLabel,
    required this.totalAmount,
    this.discountAmount = 0.0,
    this.isInitiating = false,
    this.onPay,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final isPaid = paymentStatus == 'paid' || paymentStatus == 'settlement';

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              const CardTitle('Status Pembayaran'),
              AppPill(
                label: paymentStatusLabel,
                icon: isPaid ? Icons.check_circle_rounded : Icons.access_time_rounded,
                color: AppColors.textPrimary,
                background: isPaid ? AppColors.successLight : AppColors.warningLight,
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text('Total Tagihan', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          const SizedBox(height: 2),
          Text(
            currencyFormatter.format(totalAmount),
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.7,
              color: AppColors.primaryNavy,
            ),
          ),
          if (discountAmount > 0) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.local_offer_rounded, size: 16, color: AppColors.success),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text('Diskon Promo', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                ),
                Text(
                  '-${currencyFormatter.format(discountAmount)}',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.success),
                ),
              ],
            ),
          ],
          if (!isPaid && onPay != null) ...[
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: isInitiating ? null : onPay,
              icon: isInitiating ? const ButtonLoader() : const Icon(Icons.qr_code_2_rounded, size: 22),
              label: const Text('Bayar'),
            ),
          ],
        ],
      ),
    );
  }
}
