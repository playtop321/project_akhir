import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../business_logic/controllers/cycle_controller.dart';
import '../../data/models/assessment_cycle_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/routes/app_routes.dart';
import '../../core/widgets/custom_card.dart';
import '../../core/widgets/custom_badge.dart';

class AssessmentCycleScreen extends StatelessWidget {
  const AssessmentCycleScreen({super.key});

  void _showDeleteConfirmation(BuildContext context, AssessmentCycleModel cycle) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Siklus Penilaian'),
        content: Text('Apakah Anda yakin ingin menghapus siklus "${cycle.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () async {
              Navigator.pop(ctx);
              final cycleCtrl = Provider.of<CycleController>(context, listen: false);
              await cycleCtrl.deleteCycle(cycle.id);
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cycleCtrl = Provider.of<CycleController>(context);
    final cycles = cycleCtrl.cycles;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Kalibrasi & Siklus Penilaian'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: AppColors.primary),
            tooltip: 'Tambah Siklus',
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.cycleForm);
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Siklus'),
        onPressed: () {
          Navigator.pushNamed(context, AppRoutes.cycleForm);
        },
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 80),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info Header Banner
            CustomCard(
              color: const Color(0xFFF0FDF4),
              border: Border.all(color: AppColors.success.withOpacity(0.3)),
              child: Row(
                children: [
                  const Icon(Icons.published_with_changes_rounded, color: AppColors.success, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Siklus Evaluasi Kinerja Perusahaan',
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF14532D),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Siklus aktif menjadi acuan utama pengisian progres dan pengajuan evaluasi karyawan secara serentak.',
                          style: AppTextStyles.caption.copyWith(color: const Color(0xFF166534)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Daftar Periode Penilaian', style: AppTextStyles.heading3),
                Text(
                  '${cycles.length} Siklus',
                  style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 12),

            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: cycles.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final cycle = cycles[index];
                final isActive = cycle.status == 'Aktif';

                return CustomCard(
                  padding: const EdgeInsets.all(16),
                  border: isActive ? Border.all(color: AppColors.secondary, width: 1.5) : null,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                if (isActive)
                                  const Padding(
                                    padding: EdgeInsets.only(right: 6),
                                    child: Icon(Icons.stars_rounded, size: 18, color: AppColors.secondary),
                                  ),
                                Expanded(
                                  child: Text(
                                    cycle.name,
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          CustomBadge.status(cycle.status),
                        ],
                      ),
                      if (cycle.description.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          cycle.description,
                          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                      const Divider(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.date_range_outlined, size: 16, color: AppColors.textMuted),
                              const SizedBox(width: 6),
                              Text(
                                '${cycle.startDate}  s/d  ${cycle.endDate}',
                                style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.secondary),
                                tooltip: 'Edit Periode',
                                constraints: const BoxConstraints(),
                                padding: const EdgeInsets.all(4),
                                onPressed: () {
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.cycleForm,
                                    arguments: cycle,
                                  );
                                },
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.danger),
                                tooltip: 'Hapus Periode',
                                constraints: const BoxConstraints(),
                                padding: const EdgeInsets.all(4),
                                onPressed: () => _showDeleteConfirmation(context, cycle),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Toggle active button
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isActive ? 'Status: Sedang Aktif' : 'Status: Tidak Aktif',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isActive ? AppColors.success : AppColors.textMuted,
                            ),
                          ),
                          Switch(
                            value: isActive,
                            activeColor: AppColors.secondary,
                            onChanged: (val) async {
                              if (val) {
                                await cycleCtrl.setActiveCycle(cycle.id);
                              } else {
                                await cycleCtrl.updateCycle(cycle.copyWith(status: 'Selesai'));
                              }
                            },
                          ),
                        ],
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

