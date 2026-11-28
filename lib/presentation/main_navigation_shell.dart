import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../business_logic/controllers/auth_controller.dart';
import '../data/models/user_model.dart';
import '../core/constants/app_colors.dart';
import 'dashboard/hrd_dashboard_screen.dart';
import 'dashboard/manager_dashboard_screen.dart';
import 'dashboard/employee_dashboard_screen.dart';
import 'kpi/kpi_management_screen.dart';
import 'kpi/my_kpi_screen.dart';
import 'evaluation/employee_evaluation_screen.dart';
import 'evaluation/manager_evaluation_review_screen.dart';
import 'reports/performance_report_screen.dart';
import 'profile/profile_screen.dart';

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _currentIndex = 0;

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthController>(context);
    final user = auth.currentUser;
    final role = user?.role ?? UserRole.employee;

    // Define the 4 pages based on role
    final List<Widget> pages = _buildPagesForRole(role);

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _onTabTapped,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textMuted,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 11),
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Beranda',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.checklist_rounded),
              activeIcon: const Icon(Icons.task_alt_rounded),
              label: role == UserRole.employee ? 'KPI Saya' : 'KPI',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.assignment_outlined),
              activeIcon: const Icon(Icons.assignment_rounded),
              label: role == UserRole.hrd
                  ? 'Laporan'
                  : (role == UserRole.manager ? 'Tinjau' : 'Evaluasi'),
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildPagesForRole(UserRole role) {
    switch (role) {
      case UserRole.hrd:
        return [
          HRDDashboardScreen(
            onNavigateToKPI: () => _onTabTapped(1),
            onNavigateToEvaluations: () => _onTabTapped(2),
          ),
          const KPIManagementScreen(),
          const PerformanceReportScreen(),
          const ProfileScreen(),
        ];
      case UserRole.manager:
        return [
          ManagerDashboardScreen(
            onNavigateToKPI: () => _onTabTapped(1),
            onNavigateToEvaluations: () => _onTabTapped(2),
          ),
          const KPIManagementScreen(),
          const ManagerEvaluationReviewScreen(),
          const ProfileScreen(),
        ];
      case UserRole.employee:
        return [
          EmployeeDashboardScreen(
            onNavigateToKPI: () => _onTabTapped(1),
            onNavigateToEvaluations: () => _onTabTapped(2),
          ),
          const MyKPIScreen(),
          const EmployeeEvaluationScreen(),
          const ProfileScreen(),
        ];
    }
  }
}
