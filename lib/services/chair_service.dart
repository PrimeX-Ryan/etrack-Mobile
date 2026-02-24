import 'dart:convert';
import 'package:http/http.dart' as http;
import '../services/auth_service.dart';
import '../config/constants.dart';

class ChairService {
  final AuthService _authService = AuthService();

  Map<String, String> _headers(String? token) => {
    'Authorization': 'Bearer $token',
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  Future<List<Map<String, dynamic>>> getReviews() async {
    final token = await _authService.getToken();
    final response = await http.get(
      Uri.parse('${ApiConstants.baseUrl}/api/reviews'),
      headers: _headers(token),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to load reviews');
    }
  }

  Future<Map<String, dynamic>> getCompliance() async {
    final token = await _authService.getToken();
    final response = await http.get(
      Uri.parse('${ApiConstants.baseUrl}/api/compliance'),
      headers: _headers(token),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load compliance data');
    }
  }

  Future<void> submitReview(
    int submissionId,
    String status,
    String remarks,
  ) async {
    final token = await _authService.getToken();
    final response = await http.post(
      Uri.parse('${ApiConstants.baseUrl}/api/reviews/$submissionId'),
      headers: _headers(token),
      body: jsonEncode({'status': status, 'remarks': remarks}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to submit review');
    }
  }

  Future<List<int>> downloadSubmission(int submissionId) async {
    final token = await _authService.getToken();
    final response = await http.get(
      Uri.parse(
        '${ApiConstants.baseUrl}/api/submissions/$submissionId/download',
      ),
      headers: {'Authorization': 'Bearer $token', 'Accept': '*/*'},
    );

    if (response.statusCode == 200) {
      return response.bodyBytes.toList();
    } else {
      throw Exception('Failed to download file');
    }
  }
}
