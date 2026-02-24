import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../models/checklist_model.dart';
import '../services/auth_service.dart';
import '../config/constants.dart';

class FacultyService {
  final AuthService _authService = AuthService();

  Future<List<ChecklistItem>> getChecklist() async {
    final token = await _authService.getToken();
    final response = await http.get(
      Uri.parse('${ApiConstants.baseUrl}/api/submissions/checklist'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((item) => ChecklistItem.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load checklist');
    }
  }

  Future<List<NotificationItem>> getNotifications() async {
    final token = await _authService.getToken();
    final response = await http.get(
      Uri.parse('${ApiConstants.baseUrl}/api/notifications'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((item) => NotificationItem.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load notifications');
    }
  }

  Future<void> markNotificationAsRead(int notificationId) async {
    final token = await _authService.getToken();
    await http.put(
      Uri.parse(
        '${ApiConstants.baseUrl}/api/notifications/$notificationId/read',
      ),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );
  }

  Future<void> uploadSubmission(int requirementId, File file) async {
    final token = await _authService.getToken();
    var request = http.MultipartRequest(
      'POST',
      Uri.parse('${ApiConstants.baseUrl}/api/submissions/upload'),
    );

    request.headers['Authorization'] = 'Bearer $token';
    request.fields['requirement_id'] = requirementId.toString();

    // Determine the content type based on the file extension
    String filename = file.path.split('/').last;
    String extension = filename.split('.').last.toLowerCase();

    // Default to 'application/octet-stream' unless specifically PDF or Image
    MediaType contentType = MediaType('application', 'octet-stream');
    if (extension == 'pdf') {
      contentType = MediaType('application', 'pdf');
    } else if (['jpg', 'jpeg', 'png'].contains(extension)) {
      contentType = MediaType('image', extension);
    }

    request.files.add(
      await http.MultipartFile.fromPath(
        'document',
        file.path,
        contentType: contentType,
      ),
    );

    var response = await request.send();

    if (response.statusCode != 200) {
      final respStr = await response.stream.bytesToString();
      throw Exception('Upload failed: $respStr');
    }
  }
}
