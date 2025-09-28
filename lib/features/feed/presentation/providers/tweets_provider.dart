import 'package:flutter/foundation.dart';
import 'package:oldtwitter/features/feed/data/services/tweets_service.dart';

class TweetsProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _tweets = [];
  bool _isLoading = false;
  String? _errorMessage;
  int _currentPage = 0;
  bool _hasMoreTweets = true;
  int _currentFeedType = 0;
  String? _currentSearchQuery;

  List<Map<String, dynamic>> get tweets => _tweets;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasMoreTweets => _hasMoreTweets;

  Future<void> loadTweets({
    int feedType = 0,
    String? searchQuery,
    bool refresh = false,
  }) async {
    if (refresh) {
      _currentPage = 0;
      _tweets = [];
      _hasMoreTweets = true;
      _currentFeedType = feedType;
      _currentSearchQuery = searchQuery;
    }

    if (_isLoading || (!_hasMoreTweets && !refresh)) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newTweets = await TweetsService.getTweets(
        page: _currentPage,
        feedType: _currentFeedType,
        searchQuery: _currentSearchQuery,
      );

      if (newTweets.isEmpty) {
        _hasMoreTweets = false;
      } else {
        // Garante que cada novo tweet tenha um timestamp válido
        for (final tweet in newTweets) {
          if (!tweet.containsKey('created_at') || tweet['created_at'] == null) {
            tweet['created_at'] = DateTime.now().toIso8601String();
          }
        }
        
        _tweets.addAll(newTweets);
        // Força a ordenação após cada carregamento
        _sortTweets();
        _currentPage++;
      }
    } catch (e) {
      _errorMessage = 'Falha ao carregar tweets: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createTweet(String content) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newTweet = await TweetsService.createTweet(content);
      _tweets.insert(0, newTweet);
      _sortTweets();
    } catch (e) {
      _errorMessage = 'Falha ao criar tweet: ${e.toString()}';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteTweet(int tweetId) async {
    if (tweetId <= 0) {
      _errorMessage = 'ID do tweet inválido';
      notifyListeners();
      return;
    }

    try {
      // Primeiro faz a chamada à API
      await TweetsService.deleteTweet(tweetId);
      
      // Se bem sucedido, remove localmente
      final index = _tweets.indexWhere((tweet) => tweet['id'] == tweetId);
      if (index != -1) {
        _tweets.removeAt(index);
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Falha ao excluir tweet: ${e.toString()}';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> likeTweet(int tweetId) async {
    if (tweetId <= 0) return;

    try {
      // Atualiza otimisticamente
      final index = _tweets.indexWhere((tweet) => tweet['id'] == tweetId);
      if (index != -1) {
        _tweets[index] = {
          ..._tweets[index],
          'liked': true,
        };
        notifyListeners();
      }

      // Faz a chamada à API
      await TweetsService.likeTweet(tweetId);
    } catch (e) {
      // Reverte em caso de erro
      final index = _tweets.indexWhere((tweet) => tweet['id'] == tweetId);
      if (index != -1) {
        _tweets[index] = {
          ..._tweets[index],
          'liked': false,
        };
        notifyListeners();
      }
      _errorMessage = 'Falha ao curtir tweet: ${e.toString()}';
    }
  }

  Future<void> unlikeTweet(int tweetId) async {
    if (tweetId <= 0) return;

    try {
      // Atualiza otimisticamente
      final index = _tweets.indexWhere((tweet) => tweet['id'] == tweetId);
      if (index != -1) {
        _tweets[index] = {
          ..._tweets[index],
          'liked': false,
        };
        notifyListeners();
      }

      // Faz a chamada à API
      await TweetsService.unlikeTweet(tweetId);
    } catch (e) {
      // Reverte em caso de erro
      final index = _tweets.indexWhere((tweet) => tweet['id'] == tweetId);
      if (index != -1) {
        _tweets[index] = {
          ..._tweets[index],
          'liked': true,
        };
        notifyListeners();
      }
      _errorMessage = 'Falha ao descurtir tweet: ${e.toString()}';
    }
  }

  Future<void> toggleDislike(String tweetId) async {
    try {
      // Simulação de chamada à API para descurtir um tweet
      final tweetIndex = _tweets.indexWhere((tweet) => tweet['id'] == tweetId);
      if (tweetIndex != -1) {
        _tweets[tweetIndex]['disliked'] = !(_tweets[tweetIndex]['disliked'] ?? false);
        notifyListeners();
      }
    } catch (e) {
      throw Exception('Erro ao descurtir o tweet: $e');
    }
  }

  Future<void> toggleFollow(String userId) async {
    try {
      final index = _tweets.indexWhere((tweet) => tweet['userId'] == userId);
      if (index != -1) {
        _tweets[index]['isFollowing'] = !(_tweets[index]['isFollowing'] ?? false);
        notifyListeners();
      }
    } catch (e) {
      throw Exception('Erro ao alternar seguir: $e');
    }
  }

  void _sortTweets() {
    _tweets.sort((a, b) {
      final DateTime dateA = DateTime.parse(a['created_at']);
      final DateTime dateB = DateTime.parse(b['created_at']);
      return dateB.compareTo(dateA);
    });
  }
}

