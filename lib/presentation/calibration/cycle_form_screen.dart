import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../business_logic/controllers/cycle_controller.dart';
import '../../data/models/assessment_cycle_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';

class CycleFormScreen extends StatefulWidget {
  final AssessmentCycleModel? initialCycle;

  const CycleFormScreen({super.key, this.initialCycle});

  @override
  State<CycleFormScreen> createState() => _CycleFormScreenState();
}

class _CycleFormScreenState extends State<CycleFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _startDateController;
  late TextEditingController _endDateController;
  late TextEditingController _descController;
  String _selectedStatus = 'Draft';
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.initialCycle != null;

    final c = widget.initialCycle;
    _nameController = TextEditingController(text: c?.name ?? '');
    _startDateController = TextEditingController(text: c?.startDate ?? DateFormat('yyyy-MM-dd').format(DateTime.now()));
    _endDateController = TextEditingController(text: c?.endDate ?? DateFormat('yyyy-MM-dd').format(DateTime.now().add(const Duration(days: 90))));
    _descController = TextEditingController(text: c?.description ?? '');

    if (c != null) {
      _selectedStatus = c.status;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        controller.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    final cycleCtrl = Provider.of<CycleController>(context, listen: false);

    if (_isEditing) {
      final updated = widget.initialCycle!.copyWith(
        name: _nameController.text.trim(),
        startDate: _startDateController.text.trim(),
        endDate: _endDateController.text.trim(),
        status: _selectedStatus,
        description: _descController.text.trim(),
      );
      await cycleCtrl.updateCycle(updated);
    } else {
      final newCycle = AssessmentCycleModel(
        id: 'CYC-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
        name: _nameController.text.trim(),
        startDate: _startDateController.text.trim(),
        endDate: _endDateController.text.trim(),
        status: _selectedStatus,
        description: _descController.text.trim(),
      );
      await cycleCtrl.addCycle(newCycle);
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isEditing ? 'Siklus berhasil diperbarui' : 'Siklus baru berhasil ditambahkan'),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Siklus Penilaian' : 'Tambah Siklus Penilaian'),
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
                    controller: _nameController,
                    label: 'Nama Siklus Penilaian *',
                    hint: 'contoh: Siklus Semester 2 2026',
                    prefixIcon: const Icon(Icons.calendar_month, size: 20, color: AppColors.textMuted),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Nama siklus wajib diisi' : null,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: _startDateController,
                          label: 'Tanggal Mulai *',
                          readOnly: true,
                          onTap: () => _pickDate(_startDateController),
                          prefixIcon: const Icon(Icons.date_range, size: 20, color: AppColors.textMuted),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          controller: _endDateController,
                          label: 'Tanggal Selesai *',
                          readOnly: true,
                          onTap: () => _pickDate(_endDateController),
                          prefixIcon: const Icon(Icons.event, size: 20, color: AppColors.textMuted),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Status Siklus *',
                    style: AppTextStyles.bodyMedium.copyWith(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 7),
                  DropdownButtonFormField<String>(
                    value: _selectedStatus,
                    items: const [
                      DropdownMenuItem(value: 'Aktif', child: Text('Aktif (Sebagai Siklus Berjalan)')),
                      DropdownMenuItem(value: 'Draft', child: Text('Draft (Belum Dibuka)')),
                      DropdownMenuItem(value: 'Selesai', child: Text('Selesai (Arsip Laporan)')),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedStatus = val);
                    },
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _descController,
                    label: 'Deskripsi & Tujuan Siklus',
                    hint: 'Jelaskan fokus strategis atau panduan evaluasi pada siklus ini',
                    maxLines: 3,
                    prefixIcon: const Icon(Icons.notes_rounded, size: 20, color: AppColors.textMuted),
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
                          text: _isEditing ? 'Simpan Perubahan' : 'Buat Siklus',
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

