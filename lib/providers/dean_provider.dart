import 'package:flutter/material.dart';
import '../services/dean_service.dart';

class DeanProvider extends ChangeNotifier {
  final DeanService _deanService = DeanService();

  List<Map<String, dynamic>> _reports = [];
  List<Map<String, dynamic>> _departments = [];
  String _selectedDepartment = '';
  bool _isLoading = false;
  String? _errorMessage;

  List<Map<String, dynamic>> get reports => _reports;
  List<Map<String, dynamic>> get departments => _departments;
  String get selectedDepartment => _selectedDepartment;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void setSelectedDepartment(String value) {
    _selectedDepartment = value;
    notifyListeners();
    fetchReports();
  }

  Future<void> fetchDepartments() async {
    try {
      _departments = await _deanService.getDepartments();
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load departments: $e';
      notifyListeners();
    }
  }

  Future<void> fetchReports() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _reports = await _deanService.getReports(
        departmentId: _selectedDepartment.isNotEmpty
            ? _selectedDepartment
            : null,
      );
    } catch (e) {
      _errorMessage = 'Failed to load reports: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAll() async {
    await fetchDepartments();
    await fetchReports();
  }

  // Aggregate stats
  int get totalSubmissions =>
      _reports.fold(0, (sum, r) => sum + ((r['total'] ?? 0) as int));
  int get approvedSubmissions =>
      _reports.fold(0, (sum, r) => sum + ((r['approved'] ?? 0) as int));
  int get pendingSubmissions =>
      _reports.fold(0, (sum, r) => sum + ((r['pending'] ?? 0) as int));
  int get rejectedSubmissions =>
      _reports.fold(0, (sum, r) => sum + ((r['rejected'] ?? 0) as int));
  int get complianceRate => totalSubmissions > 0
      ? ((approvedSubmissions / totalSubmissions) * 100).round()
      : 0;
}
