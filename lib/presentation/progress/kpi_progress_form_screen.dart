import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../business_logic/controllers/auth_controller.dart';
import '../../business_logic/controllers/kpi_controller.dart';
import '../../business_logic/services/notification_service.dart';
import '../../data/models/user_model.dart';
import '../../data/models/kpi_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';

class KPIProgressFormScreen extends StatefulWidget {
  final KPIModel? preselectedKPI;

  const KPIProgressFormScreen({super.key, this.preselectedKPI});

  @override
  State<KPIProgressFormScreen> createState() => _KPIProgressFormScreenState();
}

class _KPIProgressFormScreenState extends State<KPIProgressFormScreen> {
  final _formKey = GlobalKey<FormState>();

  KPIModel? _selectedKPI;
  final _valueController = TextEditingController();
  final _notesController = TextEditingController();
  final _dateController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedKPI = widget.preselectedKPI;
    if (_selectedKPI != null) {
      _valueController.text = '${_selectedKPI!.currentValue}';
    }
    _dateController.text = DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now());
  }

  @override
  void dispose() {
    _valueController.dispose();
    _notesController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
    );

    if (pickedDate != null && mounted) {
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(now),
      );

      if (pickedTime != null && mounted) {
        final combined = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          pickedTime.hour,
          pickedTime.minute,
        );
        setState(() {
          _dateController.text = DateFormat('yyyy-MM-dd HH:mm').format(combined);
        });
      }
    }
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedKPI == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih KPI yang ingin diperbarui.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    final kpiCtrl = Provider.of<KPIController>(context, listen: false);
    final auth = Provider.of<AuthController>(context, listen: false);
    final notif = Provider.of<NotificationService>(context, listen: false);

    final newValue = double.parse(_valueController.text);
    final user = auth.currentUser;

    await kpiCtrl.recordProgress(
      kpi: _selectedKPI!,
      newValue: newValue,
      notes: _notesController.text.trim(),
      employeeId: user?.id ?? 'EMP-001',
      employeeName: user?.name ?? 'Ahmad Rizki',
      formattedDate: _dateController.text,
    );

    notif.addNotification(
      title: 'Pembaruan Progres Disimpan',
      message: 'Progres "${_selectedKPI!.title}" telah diperbarui menjadi $newValue ${_selectedKPI!.unit}.',
      type: 'info',
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
              child: Text('Progres "${_selectedKPI!.title}" berhasil diperbarui ke $newValue ${_selectedKPI!.unit}'),
            ),
          ],
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final kpiCtrl = Provider.of<KPIController>(context);
    final auth = Provider.of<AuthController>(context);

    // List of KPIs available for selection (current employee's or all if HRD)
    final user = auth.currentUser;
    List<KPIModel> availableKPIs;
    if (user?.role == UserRole.hrd) {
      availableKPIs = kpiCtrl.kpis;
    } else if (user?.role == UserRole.manager) {
      availableKPIs = kpiCtrl.kpis.where((k) => k.department == user?.department).toList();
    } else {
      availableKPIs = kpiCtrl.getEmployeeKPIs('EMP-001');
    }

    // Default select first if none selected
    if (_selectedKPI == null && availableKPIs.isNotEmpty) {
      _selectedKPI = availableKPIs.first;
      _valueController.text = '${_selectedKPI!.currentValue}';
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Update Progres KPI'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pilih Indikator KPI *',
                    style: AppTextStyles.bodyMedium.copyWith(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 7),
                  DropdownButtonFormField<String>(
                    value: _selectedKPI?.id,
                    isExpanded: true,
                    items: availableKPIs.map((k) {
                      return DropdownMenuItem(
                        value: k.id,
                        child: Text(
                          '${k.title} (${k.currentValue}/${k.targetValue} ${k.unit})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _selectedKPI = availableKPIs.firstWhere((k) => k.id == val);
                          _valueController.text = '${_selectedKPI!.currentValue}';
                        });
                      }
                    },
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    ),
                  ),
                  if (_selectedKPI != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Target: ${_selectedKPI!.targetValue} ${_selectedKPI!.unit}', style: AppTextStyles.caption),
                              Text('Bobot: ${_selectedKPI!.weight.toInt()}%', style: AppTextStyles.caption),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _selectedKPI!.description,
                            style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  CustomTextField(
                    controller: _valueController,
                    label: 'Nilai Capaian Baru (${_selectedKPI?.unit ?? '%'}) *',
                    hint: 'Masukkan angka capaian terbaru',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    prefixIcon: const Icon(Icons.speed, size: 20, color: AppColors.textMuted),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Nilai capaian wajib diisi';
                      final num = double.tryParse(v);
                      if (num == null) return 'Harus berupa angka valid';
                      if (num < 0) return 'Nilai tidak boleh negatif';
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),
                  CustomTextField(
                    controller: _dateController,
                    label: 'Tanggal Pembaruan *',
                    hint: 'Pilih tanggal & waktu',
                    readOnly: true,
                    onTap: _selectDate,
                    prefixIcon: const Icon(Icons.calendar_today_outlined, size: 20, color: AppColors.textMuted),
                    suffixIcon: const Icon(Icons.arrow_drop_down, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 18),
                  CustomTextField(
                    controller: _notesController,
                    label: 'Catatan & Bukti Pelaksanaan *',
                    hint: 'Jelaskan aktivitas atau tautan bukti hasil pekerjaan yang telah diselesaikan',
                    maxLines: 3,
                    prefixIcon: const Icon(Icons.edit_note_rounded, size: 20, color: AppColors.textMuted),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Catatan pembaruan wajib diisi';
                      return null;
                    },
                  ),
                  const SizedBox(height: 28),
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
                          text: 'Simpan Progres',
                          icon: Icons.check_circle_outline,
                          onPressed: _handleSave,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
