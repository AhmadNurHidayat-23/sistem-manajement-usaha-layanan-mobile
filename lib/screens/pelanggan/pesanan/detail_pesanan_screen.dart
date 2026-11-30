import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/business_name_formatter.dart';
import '../../../models/booking_model.dart';
import '../../../services/api_service.dart';
import 'pembayaran_qris_screen.dart';
import 'widgets/payment_status_card.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_elements.dart';
import '../../../widgets/status_badge.dart';

class DetailPesananScreen extends StatefulWidget {
  final BookingModel item;

  const DetailPesananScreen({super.key, required this.item});

  @override
  State<DetailPesananScreen> createState() => _DetailPesananScreenState();
}

class _DetailPesananScreenState extends State<DetailPesananScreen> {
  late BookingModel _item;
  bool _isLoading = false;
  bool _isInitiatingPayment = false;

  @override
  void initState() {
    super.initState();
    _item = widget.item;
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() => _isLoading = true);
    final url = _item.type == 'booking'
        ? ApiEndpoints.customerBookingDetail(_item.id)
        : ApiEndpoints.customerOrderDetail(_item.id);

    final res = await ApiService.get(url);
    if (!mounted) return;

    if (res.success && res.data is Map<String, dynamic>) {
      final json = res.data as Map<String, dynamic>;
      setState(() {
        _item = _item.type == 'booking'
            ? BookingModel.fromBookingJson(json)
            : BookingModel.fromOrderJson(json);
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handlePayment() async {
    if (_item.paymentId != null) {
      final success = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => PembayaranQrisScreen(paymentId: _item.paymentId!)),
      );
      if (success == true) _loadDetail();
      return;
    }

    setState(() => _isInitiatingPayment = true);
    final body = <String, dynamic>{'payment_method': 'qris'};
    if (_item.type == 'booking') {
      body['booking_id'] = _item.id;
    } else {
      body['order_id'] = _item.id;
    }

    final res = await ApiService.post(ApiEndpoints.customerPayments, body: body);
    if (!mounted) return;
    setState(() => _isInitiatingPayment = false);

    if (res.success && res.data is Map<String, dynamic>) {
      final data = res.data as Map<String, dynamic>;
      final payId = data['id'] is int ? data['id'] : int.parse(data['id'].toString());
      final success = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => PembayaranQrisScreen(paymentId: payId)),
      );
      if (success == true) _loadDetail();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.message), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final title = _item.type == 'booking' ? 'Detail Booking' : 'Detail Pesanan';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
              ),
            )
          else
            IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: _loadDetail),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadDetail,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PaymentStatusCard(
                paymentStatus: _item.paymentStatus,
                paymentStatusLabel: _item.paymentStatusLabel,
                totalAmount: _item.totalAmount ?? _item.price,
                discountAmount: _item.discountAmount ?? 0.0,
                isInitiating: _isInitiatingPayment,
                onPay: _item.canPay ? _handlePayment : null,
              ),
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconTile(icon: businessIcon(_item.branchName), size: 50),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _item.serviceName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.2,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              StatusBadge(status: _item.status, label: _item.statusLabel),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const CardTitle('Informasi Pekerjaan'),
                    const SizedBox(height: 4),
                    DetailList(
                      rows: [
                        DetailRow(label: 'Cabang', value: BusinessNameFormatter.format(_item.branchName)),
                        if (_item.durationFormatted != null && _item.durationFormatted!.isNotEmpty)
                          DetailRow(label: 'Estimasi Durasi', value: _item.durationFormatted!),
                        DetailRow(label: 'Tanggal', value: _item.date),
                        if (_item.time != null) DetailRow(label: 'Jadwal / Estimasi', value: _item.time!),
                        if (_item.employeeName != null) DetailRow(label: 'Petugas', value: _item.employeeName!),
                        if (_item.quantity != null)
                          DetailRow(label: 'Estimasi Jumlah', value: '${_item.quantity} ${_item.unit ?? ''}'),
                        DetailRow(label: 'Harga Layanan', value: currencyFormatter.format(_item.price)),
                      ],
                    ),
                  ],
                ),
              ),
              if (_item.notes != null && _item.notes!.isNotEmpty) ...[
                const SizedBox(height: 16),
                FormSection(
                  title: 'Catatan',
                  child: Text(
                    _item.notes!,
                    style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.textSecondary),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
