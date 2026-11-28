import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../business_logic/controllers/auth_controller.dart';
import '../../business_logic/controllers/kpi_controller.dart';
import '../../business_logic/controllers/cycle_controller.dart';
import '../../business_logic/controllers/evaluation_controller.dart';
import '../../business_logic/services/notification_service.dart';
import '../../data/models/evaluation_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/custom_card.dart';

class SubmitEvaluationScreen extends StatefulWidget {
  const SubmitEvaluationScreen({super.key});

  @override
  State<SubmitEvaluationScreen> createState() => _SubmitEvaluationScreenState();
}

class _SubmitEvaluationScreenState extends State<SubmitEvaluationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();

  String? _selectedCycleId;
  bool _isLoading = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final auth = Provider.of<AuthController>(context, listen: false);
    final cycleCtrl = Provider.of<CycleController>(context, listen: false);
    final kpiCtrl = Provider.of<KPIController>(context, listen: false);
    final evalCtrl = Provider.of<EvaluationController>(context, listen: false);
    final notif = Provider.of<NotificationService>(context, listen: false);

    final user = auth.currentUser;
    const employeeId = 'EMP-001';
    final activeCycle = cycleCtrl.activeCycle;
    final cycle = cycleCtrl.cycles.firstWhere(
      (c) => c.id == (_selectedCycleId ?? activeCycle?.id),
      orElse: () => activeCycle ?? cycleCtrl.cycles.first,
    );

    final myKpis = kpiCtrl.getEmployeeKPIs(employeeId);
    final now = DateTime.now();
    final formattedDate =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    final evaluation = EvaluationModel(
      id: 'EVL-${DateTime.now().millisecondsSinceEpoch}',
      cycleId: cycle.id,
      cycleName: cycle.name,
      employeeId: employeeId,
      employeeName: user?.name ?? 'Ahmad Rizki',
      employeePosition: user?.position ?? 'Senior Mobile Developer',
      employeeDepartment: user?.department ?? 'Teknologi & Informasi',
      managerId: 'USR-002',
      managerName: 'Budi Santoso, M.T.',
      employeeNotes: _notesController.text.trim(),
      managerNotes: '',
      finalScore: 0.0,
      status: 'Menunggu',
      submittedAt: formattedDate,
      kpiItems: myKpis.map((k) {
        final progress = (k.currentValue / k.targetValue).clamp(0.0, 1.0);
        final score = (progress * k.weight);
        return EvaluationKPIItem(
          kpiId: k.id,
          title: k.title,
          targetValue: k.targetValue,
          achievedValue: k.currentValue,
          unit: k.unit,
          weight: k.weight,
          score: double.parse(score.toStringAsFixed(1)),
        );
      }).toList(),
    );

    await evalCtrl.submitEvaluation(evaluation);

    notif.addNotification(
      title: 'Pengajuan Evaluasi Berhasil',
      message: 'Evaluasi untuk ${cycle.name} berhasil diajukan ke Manager Anda.',
      type: 'approval',
    );

    setState(() => _isLoading = false);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pengajuan evaluasi berhasil dikirim ke Manager.'),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final cycleCtrl = Provider.of<CycleController>(context);
    final kpiCtrl = Provider.of<KPIController>(context);

    const employeeId = 'EMP-001';
    final myKpis = kpiCtrl.getEmployeeKPIs(employeeId);
    final activeCycle = cycleCtrl.activeCycle;

    if (_selectedCycleId == null && activeCycle != null) {
      _selectedCycleId = activeCycle.id;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Pengajuan Evaluasi Kinerja'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info Box
                CustomCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pilih Periode Siklus Penilaian *',
                        style: AppTextStyles.bodyMedium.copyWith(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _selectedCycleId ?? (cycleCtrl.cycles.isNotEmpty ? cycleCtrl.cycles.first.id : null),
                        items: cycleCtrl.cycles.map((c) {
                          return DropdownMenuItem(
                            value: c.id,
                            child: Text('${c.name} (${c.status})'),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedCycleId = val);
                        },
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.person_pin, size: 16, color: AppColors.secondary),
                          const SizedBox(width: 6),
                          Text(
                            'Penilai: Budi Santoso, M.T. (Engineering Manager)',
                            style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Self Review Notes
                CustomCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Catatan Evaluasi Diri (Self-Assessment) *', style: AppTextStyles.heading3),
                      const SizedBox(height: 4),
                      Text(
                        'Jelaskan pencapaian utama, kontribusi proyek, kendala yang dihadapi, serta rencana peningkatan kinerja Anda.',
                        style: AppTextStyles.caption,
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        controller: _notesController,
                        hint: 'Tuliskan rangkuman capaian diri Anda di sini...',
                        maxLines: 4,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Catatan evaluasi diri wajib diisi';
                          if (v.trim().length < 15) return 'Tulis minimal 15 karakter untuk self-assessment';
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // KPI Snapshot to be submitted
                Text('Ringkasan KPI yang Diajukan (${myKpis.length})', style: AppTextStyles.heading3),
                const SizedBox(height: 10),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: myKpis.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final kpi = myKpis[index];
                    final progress = kpi.progressPercentage;

                    return CustomCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  kpi.title,
                                  style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Capaian: ${kpi.currentValue}/${kpi.targetValue} ${kpi.unit} • Bobot: ${kpi.weight.toInt()}%',
                                  style: AppTextStyles.caption,
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: progress >= 100 ? AppColors.successLight : AppColors.secondarySoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${progress.toStringAsFixed(0)}%',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: progress >= 100 ? AppColors.success : AppColors.secondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 28),

                // Submit & Cancel Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Batal'),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      flex: 2,
                      child: CustomButton(
                        text: 'Kirim Pengajuan',
                        isLoading: _isLoading,
                        icon: Icons.send_rounded,
                        onPressed: _handleSubmit,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

