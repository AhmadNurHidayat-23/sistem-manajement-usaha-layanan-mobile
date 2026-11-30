import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/business_name_formatter.dart';
import '../../../../widgets/app_card.dart';
import '../../../../widgets/app_elements.dart';

class ShiftScheduleView extends StatelessWidget {
  final Map<String, dynamic>? todayShift;
  final List<dynamic> upcomingShifts;
  final Future<void> Function() onRefresh;

  const ShiftScheduleView({
    super.key,
    required this.todayShift,
    required this.upcomingShifts,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          const SectionTitle('Shift Hari Ini'),
          const SizedBox(height: 14),
          if (todayShift != null)
            _buildShiftCard(
              date: todayShift!['shift_date'] ?? 'Hari Ini',
              startTime: todayShift!['start_time'] ?? '-',
              endTime: todayShift!['end_time'] ?? '-',
              branchName: todayShift!['branch_name'],
              status: todayShift!['status'] ?? 'scheduled',
              isToday: true,
            )
          else
            const AppCard(
              child: EmptyState(icon: Icons.event_busy_rounded, title: 'Tidak ada jadwal shift kerja hari ini.'),
            ),
          const SizedBox(height: 28),
          const SectionTitle('Jadwal Shift Mendatang'),
          const SizedBox(height: 14),
          if (upcomingShifts.isEmpty)
            const AppCard(
              child: EmptyState(icon: Icons.event_note_rounded, title: 'Belum ada jadwal shift mendatang.'),
            )
          else
            ...upcomingShifts.map((s) {
              final item = s as Map<String, dynamic>;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildShiftCard(
                  date: item['shift_date'] ?? '-',
                  startTime: item['start_time'] ?? '-',
                  endTime: item['end_time'] ?? '-',
                  branchName: item['branch_name'],
                  status: item['status'] ?? 'scheduled',
                  isToday: false,
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildShiftCard({
    required String date,
    required String startTime,
    required String endTime,
    required String? branchName,
    required String status,
    required bool isToday,
  }) {
    final branchFormatted = BusinessNameFormatter.format(branchName);

    return AppCard(
      padding: const EdgeInsets.all(16),
      borderColor: isToday ? AppColors.accentBlue : AppColors.borderSubtle,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(
            icon: Icons.calendar_today_rounded,
            size: 50,
            color: isToday ? Colors.white : AppColors.primaryNavy,
            background: isToday ? AppColors.primaryNavy : AppColors.softBlue,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        date,
                        style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                      ),
                    ),
                    const SizedBox(width: 8),
                    AppPill(
                      label: isToday ? 'Hari Ini' : status.toUpperCase(),
                      color: isToday ? AppColors.textPrimary : AppColors.textSecondary,
                      background: isToday ? AppColors.successLight : AppColors.borderSubtle,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Jam: $startTime - $endTime',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (branchFormatted.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    branchFormatted,
                    style: const TextStyle(fontSize: 12, color: AppColors.primaryNavy, fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
