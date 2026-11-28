class AppConstants {
  static const String appName = 'HRIS KPI Management';
  static const String appSubtitle = 'Employee Performance Management System';
  static const String appVersion = 'v1.0.0 (UTS Edition)';

  // Storage Keys
  static const String keyCurrentUser = 'hris_current_user';
  static const String keyRememberMe = 'hris_remember_me';
  static const String keySavedEmail = 'hris_saved_email';
  static const String keyEmployees = 'hris_employees_data';
  static const String keyKpis = 'hris_kpis_data';
  static const String keyProgressHistory = 'hris_progress_history_data';
  static const String keyEvaluations = 'hris_evaluations_data';
  static const String keyCycles = 'hris_assessment_cycles_data';
  static const String keySettingsNotifications = 'hris_settings_notifications';
  static const String keySettingsEmailDigest = 'hris_settings_email_digest';
  static const String keySettingsDeadlineAlert = 'hris_settings_deadline_alert';

  // Demo Credentials
  static const String hrdEmail = 'hrd@hris.com';
  static const String managerEmail = 'manager@hris.com';
  static const String employeeEmail = 'karyawan@hris.com';
  static const String defaultPassword = '123456';

  // Departments
  static const List<String> departments = [
    'Semua Departemen',
    'Teknologi & Informasi',
    'Human Resources',
    'Pemasaran & Bisnis',
    'Keuangan & Akuntansi',
    'Operasional & Umum',
  ];

  static const List<String> kpiStatuses = [
    'Belum Dimulai',
    'Dalam Proses',
    'Selesai',
  ];

  static const List<String> evaluationStatuses = [
    'Menunggu',
    'Disetujui',
    'Ditolak',
  ];
}

