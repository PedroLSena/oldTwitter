import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:oldtwitter/shared/data/services/base_api_service.dart';

class RepliesService extends BaseApiService {
  /// Lista todas as respostas de um tweet
  static Future<List<Map<String, dynamic>>> getReplies(int tweetId) async {
    try {
      // Valida parâmetro
      if (tweetId <= 0) throw Exception('ID do tweet inválido');

      // Constrói a URL
      final uri = Uri.parse('${BaseApiService.baseUrl}/posts/$tweetId/replies');

      // Log para debug
      print('📫 Buscando respostas - TWEET: $tweetId');
      print('URL: $uri');

      // Faz a requisição
      final response = await http.get(
        uri,
        headers: BaseApiService.headers,
      );

      // Log da resposta
      print('📥 Status: ${response.statusCode}');
      print('Resposta: ${response.body}');

      // Processa a resposta
      switch (response.statusCode) {
        case 200:
          final List<dynamic> data = jsonDecode(response.body);
          final replies = data.cast<Map<String, dynamic>>();
          
          print('✅ ${replies.length} respostas carregadas');
          return replies;

        case 401:
          throw Exception('Sessão expirada. Por favor, faça login novamente.');
        
        case 404:
          throw Exception('Tweet não encontrado');
        
        default:
          throw Exception(
            'Erro ${response.statusCode} ao carregar respostas: ${response.body}',
          );
      }
    } catch (e) {
      print('❌ Erro ao buscar respostas: $e');
      rethrow;
    }
  }

  // Cria uma nova resposta
  static Future<Map<String, dynamic>> createReply(
    int tweetId,
    String content,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('${BaseApiService.baseUrl}/posts/$tweetId/replies'),
        headers: {
          ...BaseApiService.headers,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'reply': {
            'message': content,
          },
        }),
      );

      print('Create reply status: ${response.statusCode}');
      print('Create reply body: ${response.body}');

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'Erro ${response.statusCode} ao criar resposta: ${response.body}',
        );
      }
    } catch (e) {
      print('Erro no createReply: $e');
      rethrow;
    }
  }

  // Delete uma resposta
  static Future<void> deleteReply(int tweetId, int replyId) async {
    try {
      final response = await http.delete(
        Uri.parse('${BaseApiService.baseUrl}/posts/$tweetId/replies/$replyId'),
        headers: BaseApiService.headers,
      );

      print('Delete reply status: ${response.statusCode}');

      if (response.statusCode != 204) {
        throw Exception(
          'Erro ${response.statusCode} ao deletar resposta',
        );
      }
    } catch (e) {
      print('Erro no deleteReply: $e');
      rethrow;
    }
  }
}

