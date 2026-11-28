import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../business_logic/controllers/auth_controller.dart';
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

class EmployeeDashboardScreen extends StatelessWidget {
  final VoidCallback onNavigateToKPI;
  final VoidCallback onNavigateToEvaluations;

  const EmployeeDashboardScreen({
    super.key,
    required this.onNavigateToKPI,
    required this.onNavigateToEvaluations,
  });

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthController>(context);
    final kpiCtrl = Provider.of<KPIController>(context);
    final evalCtrl = Provider.of<EvaluationController>(context);
    final notifService = Provider.of<NotificationService>(context);

    final user = auth.currentUser;
    // Map current employee: Ahmad Rizki (EMP-001)
    const employeeId = 'EMP-001';
    final myKpis = kpiCtrl.getEmployeeKPIs(employeeId);
    final myEvaluations = evalCtrl.getEmployeeEvaluations(employeeId);
    final double overallProgress = kpiCtrl.getEmployeeOverallProgress(employeeId);

    // Latest evaluation score
    final latestEval = myEvaluations.isNotEmpty ? myEvaluations.first : null;
    final double currentScore = latestEval?.finalScore ?? 88.5;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            kpiCtrl.loadData();
            evalCtrl.loadEvaluations();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header (Greeting, Avatar, Role Badge, Notifications)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: AppColors.primary,
                          child: Text(
                            user?.name.substring(0, 1) ?? 'A',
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
                                Text('Halo, Selamat Bertugas', style: AppTextStyles.bodySmall),
                                const SizedBox(width: 6),
                                const CustomBadge(
                                  text: 'Karyawan',
                                  backgroundColor: Color(0xFFECFDF5),
                                  textColor: Color(0xFF047857),
                                  fontSize: 10,
                                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                ),
                              ],
                            ),
                            Text(
                              user?.name ?? 'Ahmad Rizki',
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
                const SizedBox(height: 20),

                // Performance Score Hero Card (e.g. 88.5/100, Grade A, circular ring)
                CustomCard(
                  padding: const EdgeInsets.all(20),
                  color: AppColors.primary,
                  child: Row(
                    children: [
                      CircularScoreProgress(
                        score: currentScore,
                        maxScore: 100,
                        size: 92,
                        strokeWidth: 9,
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'SKOR KINERJA SIKLUS AKTIF',
                                style: AppTextStyles.caption.copyWith(
                                  color: Colors.white.withOpacity(0.9),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Grade A - Sangat Baik',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Pencapaian target kerja Anda melampaui rata-rata departemen.',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.75),
                                fontSize: 12,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Quick Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: _buildEmployeeMenuTile(
                        title: 'KPI Saya',
                        icon: Icons.checklist_rounded,
                        color: AppColors.secondary,
                        bgColor: AppColors.secondarySoft,
                        onTap: onNavigateToKPI,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildEmployeeMenuTile(
                        title: 'Update Progres',
                        icon: Icons.add_chart_rounded,
                        color: AppColors.success,
                        bgColor: AppColors.successLight,
                        onTap: () {
                          Navigator.pushNamed(context, AppRoutes.progressForm);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _buildEmployeeMenuTile(
                        title: 'Ajukan Evaluasi',
                        icon: Icons.assignment_outlined,
                        color: AppColors.primary,
                        bgColor: const Color(0xFFECEFF5),
                        onTap: () {
                          Navigator.pushNamed(context, AppRoutes.submitEvaluation);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildEmployeeMenuTile(
                        title: 'Hasil & Profil',
                        icon: Icons.person_outline,
                        color: AppColors.warning,
                        bgColor: AppColors.warningLight,
                        onTap: () {
                          Navigator.pushNamed(context, AppRoutes.profile);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // Stats Cards
                Text('Statistik Pencapaian Kerja', style: AppTextStyles.heading3),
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
                      title: 'Total KPI Aktif',
                      value: '${myKpis.where((k) => k.status != 'Selesai').length}',
                      subtitle: 'Dari ${myKpis.length} target total',
                      icon: Icons.flag_outlined,
                      iconColor: AppColors.secondary,
                      iconBgColor: AppColors.secondarySoft,
                      onTap: onNavigateToKPI,
                    ),
                    StatCard(
                      title: 'Rata-Rata Progres',
                      value: '$overallProgress%',
                      subtitle: 'Status: On Track',
                      icon: Icons.donut_large_rounded,
                      iconColor: AppColors.success,
                      iconBgColor: AppColors.successLight,
                    ),
                    StatCard(
                      title: 'Status Evaluasi',
                      value: latestEval != null ? latestEval.status : 'Belum Ada',
                      subtitle: 'Siklus Semester 1',
                      icon: Icons.verified_user_outlined,
                      iconColor: AppColors.warning,
                      iconBgColor: AppColors.warningLight,
                      onTap: onNavigateToEvaluations,
                    ),
                    StatCard(
                      title: 'Status Karyawan',
                      value: 'Aktif',
                      subtitle: 'NIP: EMP-20230101',
                      icon: Icons.badge_outlined,
                      iconColor: AppColors.primary,
                      iconBgColor: const Color(0xFFECEFF5),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // Notifikasi Pengingat KPI Banner
                CustomCard(
                  color: const Color(0xFFEFF6FF),
                  border: Border.all(color: AppColors.secondary.withOpacity(0.3)),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.secondary.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.alarm, color: AppColors.secondary, size: 22),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pengingat Evaluasi Tengah Siklus',
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Perbarui capaian progres KPI Anda sebelum tanggal penutupan 30 Juni 2026.',
                              style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Performance Trend Chart
                CustomCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Grafik Perkembangan Performa', style: AppTextStyles.heading3),
                      const SizedBox(height: 4),
                      Text('Tren evaluasi 5 bulan terakhir', style: AppTextStyles.caption),
                      const SizedBox(height: 16),
                      const CustomTrendLineChart(
                        values: [76, 80, 83, 85, 88.5],
                        labels: ['Jun', 'Jul', 'Agu', 'Sep', 'Okt'],
                        height: 140,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Daftar Target KPI Aktif (Summary cards with progress bars)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Target KPI Saya', style: AppTextStyles.heading3),
                    TextButton(
                      onPressed: onNavigateToKPI,
                      child: const Text('Lihat Semua'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: myKpis.take(3).length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final kpi = myKpis[index];
                    final progress = kpi.progressPercentage;

                    return CustomCard(
                      padding: const EdgeInsets.all(16),
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.kpiDetail,
                          arguments: kpi,
                        );
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  kpi.title,
                                  style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              CustomBadge.status(kpi.status),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            kpi.description,
                            style: AppTextStyles.caption,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Realisasi: ${kpi.currentValue} / ${kpi.targetValue} ${kpi.unit}',
                                style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w500),
                              ),
                              Text(
                                '${progress.toStringAsFixed(0)}%',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: progress >= 100 ? AppColors.success : AppColors.secondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: progress / 100.0,
                              minHeight: 7,
                              backgroundColor: const Color(0xFFF1F5F9),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                progress >= 100 ? AppColors.success : AppColors.secondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmployeeMenuTile({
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
}

