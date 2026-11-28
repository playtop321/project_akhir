import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../business_logic/controllers/kpi_controller.dart';
import '../../business_logic/controllers/employee_controller.dart';
import '../../business_logic/controllers/cycle_controller.dart';
import '../../data/models/kpi_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';

class KPIFormScreen extends StatefulWidget {
  final KPIModel? initialKPI;

  const KPIFormScreen({super.key, this.initialKPI});

  @override
  State<KPIFormScreen> createState() => _KPIFormScreenState();
}

class _KPIFormScreenState extends State<KPIFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _targetController;
  late TextEditingController _unitController;
  late TextEditingController _weightController;
  late TextEditingController _dueDateController;

  String _selectedDepartment = AppConstants.departments[1]; // 'Teknologi & Informasi'
  String _selectedStatus = 'Belum Dimulai';
  String? _selectedEmployeeId;
  String? _selectedCycleId;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.initialKPI != null;

    final k = widget.initialKPI;
    _titleController = TextEditingController(text: k?.title ?? '');
    _descriptionController = TextEditingController(text: k?.description ?? '');
    _targetController = TextEditingController(text: k != null ? '${k.targetValue}' : '100');
    _unitController = TextEditingController(text: k?.unit ?? '%');
    _weightController = TextEditingController(text: k != null ? '${k.weight}' : '25');
    _dueDateController = TextEditingController(text: k?.dueDate ?? '30 Jun 2026');

    if (k != null) {
      _selectedDepartment = k.department;
      _selectedStatus = k.status;
      _selectedEmployeeId = k.assignedToEmployeeId;
      _selectedCycleId = k.cycleId;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _targetController.dispose();
    _unitController.dispose();
    _weightController.dispose();
    _dueDateController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    final kpiCtrl = Provider.of<KPIController>(context, listen: false);
    final empCtrl = Provider.of<EmployeeController>(context, listen: false);
    final cycleCtrl = Provider.of<CycleController>(context, listen: false);

    final assignedEmp = empCtrl.getEmployeeById(_selectedEmployeeId ?? '') ??
        empCtrl.employees.firstWhere((e) => e.department == _selectedDepartment, orElse: () => empCtrl.employees.first);

    final activeCycle = cycleCtrl.activeCycle;
    final cycleName = activeCycle?.name ?? 'Siklus Semester 1 2026';
    final cycleId = _selectedCycleId ?? (activeCycle?.id ?? 'CYC-2026-S1');

    final targetVal = double.tryParse(_targetController.text) ?? 100.0;
    final weightVal = double.tryParse(_weightController.text) ?? 20.0;

    if (_isEditing) {
      final updated = widget.initialKPI!.copyWith(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        targetValue: targetVal,
        unit: _unitController.text.trim(),
        weight: weightVal,
        department: _selectedDepartment,
        status: _selectedStatus,
        assignedToEmployeeId: assignedEmp.id,
        assignedToName: assignedEmp.name,
        assignedToPosition: assignedEmp.position,
        cycleId: cycleId,
        cycleName: cycleName,
        dueDate: _dueDateController.text.trim(),
      );
      await kpiCtrl.updateKPI(updated);
    } else {
      final newKPI = KPIModel(
        id: 'KPI-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        targetValue: targetVal,
        currentValue: 0.0,
        unit: _unitController.text.trim(),
        weight: weightVal,
        cycleId: cycleId,
        cycleName: cycleName,
        department: _selectedDepartment,
        assignedToEmployeeId: assignedEmp.id,
        assignedToName: assignedEmp.name,
        assignedToPosition: assignedEmp.position,
        status: _selectedStatus,
        dueDate: _dueDateController.text.trim(),
      );
      await kpiCtrl.addKPI(newKPI);
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isEditing ? 'KPI berhasil diperbarui' : 'KPI baru berhasil ditambahkan'),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final empCtrl = Provider.of<EmployeeController>(context);
    final cycleCtrl = Provider.of<CycleController>(context);

    final eligibleEmployees = empCtrl.employees
        .where((e) => e.department == _selectedDepartment)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Indikator KPI' : 'Tambah Indikator KPI'),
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
                  CustomTextField(
                    controller: _titleController,
                    label: 'Nama Indikator KPI *',
                    hint: 'contoh: Pengembangan Fitur Mobile HRIS',
                    prefixIcon: const Icon(Icons.title, size: 20, color: AppColors.textMuted),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Nama KPI wajib diisi' : null,
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _descriptionController,
                    label: 'Deskripsi & Target Spesifik *',
                    hint: 'Jelaskan tujuan dan kriteria keberhasilan indikator ini',
                    maxLines: 3,
                    prefixIcon: const Icon(Icons.description_outlined, size: 20, color: AppColors.textMuted),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Deskripsi wajib diisi' : null,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: _targetController,
                          label: 'Nilai Target *',
                          hint: '100',
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          prefixIcon: const Icon(Icons.track_changes, size: 20, color: AppColors.textMuted),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Target wajib diisi';
                            if (double.tryParse(v) == null) return 'Harus angka';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          controller: _unitController,
                          label: 'Satuan Ukuran *',
                          hint: '%, Sesi, Modul, dll',
                          prefixIcon: const Icon(Icons.straighten_outlined, size: 20, color: AppColors.textMuted),
                          validator: (v) => v == null || v.trim().isEmpty ? 'Satuan wajib' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: _weightController,
                          label: 'Bobot Penilaian (%) *',
                          hint: '25',
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          prefixIcon: const Icon(Icons.pie_chart_outline, size: 20, color: AppColors.textMuted),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Bobot wajib diisi';
                            final num = double.tryParse(v);
                            if (num == null || num <= 0 || num > 100) return '1 - 100%';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          controller: _dueDateController,
                          label: 'Batas Tenggat *',
                          hint: '30 Jun 2026',
                          prefixIcon: const Icon(Icons.calendar_today_outlined, size: 20, color: AppColors.textMuted),
                          validator: (v) => v == null || v.trim().isEmpty ? 'Tenggat wajib' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Departemen *',
                    style: AppTextStyles.bodyMedium.copyWith(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 7),
                  DropdownButtonFormField<String>(
                    value: _selectedDepartment,
                    items: AppConstants.departments
                        .where((d) => d != 'Semua Departemen')
                        .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _selectedDepartment = val;
                          _selectedEmployeeId = null;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Karyawan Penanggung Jawab (PIC) *',
                    style: AppTextStyles.bodyMedium.copyWith(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 7),
                  DropdownButtonFormField<String>(
                    value: _selectedEmployeeId ?? (eligibleEmployees.isNotEmpty ? eligibleEmployees.first.id : null),
                    items: eligibleEmployees.map((e) {
                      return DropdownMenuItem(
                        value: e.id,
                        child: Text('${e.name} (${e.position})'),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedEmployeeId = val);
                    },
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 15),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Periode Siklus',
                              style: AppTextStyles.bodyMedium.copyWith(fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 7),
                            DropdownButtonFormField<String>(
                              value: _selectedCycleId ?? (cycleCtrl.activeCycle?.id ?? 'CYC-2026-S1'),
                              items: cycleCtrl.cycles.map((c) {
                                return DropdownMenuItem(
                                  value: c.id,
                                  child: Text(c.name),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => _selectedCycleId = val);
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Status Indikator',
                              style: AppTextStyles.bodyMedium.copyWith(fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 7),
                            DropdownButtonFormField<String>(
                              value: _selectedStatus,
                              items: AppConstants.kpiStatuses.map((st) {
                                return DropdownMenuItem(value: st, child: Text(st));
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => _selectedStatus = val);
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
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
                          text: _isEditing ? 'Simpan Perubahan' : 'Buat Indikator KPI',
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

