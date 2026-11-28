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

class ManagerDashboardScreen extends StatelessWidget {
  final VoidCallback onNavigateToKPI;
  final VoidCallback onNavigateToEvaluations;

  const ManagerDashboardScreen({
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
    // Strict RBAC: Manager only sees team under their responsibility
    final teamMembers = empCtrl.getTeamEmployees(user?.id ?? 'USR-002');
    final teamMemberIds = teamMembers.map((e) => e.id).toList();
    final teamKPIs = kpiCtrl.getTeamKPIs(teamMemberIds);
    final pendingEvaluations = evalCtrl
        .getManagerEvaluations(user?.id ?? 'USR-002')
        .where((e) => e.status == 'Menunggu')
        .toList();

    // Calculate team average score
    final double teamAvgScore = teamMembers.isEmpty
        ? 0.0
        : double.parse((teamMembers.fold(0.0, (s, e) => s + e.performanceScore) / teamMembers.length).toStringAsFixed(1));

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
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: AppColors.secondary,
                          child: Text(
                            user?.name.substring(0, 1) ?? 'B',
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
                                Text('Selamat Datang,', style: AppTextStyles.bodySmall),
                                const SizedBox(width: 6),
                                const CustomBadge(
                                  text: 'Manager',
                                  backgroundColor: AppColors.secondarySoft,
                                  textColor: AppColors.secondary,
                                  fontSize: 10,
                                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                ),
                              ],
                            ),
                            Text(
                              user?.name ?? 'Budi Santoso, M.T.',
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

                // Quick Navigation Grid for Manager
                Row(
                  children: [
                    Expanded(
                      child: _buildManagerMenuTile(
                        title: 'Daftar Tim',
                        icon: Icons.groups_outlined,
                        color: AppColors.primary,
                        bgColor: const Color(0xFFECEFF5),
                        onTap: () {
                          Navigator.pushNamed(context, AppRoutes.employeeList);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildManagerMenuTile(
                        title: 'Tinjau Evaluasi',
                        icon: Icons.rate_review_outlined,
                        color: AppColors.secondary,
                        bgColor: AppColors.secondarySoft,
                        badgeCount: pendingEvaluations.length,
                        onTap: onNavigateToEvaluations,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _buildManagerMenuTile(
                        title: 'KPI Anggota',
                        icon: Icons.checklist_rounded,
                        color: AppColors.warning,
                        bgColor: AppColors.warningLight,
                        onTap: onNavigateToKPI,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildManagerMenuTile(
                        title: 'Hasil & Profil',
                        icon: Icons.account_circle_outlined,
                        color: AppColors.success,
                        bgColor: AppColors.successLight,
                        onTap: () {
                          Navigator.pushNamed(context, AppRoutes.profile);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // Stat Cards (Total Tim, Rata-rata Tim, Evaluasi Menunggu Approval)
                Text('Ringkasan Kinerja Tim', style: AppTextStyles.heading3),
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
                      title: 'Anggota Tim',
                      value: '${teamMembers.length} Orang',
                      subtitle: user?.department ?? 'Teknologi & Informasi',
                      icon: Icons.group_outlined,
                      iconColor: AppColors.primary,
                      iconBgColor: const Color(0xFFECEFF5),
                      onTap: () => Navigator.pushNamed(context, AppRoutes.employeeList),
                    ),
                    StatCard(
                      title: 'Rata-Rata Tim',
                      value: '$teamAvgScore',
                      subtitle: 'Grade A (Sangat Baik)',
                      icon: Icons.analytics_outlined,
                      iconColor: AppColors.success,
                      iconBgColor: AppColors.successLight,
                    ),
                    StatCard(
                      title: 'Pending Review',
                      value: '${pendingEvaluations.length}',
                      subtitle: 'Butuh penilaian manager',
                      icon: Icons.pending_actions_rounded,
                      iconColor: AppColors.warning,
                      iconBgColor: AppColors.warningLight,
                      onTap: onNavigateToEvaluations,
                    ),
                    StatCard(
                      title: 'KPI Dikelola',
                      value: '${teamKPIs.length}',
                      subtitle: '${teamKPIs.where((k) => k.status == 'Selesai').length} telah tercapai',
                      icon: Icons.task_alt_outlined,
                      iconColor: AppColors.secondary,
                      iconBgColor: AppColors.secondarySoft,
                      onTap: onNavigateToKPI,
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // Pending Evaluation Actions Banner
                if (pendingEvaluations.isNotEmpty) ...[
                  CustomCard(
                    color: const Color(0xFFFFFBEB),
                    border: Border.all(color: AppColors.warning.withOpacity(0.4)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.notifications_active_outlined, color: AppColors.warning, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'Pengajuan Evaluasi Menunggu (${pendingEvaluations.length})',
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF92400E),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Anggota tim Anda telah mengajukan laporan evaluasi kinerja. Silakan lakukan tinjauan dan berikan keputusan.',
                          style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF78350F)),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                          label: const Text('Buka Halaman Tinjau Evaluasi'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.warning,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          ),
                          onPressed: onNavigateToEvaluations,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                ],

                // Team Performance Chart
                CustomCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Grafik Skor Kinerja Anggota Tim', style: AppTextStyles.heading3),
                      const SizedBox(height: 4),
                      Text('Perbandingan capaian performa semester ini', style: AppTextStyles.caption),
                      const SizedBox(height: 16),
                      CustomBarChart(
                        height: 170,
                        items: teamMembers.map((emp) {
                          return BarChartItem(
                            label: emp.name.split(' ').first,
                            value: emp.performanceScore,
                            color: emp.performanceScore >= 90 ? AppColors.success : AppColors.secondary,
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Team Members List
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Daftar Anggota Tim Saya', style: AppTextStyles.heading3),
                    TextButton(
                      onPressed: () => Navigator.pushNamed(context, AppRoutes.employeeList),
                      child: const Text('Lihat Detail'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: teamMembers.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final emp = teamMembers[index];
                    final empKpis = kpiCtrl.getEmployeeKPIs(emp.id);
                    final completedKpis = empKpis.where((k) => k.status == 'Selesai').length;

                    return CustomCard(
                      padding: const EdgeInsets.all(14),
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.employeeDetail,
                          arguments: emp,
                        );
                      },
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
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
                                const SizedBox(height: 2),
                                Text(
                                  emp.position,
                                  style: AppTextStyles.caption,
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(Icons.check_circle, size: 13, color: AppColors.success),
                                    const SizedBox(width: 4),
                                    Text(
                                      '$completedKpis/${empKpis.length} KPI Selesai',
                                      style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w500),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.successLight,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '${emp.performanceScore}',
                                  style: const TextStyle(
                                    color: AppColors.success,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              CustomBadge.status(emp.status),
                            ],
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

  Widget _buildManagerMenuTile({
    required String title,
    required IconData icon,
    required Color color,
    required Color bgColor,
    required VoidCallback onTap,
    int badgeCount = 0,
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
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
                if (badgeCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.danger,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$badgeCount',
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

