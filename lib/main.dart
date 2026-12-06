import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'core/routes/app_routes.dart';

import 'data/local/storage_service.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/employee_repository.dart';
import 'data/repositories/kpi_repository.dart';
import 'data/repositories/evaluation_repository.dart';
import 'data/repositories/cycle_repository.dart';

import 'data/models/employee_model.dart';
import 'data/models/kpi_model.dart';
import 'data/models/evaluation_model.dart';
import 'data/models/assessment_cycle_model.dart';

import 'business_logic/services/notification_service.dart';
import 'business_logic/controllers/auth_controller.dart';
import 'business_logic/controllers/employee_controller.dart';
import 'business_logic/controllers/kpi_controller.dart';
import 'business_logic/controllers/evaluation_controller.dart';
import 'business_logic/controllers/cycle_controller.dart';
import 'business_logic/controllers/report_controller.dart';

import 'presentation/splash/splash_screen.dart';
import 'presentation/auth/login_screen.dart';
import 'presentation/auth/register_screen.dart';
import 'presentation/auth/forgot_password_screen.dart';
import 'presentation/main_navigation_shell.dart';
import 'presentation/employees/employee_list_screen.dart';
import 'presentation/employees/employee_form_screen.dart';
import 'presentation/employees/employee_detail_screen.dart';
import 'presentation/kpi/kpi_management_screen.dart';
import 'presentation/kpi/my_kpi_screen.dart';
import 'presentation/kpi/kpi_form_screen.dart';
import 'presentation/kpi/kpi_detail_screen.dart';
import 'presentation/progress/kpi_progress_form_screen.dart';
import 'presentation/evaluation/employee_evaluation_screen.dart';
import 'presentation/evaluation/submit_evaluation_screen.dart';
import 'presentation/evaluation/manager_evaluation_review_screen.dart';
import 'presentation/evaluation/evaluation_detail_screen.dart';
import 'presentation/calibration/assessment_cycle_screen.dart';
import 'presentation/calibration/cycle_form_screen.dart';
import 'presentation/reports/performance_report_screen.dart';
import 'presentation/profile/profile_screen.dart';
import 'presentation/profile/edit_profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Try initializing Firebase
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Notice: Firebase initialization will complete when google-services.json is configured: $e');
  }

  // Initialize persistent storage and seed initial demo data
  final storageService = await StorageService.init();

  // Repositories
  final authRepo = AuthRepository(storageService);
  final empRepo = EmployeeRepository(storageService);
  final kpiRepo = KPIRepository(storageService);
  final evalRepo = EvaluationRepository(storageService);
  final cycleRepo = CycleRepository(storageService);

  runApp(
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
      child: const HRISApp(),
    ),
  );
}

class HRISApp extends StatelessWidget {
  const HRISApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case AppRoutes.splash:
            return MaterialPageRoute(builder: (_) => const SplashScreen());

          case AppRoutes.login:
            return MaterialPageRoute(builder: (_) => const LoginScreen());

          case AppRoutes.register:
            return MaterialPageRoute(builder: (_) => const RegisterScreen());

          case AppRoutes.forgotPassword:
            return MaterialPageRoute(builder: (_) => const ForgotPasswordScreen());

          case AppRoutes.mainShell:
            return MaterialPageRoute(builder: (_) => const MainNavigationShell());

          case AppRoutes.employeeList:
            return MaterialPageRoute(builder: (_) => const EmployeeListScreen());

          case AppRoutes.employeeForm:
            final employee = settings.arguments as EmployeeModel?;
            return MaterialPageRoute(
              builder: (_) => EmployeeFormScreen(initialEmployee: employee),
            );

          case AppRoutes.employeeDetail:
            final employee = settings.arguments as EmployeeModel;
            return MaterialPageRoute(
              builder: (_) => EmployeeDetailScreen(employee: employee),
            );

          case AppRoutes.kpiManagement:
            return MaterialPageRoute(builder: (_) => const KPIManagementScreen());

          case AppRoutes.myKpi:
            return MaterialPageRoute(builder: (_) => const MyKPIScreen());

          case AppRoutes.kpiForm:
            final kpi = settings.arguments as KPIModel?;
            return MaterialPageRoute(
              builder: (_) => KPIFormScreen(initialKPI: kpi),
            );

          case AppRoutes.kpiDetail:
            final kpi = settings.arguments as KPIModel;
            return MaterialPageRoute(
              builder: (_) => KPIDetailScreen(kpi: kpi),
            );

          case AppRoutes.progressForm:
            final kpi = settings.arguments as KPIModel?;
            return MaterialPageRoute(
              builder: (_) => KPIProgressFormScreen(preselectedKPI: kpi),
            );

          case AppRoutes.evaluationList:
            return MaterialPageRoute(builder: (_) => const EmployeeEvaluationScreen());

          case AppRoutes.submitEvaluation:
            return MaterialPageRoute(builder: (_) => const SubmitEvaluationScreen());

          case AppRoutes.reviewEvaluation:
            return MaterialPageRoute(builder: (_) => const ManagerEvaluationReviewScreen());

          case AppRoutes.evaluationDetail:
            final evaluation = settings.arguments as EvaluationModel;
            return MaterialPageRoute(
              builder: (_) => EvaluationDetailScreen(evaluation: evaluation),
            );

          case AppRoutes.calibration:
            return MaterialPageRoute(builder: (_) => const AssessmentCycleScreen());

          case AppRoutes.cycleForm:
            final cycle = settings.arguments as AssessmentCycleModel?;
            return MaterialPageRoute(
              builder: (_) => CycleFormScreen(initialCycle: cycle),
            );

          case AppRoutes.reports:
            return MaterialPageRoute(builder: (_) => const PerformanceReportScreen());

          case AppRoutes.profile:
            return MaterialPageRoute(builder: (_) => const ProfileScreen());

          case AppRoutes.editProfile:
            return MaterialPageRoute(builder: (_) => const EditProfileScreen());

          default:
            return MaterialPageRoute(builder: (_) => const SplashScreen());
        }
      },
    );
  }
}
