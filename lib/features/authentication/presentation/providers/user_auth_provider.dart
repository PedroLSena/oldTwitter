import 'package:flutter/foundation.dart';
import 'package:oldtwitter/features/authentication/data/services/user_auth_service.dart';
import 'package:oldtwitter/features/profile/data/services/user_profile_service.dart';
import 'package:oldtwitter/shared/data/services/base_api_service.dart';

class UserAuthProvider extends ChangeNotifier {
  Map<String, dynamic>? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  // Lista de seguidores do usuário autenticado (para tela de "Seguidores")
  List<Map<String, dynamic>> _followers = [];
  // Mapa de usuários que EU sigo -> id da relação, necessário para desfazer follow
  final Map<String, int> _followingRelationIds = {};

  bool get isLoading => _isLoading;
  bool get isSignedIn => _currentUser != null;
  Map<String, dynamic>? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;
  List<Map<String, dynamic>> get followers => _followers;
  bool isFollowing(String login) => _followingRelationIds.containsKey(login);

  Future<void> signIn(String username, String password) async {
    if (username.isEmpty || password.isEmpty) {
      _errorMessage = 'Username e senha são obrigatórios';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final responseData = await UserAuthService.signIn(username, password);
      _currentUser = {
        'username': responseData['user_login'],
        'displayName': responseData['user_name'],
      };
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signUp(String username, String displayName, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await UserProfileService.createUser(username, displayName, password);
      await signIn(username, password);
    } catch (e) {
      _errorMessage = 'Falha ao criar conta: ${e.toString()}';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateUserProfile(String displayName, {String? newPassword}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updatedUserData = await UserProfileService.updateUser(displayName, password: newPassword);
      _currentUser = updatedUserData;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Falha ao atualizar perfil: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteUserAccount() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await UserProfileService.deleteUser();
      await signOut();
    } catch (e) {
      _errorMessage = 'Falha ao excluir conta: ${e.toString()}';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    try {
      _isLoading = true;
      notifyListeners();

      // Limpa dados locais
      _currentUser = null;
      BaseApiService.setAuthToken(null);
      
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Erro ao fazer logout: ${e.toString()}';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleFollow(String login) async {
    try {
      final relationId = _followingRelationIds[login];
      final isFollowing = relationId != null;
      if (isFollowing) {
        await UserAuthService.unfollowUser(login, relationId);
        _followingRelationIds.remove(login);
      } else {
        final relation = await UserAuthService.followUser(login);
        if (relation == null || relation['id'] == null) {
          throw Exception('Resposta inválida ao seguir usuário.');
        }
        _followingRelationIds[login] = relation['id'] as int;
      }
      notifyListeners();
    } catch (e) {
      throw Exception('Erro ao seguir/desseguir usuário: $e');
    }
  }

  Future<void> fetchFollowers(String login) async {
    try {
      final followers = await UserAuthService.listFollowers(login);
      if (followers == null) {
        throw Exception('Nenhum seguidor encontrado.');
      }
      _followers = followers.map((follower) {
        return {
          'id': follower['id']?.toString() ?? '0',
          'login': follower['login'] ?? 'desconhecido',
          'name': follower['name'] ?? 'Usuário desconhecido',
        };
      }).toList();
      notifyListeners();
    } catch (e) {
      throw Exception('Erro ao listar seguidores: $e');
    }
  }
}

