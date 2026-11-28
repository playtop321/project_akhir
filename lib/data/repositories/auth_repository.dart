import '../local/storage_service.dart';
import '../local/mock_data.dart';
import '../models/user_model.dart';

class AuthRepository {
  final StorageService _storage;

  AuthRepository(this._storage);

  Future<UserModel> login({required String email, required String password}) async {
    // Artificial slight delay for realistic UX
    await Future.delayed(const Duration(milliseconds: 500));

    final normalizedEmail = email.trim().toLowerCase();

    // Check against demo accounts
    final user = MockData.demoUsers.firstWhere(
      (u) => u.email.toLowerCase() == normalizedEmail,
      orElse: () {
        // Fallback or check if matches prefix
        if (normalizedEmail.contains('hrd')) {
          return MockData.demoUsers.firstWhere((u) => u.role == UserRole.hrd);
        } else if (normalizedEmail.contains('manager')) {
          return MockData.demoUsers.firstWhere((u) => u.role == UserRole.manager);
        } else if (normalizedEmail.contains('karyawan') || normalizedEmail.contains('employee')) {
          return MockData.demoUsers.firstWhere((u) => u.role == UserRole.employee);
        }
        throw Exception('Email atau password tidak valid. Silakan gunakan akun demo.');
      },
    );

    if (password != '123456') {
      throw Exception('Password salah. Password demo adalah "123456".');
    }

    await _storage.saveCurrentUser(user);
    return user;
  }

  Future<void> logout() async {
    await _storage.clearCurrentUser();
  }

  UserModel? getCurrentUser() {
    return _storage.getCurrentUser();
  }

  Future<void> updateProfile(UserModel updatedUser) async {
    await _storage.saveCurrentUser(updatedUser);
  }

  Future<bool> sendPasswordReset(String email) async {
    await Future.delayed(const Duration(milliseconds: 600));
    final normalized = email.trim().toLowerCase();
    final exists = MockData.demoUsers.any((u) => u.email.toLowerCase() == normalized);
    return exists;
  }

  bool getRememberMe() => _storage.getRememberMe();
  Future<void> setRememberMe(bool val) => _storage.setRememberMe(val);

  String getSavedEmail() => _storage.getSavedEmail();
  Future<void> setSavedEmail(String email) => _storage.setSavedEmail(email);
}

