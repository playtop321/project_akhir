import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../business_logic/controllers/auth_controller.dart';
import '../../business_logic/controllers/kpi_controller.dart';
import '../../data/models/user_model.dart';
import '../../data/models/kpi_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/routes/app_routes.dart';
import '../../core/widgets/custom_card.dart';
import '../../core/widgets/custom_badge.dart';
import '../../core/widgets/custom_button.dart';

class KPIDetailScreen extends StatelessWidget {
  final KPIModel kpi;

  const KPIDetailScreen({super.key, required this.kpi});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthController>(context);
    final kpiCtrl = Provider.of<KPIController>(context);

    // Get live updated version if exists
    final currentKpi = kpiCtrl.kpis.firstWhere((k) => k.id == kpi.id, orElse: () => kpi);
    final progress = currentKpi.progressPercentage;
    final isHRD = auth.currentUser?.role == UserRole.hrd;

    final progressHistory = kpiCtrl.progressHistory
        .where((p) => p.kpiId == currentKpi.id)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detail Indikator KPI'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (isHRD)
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: AppColors.secondary),
              tooltip: 'Edit KPI',
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  AppRoutes.kpiForm,
                  arguments: currentKpi,
                );
              },
            ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: CustomButton(
          text: 'Perbarui Progres KPI',
          icon: Icons.edit_note_rounded,
          onPressed: () {
            Navigator.pushNamed(
              context,
              AppRoutes.progressForm,
              arguments: currentKpi,
            );
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Main Status & Title Card
            CustomCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.secondarySoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          currentKpi.cycleName,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.secondary,
                          ),
                        ),
                      ),
                      CustomBadge.status(currentKpi.status),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    currentKpi.title,
                    style: AppTextStyles.heading2.copyWith(fontSize: 18),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currentKpi.description,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                  const Divider(height: 28),

                  // Progress Bar & Realisasi
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Capaian Progres', style: AppTextStyles.caption),
                          const SizedBox(height: 2),
                          Text(
                            '${progress.toStringAsFixed(1)}%',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: progress >= 100 ? AppColors.success : AppColors.secondary,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('Realisasi / Target', style: AppTextStyles.caption),
                          const SizedBox(height: 2),
                          Text(
                            '${currentKpi.currentValue} / ${currentKpi.targetValue} ${currentKpi.unit}',
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: progress / 100.0,
                      minHeight: 10,
                      backgroundColor: const Color(0xFFF1F5F9),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        progress >= 100 ? AppColors.success : AppColors.secondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Metadata Grid
            CustomCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Detail Parameter Penilaian', style: AppTextStyles.heading3),
                  const SizedBox(height: 14),
                  _buildDetailItem(
                    icon: Icons.person_outline,
                    title: 'Penanggung Jawab (PIC)',
                    value: '${currentKpi.assignedToName} (${currentKpi.assignedToPosition})',
                  ),
                  const Divider(height: 18),
                  _buildDetailItem(
                    icon: Icons.apartment_rounded,
                    title: 'Departemen',
                    value: currentKpi.department,
                  ),
                  const Divider(height: 18),
                  _buildDetailItem(
                    icon: Icons.pie_chart_outline,
                    title: 'Bobot Penilaian',
                    value: '${currentKpi.weight.toInt()}% dari total evaluasi',
                  ),
                  const Divider(height: 18),
                  _buildDetailItem(
                    icon: Icons.event_available_outlined,
                    title: 'Batas Tenggat Waktu',
                    value: currentKpi.dueDate,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // History Log of Progress Updates
            Text('Riwayat Pembaruan Progres', style: AppTextStyles.heading3),
            const SizedBox(height: 10),
            if (progressHistory.isEmpty)
              const CustomCard(
                padding: EdgeInsets.all(20),
                child: Center(
                  child: Text('Belum ada log riwayat pembaruan untuk KPI ini.'),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: progressHistory.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final log = progressHistory[index];
                  return CustomCard(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: AppColors.secondarySoft,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.history_rounded, size: 16, color: AppColors.secondary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    log.employeeName,
                                    style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  Text(log.updatedAt, style: AppTextStyles.caption.copyWith(fontSize: 10)),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Capaian: ${log.previousValue} ➔ ${log.newValue} ${log.unit}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                  fontSize: 13,
                                ),
                              ),
                              if (log.notes.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  '"${log.notes}"',
                                  style: AppTextStyles.caption.copyWith(fontStyle: FontStyle.italic),
                                ),
                              ],
                            ],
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

  Widget _buildDetailItem({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.textMuted),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.caption),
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

