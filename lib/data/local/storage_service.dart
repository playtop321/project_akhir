import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../models/user_model.dart';
import '../models/employee_model.dart';
import '../models/kpi_model.dart';
import '../models/kpi_progress_model.dart';
import '../models/evaluation_model.dart';
import '../models/assessment_cycle_model.dart';
import 'mock_data.dart';

class StorageService {
  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static Future<StorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    final service = StorageService(prefs);
    await service._seedInitialDataIfNeeded();
    return service;
  }

  Future<void> _seedInitialDataIfNeeded() async {
    // Seed employees if not present
    if (!_prefs.containsKey(AppConstants.keyEmployees)) {
      final jsonList = MockData.initialEmployees.map((e) => e.toJson()).toList();
      await _prefs.setString(AppConstants.keyEmployees, jsonEncode(jsonList));
    }

    // Seed cycles if not present
    if (!_prefs.containsKey(AppConstants.keyCycles)) {
      final jsonList = MockData.initialCycles.map((c) => c.toJson()).toList();
      await _prefs.setString(AppConstants.keyCycles, jsonEncode(jsonList));
    }

    // Seed KPIs if not present
    if (!_prefs.containsKey(AppConstants.keyKpis)) {
      final jsonList = MockData.initialKPIs.map((k) => k.toJson()).toList();
      await _prefs.setString(AppConstants.keyKpis, jsonEncode(jsonList));
    }

    // Seed progress history if not present
    if (!_prefs.containsKey(AppConstants.keyProgressHistory)) {
      final jsonList = MockData.initialProgressHistory.map((p) => p.toJson()).toList();
      await _prefs.setString(AppConstants.keyProgressHistory, jsonEncode(jsonList));
    }

    // Seed evaluations if not present
    if (!_prefs.containsKey(AppConstants.keyEvaluations)) {
      final jsonList = MockData.initialEvaluations.map((ev) => ev.toJson()).toList();
      await _prefs.setString(AppConstants.keyEvaluations, jsonEncode(jsonList));
    }
  }

  // --- Current User & Session ---
  UserModel? getCurrentUser() {
    final raw = _prefs.getString(AppConstants.keyCurrentUser);
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return UserModel.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveCurrentUser(UserModel user) async {
    await _prefs.setString(AppConstants.keyCurrentUser, jsonEncode(user.toJson()));
  }

  Future<void> clearCurrentUser() async {
    await _prefs.remove(AppConstants.keyCurrentUser);
  }

  bool getRememberMe() => _prefs.getBool(AppConstants.keyRememberMe) ?? false;
  Future<void> setRememberMe(bool val) async => await _prefs.setBool(AppConstants.keyRememberMe, val);

  String getSavedEmail() => _prefs.getString(AppConstants.keySavedEmail) ?? '';
  Future<void> setSavedEmail(String email) async => await _prefs.setString(AppConstants.keySavedEmail, email);

  // --- Employees ---
  List<EmployeeModel> getEmployees() {
    final raw = _prefs.getString(AppConstants.keyEmployees);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => EmployeeModel.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveEmployees(List<EmployeeModel> employees) async {
    final jsonList = employees.map((e) => e.toJson()).toList();
    await _prefs.setString(AppConstants.keyEmployees, jsonEncode(jsonList));
  }

  // --- Assessment Cycles ---
  List<AssessmentCycleModel> getCycles() {
    final raw = _prefs.getString(AppConstants.keyCycles);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((c) => AssessmentCycleModel.fromJson(c as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveCycles(List<AssessmentCycleModel> cycles) async {
    final jsonList = cycles.map((c) => c.toJson()).toList();
    await _prefs.setString(AppConstants.keyCycles, jsonEncode(jsonList));
  }

  // --- KPIs ---
  List<KPIModel> getKPIs() {
    final raw = _prefs.getString(AppConstants.keyKpis);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((k) => KPIModel.fromJson(k as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveKPIs(List<KPIModel> kpis) async {
    final jsonList = kpis.map((k) => k.toJson()).toList();
    await _prefs.setString(AppConstants.keyKpis, jsonEncode(jsonList));
  }

  // --- KPI Progress History ---
  List<KPIProgressModel> getProgressHistory() {
    final raw = _prefs.getString(AppConstants.keyProgressHistory);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((p) => KPIProgressModel.fromJson(p as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveProgressHistory(List<KPIProgressModel> history) async {
    final jsonList = history.map((p) => p.toJson()).toList();
    await _prefs.setString(AppConstants.keyProgressHistory, jsonEncode(jsonList));
  }

  // --- Evaluations ---
  List<EvaluationModel> getEvaluations() {
    final raw = _prefs.getString(AppConstants.keyEvaluations);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => EvaluationModel.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveEvaluations(List<EvaluationModel> evaluations) async {
    final jsonList = evaluations.map((e) => e.toJson()).toList();
    await _prefs.setString(AppConstants.keyEvaluations, jsonEncode(jsonList));
  }

  // --- Notification Settings ---
  bool getNotificationSetting() => _prefs.getBool(AppConstants.keySettingsNotifications) ?? true;
  Future<void> setNotificationSetting(bool val) async =>
      await _prefs.setBool(AppConstants.keySettingsNotifications, val);

  bool getEmailDigestSetting() => _prefs.getBool(AppConstants.keySettingsEmailDigest) ?? true;
  Future<void> setEmailDigestSetting(bool val) async =>
      await _prefs.setBool(AppConstants.keySettingsEmailDigest, val);

  bool getDeadlineAlertSetting() => _prefs.getBool(AppConstants.keySettingsDeadlineAlert) ?? true;
  Future<void> setDeadlineAlertSetting(bool val) async =>
      await _prefs.setBool(AppConstants.keySettingsDeadlineAlert, val);

  // Reset to initial demo data
  Future<void> resetToDemoData() async {
    await _prefs.clear();
    await _seedInitialDataIfNeeded();
  }
}

