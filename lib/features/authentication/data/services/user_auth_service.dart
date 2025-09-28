import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:oldtwitter/shared/data/services/base_api_service.dart';

class UserAuthService {
  static Future<Map<String, dynamic>> signIn(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('${BaseApiService.baseUrl}/sessions'),
        headers: BaseApiService.headers,
        body: jsonEncode({
          'login': username,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        BaseApiService.setAuthToken(data['token']);
        return data;
      } else {
        throw Exception('Credenciais inválidas');
      }
    } catch (e) {
      throw Exception('Falha ao fazer login: ${e.toString()}');
    }
  }

  static void signOut() {
    BaseApiService.setAuthToken(null);
  }

  static Future<Map<String, dynamic>?> followUser(String login) async {
    final response = await BaseApiService().post('/users/$login/followers');
    if (response == null || response['id'] == null) {
      throw Exception('Resposta inválida ao seguir usuário.');
    }
    return Map<String, dynamic>.from(response);
  }

  static Future<void> unfollowUser(String login, int followerId) async {
    await BaseApiService().delete('/users/$login/followers/$followerId');
  }

  static Future<List<Map<String, dynamic>>> listFollowers(String login) async {
    final response = await BaseApiService().get('/users/$login/followers');
    if (response == null || response is! List) {
      throw Exception('Resposta inválida ao listar seguidores.');
    }
    return List<Map<String, dynamic>>.from(response);
  }
}

