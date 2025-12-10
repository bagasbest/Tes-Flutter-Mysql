import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiService {
  // Emulator Android -> 10.0.2.2, Real device -> IP PC, Web/iOS -> localhost
  static String get baseUrl {
    if (kIsWeb ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.linux) {
      return 'http://localhost/sigma_backend'; // Web/desktop (Windows)
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2/sigma_backend'; // Android emulator
    }
    return 'http://localhost/sigma_backend'; // iOS simulator/other
  }

  // Menyimpan user yang sedang login di memori aplikasi sederhana
  static Map<String, dynamic>? currentUser;

  static Future<Map<String, dynamic>> login(
    String username,
    String password,
  ) async {
    try {
      final uri = Uri.parse('$baseUrl/api/login.php');
      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'username': username, 'password': password}),
          )
          .timeout(const Duration(seconds: 10));

      // Coba parse body terlepas dari status code agar pesan backend terlihat
      Map<String, dynamic>? parsed;
      try {
        parsed = jsonDecode(res.body) as Map<String, dynamic>;
      } catch (_) {
        parsed = null;
      }

      if (res.statusCode != 200) {
        return {
          'success': false,
          'message': (parsed != null && parsed['message'] != null)
              ? parsed['message'].toString()
              : 'Server error (${res.statusCode})',
          // debug info
          'statusCode': res.statusCode,
          'responseBody': res.body,
          'url': uri.toString(),
        };
      }

      final Map<String, dynamic> data = parsed ?? <String, dynamic>{};

      final result = {
        'success': data['success'] == true,
        'message': (data['message'] ?? 'Terjadi kesalahan').toString(),
        'user': data['user'],
      };

      if (result['success'] == true && result['user'] != null) {
        currentUser = Map<String, dynamic>.from(result['user'] as Map);
      }

      return result;
    } catch (e) {
      return {
        'success': false,
        'message':
            'Tidak dapat terhubung ke server. Pastikan XAMPP berjalan dan backend di folder htdocs.',
        'error': e.toString(),
      };
    }
  }

  static Future<Map<String, dynamic>> resetPassword(
    String email,
    String newPassword,
  ) async {
    try {
      final uri = Uri.parse('$baseUrl/api/forgot_password.php');
      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'new_password': newPassword}),
          )
          .timeout(const Duration(seconds: 10));

      Map<String, dynamic>? parsed;
      try {
        parsed = jsonDecode(res.body) as Map<String, dynamic>;
      } catch (_) {
        parsed = null;
      }

      if (res.statusCode != 200) {
        return {
          'success': false,
          'message': (parsed != null && parsed['message'] != null)
              ? parsed['message'].toString()
              : 'Server error (${res.statusCode})',
        };
      }

      return {
        'success': parsed?['success'] == true,
        'message': (parsed?['message'] ?? 'Terjadi kesalahan').toString(),
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server. Pastikan XAMPP berjalan.',
        'error': e.toString(),
      };
    }
  }

  static Future<Map<String, dynamic>> fetchSupervisors({
    String? search,
    String? majorId,
    String? programId,
    String? expertise,
  }) async {
    try {
      final query = <String, String>{};
      if (search != null && search.trim().isNotEmpty) {
        query['search'] = search.trim();
      }
      if (majorId != null && majorId.isNotEmpty) query['major_id'] = majorId;
      if (programId != null && programId.isNotEmpty) {
        query['program_id'] = programId;
      }
      if (expertise != null && expertise.trim().isNotEmpty) {
        query['expertise'] = expertise.trim();
      }

      final uri = Uri.parse(
        '$baseUrl/api/supervisors.php',
      ).replace(queryParameters: query.isEmpty ? null : query);
      final res = await http.get(uri).timeout(const Duration(seconds: 10));

      Map<String, dynamic>? parsed;
      try {
        parsed = jsonDecode(res.body) as Map<String, dynamic>;
      } catch (_) {
        parsed = null;
      }

      if (res.statusCode != 200) {
        return {
          'success': false,
          'message': (parsed != null && parsed['message'] != null)
              ? parsed['message'].toString()
              : 'Server error (${res.statusCode})',
        };
      }

      return {
        'success': parsed?['success'] == true,
        'message': (parsed?['message'] ?? '').toString(),
        'data': parsed?['data'] as List<dynamic>?,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server.',
        'error': e.toString(),
      };
    }
  }

  // Cek status mahasiswa pada tabel students
  static Future<Map<String, dynamic>> getStudentStatus(int userId) async {
    try {
      final uri = Uri.parse(
        '$baseUrl/api/students.php',
      ).replace(queryParameters: {'user_id': userId.toString()});
      final res = await http.get(uri).timeout(const Duration(seconds: 10));

      Map<String, dynamic>? parsed;
      try {
        parsed = jsonDecode(res.body) as Map<String, dynamic>;
      } catch (_) {
        parsed = null;
      }

      if (res.statusCode != 200) {
        return {
          'success': false,
          'message': (parsed != null && parsed['message'] != null)
              ? parsed['message'].toString()
              : 'Server error (${res.statusCode})',
        };
      }

      return parsed ?? {'success': false, 'message': 'Invalid response'};
    } catch (e) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server.',
        'error': e.toString(),
      };
    }
  }

  // Insert/Update baris mahasiswa
  static Future<Map<String, dynamic>> insertStudent({
    required int userId,
    required String thesis,
    bool approved = false,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/api/students.php');
      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'user_id': userId,
              'thesis': thesis,
              'approved': approved,
            }),
          )
          .timeout(const Duration(seconds: 10));

      Map<String, dynamic>? parsed;
      try {
        parsed = jsonDecode(res.body) as Map<String, dynamic>;
      } catch (_) {
        parsed = null;
      }

      if (res.statusCode != 200) {
        return {
          'success': false,
          'message': (parsed != null && parsed['message'] != null)
              ? parsed['message'].toString()
              : 'Server error (${res.statusCode})',
        };
      }

      return parsed ?? {'success': false, 'message': 'Invalid response'};
    } catch (e) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server.',
        'error': e.toString(),
      };
    }
  }

  static void logout() {
    currentUser = null;
  }
}
