import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../models/app_user.dart';
import '../models/attendance_result.dart';
import '../models/attendance_summary.dart';
import '../models/dashboard_stats.dart';
import '../models/lesson.dart';
import '../models/lesson_report.dart';
import '../models/student.dart';
import 'settings_service.dart';

class ApiService {
  Future<String> _baseUrl() async {
    final (ip, port) = await SettingsService().load();
    return 'http://$ip:$port/api';
  }

  Future<Student> createStudent({
    required String studentNumber,
    required String firstName,
    required String lastName,
    required String department,
    required String className,
    String? email,
  }) async {
    final baseUrl = await _baseUrl();

    final response = await http.post(
      Uri.parse('$baseUrl/students'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'student_number': studentNumber,
        'first_name': firstName,
        'last_name': lastName,
        'department': department,
        'class_name': className,
        'email': email,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception(
        'Öğrenci eklenemedi. HTTP: ${response.statusCode}\n${response.body}',
      );
    }

    final json = jsonDecode(response.body);
    return Student.fromJson(json['data']);
  }

  Future<void> uploadStudentPhotos({
    required int studentId,
    required List<XFile> photos,
  }) async {
    final baseUrl = await _baseUrl();

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/students/$studentId/photos'),
    );

    for (final photo in photos) {
      final bytes = await photo.readAsBytes();

      request.files.add(
        http.MultipartFile.fromBytes(
          'photos[]',
          bytes,
          filename: photo.name,
        ),
      );
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode != 201) {
      throw Exception(
        'Fotoğraflar yüklenemedi. HTTP: ${response.statusCode}\n${response.body}',
      );
    }
  }

  Future<LessonReport> getLessonReport(int lessonId) async {
    final baseUrl = await _baseUrl();

    final response = await http.get(
      Uri.parse('$baseUrl/lessons/$lessonId/report'),
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode != 200) {
      throw Exception('Katılım raporu alınamadı. HTTP: ${response.statusCode}');
    }

    final Map<String, dynamic> json = jsonDecode(response.body);

    if (json['success'] != true) {
      throw Exception('Katılım raporu API başarısız cevap döndürdü.');
    }

    return LessonReport.fromJson(json);
  }

  Future<DashboardStats> getDashboardStats() async {
    final baseUrl = await _baseUrl();

    final response = await http.get(
      Uri.parse('$baseUrl/dashboard'),
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Dashboard verileri alınamadı. HTTP: ${response.statusCode}',
      );
    }

    final Map<String, dynamic> json = jsonDecode(response.body);

    if (json['success'] != true) {
      throw Exception('API başarısız cevap döndürdü.');
    }

