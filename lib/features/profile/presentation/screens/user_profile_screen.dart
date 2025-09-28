import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:oldtwitter/features/profile/presentation/screens/edit_user_profile_screen.dart';
import 'package:oldtwitter/features/feed/presentation/widgets/tweet_card.dart';
import 'package:oldtwitter/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:oldtwitter/features/authentication/presentation/providers/user_auth_provider.dart';
import 'package:oldtwitter/core/app_theme.dart';

class UserProfileScreen extends StatefulWidget {
  final String? username;

  const UserProfileScreen({
    super.key,
    this.username,
  });

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProfile();
      _animationController.forward();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    if (!mounted) return;
    
    final username = widget.username ?? 
        context.read<UserAuthProvider>().currentUser!['username'];
    
    await context.read<UserProfileProvider>().loadUserProfile(username);
  }

  Future<void> _refreshProfile() async {
    await _loadProfile();
  }

  Widget _buildStatistic(BuildContext context, String value, String label) {
    final theme = Theme.of(context);
    
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.brightness == Brightness.light 
                ? OldTwitterTheme.darkGray 
                : OldTwitterTheme.white,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: OldTwitterTheme.mediumGray,
          ),
        ),
      ],
    );
  }

  Widget _buildFollowButton(UserProfileProvider profile, UserAuthProvider authProvider, String username) {
    final isFollowing = authProvider.isFollowing(username) ||
        (profile.userProfile?['following'] == true);

    return ElevatedButton.icon(
      onPressed: () async {
        try {
          await authProvider.toggleFollow(username);
          final nowFollowing = authProvider.isFollowing(username);
          if (profile.userProfile != null) {
            profile.userProfile!.update('following', (_) => nowFollowing, ifAbsent: () => nowFollowing);
            profile.notifyListeners();
          }
        } catch (e) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erro: ${e.toString()}'),
              backgroundColor: OldTwitterTheme.red,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }
      },
      icon: Icon(isFollowing ? Icons.person_remove : Icons.person_add),
      label: Text(isFollowing ? 'Deixar de Seguir' : 'Seguir'),
      style: ElevatedButton.styleFrom(
        backgroundColor: isFollowing ? OldTwitterTheme.mediumGray : OldTwitterTheme.primaryBlue,
        foregroundColor: OldTwitterTheme.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: theme.brightness == Brightness.light 
          ? OldTwitterTheme.lightGray 
          : OldTwitterTheme.darkGray,
      appBar: AppBar(
        backgroundColor: theme.brightness == Brightness.light 
            ? OldTwitterTheme.white 
            : OldTwitterTheme.darkGray,
        foregroundColor: theme.brightness == Brightness.light 
            ? OldTwitterTheme.darkGray 
            : OldTwitterTheme.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'Perfil',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Consumer<UserProfileProvider>(
            builder: (context, profile, child) {
              final isCurrentUser = widget.username == null || 
                  widget.username == context.read<UserAuthProvider>().currentUser?['username'];
              return Row(
                children: [
                  if (isCurrentUser)
                    IconButton(
                      icon: Icon(
                        Icons.edit,
                        color: OldTwitterTheme.primaryBlue,
                      ),
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const EditUserProfileScreen(),
                          ),
                        );
                        if (mounted) {
                          _loadProfile();
                        }
                      },
                    ),
                ],
              );
            },
          ),
        ],
      ),
      body: Consumer2<UserProfileProvider, UserAuthProvider>(
        builder: (context, profileProvider, authProvider, child) {
          final isCurrentUser = widget.username == null || 
              widget.username == authProvider.currentUser?['username'];

          if (profileProvider.isLoading) {
            return Center(
              child: CircularProgressIndicator(
                valueColor: const AlwaysStoppedAnimation<Color>(OldTwitterTheme.primaryBlue),
              ),
            );
          }

          if (profileProvider.errorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 64,
                      color: OldTwitterTheme.red,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Erro ao carregar perfil',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: OldTwitterTheme.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      profileProvider.errorMessage!,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: OldTwitterTheme.mediumGray,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () {
                        profileProvider.loadUserProfile(widget.username ?? 
                            authProvider.currentUser!['username']);
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Tentar novamente'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: OldTwitterTheme.primaryBlue,
                        foregroundColor: OldTwitterTheme.white,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          if (profileProvider.userProfile == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.person_off,
                    size: 64,
                    color: OldTwitterTheme.mediumGray,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Perfil não encontrado',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: OldTwitterTheme.mediumGray,
                    ),
                  ),
                ],
              ),
            );
          }

          return FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(24.0),
                    decoration: BoxDecoration(
                      color: theme.brightness == Brightness.light 
                          ? OldTwitterTheme.white 
                          : const Color(0xFF192734),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          spreadRadius: 0,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Hero(
                          tag: 'profile-${profileProvider.userProfile!['login']}',
                          child: CircleAvatar(
                            radius: 48,
                            backgroundColor: OldTwitterTheme.primaryBlue,
                            child: Text(
                              profileProvider.userProfile!['login'][0].toUpperCase(),
                              style: theme.textTheme.headlineMedium?.copyWith(
                                color: OldTwitterTheme.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          profileProvider.userProfile!['name'],
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.brightness == Brightness.light 
                                ? OldTwitterTheme.darkGray 
                                : OldTwitterTheme.white,
                          ),
                        ),
                        Text(
                          '@${profileProvider.userProfile!['login']}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: OldTwitterTheme.mediumGray,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildStatistic(
                              context,
                              (profileProvider.userProfile!['followers_count'] ?? 0).toString(),
                              'seguidores',
                            ),
                            const SizedBox(width: 32),
                            _buildStatistic(
                              context,
                              (profileProvider.userProfile!['following_count'] ?? 0).toString(),
                              'seguindo',
                            ),
                          ],
                        ),
                        if (!isCurrentUser) ...[
                          const SizedBox(height: 16),
                          _buildFollowButton(profileProvider, authProvider, widget.username!),
                        ],
                      ],
                    ),
                  ),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: _refreshProfile,
                      color: OldTwitterTheme.primaryBlue,
                      child: profileProvider.userTweets.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.alternate_email,
                                    size: 64,
                                    color: OldTwitterTheme.mediumGray,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Nenhum tweet encontrado',
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      color: OldTwitterTheme.mediumGray,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              itemCount: profileProvider.userTweets.length,
                              itemBuilder: (context, index) {
                                final tweet = profileProvider.userTweets[index];
                                return TweetCard(
                                  tweet: tweet,
                                  key: ValueKey(tweet['id']),
                                  onTweetDeleted: () async {
                                    final username = widget.username ?? 
                                        authProvider.currentUser!['username'];
                                    await profileProvider.loadUserTweets(username);
                                  },
                                );
                              },
                            ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

