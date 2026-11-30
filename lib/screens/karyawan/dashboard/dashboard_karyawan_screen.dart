import 'package:flutter/material.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/session_manager.dart';
import '../../../models/employee_task_model.dart';
import '../../../models/user_model.dart';
import '../../../services/api_service.dart';
import '../tugas/detail_tugas_screen.dart';
import 'profil_karyawan_screen.dart';
import '../komisi/widgets/commission_card.dart';
import '../tugas/widgets/employee_task_card.dart';
import '../komisi/widgets/performance_metric_card.dart';
import '../shift/widgets/shift_info_card.dart';
import '../shift/widgets/shift_schedule_view.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_elements.dart';
import '../../../widgets/brand_logo.dart';

class DashboardKaryawanScreen extends StatefulWidget {
  const DashboardKaryawanScreen({super.key});

  @override
  State<DashboardKaryawanScreen> createState() => _DashboardKaryawanScreenState();
}

class _DashboardKaryawanScreenState extends State<DashboardKaryawanScreen> {
  int _currentIndex = 0;
  UserModel? _user;
  Map<String, dynamic>? _dashboardData;
  List<EmployeeTaskModel> _tasks = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _user = SessionManager.getUser();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final dashFuture = ApiService.get(ApiEndpoints.employeeDashboard);
    final taskFuture = ApiService.get(ApiEndpoints.employeeTasks);
    final results = await Future.wait([dashFuture, taskFuture]);

    if (!mounted) return;

    final dashRes = results[0];
    final tasksRes = results[1];

    if (dashRes.success && dashRes.data is Map<String, dynamic>) {
      _dashboardData = dashRes.data as Map<String, dynamic>;
    }
    if (tasksRes.success && tasksRes.data is List) {
      _tasks = (tasksRes.data as List).map((e) => EmployeeTaskModel.fromJson(e as Map<String, dynamic>)).toList();
    }

    setState(() {
      _isLoading = false;
      if (!dashRes.success && !tasksRes.success) _errorMessage = dashRes.message;
    });
  }

  Widget _buildHomeView() {
    final taskStats = _dashboardData?['task_stats'] as Map<String, dynamic>? ?? {};
    final todayShift = _dashboardData?['today_shift'] as Map<String, dynamic>?;
    final performance = _dashboardData?['performance'] as Map<String, dynamic>?;

    return RefreshIndicator(
      onRefresh: _loadData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ShiftInfoCard(user: _user, todayShift: todayShift),
            const SizedBox(height: 20),
            if (_isLoading)
              const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()))
            else if (_errorMessage != null)
              AppCard(child: ErrorState(message: _errorMessage!, onRetry: _loadData))
            else ...[
              CommissionCard(performance: performance),
              const SizedBox(height: 28),
              const SectionTitle('Statistik Tugas Hari Ini'),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: PerformanceMetricCard(
                      title: 'Jumlah Tugas',
                      value: '${taskStats['total'] ?? 0}',
                      icon: Icons.assignment_outlined,
                      color: AppColors.primaryNavy,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: PerformanceMetricCard(
                      title: 'Tugas Menunggu',
                      value: '${taskStats['pending'] ?? 0}',
                      icon: Icons.schedule_rounded,
                      color: AppColors.warning,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: PerformanceMetricCard(
                      title: 'Sedang Dikerjakan',
                      value: '${taskStats['in_progress'] ?? 0}',
                      icon: Icons.engineering_outlined,
                      color: AppColors.accentBlue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: PerformanceMetricCard(
                      title: 'Tugas Selesai',
                      value: '${taskStats['completed'] ?? 0}',
                      icon: Icons.check_circle_outline_rounded,
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              SectionTitle(
                'Antrian Pekerjaan Saya',
                trailing: TextButton(
                  onPressed: () => setState(() => _currentIndex = 1),
                  child: const Text('Lihat Semua'),
                ),
              ),
              const SizedBox(height: 8),
              if (_tasks.isEmpty)
                const AppCard(
                  child: EmptyState(
                    icon: Icons.assignment_turned_in_outlined,
                    title: 'Tidak ada antrian pekerjaan saat ini.',
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _tasks.take(5).length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, index) => _buildTaskCard(_tasks[index]),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTaskCard(EmployeeTaskModel task) {
    return EmployeeTaskCard(
      task: task,
      onTap: () async {
        final res = await Navigator.push(context, MaterialPageRoute(builder: (_) => DetailTugasScreen(task: task)));
        if (res == true) _loadData();
      },
    );
  }

  Widget _buildTasksView() {
    return RefreshIndicator(
      onRefresh: _loadData,
      child: _tasks.isEmpty
          ? const ScrollableCenter(
              child: EmptyState(
                icon: Icons.assignment_turned_in_outlined,
                title: 'Tidak ada daftar antrian tugas.',
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              itemCount: _tasks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, index) => _buildTaskCard(_tasks[index]),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final todayShift = _dashboardData?['today_shift'] as Map<String, dynamic>?;
    final upcomingShifts = (_dashboardData?['upcoming_shifts'] as List<dynamic>?) ?? [];

    final pages = [
      _buildHomeView(),
      _buildTasksView(),
      ShiftScheduleView(
        todayShift: todayShift,
        upcomingShifts: upcomingShifts,
        onRefresh: _loadData,
      ),
      const ProfilKaryawanScreen(),
    ];

    final titles = ['SIMAUL Petugas', 'Antrean & Tugas', 'Jadwal Shift', 'Profil Petugas'];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            if (_currentIndex == 0) ...[
              const BrandMark(size: 38),
              const SizedBox(width: 10),
            ],
            Flexible(child: Text(titles[_currentIndex], overflow: TextOverflow.ellipsis)),
          ],
        ),
      ),
      body: pages[_currentIndex],
      bottomNavigationBar: AppNavBar(
        selectedIndex: _currentIndex,
        onSelected: (idx) => setState(() => _currentIndex = idx),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard_rounded), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.assignment_outlined), selectedIcon: Icon(Icons.assignment_rounded), label: 'Tugas'),
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month_rounded), label: 'Shift'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person_rounded), label: 'Profil'),
        ],
      ),
    );
  }
}
