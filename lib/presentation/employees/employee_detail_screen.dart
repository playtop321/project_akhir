import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../business_logic/controllers/auth_controller.dart';
import '../../business_logic/controllers/employee_controller.dart';
import '../../business_logic/controllers/kpi_controller.dart';
import '../../business_logic/controllers/evaluation_controller.dart';
import '../../data/models/user_model.dart';
import '../../data/models/employee_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/routes/app_routes.dart';
import '../../core/widgets/custom_card.dart';
import '../../core/widgets/custom_badge.dart';

class EmployeeDetailScreen extends StatelessWidget {
  final EmployeeModel employee;

  const EmployeeDetailScreen({super.key, required this.employee});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthController>(context);
    final empCtrl = Provider.of<EmployeeController>(context);
    final kpiCtrl = Provider.of<KPIController>(context);
    final evalCtrl = Provider.of<EvaluationController>(context);

    final currentEmp = empCtrl.getEmployeeById(employee.id) ?? employee;
    final isHRD = auth.currentUser?.role == UserRole.hrd;

    final assignedKPIs = kpiCtrl.getEmployeeKPIs(currentEmp.id);
    final evaluations = evalCtrl.getEmployeeEvaluations(currentEmp.id);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detail Informasi Karyawan'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (isHRD)
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: AppColors.secondary),
              tooltip: 'Edit Data',
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  AppRoutes.employeeForm,
                  arguments: currentEmp,
                );
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Header Card
            CustomCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 34,
                        backgroundColor: AppColors.primary,
                        child: Text(
                          currentEmp.name.substring(0, 1),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              currentEmp.name,
                              style: AppTextStyles.heading2.copyWith(fontSize: 18),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              currentEmp.position,
                              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.secondary),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${currentEmp.nip} • ${currentEmp.department}',
                              style: AppTextStyles.caption,
                            ),
                            const SizedBox(height: 8),
                            CustomBadge.status(currentEmp.status),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 28),
                  // Performance Quick Banner
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          Text('Skor Kinerja', style: AppTextStyles.caption),
                          const SizedBox(height: 4),
                          Text(
                            '${currentEmp.performanceScore}',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: AppColors.success,
                            ),
                          ),
                        ],
                      ),
                      Container(width: 1, height: 35, color: AppColors.divider),
                      Column(
                        children: [
                          Text('Total KPI', style: AppTextStyles.caption),
                          const SizedBox(height: 4),
                          Text(
                            '${assignedKPIs.length}',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      Container(width: 1, height: 35, color: AppColors.divider),
                      Column(
                        children: [
                          Text('KPI Selesai', style: AppTextStyles.caption),
                          const SizedBox(height: 4),
                          Text(
                            '${assignedKPIs.where((k) => k.status == 'Selesai').length}',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: AppColors.secondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Contact & Employment Info
            CustomCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Informasi Kontak & Kepegawaian', style: AppTextStyles.heading3),
                  const SizedBox(height: 14),
                  _buildInfoRow(Icons.email_outlined, 'Email Perusahaan', currentEmp.email),
                  const Divider(height: 18),
                  _buildInfoRow(Icons.phone_outlined, 'Telepon / WA', currentEmp.phone.isNotEmpty ? currentEmp.phone : '-'),
                  const Divider(height: 18),
                  _buildInfoRow(Icons.calendar_today_outlined, 'Tanggal Bergabung', currentEmp.joinDate),
                  const Divider(height: 18),
                  _buildInfoRow(Icons.home_outlined, 'Alamat Domisili', currentEmp.address.isNotEmpty ? currentEmp.address : '-'),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Assigned KPIs
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Daftar KPI Ditugaskan (${assignedKPIs.length})', style: AppTextStyles.heading3),
                if (isHRD)
                  TextButton.icon(
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Beri KPI'),
                    onPressed: () {
                      Navigator.pushNamed(context, AppRoutes.kpiForm);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (assignedKPIs.isEmpty)
              const CustomCard(
                padding: EdgeInsets.all(20),
                child: Center(
                  child: Text('Belum ada KPI yang ditugaskan ke karyawan ini.'),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: assignedKPIs.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final kpi = assignedKPIs[index];
                  final progress = kpi.progressPercentage;

                  return CustomCard(
                    padding: const EdgeInsets.all(14),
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
                                style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            CustomBadge.status(kpi.status),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Target: ${kpi.targetValue} ${kpi.unit} • Bobot: ${kpi.weight}%',
                          style: AppTextStyles.caption,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Realisasi: ${kpi.currentValue} ${kpi.unit}',
                              style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              '${progress.toStringAsFixed(0)}%',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: progress >= 100 ? AppColors.success : AppColors.secondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progress / 100.0,
                            minHeight: 6,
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
            const SizedBox(height: 20),

            // Evaluations History
            Text('Riwayat Evaluasi Kinerja', style: AppTextStyles.heading3),
            const SizedBox(height: 10),
            if (evaluations.isEmpty)
              const CustomCard(
                padding: EdgeInsets.all(20),
                child: Center(
                  child: Text('Belum ada riwayat pengajuan evaluasi.'),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: evaluations.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final eval = evaluations[index];
                  return CustomCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              eval.cycleName,
                              style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                            ),
                            CustomBadge.status(eval.status),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Diajukan pada: ${eval.submittedAt}',
                          style: AppTextStyles.caption,
                        ),
                        if (eval.finalScore > 0) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Skor Hasil: ${eval.finalScore} (${eval.grade})',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.success,
                            ),
                          ),
                        ],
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

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.textMuted),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextStyles.caption),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppTextStyles.bodyMedium.copyWith(fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
