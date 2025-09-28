import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:oldtwitter/shared/data/services/base_api_service.dart';

class TweetDetailsService extends BaseApiService {
  static Future<List<Map<String, dynamic>>> getReplies(
    int tweetId, {
    int page = 1,
  }) async {
    final queryParams = {'page': page.toString()};
    
    final response = await http.get(
      Uri.parse('${BaseApiService.baseUrl}/posts/$tweetId/replies')
          .replace(queryParameters: queryParams),
      headers: BaseApiService.headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Falha ao carregar respostas');
    }
  }

  static Future<Map<String, dynamic>> createReply(
    int tweetId,
    String content,
  ) async {
    final response = await http.post(
      Uri.parse('${BaseApiService.baseUrl}/posts/$tweetId/replies'),
      headers: BaseApiService.headers,
      body: jsonEncode({
        'reply': {
          'message': content,
        },
      }),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Falha ao criar resposta');
    }
  }

  static Future<List<Map<String, dynamic>>> getLikes(int tweetId) async {
    final response = await http.get(
      Uri.parse('${BaseApiService.baseUrl}/posts/$tweetId/likes'),
      headers: BaseApiService.headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Falha ao carregar curtidas');
    }
  }
}

