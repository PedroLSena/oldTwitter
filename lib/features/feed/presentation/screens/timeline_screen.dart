import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:oldtwitter/features/feed/presentation/widgets/tweet_card.dart';
import 'package:oldtwitter/features/profile/presentation/screens/user_profile_screen.dart';
import 'package:oldtwitter/features/feed/presentation/providers/tweets_provider.dart';
import 'package:oldtwitter/features/authentication/presentation/providers/user_auth_provider.dart';
import 'package:oldtwitter/features/feed/presentation/widgets/timeline_search_bar.dart';
import 'package:oldtwitter/core/app_theme.dart';
import 'package:oldtwitter/features/profile/presentation/screens/following_list_screen.dart';

class TimelineScreen extends StatefulWidget {
  const TimelineScreen({super.key});

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  bool _showingFollowingOnly = false;
  bool _showingUserTweets = false;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _initializeTimeline();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _initializeTimeline() async {
    await Future.microtask(() {
      if (!mounted) return;
      context.read<TweetsProvider>().loadTweets(
        feedType: _showingFollowingOnly ? 1 : 0,
        refresh: true,
      );
    });
  }

  Future<void> _toggleFeed() async {
    setState(() {
      _showingFollowingOnly = !_showingFollowingOnly;
    });
    
    await context.read<TweetsProvider>().loadTweets(
      feedType: _showingFollowingOnly ? 1 : 0,
      refresh: true,
    );
  }

  Future<void> _toggleUserTweets() async {
    setState(() {
      _showingUserTweets = !_showingUserTweets;
    });

    await context.read<TweetsProvider>().loadTweets(
      feedType: _showingUserTweets ? 2 : (_showingFollowingOnly ? 1 : 0),
      refresh: true,
    );
  }

