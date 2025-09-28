import 'package:flutter/foundation.dart';
import 'package:oldtwitter/features/profile/data/services/user_profile_service.dart';

class UserProfileProvider extends ChangeNotifier {
  Map<String, dynamic>? _userProfile;
  List<Map<String, dynamic>> _userTweets = [];
  bool _isLoading = false;
  String? _errorMessage;

  Map<String, dynamic>? get userProfile => _userProfile;
  List<Map<String, dynamic>> get userTweets => _userTweets;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadUserProfile(String username) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _userProfile = await UserProfileService.getUser(username);
      await loadUserTweets(username);
    } catch (e) {
      _errorMessage = 'Falha ao carregar perfil: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadUserTweets(String username) async {
    try {
      _userTweets = await UserProfileService.getUserTweets(username);
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Falha ao carregar tweets: ${e.toString()}';
      _userTweets = [];
      notifyListeners();
      rethrow;
    }
  }

  Future<void> followUser(String username) async {
    try {
      await UserProfileService.followUser(username);
      if (_userProfile != null) {
        _userProfile = {
          ..._userProfile!,
          'following': true,
        };
      }
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Falha ao seguir usuário: ${e.toString()}';
      rethrow;
    }
  }

  Future<void> unfollowUser(String username) async {
    try {
      await UserProfileService.unfollowUser(username);
      if (_userProfile != null) {
        _userProfile = {
          ..._userProfile!,
          'following': false,
        };
      }
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Falha ao deixar de seguir usuário: ${e.toString()}';
      rethrow;
    }
  }

  Future<void> removeTweet(int tweetId) async {
    final index = _userTweets.indexWhere((tweet) => tweet['id'] == tweetId);
    if (index != -1) {
      _userTweets.removeAt(index);
      notifyListeners();
    }
  }
}

