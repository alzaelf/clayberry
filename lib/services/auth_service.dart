import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  static const _storage = FlutterSecureStorage();
  
  static const String _baseUrl = 'https://task.itprojects.web.id/api';

  static Future<bool> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/login'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json', 
        },
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        
        final String token = responseData['data']['token'];

        await _storage.write(key: 'token', value: token);
        
        print('Login berhasil, token disimpan!');
        return true;
      } else {
        print('Login gagal: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Terjadi kesalahan: $e');
      return false;
    }
  }

  static Future<String?> getToken() async {
    return await _storage.read(key: 'token');
  }

  static Future<void> logout() async {
    await _storage.delete(key: 'token');
  }
}