import 'package:flutter/foundation.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';
import '../../core/constants/app_constants.dart';

class AuthController extends ChangeNotifier {
  final AuthRepository _authRepo;

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  bool _rememberMe = false;
  String _savedEmail = '';

  // Settings
  bool _notificationsEnabled = true;
  bool _emailDigestEnabled = true;
  bool _deadlineAlertEnabled = true;

  AuthController(this._authRepo) {
    _init();
  }

  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get rememberMe => _rememberMe;
  String get savedEmail => _savedEmail;

  bool get notificationsEnabled => _notificationsEnabled;
  bool get emailDigestEnabled => _emailDigestEnabled;
  bool get deadlineAlertEnabled => _deadlineAlertEnabled;

  void _init() {
    _currentUser = _authRepo.getCurrentUser();
    _rememberMe = _authRepo.getRememberMe();
    _savedEmail = _authRepo.getSavedEmail();
  }

  void setRememberMe(bool value) {
    _rememberMe = value;
    _authRepo.setRememberMe(value);
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _authRepo.login(email: email, password: password);
      _currentUser = user;

      if (_rememberMe) {
        await _authRepo.setSavedEmail(email);
        _savedEmail = email;
      } else {
        await _authRepo.setSavedEmail('');
        _savedEmail = '';
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> signInWithGoogle({UserRole defaultRole = UserRole.employee}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _authRepo.signInWithGoogle(defaultRole: defaultRole);
      _currentUser = user;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    required String name,
    required UserRole role,
    String department = 'Umum',
    String position = 'Karyawan',
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _authRepo.register(
        email: email,
        password: password,
        name: name,
        role: role,
        department: department,
        position: position,
      );
      _currentUser = user;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> loginAsRole(UserRole role) async {
    String email;
    switch (role) {
      case UserRole.hrd:
        email = AppConstants.hrdEmail;
        break;
      case UserRole.manager:
        email = AppConstants.managerEmail;
        break;
      case UserRole.employee:
        email = AppConstants.employeeEmail;
        break;
    }
    return await login(email: email, password: AppConstants.defaultPassword);
  }

  Future<void> logout() async {
    await _authRepo.logout();
    _currentUser = null;
    notifyListeners();
  }

  Future<bool> sendPasswordReset(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _authRepo.sendPasswordReset(email);
      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<void> updateProfile({
    required String name,
    required String phone,
    required String bio,
  }) async {
    if (_currentUser == null) return;

    final updated = _currentUser!.copyWith(
      name: name,
      phone: phone,
      bio: bio,
    );

    await _authRepo.updateProfile(updated);
    _currentUser = updated;
    notifyListeners();
  }

  void toggleNotifications(bool val) {
    _notificationsEnabled = val;
    notifyListeners();
  }

  void toggleEmailDigest(bool val) {
    _emailDigestEnabled = val;
    notifyListeners();
  }

  void toggleDeadlineAlert(bool val) {
    _deadlineAlertEnabled = val;
    notifyListeners();
  }
}
