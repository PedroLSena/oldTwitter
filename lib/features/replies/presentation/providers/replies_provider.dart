import 'package:flutter/foundation.dart';
import 'package:oldtwitter/features/replies/data/services/replies_service.dart';

class RepliesProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _replies = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<Map<String, dynamic>> get replies => _replies;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadReplies(int tweetId) async {
    if (_isLoading) return;

    try {
      _isLoading = true;
      notifyListeners();

      final replies = await RepliesService.getReplies(tweetId);
      _replies = replies;
      _errorMessage = null;

      // Ordena as respostas por data
      _sortReplies();
    } catch (e) {
      _errorMessage = e.toString();
      print('Erro ao carregar respostas: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createReply(int tweetId, String content) async {
    if (content.trim().isEmpty) return;

    try {
      _isLoading = true;
      notifyListeners();

      final newReply = await RepliesService.createReply(
        tweetId,
        content.trim(),
      );

      _replies.insert(0, newReply);
      _errorMessage = null;

      // Recarrega todas as respostas para garantir consistência
      await loadReplies(tweetId);
    } catch (e) {
      print('Erro ao criar resposta: $e');
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteReply(int tweetId, int replyId) async {
    try {
      await RepliesService.deleteReply(tweetId, replyId);
      _replies.removeWhere((reply) => reply['id'] == replyId);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Falha ao excluir resposta: ${e.toString()}';
      rethrow;
    }
  }

  void _sortReplies() {
    try {
      _replies.sort((a, b) {
        final DateTime dateA = DateTime.parse(a['created_at'] ?? '');
        final DateTime dateB = DateTime.parse(b['created_at'] ?? '');
        return dateB.compareTo(dateA);
      });
    } catch (e) {
      print('Erro ao ordenar respostas: $e');
    }
  }
}

