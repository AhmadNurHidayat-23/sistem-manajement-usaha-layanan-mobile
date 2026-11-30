import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../models/branch_model.dart';
import '../../../models/service_model.dart';
import '../../../services/api_service.dart';
import 'widgets/booking_promo_selector.dart';
import 'widgets/booking_schedule_picker.dart';
import 'widgets/booking_service_dropdown.dart';
import 'widgets/booking_summary_card.dart';
import '../../../core/constants/app_colors.dart';
import '../../../widgets/app_elements.dart';

class BuatBookingScreen extends StatefulWidget {
  final int? initialBranchId;
  final int? initialServiceId;

  const BuatBookingScreen({super.key, this.initialBranchId, this.initialServiceId});

  @override
  State<BuatBookingScreen> createState() => _BuatBookingScreenState();
}

class _BuatBookingScreenState extends State<BuatBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();

  List<BranchModel> _branches = [];
  List<ServiceModel> _services = [];
  List<Map<String, dynamic>> _promos = [];

  int? _selectedBranchId;
  ServiceModel? _selectedService;
  Map<String, dynamic>? _selectedPromo;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 10, minute: 0);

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
          .where((s) => s.serviceType != 'drop_off' && !s.isWeightBased)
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

  Future<void> _submitBooking() async {
    if (_selectedBranchId == null || _selectedService == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih cabang dan layanan.')));
      return;
    }
    setState(() => _isSubmitting = true);
    final timeStr = '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}';
    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);

    final body = <String, dynamic>{
      'branch_id': _selectedBranchId,
      'service_id': _selectedService!.id,
      'booking_date': dateStr,
      'booking_time': timeStr,
      'notes': _notesController.text.trim(),
    };
    if (_selectedPromo != null && _selectedPromo!['code'] != null) {
      body['promo_code'] = _selectedPromo!['code'];
    }

    final res = await ApiService.post(ApiEndpoints.customerBookings, body: body);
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
          title: const Text('Booking Berhasil', textAlign: TextAlign.center),
          content: Text('Booking ${_selectedService!.name} tanggal $dateStr jam $timeStr berhasil dibuat.', textAlign: TextAlign.center),
          actions: [ElevatedButton(onPressed: () { Navigator.pop(ctx); Navigator.pop(context, true); }, child: const Text('OK'))],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message), backgroundColor: AppColors.error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final timeStr = '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}';
    final dateStr = DateFormat('dd/MM/yyyy').format(_selectedDate);

    return Scaffold(
      appBar: AppBar(title: const Text('Buat Booking Janji Temu')),
      bottomNavigationBar: _isLoadingBranches
          ? null
          : BottomActionBar(
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitBooking,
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
                      title: '1. Pilih Unit Usaha',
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
                      title: '2. Pilih Layanan Cabang',
                      child: BookingServiceDropdown(
                        isLoading: _isLoadingServices,
                        services: _services,
                        selectedService: _selectedService,
                        onChanged: (val) => setState(() => _selectedService = val),
                      ),
                    ),
                    const SizedBox(height: 14),
                    FormSection(
                      title: '3. Jadwal Waktu',
                      child: BookingSchedulePicker(
                        dateText: dateStr,
                        timeText: timeStr,
                        onPickDate: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _selectedDate,
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 30)),
                          );
                          if (picked != null) setState(() => _selectedDate = picked);
                        },
                        onPickTime: () async {
                          final picked = await showTimePicker(context: context, initialTime: _selectedTime);
                          if (picked != null) setState(() => _selectedTime = picked);
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                    BookingPromoSelector(
                      promos: _promos,
                      selectedPromo: _selectedPromo,
                      onChanged: (v) => setState(() => _selectedPromo = v),
                    ),
                    FormSection(
                      title: 'Catatan Tambahan',
                      child: TextField(
                        controller: _notesController,
                        maxLines: 2,
                        decoration: const InputDecoration(hintText: 'Keluhan / instruksi khusus'),
                      ),
                    ),
                    const SizedBox(height: 14),
                    BookingSummaryCard(service: _selectedService, dateFormatted: dateStr, timeFormatted: timeStr),
                  ],
                ),
              ),
            ),
    );
  }
}