    return DashboardStats.fromJson(json['data']);
  }

  Future<List<Lesson>> getLessons() async {
    final baseUrl = await _baseUrl();

    final response = await http.get(
      Uri.parse('$baseUrl/lessons'),
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode != 200) {
      throw Exception('Dersler alınamadı. HTTP: ${response.statusCode}');
    }

    final Map<String, dynamic> json = jsonDecode(response.body);

    if (json['success'] != true) {
      throw Exception('API başarısız cevap döndürdü.');
    }

    final List data = json['data'];
    return data.map((item) => Lesson.fromJson(item)).toList();
  }

  Future<Lesson> getLessonDetail(int lessonId) async {
    final baseUrl = await _baseUrl();

    final response = await http.get(
      Uri.parse('$baseUrl/lessons/$lessonId'),
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode != 200) {
      throw Exception('Ders detayı alınamadı. HTTP: ${response.statusCode}');
    }

    final Map<String, dynamic> json = jsonDecode(response.body);

    if (json['success'] != true) {
      throw Exception('API başarısız cevap döndürdü.');
    }

    return Lesson.fromJson(json['data']);
  }

  Future<AttendanceResult> startAttendance({
    required int lessonId,
    required XFile image,
  }) async {
    final baseUrl = await _baseUrl();

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/attendance/start'),
    );

    request.fields['lesson_id'] = lessonId.toString();

    final bytes = await image.readAsBytes();

    request.files.add(
      http.MultipartFile.fromBytes(
        'image',
        bytes,
        filename: image.name,
      ),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode != 201) {
      throw Exception(
        'Yoklama başlatılamadı. HTTP: ${response.statusCode}\n${response.body}',
      );
    }

    final Map<String, dynamic> json = jsonDecode(response.body);

    if (json['success'] != true) {
      throw Exception('Yoklama API başarısız cevap döndürdü.');
    }

    final int attendanceId = json['attendance']['id'];
    return getAttendanceResult(attendanceId);
  }

  Future<AttendanceResult> getAttendanceResult(int attendanceId) async {
    final baseUrl = await _baseUrl();

    final response = await http.get(
      Uri.parse('$baseUrl/attendance/$attendanceId'),
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Yoklama sonucu alınamadı. HTTP: ${response.statusCode}',
      );
    }

    final Map<String, dynamic> json = jsonDecode(response.body);

    if (json['success'] != true) {
      throw Exception('Yoklama sonucu API başarısız cevap döndürdü.');
    }

    return AttendanceResult.fromJson(json);
  }

  Future<List<AttendanceSummary>> getAttendances() async {
    final baseUrl = await _baseUrl();

    final response = await http.get(
      Uri.parse('$baseUrl/attendances'),
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode != 200) {
      throw Exception('Yoklamalar alınamadı. HTTP: ${response.statusCode}');
    }

    final Map<String, dynamic> json = jsonDecode(response.body);

    if (json['success'] != true) {
      throw Exception('Yoklama listesi API başarısız cevap döndürdü.');
    }

    final List data = json['data'];
    return data.map((item) => AttendanceSummary.fromJson(item)).toList();
  }

  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    final baseUrl = await _baseUrl();

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/login'),
    );

    request.fields['login'] = email;
    request.fields['password'] = password;

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode != 200) {
      throw Exception(
        'Giriş başarısız. HTTP: ${response.statusCode}\n${response.body}',
      );
    }

    final Map<String, dynamic> json = jsonDecode(response.body);

    if (json['success'] != true) {
      throw Exception(json['message'] ?? 'Giriş başarısız');
    }

    return AppUser.fromJson(json['user']);
  }

  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
    required String role,
    String? studentNumber,
    String? department,
    String? className,
  }) async {
    final baseUrl = await _baseUrl();

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/register'),
    );

    request.fields['name'] = name;
    request.fields['email'] = email;
    request.fields['password'] = password;
    request.fields['role'] = role;

    if (role == 'student') {
      request.fields['student_number'] = studentNumber ?? '';
      request.fields['department'] = department ?? '';
      request.fields['class_name'] = className ?? '';
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Kayıt başarısız: ${response.body}');
    }

    final Map<String, dynamic> json = jsonDecode(response.body);

    if (json['success'] != true) {
      throw Exception(json['message'] ?? 'Kayıt başarısız');
    }

    return AppUser.fromJson(json['user']);
  }
  Future<List<dynamic>> getStudentLessons(int studentId) async {
    final baseUrl = await _baseUrl();

    final response = await http.get(
      Uri.parse('$baseUrl/students/$studentId/lessons'),
      headers: {
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body['data'] ?? [];
    }

    throw Exception('Öğrenci dersleri getirilemedi.');
  }
  Future<List<dynamic>> getStudentAttendances(int studentId) async {
    final baseUrl = await _baseUrl();

    final response = await http.get(
      Uri.parse('$baseUrl/students/$studentId/attendances'),
      headers: {
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body['data'] ?? [];
    }

    throw Exception('Yoklama geçmişi getirilemedi.');
  }
  Future<List<dynamic>> getStudentTodayLessons(int studentId) async {
    final baseUrl = await _baseUrl();

    final response = await http.get(
      Uri.parse('$baseUrl/students/$studentId/today-lessons'),
      headers: {
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body['data'] ?? [];
    }

    throw Exception('Bugünkü dersler getirilemedi.');
  }
  Future<List<dynamic>> getStudentPhotos(int studentId) async {
    final baseUrl = await _baseUrl();

    final response = await http.get(
      Uri.parse('$baseUrl/students/$studentId/photos'),
      headers: {
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body['data'] ?? [];
    }

    throw Exception('Yüz fotoğrafları getirilemedi.');
  }
  Future<void> updateStudent({
    required int studentId,
    required String studentNumber,
    required String firstName,
    required String lastName,
    required String department,
    required String className,
    String? email,
  }) async {
    final baseUrl = await _baseUrl();

    final response = await http.put(
      Uri.parse('$baseUrl/students/$studentId'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'student_number': studentNumber,
        'first_name': firstName,
        'last_name': lastName,
        'department': department,
        'class_name': className,
        'email': email,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Öğrenci güncellenemedi.\n${response.body}');
    }
  }

  Future<void> deleteStudent(int studentId) async {
    final baseUrl = await _baseUrl();

    final response = await http.delete(
      Uri.parse('$baseUrl/students/$studentId'),
      headers: {
        'Accept': 'application/json',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Öğrenci silinemedi.\n${response.body}');
    }
  }
  Future<List<dynamic>> getStudents() async {
    final baseUrl = await _baseUrl();

    final response = await http.get(
      Uri.parse('$baseUrl/students'),
      headers: {
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body['data'] ?? [];
    }

    throw Exception('Öğrenciler getirilemedi.');
  }
  Future<void> deleteStudentPhoto(int photoId) async {
    final baseUrl = await _baseUrl();

    final response = await http.delete(
      Uri.parse('$baseUrl/student-photos/$photoId'),
      headers: {
        'Accept': 'application/json',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Fotoğraf silinemedi.\n${response.body}');
    }
  }
  Future<void> changePassword({
    required int userId,
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    final baseUrl = await _baseUrl();

    final response = await http.post(
      Uri.parse('$baseUrl/change-password'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'user_id': userId,
        'current_password': currentPassword,
        'new_password': newPassword,
        'new_password_confirmation': newPasswordConfirmation,
      }),
    );

    if (response.statusCode != 200) {
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? 'Şifre değiştirilemedi.');
    }
  }
  Future<String> storageUrl(String path) async {
    final baseUrl = await _baseUrl();
    final rootUrl = baseUrl.replaceAll('/api', '');

    return '$rootUrl/storage/$path';
  }
}