  Future<void> _handleSignOut() async {
    try {
      final navigator = Navigator.of(context);
      await context.read<UserAuthProvider>().signOut();
      
      if (mounted) {
        navigator.pushNamedAndRemoveUntil('/signin', (route) => false);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao fazer logout: ${e.toString()}'),
            backgroundColor: OldTwitterTheme.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
  }

  void _onScroll() {
    final tweetsProvider = context.read<TweetsProvider>();
    if (!tweetsProvider.isLoading && 
        _scrollController.position.pixels >= 
        _scrollController.position.maxScrollExtent * 0.8) {
      tweetsProvider.loadTweets(
        feedType: _showingFollowingOnly ? 1 : 0,
      );
    }
  }

  Widget _buildLoadingIndicator() {
    return const Padding(
      padding: EdgeInsets.all(16.0),
      child: Center(
        child: SizedBox(
          height: 32,
          width: 32,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(OldTwitterTheme.primaryBlue),
          ),
        ),
      ),
    );
  }

  Future<void> _toggleFollow(String login) async {
    try {
      if (login.isEmpty) {
        throw Exception('Login do usuário inválido.');
      }
      await context.read<UserAuthProvider>().toggleFollow(login);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ação de seguir/desseguir realizada com sucesso!'),
          backgroundColor: OldTwitterTheme.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao seguir/desseguir: ${e.toString()}'),
          backgroundColor: OldTwitterTheme.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  Future<void> _navigateToFollowingList() async {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const FollowingListScreen(),
      ),
    );
  }

  Future<void> _toggleDislike(String tweetId) async {
    try {
      await context.read<TweetsProvider>().toggleDislike(tweetId);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Tweet descurtido com sucesso!'),
          backgroundColor: OldTwitterTheme.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao descurtir o tweet: ${e.toString()}'),
          backgroundColor: OldTwitterTheme.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      color: OldTwitterTheme.black,
      child: Column(
        children: [
          // Barra de ações
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: OldTwitterTheme.cardBackground,
              border: Border(
                bottom: BorderSide(
                  color: OldTwitterTheme.mediumGray.withOpacity(0.2),
                  width: 1,
                ),
              ),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.group,
                    color: OldTwitterTheme.primaryBlue,
                  ),
                  onPressed: _navigateToFollowingList,
                  tooltip: 'Ver quem você está seguindo',
                ),
                IconButton(
                  icon: Icon(
                    _showingUserTweets ? Icons.list : Icons.person,
                    color: OldTwitterTheme.primaryBlue,
                  ),
                  onPressed: _toggleUserTweets,
                  tooltip: _showingUserTweets 
                    ? 'Voltar para a timeline'
                    : 'Ver meus tweets',
                ),
                Consumer<TweetsProvider>(
                  builder: (context, tweetsProvider, _) => IconButton(
                    icon: tweetsProvider.isLoading
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: OldTwitterTheme.primaryBlue,
                          ),
                        )
                      : Icon(
                          Icons.refresh,
                          color: OldTwitterTheme.primaryBlue,
                        ),
                    onPressed: tweetsProvider.isLoading
                      ? null
                      : () => tweetsProvider.loadTweets(
                          feedType: _showingFollowingOnly ? 1 : 0,
                          refresh: true,
                        ),
                    tooltip: 'Atualizar timeline',
                  ),
                ),
                IconButton(
                  icon: Icon(
                    _showingFollowingOnly ? Icons.group : Icons.public,
                    color: OldTwitterTheme.primaryBlue,
                  ),
                  onPressed: _toggleFeed,
                  tooltip: _showingFollowingOnly 
                    ? 'Mostrando tweets de quem você segue'
                    : 'Mostrando todos os tweets',
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(
                    Icons.logout,
                    color: OldTwitterTheme.red,
                  ),
                  onPressed: _handleSignOut,
                  tooltip: 'Sair',
                ),
              ],
            ),
          ),
          if (!_showingUserTweets) 
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 12.0,
              ),
              decoration: BoxDecoration(
                color: OldTwitterTheme.cardBackground,
                boxShadow: [
                  BoxShadow(
                    color: OldTwitterTheme.primaryBlue.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const TimelineSearchBar(),
            ),
          // Tabs para diferentes feeds
          Container(
            color: OldTwitterTheme.cardBackground,
            child: TabBar(
              controller: _tabController,
              indicatorColor: OldTwitterTheme.primaryBlue,
              labelColor: OldTwitterTheme.primaryBlue,
              unselectedLabelColor: OldTwitterTheme.mediumGray,
              labelStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
              tabs: const [
                Tab(text: 'Para você'),
                Tab(text: 'Seguindo'),
              ],
              onTap: (index) {
                setState(() {
                  _showingFollowingOnly = index == 1;
                });
                context.read<TweetsProvider>().loadTweets(
                  feedType: _showingFollowingOnly ? 1 : 0,
                  refresh: true,
                );
              },
            ),
          ),
          // Lista de tweets
          Expanded(
            child: Consumer<TweetsProvider>(
              builder: (context, tweetsProvider, child) {
                if (tweetsProvider.tweets.isEmpty && tweetsProvider.isLoading) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          valueColor: const AlwaysStoppedAnimation<Color>(OldTwitterTheme.primaryBlue),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Carregando tweets...',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: OldTwitterTheme.mediumGray,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                if (tweetsProvider.errorMessage != null && tweetsProvider.tweets.isEmpty) {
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
                            'Ops! Algo deu errado',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: OldTwitterTheme.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            tweetsProvider.errorMessage!,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: OldTwitterTheme.mediumGray,
                            ),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: () => tweetsProvider.loadTweets(refresh: true),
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

                if (tweetsProvider.tweets.isEmpty) {
                  return Center(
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
                          _showingUserTweets
                            ? 'Você ainda não twittou nada'
                            : 'Nenhum tweet encontrado',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _showingUserTweets
                            ? 'Publique seu primeiro tweet agora mesmo!'
                            : (_showingFollowingOnly 
                                ? 'Siga outros usuários para ver seus tweets'
                                : 'Seja o primeiro a twittar algo!'),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: OldTwitterTheme.mediumGray,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    messenger.showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            Icon(Icons.refresh, color: OldTwitterTheme.white),
                            const SizedBox(width: 10),
                            const Text('Atualizando...'),
                          ],
                        ),
                        duration: const Duration(milliseconds: 800),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: OldTwitterTheme.primaryBlue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    );
                    
                    await tweetsProvider.loadTweets(
                      feedType: _showingUserTweets 
                        ? 2 
                        : (_showingFollowingOnly ? 1 : 0),
                      refresh: true,
                    );
                    
                    if (mounted) {
                      messenger.hideCurrentSnackBar();
                      messenger.showSnackBar(
                        SnackBar(
                          content: Row(
                            children: [
                              Icon(Icons.check_circle, color: OldTwitterTheme.white),
                              const SizedBox(width: 10),
                              const Text('Atualizado!'),
                            ],
                          ),
                          duration: const Duration(seconds: 1),
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: OldTwitterTheme.green,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      );
                    }
                  },
                  color: OldTwitterTheme.primaryBlue,
                  displacement: 40,
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.only(bottom: 80),
                    itemCount: tweetsProvider.tweets.length + 1,
                    itemBuilder: (context, index) {
                      if (index == tweetsProvider.tweets.length) {
                        if (!tweetsProvider.hasMoreTweets) {
                          return Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Text(
                              'Não há mais tweets para carregar',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: OldTwitterTheme.mediumGray,
                              ),
                            ),
                          );
                        }
                        if (tweetsProvider.isLoading) {
                          return _buildLoadingIndicator();
                        }
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 8.0,
                        ),
                        child: TweetCard(
                          tweet: tweetsProvider.tweets[index],
                          key: ValueKey(tweetsProvider.tweets[index]['id']),
                          onDislike: () => _toggleDislike(tweetsProvider.tweets[index]['id']),
                          onFollow: () => _toggleFollow(
                            (tweetsProvider.tweets[index]['user_login'] ?? '').toString(),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToProfile(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const UserProfileScreen(),
      ),
    );
  }
}
