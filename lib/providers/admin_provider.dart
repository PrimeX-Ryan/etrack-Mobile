import 'package:flutter/material.dart';
import '../models/admin_user_model.dart';
import '../services/admin_service.dart';

class AdminProvider extends ChangeNotifier {
  final AdminService _adminService = AdminService();

  List<AdminUser> _users = [];
  List<Map<String, dynamic>> _departments = [];
  List<Map<String, dynamic>> _requirements = [];
  List<Map<String, dynamic>> _semesters = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<AdminUser> get users => _users;
  List<Map<String, dynamic>> get departments => _departments;
  List<Map<String, dynamic>> get requirements => _requirements;
  List<Map<String, dynamic>> get semesters => _semesters;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get pendingCount => _users.where((u) => u.status == 'pending').length;
  int get activeUsersCount =>
      _users.where((u) => u.status == 'approved').length;

  // ─── Users ───────────────────────────────────────────────

  Future<void> fetchUsers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _users = await _adminService.getUsers();
    } catch (e) {
      _errorMessage = 'Failed to load users: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createUser(Map<String, dynamic> payload) async {
    try {
      await _adminService.createUser(payload);
      await fetchUsers();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateUser(int userId, Map<String, dynamic> payload) async {
    try {
      await _adminService.updateUser(userId, payload);
      await fetchUsers();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> approveUser(int userId) async {
    try {
      await _adminService.approveUser(userId);
      await fetchUsers();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to approve user: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteUser(int userId) async {
    try {
      await _adminService.deleteUser(userId);
      await fetchUsers();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete user: $e';
      notifyListeners();
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getUserSubmissions(int userId) async {
    try {
      return await _adminService.getUserSubmissions(userId);
    } catch (e) {
      _errorMessage = 'Failed to load submissions: $e';
      notifyListeners();
      return [];
    }
  }

  // ─── Departments ──────────────────────────────────────────

  Future<void> fetchDepartments() async {
    try {
      _departments = await _adminService.getDepartments();
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load departments: $e';
      notifyListeners();
    }
  }

  // ─── Requirements ─────────────────────────────────────────

  Future<void> fetchRequirements() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _requirements = await _adminService.getRequirements();
    } catch (e) {
      _errorMessage = 'Failed to load requirements: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createRequirement(Map<String, dynamic> payload) async {
    try {
      await _adminService.createRequirement(payload);
      await fetchRequirements();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateRequirement(int id, Map<String, dynamic> payload) async {
    try {
      await _adminService.updateRequirement(id, payload);
      await fetchRequirements();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteRequirement(int id, {bool force = false}) async {
    try {
      await _adminService.deleteRequirement(id, force: force);
      await fetchRequirements();
      return true;
    } catch (e) {
      if (e is RequiresConfirmationException) {
        rethrow;
      }
      _errorMessage = 'Failed to delete requirement: $e';
      notifyListeners();
      return false;
    }
  }

  // ─── Semesters ────────────────────────────────────────────

  Future<void> fetchSemesters() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _semesters = await _adminService.getSemesters();
    } catch (e) {
      _errorMessage = 'Failed to load semesters: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createSemester(Map<String, dynamic> payload) async {
    try {
      await _adminService.createSemester(payload);
      await fetchSemesters();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateSemester(int id, Map<String, dynamic> payload) async {
    try {
      await _adminService.updateSemester(id, payload);
      await fetchSemesters();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteSemester(int id) async {
    try {
      await _adminService.deleteSemester(id);
      await fetchSemesters();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete semester: $e';
      notifyListeners();
      return false;
    }
  }
}
