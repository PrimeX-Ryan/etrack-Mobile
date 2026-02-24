import 'dart:convert';
import 'package:http/http.dart' as http;
import '../services/auth_service.dart';
import '../config/constants.dart';

class DeanService {
  final AuthService _authService = AuthService();

  Map<String, String> _headers(String? token) => {
    'Authorization': 'Bearer $token',
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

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

  Future<List<Map<String, dynamic>>> getReports({String? departmentId}) async {
    final token = await _authService.getToken();
    String url = '${ApiConstants.baseUrl}/api/reports';
    if (departmentId != null && departmentId.isNotEmpty) {
      url += '?department_id=$departmentId';
    }
    final response = await http.get(Uri.parse(url), headers: _headers(token));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to load reports');
    }
  }
}
