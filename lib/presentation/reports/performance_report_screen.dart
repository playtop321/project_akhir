import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../business_logic/controllers/employee_controller.dart';
import '../../business_logic/controllers/kpi_controller.dart';
import '../../business_logic/controllers/evaluation_controller.dart';
import '../../business_logic/controllers/cycle_controller.dart';
import '../../business_logic/controllers/report_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/widgets/custom_card.dart';
import '../../core/widgets/custom_chart.dart';
import '../../core/widgets/stat_card.dart';

class PerformanceReportScreen extends StatelessWidget {
  const PerformanceReportScreen({super.key});

  void _showExportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.picture_as_pdf_outlined, color: AppColors.danger),
            SizedBox(width: 8),
            Text('Ekspor Laporan Kinerja'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pilih format laporan kinerja yang ingin diunduh:'),
            SizedBox(height: 14),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.picture_as_pdf, color: AppColors.danger),
              title: Text('Dokumen PDF Eksekutif'),
              subtitle: Text('Rangkuman performa lengkap dengan visual chart'),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.table_chart, color: AppColors.success),
              title: Text('Lembar Kerja Excel (.xlsx)'),
              subtitle: Text('Rekapitulasi data mentah KPI dan skor karyawan'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.download_rounded, size: 16),
            label: const Text('Unduh Sekarang'),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Row(
                    children: [
                      Icon(Icons.check_circle_outline, color: Colors.white),
                      SizedBox(width: 10),
                      Text('Laporan berhasil diekspor ke format PDF & Excel.'),
                    ],
                  ),
                  backgroundColor: AppColors.success,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final empCtrl = Provider.of<EmployeeController>(context);
    final kpiCtrl = Provider.of<KPIController>(context);
    final evalCtrl = Provider.of<EvaluationController>(context);
    final cycleCtrl = Provider.of<CycleController>(context);
    final reportCtrl = Provider.of<ReportController>(context);

    final rankedEmployees = reportCtrl.getRankedEmployees(empCtrl.employees);
    final gradeDist = reportCtrl.calculateGradeDistribution(empCtrl.employees);
    final deptPerformances = reportCtrl.calculateDepartmentPerformances(
      employees: empCtrl.employees,
      kpis: kpiCtrl.kpis,
    );
    final evalSummary = reportCtrl.getEvaluationSummary(evalCtrl.evaluations);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Laporan Kinerja Perusahaan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download_outlined, color: AppColors.primary),
            tooltip: 'Ekspor Laporan',
            onPressed: () => _showExportDialog(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Filter Options (Department & Cycle)
            CustomCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: reportCtrl.selectedDepartment,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Filter Departemen',
                            contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          ),
                          items: AppConstants.departments.map((d) {
                            return DropdownMenuItem(value: d, child: Text(d, style: const TextStyle(fontSize: 12)));
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) reportCtrl.setSelectedDepartment(val);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: reportCtrl.selectedCycle,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Filter Periode Siklus',
                            contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          ),
                          items: ['Semua Siklus', ...cycleCtrl.cycles.map((c) => c.name)].map((c) {
                            return DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 12)));
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) reportCtrl.setSelectedCycle(val);
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Top Stat Cards
            Text('Ringkasan Eksekutif', style: AppTextStyles.heading3),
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
                  title: 'Rata-Rata Skor KPI',
                  value: '${empCtrl.averageCompanyScore}',
                  subtitle: 'Skor Target >= 80.0',
                  icon: Icons.speed_rounded,
                  iconColor: AppColors.success,
                  iconBgColor: AppColors.successLight,
                ),
                StatCard(
                  title: 'KPI Selesai',
                  value: '${kpiCtrl.overallCompletionPercentage}%',
                  subtitle: '${kpiCtrl.totalCompletedKPIs} dari ${kpiCtrl.kpis.length} tercapai',
                  icon: Icons.task_alt,
                  iconColor: AppColors.secondary,
                  iconBgColor: AppColors.secondarySoft,
                ),
                StatCard(
                  title: 'Evaluasi Disetujui',
                  value: '${evalSummary['Disetujui']}',
                  subtitle: '${evalSummary['Menunggu']} menunggu approval',
                  icon: Icons.verified_rounded,
                  iconColor: AppColors.primary,
                  iconBgColor: const Color(0xFFECEFF5),
                ),
                StatCard(
                  title: 'Total Karyawan',
                  value: '${empCtrl.employees.length} Orang',
                  subtitle: 'Semua divisi terevaluasi',
                  icon: Icons.people_outline,
                  iconColor: AppColors.warning,
                  iconBgColor: AppColors.warningLight,
                ),
              ],
            ),
            const SizedBox(height: 22),

            // Department Average Scores Chart
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Perbandingan Performa Antar Departemen', style: AppTextStyles.heading3),
                  const SizedBox(height: 4),
                  Text('Rata-rata skor evaluasi semester berjalan', style: AppTextStyles.caption),
                  const SizedBox(height: 16),
                  CustomBarChart(
                    height: 170,
                    items: deptPerformances.map((d) {
                      return BarChartItem(
                        label: d.department.split(' ').first,
                        value: d.averageScore,
                        color: d.averageScore >= 85 ? AppColors.success : AppColors.secondary,
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Grade Distribution Breakdown
            CustomCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Distribusi Grade Kinerja', style: AppTextStyles.heading3),
                  const SizedBox(height: 4),
                  Text('Sebaran peringkat performa karyawan secara proporsional', style: AppTextStyles.caption),
                  const SizedBox(height: 16),
                  _buildGradeBar('Grade A (90 - 100)', gradeDist.gradeA, gradeDist.total, AppColors.success),
                  const SizedBox(height: 10),
                  _buildGradeBar('Grade B (80 - 89)', gradeDist.gradeB, gradeDist.total, AppColors.secondary),
                  const SizedBox(height: 10),
                  _buildGradeBar('Grade C (70 - 79)', gradeDist.gradeC, gradeDist.total, AppColors.warning),
                  const SizedBox(height: 10),
                  _buildGradeBar('Grade D (< 70)', gradeDist.gradeD, gradeDist.total, AppColors.danger),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Leaderboard / Ranked Employees List
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Peringkat Kinerja Karyawan', style: AppTextStyles.heading3),
                Text(
                  '${rankedEmployees.length} Karyawan',
                  style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: rankedEmployees.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final emp = rankedEmployees[index];

                return CustomCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: index < 3 ? AppColors.secondarySoft : const Color(0xFFF1F5F9),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '#${index + 1}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: index < 3 ? AppColors.secondary : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: AppColors.primary,
                        child: Text(
                          emp.name.substring(0, 1),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              emp.name,
                              style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              '${emp.position} • ${emp.department}',
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: emp.performanceScore >= 85 ? AppColors.successLight : AppColors.secondarySoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${emp.performanceScore}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: emp.performanceScore >= 85 ? AppColors.success : AppColors.secondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildGradeBar(String label, int count, int total, Color color) {
    final double percent = total > 0 ? (count / total) : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600)),
            Text(
              '$count orang (${(percent * 100).toStringAsFixed(0)}%)',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: percent,
            minHeight: 7,
            backgroundColor: const Color(0xFFF1F5F9),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

