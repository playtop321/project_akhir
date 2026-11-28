import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../business_logic/controllers/auth_controller.dart';
import '../../business_logic/controllers/kpi_controller.dart';
import '../../business_logic/controllers/employee_controller.dart';
import '../../data/models/user_model.dart';
import '../../data/models/kpi_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/routes/app_routes.dart';
import '../../core/widgets/custom_card.dart';
import '../../core/widgets/custom_badge.dart';
import '../../core/widgets/empty_state.dart';

class KPIManagementScreen extends StatefulWidget {
  const KPIManagementScreen({super.key});

  @override
  State<KPIManagementScreen> createState() => _KPIManagementScreenState();
}

class _KPIManagementScreenState extends State<KPIManagementScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showDeleteConfirmation(BuildContext context, KPIModel kpi) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Indikator KPI'),
        content: Text('Apakah Anda yakin ingin menghapus indikator "${kpi.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () async {
              Navigator.pop(ctx);
              final kpiCtrl = Provider.of<KPIController>(context, listen: false);
              await kpiCtrl.deleteKPI(kpi.id);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('KPI "${kpi.title}" berhasil dihapus'),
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
    final kpiCtrl = Provider.of<KPIController>(context);
    final empCtrl = Provider.of<EmployeeController>(context);
    final user = auth.currentUser;
    final isHRD = user?.role == UserRole.hrd;

    List<KPIModel> displayList;
    if (user?.role == UserRole.manager) {
      // Manager sees KPIs assigned to team members
      final team = empCtrl.getTeamEmployees(user?.id ?? 'USR-002');
      final teamIds = team.map((e) => e.id).toList();
      displayList = kpiCtrl.getTeamKPIs(teamIds).where((k) {
        final matchesSearch = k.title.toLowerCase().contains(kpiCtrl.searchQuery.toLowerCase()) ||
            k.assignedToName.toLowerCase().contains(kpiCtrl.searchQuery.toLowerCase());
        final matchesStatus = kpiCtrl.selectedStatus == 'Semua Status' || k.status == kpiCtrl.selectedStatus;
        return matchesSearch && matchesStatus;
      }).toList();
    } else {
      displayList = kpiCtrl.filteredKPIs;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isHRD ? 'Manajemen KPI Perusahaan' : 'KPI Anggota Tim'),
        actions: [
          if (isHRD)
            IconButton(
              icon: const Icon(Icons.add_task_rounded, color: AppColors.primary),
              tooltip: 'Tambah KPI Baru',
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.kpiForm);
              },
            ),
        ],
      ),
      floatingActionButton: isHRD
          ? FloatingActionButton.extended(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Tambah KPI'),
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.kpiForm);
              },
            )
          : null,
      body: Column(
        children: [
          // Filter & Search Header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            color: Colors.white,
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (v) => kpiCtrl.setSearchQuery(v),
                  decoration: InputDecoration(
                    hintText: 'Cari indikator KPI atau karyawan...',
                    prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.textMuted),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              kpiCtrl.setSearchQuery('');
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
                const SizedBox(height: 12),
                // Status Filter Chips
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      'Semua Status',
                      'Dalam Proses',
                      'Selesai',
                      'Belum Dimulai',
                    ].map((st) {
                      final isSelected = kpiCtrl.selectedStatus == st;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(
                            st,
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
                            if (selected) kpiCtrl.setSelectedStatus(st);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // Count Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total ${displayList.length} Indikator KPI',
                  style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600),
                ),
                if (kpiCtrl.selectedStatus != 'Semua Status' || kpiCtrl.selectedDepartment != 'Semua Departemen')
                  TextButton(
                    onPressed: () {
                      kpiCtrl.setSelectedStatus('Semua Status');
                      kpiCtrl.setSelectedDepartment('Semua Departemen');
                    },
                    child: const Text('Reset', style: TextStyle(fontSize: 12)),
                  ),
              ],
            ),
          ),

          // KPI List
          Expanded(
            child: displayList.isEmpty
                ? EmptyStateWidget(
                    icon: Icons.track_changes_outlined,
                    title: 'Indikator KPI Kosong',
                    message: 'Tidak ada indikator KPI yang sesuai filter saat ini.',
                    buttonText: isHRD ? 'Tambah Indikator KPI' : null,
                    onButtonPressed: isHRD
                        ? () => Navigator.pushNamed(context, AppRoutes.kpiForm)
                        : null,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                    itemCount: displayList.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final kpi = displayList[index];
                      final progress = kpi.progressPercentage;

                      return CustomCard(
                        padding: const EdgeInsets.all(16),
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.kpiDetail,
                            arguments: kpi,
                          );
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        kpi.title,
                                        style: AppTextStyles.bodyMedium.copyWith(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'PIC: ${kpi.assignedToName} (${kpi.department})',
                                        style: AppTextStyles.caption.copyWith(
                                          color: AppColors.secondary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                CustomBadge.status(kpi.status),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              kpi.description,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                                height: 1.35,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 12),
                            // Metrics info row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Capaian: ${kpi.currentValue} / ${kpi.targetValue} ${kpi.unit}',
                                  style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600),
                                ),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF1F5F9),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        'Bobot ${kpi.weight.toInt()}%',
                                        style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${progress.toStringAsFixed(0)}%',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                        color: progress >= 100 ? AppColors.success : AppColors.secondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: progress / 100.0,
                                minHeight: 7,
                                backgroundColor: const Color(0xFFF1F5F9),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  progress >= 100 ? AppColors.success : AppColors.secondary,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.event_outlined, size: 13, color: AppColors.textMuted),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Tenggat: ${kpi.dueDate}',
                                      style: AppTextStyles.caption,
                                    ),
                                  ],
                                ),
                                if (isHRD)
                                  Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.secondary),
                                        padding: const EdgeInsets.all(4),
                                        constraints: const BoxConstraints(),
                                        tooltip: 'Edit KPI',
                                        onPressed: () {
                                          Navigator.pushNamed(
                                            context,
                                            AppRoutes.kpiForm,
                                            arguments: kpi,
                                          );
                                        },
                                      ),
                                      const SizedBox(width: 8),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.danger),
                                        padding: const EdgeInsets.all(4),
                                        constraints: const BoxConstraints(),
                                        tooltip: 'Hapus KPI',
                                        onPressed: () => _showDeleteConfirmation(context, kpi),
                                      ),
                                    ],
                                  ),
                              ],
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
