import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../local/storage_service.dart';
import '../local/mock_data.dart';
import '../models/user_model.dart';

class AuthRepository {
  final StorageService _storage;
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  AuthRepository(this._storage);

  bool get _isFirebaseAvailable {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<UserModel> login({required String email, required String password}) async {
    final normalizedEmail = email.trim().toLowerCase();

    if (_isFirebaseAvailable) {
      try {
        final credential = await _firebaseAuth.signInWithEmailAndPassword(
          email: normalizedEmail,
          password: password,
        );

        final uid = credential.user?.uid;
        if (uid != null) {
          final doc = await _firestore.collection('users').doc(uid).get();
          if (doc.exists && doc.data() != null) {
            final user = UserModel.fromJson(doc.data()!);
            await _storage.saveCurrentUser(user);
            return user;
          } else {
            // Build model from Firebase User
            final firebaseUser = credential.user!;
            final newUser = UserModel(
              id: firebaseUser.uid,
              name: firebaseUser.displayName ?? firebaseUser.email?.split('@').first ?? 'User',
              email: firebaseUser.email ?? normalizedEmail,
              role: normalizedEmail.contains('hrd')
                  ? UserRole.hrd
                  : normalizedEmail.contains('manager')
                      ? UserRole.manager
                      : UserRole.employee,
              department: 'Umum',
              position: 'Karyawan',
              avatarUrl: firebaseUser.photoURL ?? '',
            );

            await _firestore.collection('users').doc(uid).set(newUser.toJson());
            await _storage.saveCurrentUser(newUser);
            return newUser;
          }
        }
      } catch (e) {
        // If firebase auth fails due to invalid credentials, rethrow readable message
        if (e is FirebaseAuthException) {
          if (e.code == 'user-not-found' || e.code == 'wrong-password' || e.code == 'invalid-credential') {
            throw Exception('Email atau password tidak sesuai.');
          }
          throw Exception(e.message ?? 'Login gagal.');
        }
      }
    }

    // Fallback to Demo / Mock authentication
    await Future.delayed(const Duration(milliseconds: 500));
    final user = MockData.demoUsers.firstWhere(
      (u) => u.email.toLowerCase() == normalizedEmail,
      orElse: () {
        if (normalizedEmail.contains('hrd')) {
          return MockData.demoUsers.firstWhere((u) => u.role == UserRole.hrd);
        } else if (normalizedEmail.contains('manager')) {
          return MockData.demoUsers.firstWhere((u) => u.role == UserRole.manager);
        } else if (normalizedEmail.contains('karyawan') || normalizedEmail.contains('employee')) {
          return MockData.demoUsers.firstWhere((u) => u.role == UserRole.employee);
        }
        throw Exception('Email atau password tidak valid.');
      },
    );

    if (password != '123456' && _isFirebaseAvailable) {
      throw Exception('Password salah.');
    }

    await _storage.saveCurrentUser(user);
    return user;
  }

  Future<UserModel> signInWithGoogle({UserRole defaultRole = UserRole.employee}) async {
    if (!_isFirebaseAvailable) {
      // Demo Google Sign-In Fallback
      final demoUser = MockData.demoUsers.firstWhere(
        (u) => u.role == defaultRole,
        orElse: () => MockData.demoUsers.first,
      );
      await _storage.saveCurrentUser(demoUser);
      return demoUser;
    }

    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw Exception('Login Google dibatalkan oleh pengguna.');
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _firebaseAuth.signInWithCredential(credential);
      final firebaseUser = userCredential.user;

      if (firebaseUser == null) {
        throw Exception('Gagal melakukan autentikasi Google.');
      }

      final doc = await _firestore.collection('users').doc(firebaseUser.uid).get();
      UserModel user;

      if (doc.exists && doc.data() != null) {
        user = UserModel.fromJson(doc.data()!);
      } else {
        user = UserModel(
          id: firebaseUser.uid,
          name: firebaseUser.displayName ?? 'Pengguna Google',
          email: firebaseUser.email ?? '',
          role: defaultRole,
          department: 'Operasional',
          position: 'Staff',
          avatarUrl: firebaseUser.photoURL ?? '',
        );
        await _firestore.collection('users').doc(firebaseUser.uid).set(user.toJson());
      }

      await _storage.saveCurrentUser(user);
      return user;
    } catch (e) {
      throw Exception('Gagal Login with Google: ${e.toString()}');
    }
  }

  Future<UserModel> register({
    required String email,
    required String password,
    required String name,
    required UserRole role,
    String department = 'Umum',
    String position = 'Karyawan',
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    if (_isFirebaseAvailable) {
      try {
        final credential = await _firebaseAuth.createUserWithEmailAndPassword(
          email: normalizedEmail,
          password: password,
        );

        final firebaseUser = credential.user;
        if (firebaseUser != null) {
          await firebaseUser.updateDisplayName(name);

          final newUser = UserModel(
            id: firebaseUser.uid,
            name: name,
            email: normalizedEmail,
            role: role,
            department: department,
            position: position,
          );

          await _firestore.collection('users').doc(firebaseUser.uid).set(newUser.toJson());
          await _storage.saveCurrentUser(newUser);
          return newUser;
        }
      } catch (e) {
        if (e is FirebaseAuthException) {
          if (e.code == 'email-already-in-use') {
            throw Exception('Email ini sudah terdaftar.');
          } else if (e.code == 'weak-password') {
            throw Exception('Password terlalu lemah (minimal 6 karakter).');
          }
          throw Exception(e.message ?? 'Registrasi gagal.');
        }
      }
    }

    // Fallback registration
    final newUser = UserModel(
      id: 'USR-${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      email: normalizedEmail,
      role: role,
      department: department,
      position: position,
    );

    await _storage.saveCurrentUser(newUser);
    return newUser;
  }

  Future<void> logout() async {
    if (_isFirebaseAvailable) {
      try {
        await _firebaseAuth.signOut();
        await _googleSignIn.signOut();
      } catch (_) {}
    }
    await _storage.clearCurrentUser();
  }

  UserModel? getCurrentUser() {
    return _storage.getCurrentUser();
  }

  Future<void> updateProfile(UserModel updatedUser) async {
    if (_isFirebaseAvailable) {
      try {
        await _firestore.collection('users').doc(updatedUser.id).set(updatedUser.toJson(), SetOptions(merge: true));
      } catch (_) {}
    }
    await _storage.saveCurrentUser(updatedUser);
  }

  Future<bool> sendPasswordReset(String email) async {
    final normalized = email.trim().toLowerCase();
    if (_isFirebaseAvailable) {
      try {
        await _firebaseAuth.sendPasswordResetEmail(email: normalized);
        return true;
      } catch (e) {
        if (e is FirebaseAuthException) {
          throw Exception(e.message ?? 'Gagal mengirim email reset password.');
        }
        return false;
      }
    }

    await Future.delayed(const Duration(milliseconds: 600));
    final exists = MockData.demoUsers.any((u) => u.email.toLowerCase() == normalized);
    return exists;
  }

  bool getRememberMe() => _storage.getRememberMe();
  Future<void> setRememberMe(bool val) => _storage.setRememberMe(val);

  String getSavedEmail() => _storage.getSavedEmail();
  Future<void> setSavedEmail(String email) => _storage.setSavedEmail(email);
}
