import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/business_name_formatter.dart';
import '../../../../models/promo_model.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../widgets/app_card.dart';

class PromoCard extends StatelessWidget {
  static const double _stubWidth = 92;

  final PromoModel promo;
  final VoidCallback? onUse;

  const PromoCard({
    super.key,
    required this.promo,
    this.onUse,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AppCard(
        padding: EdgeInsets.zero,
        child: Stack(
          children: [
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildStub(),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 14, 14),
                      child: _buildContent(context),
                    ),
                  ),
                ],
              ),
            ),
            const Positioned(left: _stubWidth - 9, top: -9, child: _Notch()),
            const Positioned(left: _stubWidth - 9, bottom: -9, child: _Notch()),
          ],
        ),
      ),
    );
  }

  /// Sisi kiri kupon berisi besaran diskon.
  Widget _buildStub() {
    return Container(
      width: _stubWidth,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: const BoxDecoration(gradient: AppGradients.brand),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('Diskon', style: TextStyle(color: AppColors.softBlue, fontSize: 12)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              promo.discountFormatted,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          promo.name,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15,
            letterSpacing: -0.1,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        _buildMeta(Icons.location_on_outlined, BusinessNameFormatter.format(promo.branchName)),
        if (promo.endDate != null) ...[
          const SizedBox(height: 5),
          _buildMeta(Icons.calendar_today_outlined, 'Berlaku s/d ${promo.endDate}'),
        ],
        const SizedBox(height: 12),
        Material(
          color: AppColors.softBlue,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              Clipboard.setData(ClipboardData(text: promo.code));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Kode promo ${promo.code} disalin!'),
                  duration: const Duration(seconds: 2),
                ),
              );
              onUse?.call();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 18,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          promo.code,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            letterSpacing: 0.8,
                            color: AppColors.primaryNavy,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Salin Kode',
                    style: TextStyle(color: AppColors.primaryNavy, fontWeight: FontWeight.w600, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMeta(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

/// Lekukan kupon.
class _Notch extends StatelessWidget {
  const _Notch();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 18,
      decoration: const BoxDecoration(color: AppColors.background, shape: BoxShape.circle),
    );
  }
}
