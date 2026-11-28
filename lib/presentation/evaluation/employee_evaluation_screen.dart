import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../business_logic/controllers/evaluation_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/routes/app_routes.dart';
import '../../core/widgets/custom_card.dart';
import '../../core/widgets/custom_badge.dart';
import '../../core/widgets/empty_state.dart';

class EmployeeEvaluationScreen extends StatelessWidget {
  const EmployeeEvaluationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final evalCtrl = Provider.of<EvaluationController>(context);
    const employeeId = 'EMP-001';
    final myEvaluations = evalCtrl.getEmployeeEvaluations(employeeId);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Evaluasi Kinerja Saya'),
        actions: [
          IconButton(
            icon: const Icon(Icons.post_add_rounded, color: AppColors.primary),
            tooltip: 'Ajukan Evaluasi Baru',
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.submitEvaluation);
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.send_rounded),
        label: const Text('Ajukan Evaluasi'),
        onPressed: () {
          Navigator.pushNamed(context, AppRoutes.submitEvaluation);
        },
      ),
      body: myEvaluations.isEmpty
          ? EmptyStateWidget(
              icon: Icons.assignment_outlined,
              title: 'Belum Ada Pengajuan',
              message: 'Anda belum mengajukan penilaian evaluasi kinerja untuk siklus ini.',
              buttonText: 'Ajukan Evaluasi Sekarang',
              onButtonPressed: () => Navigator.pushNamed(context, AppRoutes.submitEvaluation),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 90),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Info banner
                  CustomCard(
                    color: AppColors.secondarySoft,
                    border: Border.all(color: AppColors.secondary.withOpacity(0.3)),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, color: AppColors.secondary, size: 24),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            'Setelah diajukan, laporan kinerja Anda akan ditinjau langsung oleh Manager divisi untuk pemberian skor dan evaluasi akhir.',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.primary,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text('Riwayat Pengajuan Evaluasi', style: AppTextStyles.heading3),
                  const SizedBox(height: 12),

                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: myEvaluations.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final eval = myEvaluations[index];

                      return CustomCard(
                        padding: const EdgeInsets.all(16),
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.evaluationDetail,
                            arguments: eval,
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
                                    eval.cycleName,
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                                CustomBadge.status(eval.status),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Diajukan kepada: ${eval.managerName}',
                              style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Waktu Pengajuan: ${eval.submittedAt}',
                              style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
                            ),
                            const Divider(height: 20),
                            Text(
                              'Catatan Diri (Self Review):',
                              style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              eval.employeeNotes,
                              style: AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (eval.status == 'Disetujui' && eval.finalScore > 0) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.successLight,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Hasil Skor Final',
                                          style: TextStyle(fontSize: 11, color: AppColors.success),
                                        ),
                                        Text(
                                          '${eval.finalScore} / 100',
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.success,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        eval.grade,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.success,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.centerRight,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Lihat Detail Hasil',
                                    style: AppTextStyles.caption.copyWith(
                                      color: AppColors.secondary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right, size: 16, color: AppColors.secondary),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
    );
  }
}

