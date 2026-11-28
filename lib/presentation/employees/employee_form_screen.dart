import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../business_logic/controllers/employee_controller.dart';
import '../../data/models/employee_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';

class EmployeeFormScreen extends StatefulWidget {
  final EmployeeModel? initialEmployee;

  const EmployeeFormScreen({super.key, this.initialEmployee});

  @override
  State<EmployeeFormScreen> createState() => _EmployeeFormScreenState();
}

class _EmployeeFormScreenState extends State<EmployeeFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _nipController;
  late TextEditingController _emailController;
  late TextEditingController _positionController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;

  String _selectedDepartment = AppConstants.departments[1]; // 'Teknologi & Informasi'
  String _selectedStatus = 'Aktif';
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.initialEmployee != null;

    final emp = widget.initialEmployee;
    _nameController = TextEditingController(text: emp?.name ?? '');
    _nipController = TextEditingController(text: emp?.nip ?? 'EMP-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}');
    _emailController = TextEditingController(text: emp?.email ?? '');
    _positionController = TextEditingController(text: emp?.position ?? '');
    _phoneController = TextEditingController(text: emp?.phone ?? '+62 8');
    _addressController = TextEditingController(text: emp?.address ?? '');

    if (emp != null && AppConstants.departments.contains(emp.department)) {
      _selectedDepartment = emp.department;
    }
    if (emp != null) {
      _selectedStatus = emp.status;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nipController.dispose();
    _emailController.dispose();
    _positionController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    final empCtrl = Provider.of<EmployeeController>(context, listen: false);

    if (_isEditing) {
      final updated = widget.initialEmployee!.copyWith(
        name: _nameController.text.trim(),
        nip: _nipController.text.trim(),
        email: _emailController.text.trim(),
        position: _positionController.text.trim(),
        department: _selectedDepartment,
        status: _selectedStatus,
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
      );
      await empCtrl.updateEmployee(updated);
    } else {
      final newEmp = EmployeeModel(
        id: 'EMP-${DateTime.now().millisecondsSinceEpoch}',
        nip: _nipController.text.trim(),
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        position: _positionController.text.trim(),
        department: _selectedDepartment,
        managerId: 'USR-002',
        status: _selectedStatus,
        joinDate: '01 Nov 2026',
        avatarUrl: '',
        performanceScore: 80.0,
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
      );
      await empCtrl.addEmployee(newEmp);
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isEditing ? 'Data karyawan berhasil diperbarui' : 'Karyawan baru berhasil ditambahkan'),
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
        title: Text(_isEditing ? 'Edit Data Karyawan' : 'Tambah Karyawan Baru'),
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
                    label: 'Nama Lengkap Karyawan *',
                    hint: 'Masukkan nama lengkap beserta gelar',
                    prefixIcon: const Icon(Icons.person_outline, size: 20, color: AppColors.textMuted),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Nama wajib diisi' : null,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: _nipController,
                          label: 'NIP / ID Karyawan *',
                          hint: 'EMP-001',
                          prefixIcon: const Icon(Icons.badge_outlined, size: 20, color: AppColors.textMuted),
                          validator: (v) => v == null || v.trim().isEmpty ? 'NIP wajib diisi' : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Status Karyawan',
                              style: AppTextStyles.bodyMedium.copyWith(fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 7),
                            DropdownButtonFormField<String>(
                              value: _selectedStatus,
                              items: const [
                                DropdownMenuItem(value: 'Aktif', child: Text('Aktif')),
                                DropdownMenuItem(value: 'Cuti', child: Text('Cuti')),
                                DropdownMenuItem(value: 'Nonaktif', child: Text('Nonaktif')),
                              ],
                              onChanged: (val) {
                                if (val != null) setState(() => _selectedStatus = val);
                              },
                              decoration: const InputDecoration(
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 15),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _emailController,
                    label: 'Alamat Email Perusahaan *',
                    hint: 'nama@hris.com',
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: const Icon(Icons.email_outlined, size: 20, color: AppColors.textMuted),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Email wajib diisi';
                      if (!v.contains('@')) return 'Format email tidak valid';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _positionController,
                    label: 'Jabatan / Posisi Kerja *',
                    hint: 'contoh: Senior Software Engineer',
                    prefixIcon: const Icon(Icons.work_outline, size: 20, color: AppColors.textMuted),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Jabatan wajib diisi' : null,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Departemen / Divisi *',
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
                      if (val != null) setState(() => _selectedDepartment = val);
                    },
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _phoneController,
                    label: 'Nomor Telepon / WhatsApp',
                    hint: '+62 812-xxxx-xxxx',
                    keyboardType: TextInputType.phone,
                    prefixIcon: const Icon(Icons.phone_outlined, size: 20, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _addressController,
                    label: 'Alamat Domisili',
                    hint: 'Masukkan alamat tempat tinggal',
                    maxLines: 2,
                    prefixIcon: const Icon(Icons.home_outlined, size: 20, color: AppColors.textMuted),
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
                          text: _isEditing ? 'Simpan Perubahan' : 'Tambah Karyawan',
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

