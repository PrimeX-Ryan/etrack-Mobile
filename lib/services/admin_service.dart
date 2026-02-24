import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/admin_user_model.dart';
import '../services/auth_service.dart';
import '../config/constants.dart';

class AdminService {
  final AuthService _authService = AuthService();

  Map<String, String> _headers(String? token) => {
    'Authorization': 'Bearer $token',
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  // ─── Users ───────────────────────────────────────────────

  Future<List<AdminUser>> getUsers() async {
    final token = await _authService.getToken();
    final response = await http.get(
      Uri.parse('${ApiConstants.baseUrl}/api/admin/users'),
      headers: _headers(token),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((item) => AdminUser.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load users');
    }
  }

  Future<void> createUser(Map<String, dynamic> payload) async {
    final token = await _authService.getToken();
    final response = await http.post(
      Uri.parse('${ApiConstants.baseUrl}/api/admin/users'),
      headers: _headers(token),
      body: jsonEncode(payload),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      final data = jsonDecode(response.body);
      throw Exception(data['message'] ?? 'Failed to create user');
    }
  }

  Future<void> updateUser(int userId, Map<String, dynamic> payload) async {
    final token = await _authService.getToken();
    final response = await http.put(
      Uri.parse('${ApiConstants.baseUrl}/api/admin/users/$userId'),
      headers: _headers(token),
      body: jsonEncode(payload),
    );

    if (response.statusCode != 200) {
      final data = jsonDecode(response.body);
      throw Exception(data['message'] ?? 'Failed to update user');
    }
  }

  Future<void> approveUser(int userId) async {
    final token = await _authService.getToken();
    final response = await http.post(
      Uri.parse('${ApiConstants.baseUrl}/api/admin/users/$userId/approve'),
      headers: _headers(token),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to approve user');
    }
  }

  Future<void> deleteUser(int userId) async {
    final token = await _authService.getToken();
    final response = await http.delete(
      Uri.parse('${ApiConstants.baseUrl}/api/admin/users/$userId'),
      headers: _headers(token),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete user');
    }
  }

  Future<List<Map<String, dynamic>>> getUserSubmissions(int userId) async {
    final token = await _authService.getToken();
    final response = await http.get(
      Uri.parse('${ApiConstants.baseUrl}/api/admin/users/$userId/submissions'),
      headers: _headers(token),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to load submissions');
    }
  }

  // ─── Departments ──────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getDepartments() async {
    final token = await _authService.getToken();
    final response = await http.get(
      Uri.parse('${ApiConstants.baseUrl}/api/departments'),
      headers: _headers(token),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to load departments');
    }
  }

  // ─── Requirements ─────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getRequirements() async {
    final token = await _authService.getToken();
    final response = await http.get(
      Uri.parse('${ApiConstants.baseUrl}/api/admin/requirements'),
      headers: _headers(token),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to load requirements');
    }
  }

  Future<void> createRequirement(Map<String, dynamic> payload) async {
    final token = await _authService.getToken();
    final response = await http.post(
      Uri.parse('${ApiConstants.baseUrl}/api/admin/requirements'),
      headers: _headers(token),
      body: jsonEncode(payload),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      final data = jsonDecode(response.body);
      throw Exception(data['message'] ?? 'Failed to create requirement');
    }
  }

  Future<void> updateRequirement(int id, Map<String, dynamic> payload) async {
    final token = await _authService.getToken();
    final response = await http.put(
      Uri.parse('${ApiConstants.baseUrl}/api/admin/requirements/$id'),
      headers: _headers(token),
      body: jsonEncode(payload),
    );

    if (response.statusCode != 200) {
      final data = jsonDecode(response.body);
      throw Exception(data['message'] ?? 'Failed to update requirement');
    }
  }

  Future<void> deleteRequirement(int id, {bool force = false}) async {
    final token = await _authService.getToken();
    final uri = force
        ? '${ApiConstants.baseUrl}/api/admin/requirements/$id?force=true'
        : '${ApiConstants.baseUrl}/api/admin/requirements/$id';
    final response = await http.delete(
      Uri.parse(uri),
      headers: _headers(token),
    );

    if (response.statusCode == 422) {
      final data = jsonDecode(response.body);
      if (data['requires_confirmation'] == true) {
        throw RequiresConfirmationException(
          data['submission_count'] ?? 0,
          data['message'] ?? 'This requirement has submissions.',
        );
      }
    }

    if (response.statusCode != 200) {
      throw Exception('Failed to delete requirement');
    }
  }

  // ─── Semesters ────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getSemesters() async {
    final token = await _authService.getToken();
    final response = await http.get(
      Uri.parse('${ApiConstants.baseUrl}/api/semesters'),
      headers: _headers(token),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to load semesters');
    }
  }

  Future<void> createSemester(Map<String, dynamic> payload) async {
    final token = await _authService.getToken();
    final response = await http.post(
      Uri.parse('${ApiConstants.baseUrl}/api/semesters'),
      headers: _headers(token),
      body: jsonEncode(payload),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      final data = jsonDecode(response.body);
      throw Exception(data['message'] ?? 'Failed to create semester');
    }
  }

  Future<void> updateSemester(int id, Map<String, dynamic> payload) async {
    final token = await _authService.getToken();
    final response = await http.put(
      Uri.parse('${ApiConstants.baseUrl}/api/semesters/$id'),
      headers: _headers(token),
      body: jsonEncode(payload),
    );

    if (response.statusCode != 200) {
      final data = jsonDecode(response.body);
      throw Exception(data['message'] ?? 'Failed to update semester');
    }
  }

  Future<void> deleteSemester(int id) async {
    final token = await _authService.getToken();
    final response = await http.delete(
      Uri.parse(
        '${ApiConstants.baseUrl}/api/semesters/$id?confirmation=delete',
      ),
      headers: _headers(token),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete semester');
    }
  }
}

class RequiresConfirmationException implements Exception {
  final int submissionCount;
  final String message;
  RequiresConfirmationException(this.submissionCount, this.message);
  @override
  String toString() => message;
}
