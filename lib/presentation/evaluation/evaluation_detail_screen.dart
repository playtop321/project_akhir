import 'package:flutter/material.dart';
import '../../data/models/evaluation_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/widgets/custom_card.dart';
import '../../core/widgets/custom_badge.dart';

class EvaluationDetailScreen extends StatelessWidget {
  final EvaluationModel evaluation;

  const EvaluationDetailScreen({super.key, required this.evaluation});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detail Hasil Evaluasi Kinerja'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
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
                          evaluation.cycleName,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.secondary,
                          ),
                        ),
                      ),
                      CustomBadge.status(evaluation.status),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    evaluation.employeeName,
                    style: AppTextStyles.heading2,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${evaluation.employeePosition} • ${evaluation.employeeDepartment}',
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Penilai / Manager', style: AppTextStyles.caption),
                          const SizedBox(height: 2),
                          Text(
                            evaluation.managerName,
                            style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('Waktu Pengajuan', style: AppTextStyles.caption),
                          const SizedBox(height: 2),
                          Text(
                            evaluation.submittedAt,
                            style: AppTextStyles.bodyMedium.copyWith(fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Final Score Hero Card (if reviewed)
            if (evaluation.status == 'Disetujui' && evaluation.finalScore > 0) ...[
              CustomCard(
                color: AppColors.primary,
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${evaluation.finalScore.toInt()}',
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SKOR AKHIR EVALUASI',
                            style: AppTextStyles.caption.copyWith(
                              color: Colors.white.withOpacity(0.8),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            evaluation.grade,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (evaluation.reviewedAt.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Disetujui pada: ${evaluation.reviewedAt}',
                              style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 11),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Self Assessment Notes
            CustomCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.person_pin_outlined, size: 18, color: AppColors.secondary),
                      const SizedBox(width: 8),
                      Text('Catatan Diri Karyawan (Self-Assessment)', style: AppTextStyles.heading3),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    evaluation.employeeNotes,
                    style: AppTextStyles.body.copyWith(height: 1.45),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Manager Comments (if any)
            if (evaluation.managerNotes.isNotEmpty) ...[
              CustomCard(
                padding: const EdgeInsets.all(18),
                color: const Color(0xFFF0FDF4),
                border: Border.all(color: AppColors.success.withOpacity(0.3)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.rate_review_outlined, size: 18, color: AppColors.success),
                        const SizedBox(width: 8),
                        Text('Umpan Balik Manager', style: AppTextStyles.heading3.copyWith(color: const Color(0xFF166534))),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      evaluation.managerNotes,
                      style: AppTextStyles.body.copyWith(color: const Color(0xFF14532D), height: 1.45),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Breakdown of Individual KPIs
            Text('Rincian Capaian Indikator KPI (${evaluation.kpiItems.length})', style: AppTextStyles.heading3),
            const SizedBox(height: 10),
            if (evaluation.kpiItems.isEmpty)
              const CustomCard(
                padding: EdgeInsets.all(16),
                child: Center(child: Text('Tidak ada rincian item KPI.')),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: evaluation.kpiItems.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final item = evaluation.kpiItems[index];
                  final percent = item.targetValue > 0 ? (item.achievedValue / item.targetValue * 100) : 0.0;

                  return CustomCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                item.title,
                                style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Bobot ${item.weight.toInt()}%',
                                style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Target: ${item.targetValue} ${item.unit}  •  Capaian: ${item.achievedValue} ${item.unit}',
                              style: AppTextStyles.caption,
                            ),
                            Text(
                              '${percent.toStringAsFixed(0)}%',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: percent >= 100 ? AppColors.success : AppColors.secondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: (percent / 100.0).clamp(0.0, 1.0),
                            minHeight: 6,
                            backgroundColor: const Color(0xFFF1F5F9),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              percent >= 100 ? AppColors.success : AppColors.secondary,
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
}

