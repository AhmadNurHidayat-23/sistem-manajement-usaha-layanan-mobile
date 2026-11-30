import 'package:flutter/material.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/business_name_formatter.dart';
import '../../../models/employee_task_model.dart';
import '../../../services/api_service.dart';
import '../../../widgets/status_badge.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_elements.dart';

class DetailTugasScreen extends StatefulWidget {
  final EmployeeTaskModel task;

  const DetailTugasScreen({super.key, required this.task});

  @override
  State<DetailTugasScreen> createState() => _DetailTugasScreenState();
}

class _DetailTugasScreenState extends State<DetailTugasScreen> {
  late EmployeeTaskModel _task;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _task = widget.task;
    _loadTaskDetail();
  }

  Future<void> _loadTaskDetail() async {
    final res = await ApiService.get(ApiEndpoints.employeeTaskDetail(_task.id));
    if (!mounted) return;

    if (res.success && res.data is Map<String, dynamic>) {
      setState(() {
        _task = EmployeeTaskModel.fromJson(res.data as Map<String, dynamic>);
      });
    }
  }

  Future<void> _updateStatus(String newStatus) async {
    setState(() => _isUpdating = true);

    final res = await ApiService.patch(
      ApiEndpoints.employeeTaskStatus(_task.id),
      body: {'status': newStatus},
    );

    if (!mounted) return;
    setState(() => _isUpdating = false);

    if (res.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Status tugas berhasil diperbarui'), backgroundColor: AppColors.success),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.message), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final durationText = _task.durationFormatted ?? _task.serviceDuration;
    final action = _buildAction();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Tugas'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: _loadTaskDetail),
          const SizedBox(width: 8),
        ],
      ),
      bottomNavigationBar: action == null ? null : BottomActionBar(child: action),
      body: RefreshIndicator(
        onRefresh: _loadTaskDetail,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                child: Row(
                  children: [
                    IconTile(icon: businessIcon(_task.branchName), size: 54),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _task.serviceName,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          StatusBadge(status: _task.status, label: _task.statusLabel),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CardTitle('Informasi Pekerjaan'),
                    const SizedBox(height: 4),
                    DetailList(
                      rows: [
                        DetailRow(label: 'Pelanggan', value: _task.customerName),
                        if (_task.customerPhone != null)
                          DetailRow(label: 'Nomor Telepon', value: _task.customerPhone!),
                        if (durationText != null && durationText.isNotEmpty)
                          DetailRow(label: 'Durasi', value: durationText),
                        DetailRow(label: 'Tanggal', value: _task.bookingDate),
                        if (_task.bookingTime != null) DetailRow(label: 'Jam Jadwal', value: _task.bookingTime!),
                        if (_task.branchName != null)
                          DetailRow(label: 'Cabang', value: BusinessNameFormatter.format(_task.branchName)),
                      ],
                    ),
                  ],
                ),
              ),
              if (_task.notes != null && _task.notes!.isNotEmpty) ...[
                const SizedBox(height: 16),
                FormSection(
                  title: 'Catatan Pelanggan',
                  child: Text(
                    _task.notes!,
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

  Widget? _buildAction() {
    if (_task.status == 'confirmed') {
      return ElevatedButton.icon(
        icon: _isUpdating ? const ButtonLoader() : const Icon(Icons.play_arrow_rounded),
        label: const Text('Mulai'),
        onPressed: _isUpdating ? null : () => _updateStatus('in_progress'),
      );
    } else if (_task.status == 'in_progress') {
      return ElevatedButton.icon(
        icon: _isUpdating ? const ButtonLoader() : const Icon(Icons.check_rounded),
        label: const Text('Selesai'),
        style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
        onPressed: _isUpdating ? null : () => _updateStatus('completed'),
      );
    }
    return null;
  }
}
