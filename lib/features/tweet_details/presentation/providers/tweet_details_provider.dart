import 'package:flutter/foundation.dart';
import 'package:oldtwitter/features/tweet_details/data/services/tweet_details_service.dart';

class TweetDetailsProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _replies = [];
  List<Map<String, dynamic>> _likes = [];
  bool _isLoading = false;
  String? _errorMessage;
  int _currentPage = 1;
  bool _hasMoreReplies = true;
  Map<String, dynamic>? _currentTweet;

  List<Map<String, dynamic>> get replies => _replies;
  List<Map<String, dynamic>> get likes => _likes;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasMoreReplies => _hasMoreReplies;
  Map<String, dynamic>? get currentTweet => _currentTweet;

  Future<void> loadReplies(int tweetId, {bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _replies = [];
      _hasMoreReplies = true;
    }

    if (_isLoading || (!_hasMoreReplies && !refresh)) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newReplies = await TweetDetailsService.getReplies(tweetId, page: _currentPage);
      
      if (newReplies.isEmpty) {
        _hasMoreReplies = false;
      } else {
        _replies.addAll(newReplies);
        _sortReplies();
        _currentPage++;
      }
    } catch (e) {
      _errorMessage = 'Falha ao carregar respostas: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadLikes(int tweetId) async {
    try {
      _likes = await TweetDetailsService.getLikes(tweetId);
    } catch (e) {
      _errorMessage = 'Falha ao carregar curtidas: ${e.toString()}';
    }
    notifyListeners();
  }

  Future<void> createReply(int tweetId, String content) async {
    if (content.trim().isEmpty) {
      _errorMessage = 'A resposta não pode estar vazia';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newReply = await TweetDetailsService.createReply(tweetId, content.trim());
      _replies.insert(0, newReply);
      _sortReplies();
    } catch (e) {
      _errorMessage = 'Falha ao criar resposta: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _sortReplies() {
    _replies.sort((a, b) {
      final DateTime dateA = DateTime.parse(a['created_at']);
      final DateTime dateB = DateTime.parse(b['created_at']);
      return dateB.compareTo(dateA);
    });
  }
}

