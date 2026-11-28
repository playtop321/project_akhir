import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../business_logic/controllers/auth_controller.dart';
import '../../business_logic/controllers/employee_controller.dart';
import '../../data/models/user_model.dart';
import '../../data/models/employee_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/routes/app_routes.dart';
import '../../core/widgets/custom_card.dart';
import '../../core/widgets/custom_badge.dart';
import '../../core/widgets/empty_state.dart';

class EmployeeListScreen extends StatefulWidget {
  const EmployeeListScreen({super.key});

  @override
  State<EmployeeListScreen> createState() => _EmployeeListScreenState();
}

class _EmployeeListScreenState extends State<EmployeeListScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showDeleteConfirmation(BuildContext context, EmployeeModel employee) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Data Karyawan'),
        content: Text('Apakah Anda yakin ingin menghapus data "${employee.name}" (${employee.nip})? Data tidak dapat dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () async {
              Navigator.pop(ctx);
              final empCtrl = Provider.of<EmployeeController>(context, listen: false);
              await empCtrl.deleteEmployee(employee.id);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Karyawan "${employee.name}" berhasil dihapus'),
                    backgroundColor: AppColors.primary,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthController>(context);
    final empCtrl = Provider.of<EmployeeController>(context);
    final user = auth.currentUser;
    final isHRD = user?.role == UserRole.hrd;

    // Filter employees based on role and search
    List<EmployeeModel> displayEmployees;
    if (user?.role == UserRole.manager) {
      // Manager only sees their own team
      final team = empCtrl.getTeamEmployees(user?.id ?? 'USR-002');
      displayEmployees = team.where((e) {
        final matchesSearch = e.name.toLowerCase().contains(empCtrl.searchQuery.toLowerCase()) ||
            e.nip.toLowerCase().contains(empCtrl.searchQuery.toLowerCase()) ||
            e.position.toLowerCase().contains(empCtrl.searchQuery.toLowerCase());
        return matchesSearch;
      }).toList();
    } else {
      displayEmployees = empCtrl.filteredEmployees;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isHRD ? 'Data Karyawan' : 'Anggota Tim Saya'),
        actions: [
          if (isHRD)
            IconButton(
              icon: const Icon(Icons.person_add_alt_1_rounded, color: AppColors.primary),
              tooltip: 'Tambah Karyawan Baru',
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.employeeForm);
              },
            ),
        ],
      ),
      floatingActionButton: isHRD
          ? FloatingActionButton.extended(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Tambah Karyawan'),
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.employeeForm);
              },
            )
          : null,
      body: Column(
        children: [
          // Search & Filter Header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            color: Colors.white,
            child: Column(
              children: [
                // Search Bar
                TextField(
                  controller: _searchController,
                  onChanged: (val) => empCtrl.setSearchQuery(val),
                  decoration: InputDecoration(
                    hintText: 'Cari nama, NIP, atau jabatan...',
                    prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.textMuted),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              empCtrl.setSearchQuery('');
                            },
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ),
                if (isHRD) ...[
                  const SizedBox(height: 12),
                  // Department Filter Chips
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: AppConstants.departments.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final dept = AppConstants.departments[index];
                        final isSelected = empCtrl.selectedDepartment == dept;

                        return ChoiceChip(
                          label: Text(
                            dept,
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
                          onSelected: (selected) {
                            if (selected) empCtrl.setSelectedDepartment(dept);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Count Info Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Menampilkan ${displayEmployees.length} Karyawan',
                  style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600),
                ),
                if (isHRD && empCtrl.selectedDepartment != 'Semua Departemen')
                  TextButton(
                    onPressed: () => empCtrl.setSelectedDepartment('Semua Departemen'),
                    child: const Text('Reset Filter', style: TextStyle(fontSize: 12)),
                  ),
              ],
            ),
          ),

          // Employee List View
          Expanded(
            child: displayEmployees.isEmpty
                ? EmptyStateWidget(
                    icon: Icons.person_search_outlined,
                    title: 'Karyawan Tidak Ditemukan',
                    message: 'Tidak ada data karyawan yang cocok dengan kriteria pencarian.',
                    buttonText: isHRD ? 'Tambah Karyawan Baru' : null,
                    onButtonPressed: isHRD
                        ? () => Navigator.pushNamed(context, AppRoutes.employeeForm)
                        : null,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                    itemCount: displayEmployees.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final employee = displayEmployees[index];

                      return CustomCard(
                        padding: const EdgeInsets.all(14),
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.employeeDetail,
                            arguments: employee,
                          );
                        },
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: AppColors.secondarySoft,
                              child: Text(
                                employee.name.substring(0, 1),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.secondary,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          employee.name,
                                          style: AppTextStyles.bodyMedium.copyWith(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      CustomBadge.status(employee.status),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${employee.nip} • ${employee.position}',
                                    style: AppTextStyles.caption.copyWith(
                                      color: AppColors.textSecondary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(Icons.apartment_rounded, size: 13, color: AppColors.textMuted),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          employee.department,
                                          style: AppTextStyles.caption,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(Icons.email_outlined, size: 13, color: AppColors.textMuted),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          employee.email,
                                          style: AppTextStyles.caption,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: AppColors.successLight,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(Icons.star_rounded, size: 14, color: AppColors.success),
                                            const SizedBox(width: 4),
                                            Text(
                                              'Skor: ${employee.performanceScore}',
                                              style: const TextStyle(
                                                color: AppColors.success,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 11,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (isHRD)
                                        Row(
                                          children: [
                                            IconButton(
                                              icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.secondary),
                                              constraints: const BoxConstraints(),
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                              tooltip: 'Edit Data',
                                              onPressed: () {
                                                Navigator.pushNamed(
                                                  context,
                                                  AppRoutes.employeeForm,
                                                  arguments: employee,
                                                );
                                              },
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.danger),
                                              constraints: const BoxConstraints(),
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                              tooltip: 'Hapus Karyawan',
                                              onPressed: () => _showDeleteConfirmation(context, employee),
                                            ),
                                          ],
                                        ),
                                    ],
                                  ),
                                ],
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

