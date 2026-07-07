// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Untuk Windows desktop: 127.0.0.1:8000
  // Untuk HP Android (hubungkan ke WiFi yang sama): gunakan IP lokal PC
  // IP lokal PC kamu: 192.168.149.45
  static const String baseUrl = 'http://192.168.149.45:8000/api';

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return data; // contains 'token' and 'user'
    }
    throw Exception(data['message'] ?? 'Login gagal');
  }

  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String role,
    required String organisasi,
    String? nomorAnggota,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
        'role': role,
        'organisasi': organisasi,
        'nomor_anggota': nomorAnggota,
      }),
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 201) {
      return data;
    }
    throw Exception(data['message'] ?? 'Pendaftaran gagal');
  }

  static Future<List<dynamic>> getActivities(String token, {String? organisasi}) async {
    String url = '$baseUrl/activities';
    if (organisasi != null) {
      url += '?organisasi=$organisasi';
    }
    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data is Map && data.containsKey('data')) {
        return data['data'] as List<dynamic>;
      }
      return data as List<dynamic>;
    }
    throw Exception('Gagal memuat kegiatan');
  }

  static Future<Map<String, dynamic>> submitAttendance({
    required String token,
    required int activityId,
    required String qrToken,
    required double latitude,
    required double longitude,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/activities/$activityId/attend'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'qr_code_token': qrToken,
        'latitude': latitude,
        'longitude': longitude,
      }),
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      return data;
    }
    throw Exception(data['message'] ?? 'Absensi gagal');
  }

  static Future<List<dynamic>> getAttendanceHistory(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/attendances'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data is Map && data.containsKey('data')) {
        return data['data'] as List<dynamic>;
      }
      return data as List<dynamic>;
    }
    throw Exception('Gagal memuat riwayat absensi');
  }

  static Future<Map<String, dynamic>> getProfile(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/profile'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return data;
    }
    throw Exception(data['message'] ?? 'Gagal memuat profil');
  }

  static Future<List<dynamic>> getMembers(String token, {String? status, String? organisasi}) async {
    String url = '$baseUrl/members';
    List<String> params = [];
    if (status != null) {
      params.add('status=$status');
    }
    if (organisasi != null) {
      params.add('organisasi=$organisasi');
    }
    if (params.isNotEmpty) {
      url += '?${params.join('&')}';
    }
    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      if (data is Map && data.containsKey('data')) {
        return data['data'] as List<dynamic>;
      }
      return data as List<dynamic>;
    }
    throw Exception(data['message'] ?? 'Gagal memuat data anggota');
  }

  static Future<Map<String, dynamic>> updateMemberStatus({
    required String token,
    required int userId,
    required String status,
    String? alasanPenolakan,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/members/$userId/status'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'status': status,
        'alasan_penolakan': alasanPenolakan,
      }),
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return data;
    }
    throw Exception(data['message'] ?? 'Gagal memperbarui status keanggotaan');
  }

  static Future<Map<String, dynamic>> createActivity({
    required String token,
    required String title,
    String? description,
    required String date,
    required String startTime,
    required String endTime,
    String? locationName,
    int? radius,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/activities'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'title': title,
        'description': description,
        'date': date,
        'start_time': startTime,
        'end_time': endTime,
        'location_name': locationName,
        'radius': radius ?? 100,
      }),
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      return data;
    }
    throw Exception(data['message'] ?? 'Gagal membuat kegiatan');
  }

  static Future<Map<String, dynamic>> getActivityAttendees(String token, int activityId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/activities/$activityId/attendees'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return data;
    }
    throw Exception(data['message'] ?? 'Gagal memuat daftar peserta');
  }

  static Future<Map<String, dynamic>> updateActivity({
    required String token,
    required int activityId,
    required String title,
    String? description,
    required String date,
    required String startTime,
    required String endTime,
    String? locationName,
    int? radius,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/activities/$activityId'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'title': title,
        'description': description,
        'date': date,
        'start_time': startTime,
        'end_time': endTime,
        'location_name': locationName,
        'radius': radius ?? 100,
      }),
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return data;
    }
    throw Exception(data['message'] ?? 'Gagal memperbarui kegiatan');
  }

  static Future<Map<String, dynamic>> deleteActivity(String token, int activityId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/activities/$activityId'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return data;
    }
    throw Exception(data['message'] ?? 'Gagal menghapus kegiatan');
  }

  static Future<Map<String, dynamic>> deleteMember(String token, int userId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/members/$userId'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return data;
    }
    throw Exception(data['message'] ?? 'Gagal menghapus anggota');
  }

  static Future<List<String>> getOrganizations() async {
    final response = await http.get(
      Uri.parse('$baseUrl/organizations'),
      headers: {'Accept': 'application/json'},
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      final List<dynamic> list = data['data'] ?? [];
      return list.map((e) => e.toString()).toList();
    }
    throw Exception(data['message'] ?? 'Gagal mengambil daftar organisasi');
  }

  static Future<List<dynamic>> getAdminOrganizations(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/admin/organizations'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return data['data'] ?? [];
    }
    throw Exception(data['message'] ?? 'Gagal mengambil data organisasi');
  }

  static Future<Map<String, dynamic>> deleteOrganization(String token, String name) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/admin/organizations?name=${Uri.encodeQueryComponent(name)}'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return data;
    }
    throw Exception(data['message'] ?? 'Gagal menghapus organisasi');
  }

  static Future<List<String>> getPublicDivisions(String orgName) async {
    final response = await http.get(
      Uri.parse('$baseUrl/public/divisions?organisasi=${Uri.encodeQueryComponent(orgName)}'),
      headers: {'Accept': 'application/json'},
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      final List<dynamic> list = data['data'] ?? [];
      return list.map((e) => e.toString()).toList();
    }
    throw Exception(data['message'] ?? 'Gagal mengambil daftar devisi');
  }

  static Future<List<dynamic>> getDivisions(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/divisions'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return data['data'] ?? [];
    }
    throw Exception(data['message'] ?? 'Gagal mengambil data devisi');
  }

  static Future<Map<String, dynamic>> storeDivision(String token, String name) async {
    final response = await http.post(
      Uri.parse('$baseUrl/divisions'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({'name': name}),
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 201) {
      return data;
    }
    throw Exception(data['message'] ?? 'Gagal menambahkan devisi');
  }

  static Future<Map<String, dynamic>> deleteDivision(String token, int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/divisions/$id'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return data;
    }
    throw Exception(data['message'] ?? 'Gagal menghapus devisi');
  }
}

