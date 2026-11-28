import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../business_logic/controllers/auth_controller.dart';
import '../../business_logic/controllers/employee_controller.dart';
import '../../business_logic/controllers/kpi_controller.dart';
import '../../business_logic/controllers/evaluation_controller.dart';
import '../../business_logic/services/notification_service.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/routes/app_routes.dart';
import '../../core/widgets/custom_card.dart';
import '../../core/widgets/custom_badge.dart';
import '../../core/widgets/custom_chart.dart';
import '../../core/widgets/stat_card.dart';
import '../../core/widgets/notification_sheet.dart';

class HRDDashboardScreen extends StatelessWidget {
  final VoidCallback onNavigateToKPI;
  final VoidCallback onNavigateToEvaluations;

  const HRDDashboardScreen({
    super.key,
    required this.onNavigateToKPI,
    required this.onNavigateToEvaluations,
  });

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthController>(context);
    final empCtrl = Provider.of<EmployeeController>(context);
    final kpiCtrl = Provider.of<KPIController>(context);
    final evalCtrl = Provider.of<EvaluationController>(context);
    final notifService = Provider.of<NotificationService>(context);

    final user = auth.currentUser;
    final topPerformers = empCtrl.topPerformers;
    final progressHistory = kpiCtrl.progressHistory.take(4).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            empCtrl.loadEmployees();
            kpiCtrl.loadData();
            evalCtrl.loadEvaluations();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header: Welcome, Avatar, Notification Icon
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: AppColors.primary,
                          child: Text(
                            user?.name.substring(0, 1) ?? 'S',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'Selamat Datang,',
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const CustomBadge(
                                  text: 'HRD',
                                  backgroundColor: Color(0xFFE0E7FF),
                                  textColor: Color(0xFF4338CA),
                                  fontSize: 10,
                                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                ),
                              ],
                            ),
                            Text(
                              user?.name ?? 'Sarah Jenkins',
                              style: AppTextStyles.heading3.copyWith(fontSize: 16),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Stack(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.notifications_none_rounded, color: AppColors.textPrimary),
                            onPressed: () => NotificationSheet.show(context),
                          ),
                        ),
                        if (notifService.unreadCount > 0)
                          Positioned(
                            top: 6,
                            right: 6,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: AppColors.danger,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '${notifService.unreadCount}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // Quick Menu Buttons
                Row(
                  children: [
                    Expanded(
                      child: _buildQuickActionCard(
                        context,
                        title: 'Data Karyawan',
                        icon: Icons.people_alt_outlined,
                        color: const Color(0xFF3478F6),
                        bgColor: const Color(0xFFEBF2FE),
                        onTap: () => Navigator.pushNamed(context, AppRoutes.employeeList),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildQuickActionCard(
                        context,
                        title: 'Manajemen KPI',
                        icon: Icons.track_changes_rounded,
                        color: const Color(0xFF142D4E),
                        bgColor: const Color(0xFFECEFF5),
                        onTap: () => Navigator.pushNamed(context, AppRoutes.kpiManagement),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _buildQuickActionCard(
                        context,
                        title: 'Kalibrasi & Siklus',
                        icon: Icons.calendar_month_outlined,
                        color: const Color(0xFFF59E0B),
                        bgColor: const Color(0xFFFEF3C7),
                        onTap: () => Navigator.pushNamed(context, AppRoutes.calibration),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildQuickActionCard(
                        context,
                        title: 'Laporan Kinerja',
                        icon: Icons.insights_rounded,
                        color: const Color(0xFF22A06B),
                        bgColor: const Color(0xFFE8F7F0),
                        onTap: () => Navigator.pushNamed(context, AppRoutes.reports),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // Stat Cards Grid (Total Karyawan, KPI Aktif, Evaluasi Menunggu, Rata-rata Skor)
                Text('Ringkasan Metrik Perusahaan', style: AppTextStyles.heading3),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.35,
                  children: [
                    StatCard(
                      title: 'Total Karyawan',
                      value: '${empCtrl.employees.length}',
                      subtitle: '8 divisi aktif',
                      icon: Icons.badge_outlined,
                      iconColor: AppColors.primary,
                      iconBgColor: const Color(0xFFECEFF5),
                      onTap: () => Navigator.pushNamed(context, AppRoutes.employeeList),
                    ),
                    StatCard(
                      title: 'KPI Aktif',
                      value: '${kpiCtrl.totalActiveKPIs}',
                      subtitle: '${kpiCtrl.totalCompletedKPIs} selesai dicapai',
                      icon: Icons.flag_outlined,
                      iconColor: AppColors.secondary,
                      iconBgColor: AppColors.secondarySoft,
                      onTap: onNavigateToKPI,
                    ),
                    StatCard(
                      title: 'Evaluasi Menunggu',
                      value: '${evalCtrl.getPendingEvaluationsCount()}',
                      subtitle: 'Perlu review manager',
                      icon: Icons.pending_actions_rounded,
                      iconColor: AppColors.warning,
                      iconBgColor: AppColors.warningLight,
                      onTap: onNavigateToEvaluations,
                    ),
                    StatCard(
                      title: 'Rata-Rata Performa',
                      value: '${empCtrl.averageCompanyScore}',
                      subtitle: 'Target standar >= 80',
                      icon: Icons.star_outline_rounded,
                      iconColor: AppColors.success,
                      iconBgColor: AppColors.successLight,
                      onTap: () => Navigator.pushNamed(context, AppRoutes.reports),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // Chart: Department Performance Distribution
                CustomCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Grafik Performa Departemen', style: AppTextStyles.heading3),
                              const SizedBox(height: 2),
                              Text('Rata-rata skor per divisi', style: AppTextStyles.caption),
                            ],
                          ),
                          TextButton(
                            onPressed: () => Navigator.pushNamed(context, AppRoutes.reports),
                            child: const Text('Detail'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      CustomBarChart(
                        height: 170,
                        items: const [
                          BarChartItem(label: 'Teknologi', value: 88.8, color: AppColors.secondary),
                          BarChartItem(label: 'HR', value: 89.0, color: AppColors.primary),
                          BarChartItem(label: 'Bisnis', value: 78.5, color: AppColors.warning),
                          BarChartItem(label: 'Keuangan', value: 91.5, color: AppColors.success),
                          BarChartItem(label: 'Operasional', value: 81.0, color: AppColors.secondary),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Ringkasan Status KPI (Horizontal Progress Breakdown)
                CustomCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Ringkasan Status KPI', style: AppTextStyles.heading3),
                      const SizedBox(height: 6),
                      Text('Distribusi penyelesaian seluruh indikator kinerja', style: AppTextStyles.caption),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildKPIStatusProgress(
                              label: 'Selesai',
                              count: kpiCtrl.totalCompletedKPIs,
                              total: kpiCtrl.kpis.length,
                              color: AppColors.success,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildKPIStatusProgress(
                              label: 'Dalam Proses',
                              count: kpiCtrl.kpis.where((k) => k.status == 'Dalam Proses').length,
                              total: kpiCtrl.kpis.length,
                              color: AppColors.warning,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildKPIStatusProgress(
                              label: 'Belum Mulai',
                              count: kpiCtrl.kpis.where((k) => k.status == 'Belum Dimulai').length,
                              total: kpiCtrl.kpis.length,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Top Performers List
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Karyawan Performa Terbaik', style: AppTextStyles.heading3),
                    TextButton(
                      onPressed: () => Navigator.pushNamed(context, AppRoutes.employeeList),
                      child: const Text('Semua'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: topPerformers.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final emp = topPerformers[index];
                    return CustomCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.employeeDetail,
                          arguments: emp,
                        );
                      },
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: index == 0
                                  ? const Color(0xFFFEF3C7)
                                  : (index == 1 ? const Color(0xFFF1F5F9) : const Color(0xFFFFF7ED)),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                '#${index + 1}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: index == 0
                                      ? const Color(0xFFB45309)
                                      : (index == 1 ? AppColors.textSecondary : const Color(0xFFC2410C)),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: AppColors.secondarySoft,
                            child: Text(
                              emp.name.substring(0, 1),
                              style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.secondary),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  emp.name,
                                  style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
                                ),
                                Text(
                                  '${emp.position} • ${emp.department}',
                                  style: AppTextStyles.caption,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.successLight,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${emp.performanceScore}',
                              style: const TextStyle(
                                color: AppColors.success,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 22),

                // Aktivitas Terbaru Timeline
                Text('Aktivitas Progres KPI Terbaru', style: AppTextStyles.heading3),
                const SizedBox(height: 12),
                if (progressHistory.isEmpty)
                  const Text('Belum ada pembaruan aktivitas.', style: AppTextStyles.caption)
                else
                  CustomCard(
                    padding: const EdgeInsets.all(16),
                    child: ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: progressHistory.length,
                      separatorBuilder: (_, __) => const Divider(height: 24),
                      itemBuilder: (context, index) {
                        final act = progressHistory[index];
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color: AppColors.secondarySoft,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.sync_alt_rounded, size: 16, color: AppColors.secondary),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  RichText(
                                    text: TextSpan(
                                      style: AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary),
                                      children: [
                                        TextSpan(
                                          text: act.employeeName,
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                        const TextSpan(text: ' memperbarui '),
                                        TextSpan(
                                          text: act.kpiTitle,
                                          style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${act.previousValue} ${act.unit}  ➔  ${act.newValue} ${act.unit} (${act.notes})',
                                    style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(act.updatedAt, style: AppTextStyles.caption.copyWith(fontSize: 10)),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return CustomCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKPIStatusProgress({
    required String label,
    required int count,
    required int total,
    required Color color,
  }) {
    final double percent = total > 0 ? (count / total) : 0.0;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: AppTextStyles.caption),
              Text(
                '$count',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: color),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 6,
              backgroundColor: const Color(0xFFE2E8F0),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}

