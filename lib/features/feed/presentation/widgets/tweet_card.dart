import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:oldtwitter/features/feed/presentation/providers/tweets_provider.dart';
import 'package:oldtwitter/features/authentication/presentation/providers/user_auth_provider.dart';
import 'package:oldtwitter/features/tweet_details/presentation/screens/tweet_details_screen.dart';
import 'package:oldtwitter/features/tweet_details/presentation/providers/tweet_details_provider.dart';
import 'package:oldtwitter/core/app_theme.dart';

class TweetCard extends StatelessWidget {
  final Map<String, dynamic> tweet;
  final bool isInDetailsScreen;
  final VoidCallback? onTweetDeleted;
  final VoidCallback? onDislike;
  final VoidCallback? onFollow;

  const TweetCard({
    required this.tweet,
    this.isInDetailsScreen = false,
    this.onTweetDeleted,
    this.onDislike,
    this.onFollow,
    Key? key,
  }) : super(key: key);

  Future<void> _handleDelete(BuildContext context) async {
    try {
      // Primeiro exclui o tweet na API via TweetsProvider
      await context.read<TweetsProvider>().deleteTweet(tweet['id']);

      // Notifica que o tweet foi excluído
      onTweetDeleted?.call();

      if (context.mounted) {
        // Se estiver na tela de detalhes, volta
        if (isInDetailsScreen) {
          Navigator.of(context).pop();
        }

        // Mostra mensagem de sucesso
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Tweet excluído com sucesso'),
            backgroundColor: OldTwitterTheme.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao excluir tweet: ${e.toString()}'),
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

  @override
  Widget build(BuildContext context) {
    final createdAtRaw = tweet['created_at'];
    final DateTime createdAt = createdAtRaw is String
        ? DateTime.parse(createdAtRaw)
        : DateTime.fromMillisecondsSinceEpoch(0);
    final String timeAgoText = timeago.format(createdAt, locale: 'pt_BR');
    final bool isLiked = tweet['liked'] ?? false;
    final String userLogin = (tweet['user_login'] ?? '').toString();
    final bool isCurrentUserTweet = context.read<UserAuthProvider>().currentUser?['username'] == userLogin;
    final theme = Theme.of(context);
    
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 0,
        vertical: 4.0,
      ),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(
          color: Color(0xFF333333),
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: isInDetailsScreen ? null : () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChangeNotifierProvider(
                create: (_) => TweetDetailsProvider(),
                child: TweetDetailsScreen(tweet: tweet),
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: OldTwitterTheme.primaryBlue,
                    child: Text(
                      userLogin.isNotEmpty ? userLogin[0].toUpperCase() : '?',
                      style: const TextStyle(
                        color: OldTwitterTheme.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '@$userLogin',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: OldTwitterTheme.white,
                          ),
                        ),
                        Text(
                          timeAgoText,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: OldTwitterTheme.mediumGray,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isCurrentUserTweet)
                    PopupMenuButton<String>(
                      icon: Icon(
                        Icons.more_vert,
                        color: OldTwitterTheme.mediumGray,
                      ),
                      onSelected: (value) async {
                        if (value == 'delete') {
                          final shouldDelete = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Excluir tweet'),
                              content: const Text(
                                'Tem certeza que deseja excluir este tweet? Esta ação não pode ser desfeita.'
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(false),
                                  child: const Text('CANCELAR'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(true),
                                  style: TextButton.styleFrom(
                                    foregroundColor: OldTwitterTheme.red,
                                  ),
                                  child: const Text('EXCLUIR'),
                                ),
                              ],
                            ),
                          ) ?? false;

                          if (shouldDelete) {
                            await _handleDelete(context);
                          }
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete, color: OldTwitterTheme.red),
                              SizedBox(width: 8),
                              Text(
                                'Excluir',
                                style: TextStyle(color: OldTwitterTheme.red),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                (tweet['message'] ?? '').toString(),
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: OldTwitterTheme.white,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  _TweetActionButton(
                    icon: isLiked 
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: isLiked ? OldTwitterTheme.red : OldTwitterTheme.mediumGray,
                    label: isLiked ? 'Curtido' : 'Curtir',
                    onPressed: () {
                      final tweetsProvider = context.read<TweetsProvider>();
                      if (isLiked) {
                        tweetsProvider.unlikeTweet(tweet['id']);
                      } else {
                        tweetsProvider.likeTweet(tweet['id']);
                      }
                    },
                  ),
                  const SizedBox(width: 24),
                  _TweetActionButton(
                    icon: Icons.chat_bubble_outline,
                    color: OldTwitterTheme.mediumGray,
                    label: 'Responder',
                    onPressed: isInDetailsScreen ? null : () {
                      if (!isInDetailsScreen) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ChangeNotifierProvider(
                              create: (_) => TweetDetailsProvider(),
                              child: TweetDetailsScreen(tweet: tweet),
                            ),
                          ),
                        );
                      }
                    },
                  ),
                  const SizedBox(width: 24),
                  _TweetActionButton(
                    icon: Icons.share_outlined,
                    color: OldTwitterTheme.mediumGray,
                    label: 'Compartilhar',
                    onPressed: () {
                      // TODO: Implementar compartilhamento
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Funcionalidade de compartilhamento em breve!'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(
                      tweet['disliked'] == true
                          ? Icons.thumb_down
                          : Icons.thumb_down_alt_outlined,
                      color: tweet['disliked'] == true
                          ? OldTwitterTheme.red
                          : OldTwitterTheme.mediumGray,
                    ),
                    onPressed: onDislike,
                  ),
                  TextButton(
                    onPressed: onFollow,
                    child: Text(
                      tweet['isFollowing'] == true ? 'Seguindo' : 'Seguir',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: tweet['isFollowing'] == true
                            ? OldTwitterTheme.mediumGray
                            : OldTwitterTheme.primaryBlue,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TweetActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final Color color;

  const _TweetActionButton({
    required this.icon,
    required this.label,
    this.onPressed,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 20,
              color: color,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
