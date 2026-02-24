import 'package:flutter/material.dart';
import '../services/chair_service.dart';

class ChairProvider extends ChangeNotifier {
  final ChairService _chairService = ChairService();

  List<Map<String, dynamic>> _submissions = [];
  Map<String, dynamic>? _complianceData;
  bool _isLoading = false;
  String? _errorMessage;

  List<Map<String, dynamic>> get submissions => _submissions;
  Map<String, dynamic>? get complianceData => _complianceData;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _chairService.getReviews(),
        _chairService.getCompliance(),
      ]);
      _submissions = results[0] as List<Map<String, dynamic>>;
      _complianceData = results[1] as Map<String, dynamic>;
    } catch (e) {
      _errorMessage = 'Failed to load data: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> submitReview(
    int submissionId,
    String status,
    String remarks,
  ) async {
    try {
      await _chairService.submitReview(submissionId, status, remarks);
      await fetchData();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to submit review: $e';
      notifyListeners();
      return false;
    }
  }
}
