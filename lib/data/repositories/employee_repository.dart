import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../local/storage_service.dart';
import '../models/employee_model.dart';

class EmployeeRepository {
  final StorageService _storage;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  EmployeeRepository(this._storage);

  bool get _isFirebaseAvailable {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  List<EmployeeModel> getAllEmployees() {
    return _storage.getEmployees();
  }

  List<EmployeeModel> getEmployeesByManager(String managerId) {
    final all = _storage.getEmployees();
    return all.where((e) => e.managerId == managerId).toList();
  }

  EmployeeModel? getEmployeeById(String id) {
    final all = _storage.getEmployees();
    try {
      return all.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> addEmployee(EmployeeModel employee) async {
    final list = _storage.getEmployees();
    list.add(employee);
    await _storage.saveEmployees(list);

    if (_isFirebaseAvailable) {
      try {
        await _firestore.collection('employees').doc(employee.id).set(employee.toJson());
      } catch (_) {}
    }
  }

  Future<void> updateEmployee(EmployeeModel employee) async {
    final list = _storage.getEmployees();
    final index = list.indexWhere((e) => e.id == employee.id);
    if (index != -1) {
      list[index] = employee;
      await _storage.saveEmployees(list);
    }

    if (_isFirebaseAvailable) {
      try {
        await _firestore.collection('employees').doc(employee.id).set(employee.toJson(), SetOptions(merge: true));
      } catch (_) {}
    }
  }

  Future<void> deleteEmployee(String id) async {
    final list = _storage.getEmployees();
    list.removeWhere((e) => e.id == id);
    await _storage.saveEmployees(list);

    if (_isFirebaseAvailable) {
      try {
        await _firestore.collection('employees').doc(id).delete();
      } catch (_) {}
    }
  }
}
