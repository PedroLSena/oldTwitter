import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:oldtwitter/shared/data/services/base_api_service.dart';

class TweetsService extends BaseApiService {
  static Future<List<Map<String, dynamic>>> getTweets({
    int feedType = 0,
    String? searchQuery,
    int page = 0,
  }) async {
    final queryParams = <String, String>{
      'page': page.toString(),
      'feed': feedType.toString(),
      if (searchQuery != null && searchQuery.isNotEmpty) 'search': searchQuery,
    };

    final response = await http.get(
      Uri.parse('${BaseApiService.baseUrl}/posts')
          .replace(queryParameters: queryParams),
      headers: BaseApiService.headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Falha ao carregar tweets');
    }
  }

  static Future<Map<String, dynamic>> createTweet(String content) async {
    final response = await http.post(
      Uri.parse('${BaseApiService.baseUrl}/posts'),
      headers: BaseApiService.headers,
      body: jsonEncode({
        'post': {'message': content},
      }),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Falha ao criar tweet');
    }
  }

  static Future<void> deleteTweet(int tweetId) async {
    final response = await http.delete(
      Uri.parse('${BaseApiService.baseUrl}/posts/$tweetId'),
      headers: BaseApiService.headers,
    );

    if (response.statusCode != 204) {
      throw Exception('Falha ao excluir tweet');
    }
  }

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

  static Future<void> likeTweet(int tweetId) async {
    final response = await http.post(
      Uri.parse('${BaseApiService.baseUrl}/posts/$tweetId/likes'),
      headers: BaseApiService.headers,
    );

    if (response.statusCode != 201) {
      throw Exception('Falha ao curtir tweet');
    }
  }

  static Future<void> unlikeTweet(int tweetId) async {
    final response = await http.delete(
      Uri.parse('${BaseApiService.baseUrl}/posts/$tweetId/likes/1'),
      headers: BaseApiService.headers,
    );

    if (response.statusCode != 204) {
      throw Exception('Falha ao descurtir tweet');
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

