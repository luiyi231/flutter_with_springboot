import '../api/dio_client.dart';
import 'package:dio/dio.dart';

class AuthRepository {
  Future<String?> login(String email, String password) async {
    try {
      final response = await DioClient().dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });

      return response.data['token'];
    } catch (e) {
      print('Login error: $e');
      return null;
    }
  }

  Future<String?> register(String firstname, String lastname, String email, String password) async {
    try {
      final response = await DioClient().dio.post('/auth/register', data: {
        'firstname': firstname,
        'lastname': lastname,
        'email': email,
        'password': password,
      });

      final data = response.data;
      return data['token'] ?? data['accessToken'];
    } catch (e) {
      print('Register error: $e');
      return null;
    }
  }
}
