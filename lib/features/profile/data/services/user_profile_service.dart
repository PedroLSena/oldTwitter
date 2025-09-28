import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:oldtwitter/shared/data/services/base_api_service.dart';

class UserProfileService extends BaseApiService {
  static Future<Map<String, dynamic>> createUser(
    String username,
    String displayName,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('${BaseApiService.baseUrl}/users'),
      headers: BaseApiService.headers,
      body: jsonEncode({
        'user': {
          'login': username,
          'name': displayName,
          'password': password,
          'password_confirmation': password,
        },
      }),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Falha ao criar usuário');
    }
  }

  static Future<Map<String, dynamic>> updateUser(
    String displayName, {
    String? password,
  }) async {
    final Map<String, dynamic> userData = {'name': displayName};
    if (password != null) {
      userData['password'] = password;
      userData['password_confirmation'] = password;
    }

    final response = await http.patch(
      Uri.parse('${BaseApiService.baseUrl}/users/1'),
      headers: BaseApiService.headers,
      body: jsonEncode({'user': userData}),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Falha ao atualizar usuário');
    }
  }

  static Future<void> deleteUser() async {
    final response = await http.delete(
      Uri.parse('${BaseApiService.baseUrl}/users/1'),
      headers: BaseApiService.headers,
    );

    if (response.statusCode != 204) {
      throw Exception('Falha ao excluir usuário');
    }
  }

  static Future<Map<String, dynamic>> getUser(String username) async {
    final response = await http.get(
      Uri.parse('${BaseApiService.baseUrl}/users/$username'),
      headers: BaseApiService.headers,
    );

    if (response.statusCode == 200) {
      final userData = jsonDecode(response.body);
      
      // Busca os seguidores e seguindo para calcular os contadores
      try {
        final followers = await getFollowers(username);
        final following = await getFollowing(username);
        
        userData['followers_count'] = followers.length;
        userData['following_count'] = following.length;
      } catch (e) {
        // Se não conseguir buscar os contadores, define como 0
        userData['followers_count'] = 0;
        userData['following_count'] = 0;
      }
      
      return userData;
    } else {
      throw Exception('Falha ao carregar usuário');
    }
  }

  static Future<List<Map<String, dynamic>>> getFollowers(String username) async {
    final response = await http.get(
      Uri.parse('${BaseApiService.baseUrl}/users/$username/followers'),
      headers: BaseApiService.headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      return [];
    }
  }

  static Future<List<Map<String, dynamic>>> getFollowing(String username) async {
    // Como a API não tem endpoint para listar quem o usuário segue,
    // vamos retornar uma lista vazia por enquanto
    // TODO: Implementar quando a API tiver esse endpoint
    return [];
  }

  static Future<List<Map<String, dynamic>>> getUserTweets(String username) async {
    final response = await http.get(
      Uri.parse('${BaseApiService.baseUrl}/users/$username/posts'),
      headers: BaseApiService.headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Falha ao carregar tweets do usuário');
    }
  }

  static Future<void> followUser(String username) async {
    final response = await http.post(
      Uri.parse('${BaseApiService.baseUrl}/users/$username/followers'),
      headers: BaseApiService.headers,
    );

    if (response.statusCode != 201) {
      throw Exception('Falha ao seguir usuário');
    }
  }

  static Future<void> unfollowUser(String username) async {
    final response = await http.delete(
      Uri.parse('${BaseApiService.baseUrl}/users/$username/followers/1'),
      headers: BaseApiService.headers,
    );

    if (response.statusCode != 204) {
      throw Exception('Falha ao deixar de seguir usuário');
    }
  }
}

