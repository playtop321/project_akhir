import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';

import 'package:project_akhir/core/constants/app_constants.dart';
import 'package:project_akhir/core/theme/app_theme.dart';

import 'package:project_akhir/data/local/storage_service.dart';
import 'package:project_akhir/data/local/mock_data.dart';
import 'package:project_akhir/data/repositories/auth_repository.dart';
import 'package:project_akhir/data/repositories/employee_repository.dart';
import 'package:project_akhir/data/repositories/kpi_repository.dart';
import 'package:project_akhir/data/repositories/evaluation_repository.dart';
import 'package:project_akhir/data/repositories/cycle_repository.dart';

import 'package:project_akhir/business_logic/services/notification_service.dart';
import 'package:project_akhir/business_logic/controllers/auth_controller.dart';
import 'package:project_akhir/business_logic/controllers/employee_controller.dart';
import 'package:project_akhir/business_logic/controllers/kpi_controller.dart';
import 'package:project_akhir/business_logic/controllers/evaluation_controller.dart';
import 'package:project_akhir/business_logic/controllers/cycle_controller.dart';
import 'package:project_akhir/business_logic/controllers/report_controller.dart';

import 'package:project_akhir/presentation/auth/login_screen.dart';
import 'package:project_akhir/presentation/main_navigation_shell.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('HRIS Data Seeding and Mock Data Smoke Test', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.init();

    final employees = storage.getEmployees();
    expect(employees.isNotEmpty, true);
    expect(employees.length, MockData.initialEmployees.length);

    final kpis = storage.getKPIs();
    expect(kpis.isNotEmpty, true);

    final cycles = storage.getCycles();
    expect(cycles.isNotEmpty, true);

    final evaluations = storage.getEvaluations();
    expect(evaluations.isNotEmpty, true);

    expect(AppConstants.appName, 'HRIS KPI Management');
  });

  testWidgets('Login Screen renders demo role chips and fields correctly', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.init();

    final authRepo = AuthRepository(storage);
    final empRepo = EmployeeRepository(storage);
    final kpiRepo = KPIRepository(storage);
    final evalRepo = EvaluationRepository(storage);
    final cycleRepo = CycleRepository(storage);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => NotificationService()),
          ChangeNotifierProvider(create: (_) => AuthController(authRepo)),
          ChangeNotifierProvider(create: (_) => EmployeeController(empRepo)),
          ChangeNotifierProvider(create: (_) => KPIController(kpiRepo)),
          ChangeNotifierProvider(create: (_) => EvaluationController(evalRepo)),
          ChangeNotifierProvider(create: (_) => CycleController(cycleRepo)),
          ChangeNotifierProvider(create: (_) => ReportController()),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const LoginScreen(),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.text('HRD'), findsOneWidget);
    expect(find.text('Manager'), findsOneWidget);
    expect(find.text('Karyawan'), findsOneWidget);
    expect(find.text('Masuk Sekarang'), findsOneWidget);
  });

  testWidgets('Main Navigation Shell renders tabs for HRD role', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.init();
    await storage.saveCurrentUser(MockData.demoUsers.first); // HRD

    final authRepo = AuthRepository(storage);
    final empRepo = EmployeeRepository(storage);
    final kpiRepo = KPIRepository(storage);
    final evalRepo = EvaluationRepository(storage);
    final cycleRepo = CycleRepository(storage);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => NotificationService()),
          ChangeNotifierProvider(create: (_) => AuthController(authRepo)),
          ChangeNotifierProvider(create: (_) => EmployeeController(empRepo)),
          ChangeNotifierProvider(create: (_) => KPIController(kpiRepo)),
          ChangeNotifierProvider(create: (_) => EvaluationController(evalRepo)),
          ChangeNotifierProvider(create: (_) => CycleController(cycleRepo)),
          ChangeNotifierProvider(create: (_) => ReportController()),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const MainNavigationShell(),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('KPI'), findsOneWidget);
    expect(find.text('Laporan'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
  });
}
