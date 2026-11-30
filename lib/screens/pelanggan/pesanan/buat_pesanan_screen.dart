import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../models/branch_model.dart';
import '../../../models/service_model.dart';
import '../../../services/api_service.dart';
import '../booking/widgets/booking_promo_selector.dart';
import 'widgets/drop_off_pickup_tile.dart';
import 'widgets/order_pricing_info_card.dart';
import '../../../core/constants/app_colors.dart';
import '../../../widgets/app_elements.dart';

class BuatPesananScreen extends StatefulWidget {
  final int? initialBranchId;
  final int? initialServiceId;

  const BuatPesananScreen({super.key, this.initialBranchId, this.initialServiceId});

  @override
  State<BuatPesananScreen> createState() => _BuatPesananScreenState();
}

class _BuatPesananScreenState extends State<BuatPesananScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  final _currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  List<BranchModel> _branches = [];
  List<ServiceModel> _services = [];
  List<Map<String, dynamic>> _promos = [];

  int? _selectedBranchId;
  ServiceModel? _selectedService;
  Map<String, dynamic>? _selectedPromo;
  bool _pickupOption = false;
  bool _isLoadingBranches = true;
  bool _isLoadingServices = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadBranches();
    _loadPromos();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadBranches() async {
    final res = await ApiService.get(ApiEndpoints.branches);
    if (!mounted) return;
    if (res.success && res.data is List) {
      final list = (res.data as List).map((e) => BranchModel.fromJson(e as Map<String, dynamic>)).toList();
      setState(() {
        _branches = list;
        _isLoadingBranches = false;
        final targetId = (widget.initialBranchId != null && list.any((b) => b.id == widget.initialBranchId))
            ? widget.initialBranchId
            : list.firstOrNull?.id;
        if (targetId != null) {
          _selectedBranchId = targetId;
          _loadBranchServices(targetId);
        }
      });
    } else {
      setState(() => _isLoadingBranches = false);
    }
  }

  Future<void> _loadPromos() async {
    final res = await ApiService.get(ApiEndpoints.customerPromos);
    if (res.success && res.data is List && mounted) {
      setState(() => _promos = (res.data as List).cast<Map<String, dynamic>>());
    }
  }

  Future<void> _loadBranchServices(int branchId) async {
    setState(() {
      _isLoadingServices = true;
      _services = [];
      _selectedService = null;
    });
    final res = await ApiService.get('${ApiEndpoints.services}?branch_id=$branchId');
    if (!mounted) return;
    List<ServiceModel> loaded = [];
    if (res.success && res.data is List) {
      loaded = ServiceModel.listFromJson(res.data as List)
          .where((s) => s.serviceType == 'drop_off' || s.isWeightBased)
          .toList();
    }
    setState(() {
      _services = loaded;
      _isLoadingServices = false;
      _selectedService = (widget.initialServiceId != null)
          ? loaded.where((s) => s.id == widget.initialServiceId).firstOrNull ?? loaded.firstOrNull
          : loaded.firstOrNull;
    });
  }

  Future<void> _submitOrder() async {
    if (_selectedBranchId == null || _selectedService == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih cabang dan layanan drop-off.')));
      return;
    }
    setState(() => _isSubmitting = true);

    final body = <String, dynamic>{
      'branch_id': _selectedBranchId,
      'service_id': _selectedService!.id,
      'pickup_option': _pickupOption,
      'notes': _notesController.text.trim(),
    };
    if (_selectedPromo != null && _selectedPromo!['code'] != null) {
      body['promo_code'] = _selectedPromo!['code'];
    }

    final res = await ApiService.post(ApiEndpoints.customerOrders, body: body);
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (res.success) {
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
          title: const Text('Pesanan Dibuat', textAlign: TextAlign.center),
          content: Text('Pesanan ${_selectedService!.name} berhasil dibuat. Silakan serahkan barang Anda ke cabang pilihan.', textAlign: TextAlign.center),
          actions: [ElevatedButton(onPressed: () { Navigator.pop(ctx); Navigator.pop(context, true); }, child: const Text('OK'))],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message), backgroundColor: AppColors.error));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Pesanan Drop-off')),
      bottomNavigationBar: _isLoadingBranches
          ? null
          : BottomActionBar(
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitOrder,
                child: _isSubmitting ? const ButtonLoader() : const Text('Kirim'),
              ),
            ),
      body: _isLoadingBranches
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FormSection(
                      title: '1. Pilih Unit Usaha Drop-off',
                      child: DropdownButtonFormField<int>(
                        initialValue: _selectedBranchId,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Pilih Usaha'),
                        items: _branches
                            .map((b) => DropdownMenuItem(
                                  value: b.id,
                                  child: Text(
                                    b.displayName,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                  ),
                                ))
                            .toList(),
                        onChanged: (val) {
                          if (val != null && val != _selectedBranchId) {
                            setState(() => _selectedBranchId = val);
                            _loadBranchServices(val);
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                    FormSection(
                      title: '2. Pilih Layanan',
                      child: _buildServicePicker(),
                    ),
                    const SizedBox(height: 14),
                    BookingPromoSelector(
                      step: 3,
                      promos: _promos,
                      selectedPromo: _selectedPromo,
                      onChanged: (v) => setState(() => _selectedPromo = v),
                    ),
                    DropOffPickupTile(value: _pickupOption, onChanged: (v) => setState(() => _pickupOption = v)),
                    const SizedBox(height: 14),
                    FormSection(
                      title: 'Catatan & Instruksi Khusus',
                      child: TextField(
                        controller: _notesController,
                        maxLines: 2,
                        decoration: const InputDecoration(hintText: 'Misal: tolong pisahkan baju putih'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildServicePicker() {
    if (_isLoadingServices) {
      return const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()));
    }
    if (_services.isEmpty) {
      return const InlineNotice(message: 'Tidak ada layanan drop-off pada cabang ini.');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<ServiceModel>(
          initialValue: _selectedService,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Pilih Layanan'),
          items: _services
              .map((s) => DropdownMenuItem(
                    value: s,
                    child: Text(
                      '${s.name} (${_currency.format(s.price)}/${s.unit})',
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ))
              .toList(),
          onChanged: (val) => setState(() => _selectedService = val),
        ),
        if (_selectedService != null) ...[
          const SizedBox(height: 16),
          OrderPricingInfoCard(service: _selectedService!),
        ],
      ],
    );
  }
}
