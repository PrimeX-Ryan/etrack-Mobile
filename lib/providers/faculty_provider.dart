import 'dart:io';
import 'package:flutter/material.dart';
import '../models/checklist_model.dart';
import '../services/faculty_service.dart';

class FacultyProvider extends ChangeNotifier {
  final FacultyService _facultyService = FacultyService();
  List<ChecklistItem> _checklist = [];
  List<NotificationItem> _notifications = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<ChecklistItem> get checklist => _checklist;
  List<NotificationItem> get notifications => _notifications;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get pendingCount =>
      _checklist.where((i) => i.status != 'approved').length;
  int get approvedCount =>
      _checklist.where((i) => i.status == 'approved').length;
  int get rejectedCount =>
      _checklist.where((i) => i.status == 'rejected').length;
  int get unreadNotificationsCount =>
      _notifications.where((n) => !n.read).length;

  Future<void> fetchChecklist() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _checklist = await _facultyService.getChecklist();
    } catch (e) {
      _errorMessage = 'Failed to load checklist: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchNotifications() async {
    try {
      _notifications = await _facultyService.getNotifications();
      notifyListeners();
    } catch (e) {
      print('Failed to load notifications: $e');
    }
  }

  Future<void> refreshData() async {
    await Future.wait([fetchChecklist(), fetchNotifications()]);
  }

  Future<void> markNotificationAsRead(int id) async {
    try {
      await _facultyService.markNotificationAsRead(id);
      final index = _notifications.indexWhere((n) => n.id == id);
      if (index != -1) {
        _notifications[index] = NotificationItem(
          id: _notifications[index].id,
          message: _notifications[index].message,
          read: true,
          createdAt: _notifications[index].createdAt,
        );
        notifyListeners();
      }
    } catch (e) {
      print('Failed to mark notification as read: $e');
    }
  }

  Future<bool> uploadSubmission(int requirementId, File file) async {
    try {
      await _facultyService.uploadSubmission(requirementId, file);
      await fetchChecklist(); // Refresh list after upload
      return true;
    } catch (e) {
      _errorMessage = 'Upload failed: $e';
      notifyListeners();
      return false;
    }
  }
}
