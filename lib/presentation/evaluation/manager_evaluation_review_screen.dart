import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../business_logic/controllers/auth_controller.dart';
import '../../business_logic/controllers/evaluation_controller.dart';
import '../../business_logic/services/notification_service.dart';
import '../../data/models/evaluation_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/routes/app_routes.dart';
import '../../core/widgets/custom_card.dart';
import '../../core/widgets/custom_badge.dart';
import '../../core/widgets/empty_state.dart';

class ManagerEvaluationReviewScreen extends StatefulWidget {
  const ManagerEvaluationReviewScreen({super.key});

  @override
  State<ManagerEvaluationReviewScreen> createState() => _ManagerEvaluationReviewScreenState();
}

class _ManagerEvaluationReviewScreenState extends State<ManagerEvaluationReviewScreen> {
  String _selectedFilter = 'Semua';

  void _showDecisionDialog(BuildContext context, EvaluationModel eval, bool isApprove) {
    final scoreController = TextEditingController(text: isApprove ? '88.5' : '65.0');
    final notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isApprove ? 'Setujui Evaluasi Karyawan' : 'Tolak / Minta Revisi Evaluasi'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Karyawan: ${eval.employeeName} (${eval.employeePosition})',
                style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text('Siklus: ${eval.cycleName}', style: AppTextStyles.caption),
              const Divider(height: 20),
              if (isApprove) ...[
                Text(
                  'Skor Akhir (0 - 100) *',
                  style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: scoreController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    hintText: 'contoh: 88.5',
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                ),
                const SizedBox(height: 14),
              ],
              Text(
                isApprove ? 'Komentar & Catatan Manager' : 'Alasan Penolakan / Catatan Perbaikan *',
                style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: notesController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: isApprove
                      ? 'Berikan umpan balik positif atau arahan kinerja...'
                      : 'Jelaskan aspek KPI yang perlu dilengkapi kembali...',
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isApprove ? AppColors.success : AppColors.danger,
            ),
            onPressed: () async {
              final score = isApprove ? (double.tryParse(scoreController.text) ?? 85.0) : 0.0;
              final notes = notesController.text.trim();

              Navigator.pop(ctx);

              final evalCtrl = Provider.of<EvaluationController>(context, listen: false);
              final notif = Provider.of<NotificationService>(context, listen: false);

              await evalCtrl.reviewEvaluation(
                id: eval.id,
                status: isApprove ? 'Disetujui' : 'Ditolak',
                score: score,
                managerNotes: notes.isNotEmpty ? notes : (isApprove ? 'Evaluasi disetujui tanpa catatan.' : 'Evaluasi ditolak.'),
              );

              notif.addNotification(
                title: isApprove ? 'Evaluasi Disetujui' : 'Evaluasi Ditolak',
                message: 'Evaluasi ${eval.employeeName} untuk ${eval.cycleName} telah ${isApprove ? "disetujui" : "ditolak"}.',
                type: 'approval',
              );

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isApprove
                          ? 'Evaluasi "${eval.employeeName}" berhasil disetujui dengan skor $score'
                          : 'Evaluasi "${eval.employeeName}" telah ditolak',
                    ),
                    backgroundColor: isApprove ? AppColors.success : AppColors.danger,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            child: Text(isApprove ? 'Setujui' : 'Tolak'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthController>(context);
    final evalCtrl = Provider.of<EvaluationController>(context);

    final user = auth.currentUser;
    // Manager ID
    final managerId = user?.id ?? 'USR-002';
    final allManagerEvaluations = evalCtrl.getManagerEvaluations(managerId);

    final filtered = allManagerEvaluations.where((e) {
      if (_selectedFilter == 'Semua') return true;
      return e.status == _selectedFilter;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Tinjau Evaluasi Tim'),
      ),
      body: Column(
        children: [
          // Filter Chips Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: Colors.white,
            child: Row(
              children: ['Semua', 'Menunggu', 'Disetujui', 'Ditolak'].map((f) {
                final isSelected = _selectedFilter == f;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                      f,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: AppColors.primary,
                    backgroundColor: const Color(0xFFF1F5F9),
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    onSelected: (val) {
                      if (val) setState(() => _selectedFilter = f);
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          // Count Info
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${filtered.length} Pengajuan Evaluasi',
                  style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),

          // List View
          Expanded(
            child: filtered.isEmpty
                ? const EmptyStateWidget(
                    icon: Icons.assignment_turned_in_outlined,
                    title: 'Tidak Ada Evaluasi',
                    message: 'Tidak ada pengajuan evaluasi dalam status ini.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final eval = filtered[index];
                      final isPending = eval.status == 'Menunggu';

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
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 18,
                                      backgroundColor: AppColors.secondarySoft,
                                      child: Text(
                                        eval.employeeName.substring(0, 1),
                                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.secondary),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          eval.employeeName,
                                          style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                                        ),
                                        Text(
                                          eval.employeePosition,
                                          style: AppTextStyles.caption,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                CustomBadge.status(eval.status),
                              ],
                            ),
                            const Divider(height: 20),
                            Text(
                              'Periode: ${eval.cycleName}',
                              style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Diajukan: ${eval.submittedAt}',
                              style: AppTextStyles.caption,
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Catatan Anggota Tim:',
                                    style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    eval.employeeNotes,
                                    style: AppTextStyles.bodySmall,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            if (!isPending) ...[
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Skor Diberikan: ${eval.finalScore} / 100',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.success,
                                    ),
                                  ),
                                  Text(
                                    'Grade: ${eval.grade.split(' ').first}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 14),

                            // Decision Action Buttons if Pending
                            if (isPending)
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      icon: const Icon(Icons.close_rounded, size: 16, color: AppColors.danger),
                                      label: const Text('Tolak', style: TextStyle(color: AppColors.danger)),
                                      style: OutlinedButton.styleFrom(
                                        side: const BorderSide(color: AppColors.danger),
                                        padding: const EdgeInsets.symmetric(vertical: 10),
                                      ),
                                      onPressed: () => _showDecisionDialog(context, eval, false),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      icon: const Icon(Icons.check_rounded, size: 16),
                                      label: const Text('Setujui'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.success,
                                        padding: const EdgeInsets.symmetric(vertical: 10),
                                      ),
                                      onPressed: () => _showDecisionDialog(context, eval, true),
                                    ),
                                  ),
                                ],
                              )
                            else
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  icon: const Icon(Icons.remove_red_eye_outlined, size: 16),
                                  label: const Text('Lihat Detail Penilaian'),
                                  onPressed: () {
                                    Navigator.pushNamed(
                                      context,
                                      AppRoutes.evaluationDetail,
                                      arguments: eval,
                                    );
                                  },
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

