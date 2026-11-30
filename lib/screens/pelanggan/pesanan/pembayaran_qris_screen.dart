import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/payment_model.dart';
import '../../../services/api_service.dart';
import 'widgets/payment_timer_badge.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../widgets/app_elements.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/brand_panel.dart';

class PembayaranQrisScreen extends StatefulWidget {
  final int paymentId;
  final PaymentModel? initialPayment;

  const PembayaranQrisScreen({
    super.key,
    required this.paymentId,
    this.initialPayment,
  });

  @override
  State<PembayaranQrisScreen> createState() => _PembayaranQrisScreenState();
}

class _PembayaranQrisScreenState extends State<PembayaranQrisScreen> {
  PaymentModel? _payment;
  bool _isLoading = true;
  String? _errorMessage;
  Timer? _pollTimer;
  bool _isSimulating = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialPayment != null) {
      _payment = widget.initialPayment;
      _isLoading = false;
      if (!_payment!.isFinal) {
        _startPolling();
      }
    } else {
      _loadPaymentDetail();
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadPaymentDetail() async {
    final response = await ApiService.get(ApiEndpoints.customerPaymentDetail(widget.paymentId));
    if (!mounted) return;

    if (response.success && response.data is Map<String, dynamic>) {
      setState(() {
        _payment = PaymentModel.fromJson(response.data as Map<String, dynamic>);
        _isLoading = false;
      });
      if (!_payment!.isFinal) {
        _startPolling();
      }
    } else {
      setState(() {
        _errorMessage = response.message;
        _isLoading = false;
      });
    }
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      final response = await ApiService.get(ApiEndpoints.customerPaymentStatus(widget.paymentId));
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (response.success && response.data is Map<String, dynamic>) {
        final data = response.data as Map<String, dynamic>;
        final isPaid = data['is_paid'] == true;
        final isFinal = data['is_final'] == true;
        final status = data['status']?.toString() ?? '';
        final statusLabel = data['status_label']?.toString() ?? '';

        if (isPaid || status == 'paid' || status == 'settlement') {
          timer.cancel();
          setState(() {
            _payment = PaymentModel(
              id: widget.paymentId,
              transactionId: _payment?.transactionId,
              transactionCode: _payment?.transactionCode,
              amount: _payment?.amount ?? 0,
              paymentMethod: 'qris',
              status: status,
              statusLabel: statusLabel.isNotEmpty ? statusLabel : 'Pembayaran Berhasil',
              qrUrl: _payment?.qrUrl,
              isPaid: true,
              isFinal: true,
            );
          });
          _showSuccessModal();
        } else if (isFinal) {
          timer.cancel();
          setState(() {
            _payment = PaymentModel(
              id: widget.paymentId,
              transactionId: _payment?.transactionId,
              transactionCode: _payment?.transactionCode,
              amount: _payment?.amount ?? 0,
              paymentMethod: 'qris',
              status: status,
              statusLabel: statusLabel.isNotEmpty ? statusLabel : 'Kadaluarsa',
              qrUrl: _payment?.qrUrl,
              isPaid: false,
              isFinal: true,
            );
          });
        }
      }
    });
  }

  void _showSuccessModal() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        icon: const Center(
          child: IconTile(
            icon: Icons.check_rounded,
            color: AppColors.success,
            background: AppColors.successLight,
            size: 64,
          ),
        ),
        title: const Text('Pembayaran Berhasil!', textAlign: TextAlign.center),
        content: const Text(
          'Pembayaran QRIS telah kami terima dan diverifikasi. Status pesanan Anda kini telah diperbarui.',
          textAlign: TextAlign.center,
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context, true);
            },
            child: const Text('Lihat'),
          ),
        ],
      ),
    );
  }

  Future<void> _simulatePayment() async {
    setState(() => _isSimulating = true);
    final response = await ApiService.post(ApiEndpoints.customerPaymentSimulate(widget.paymentId));
    if (!mounted) return;
    setState(() => _isSimulating = false);

    if (response.success) {
      _pollTimer?.cancel();
      _showSuccessModal();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response.message), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Pembayaran QRIS')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_errorMessage != null) {
      return ScrollableCenter(child: ErrorState(message: _errorMessage!, onRetry: _loadPaymentDetail));
    }

    final p = _payment!;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BrandPanel(
            child: Column(
              children: [
                const Text('Total Pembayaran', style: TextStyle(color: AppColors.softBlue, fontSize: 13)),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    p.amountFormatted,
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.8,
                      color: Colors.white,
                    ),
                  ),
                ),
                if (p.transactionCode != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Kode: ${p.transactionCode}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.softBlue, fontSize: 12),
                  ),
                ],
                const SizedBox(height: 16),
                PaymentTimerBadge(status: p.status, statusLabel: p.statusLabel, expiredAt: p.expiredAt),
              ],
            ),
          ),
          const SizedBox(height: 20),
          AppCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                if (p.qrUrl != null && p.qrUrl!.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: AppColors.softBlue, width: 3),
                    ),
                    child: Image.network(
                      p.qrUrl!,
                      width: 220,
                      height: 220,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const SizedBox(
                        width: 220,
                        height: 220,
                        child: Center(
                          child: Text('Gagal memuat QR', style: TextStyle(color: AppColors.textSecondary)),
                        ),
                      ),
                    ),
                  )
                else
                  const InlineNotice.error(message: 'QR Code tidak tersedia'),
                const SizedBox(height: 20),
                const Text(
                  'Scan QRIS menggunakan GoPay, OVO, Dana, BCA, atau aplikasi m-Banking Anda.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, height: 1.5, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (!p.isPaid)
            OutlinedButton.icon(
              onPressed: _isSimulating ? null : _simulatePayment,
              icon: _isSimulating
                  ? const ButtonLoader(color: AppColors.primaryNavy)
                  : const Icon(Icons.flash_on_rounded, color: AppColors.warning, size: 20),
              label: const Text('Simulasi Bayar'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                side: BorderSide(color: AppColors.warning.withValues(alpha: 0.5)),
              ),
            ),
        ],
      ),
    );
  }
}
