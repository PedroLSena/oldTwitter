import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:oldtwitter/features/replies/presentation/providers/replies_provider.dart';
import 'package:oldtwitter/features/replies/presentation/widgets/reply_card.dart';
import 'package:oldtwitter/features/feed/presentation/widgets/tweet_card.dart';
import 'package:oldtwitter/core/app_theme.dart';

class TweetDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> tweet;

  const TweetDetailsScreen({
    super.key,
    required this.tweet,
  });

  @override
  State<TweetDetailsScreen> createState() => _TweetDetailsScreenState();
}

class _TweetDetailsScreenState extends State<TweetDetailsScreen> with TickerProviderStateMixin {
  final TextEditingController _replyController = TextEditingController();
  bool _isSubmitting = false;
  String? _error;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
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
    
    _initializeReplies();
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _replyController.dispose();
    super.dispose();
  }

  Future<void> _initializeReplies() async {
    await Future.delayed(Duration.zero);
    if (!mounted) return;
    
    try {
      await context.read<RepliesProvider>().loadReplies(widget.tweet['id']);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao carregar respostas: ${e.toString()}'),
            backgroundColor: OldTwitterTheme.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            action: SnackBarAction(
              label: 'Tentar Novamente',
              textColor: OldTwitterTheme.white,
              onPressed: _initializeReplies,
            ),
          ),
        );
      }
    }
  }

  Future<void> _handleSubmitReply() async {
    final content = _replyController.text.trim();
    if (content.isEmpty) return;

    setState(() => _isSubmitting = true);

    try {
      await context.read<RepliesProvider>().createReply(
        widget.tweet['id'],
        content,
      );

      if (mounted) {
        _replyController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Resposta publicada com sucesso!'),
            backgroundColor: OldTwitterTheme.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString());
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao publicar resposta: ${e.toString()}'),
            backgroundColor: OldTwitterTheme.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.brightness == Brightness.light 
          ? OldTwitterTheme.lightGray 
          : OldTwitterTheme.darkGray,
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          'Conversa',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.brightness == Brightness.light 
                ? OldTwitterTheme.darkGray 
                : OldTwitterTheme.white,
          ),
        ),
        backgroundColor: theme.brightness == Brightness.light 
            ? OldTwitterTheme.white 
            : OldTwitterTheme.darkGray,
        foregroundColor: theme.brightness == Brightness.light 
            ? OldTwitterTheme.darkGray 
            : OldTwitterTheme.white,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Column(
            children: [
              // Tweet principal
              Container(
                decoration: BoxDecoration(
                  color: theme.brightness == Brightness.light 
                      ? OldTwitterTheme.white 
                      : const Color(0xFF192734),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      offset: const Offset(0, 2),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: TweetCard(
                  tweet: widget.tweet,
                  isInDetailsScreen: true,
                ),
              ),

              // Contador de respostas
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  children: [
                    Icon(
                      Icons.chat_bubble_outline,
                      size: 20,
                      color: OldTwitterTheme.primaryBlue,
                    ),
                    const SizedBox(width: 8),
                    Consumer<RepliesProvider>(
                      builder: (context, provider, _) {
                        final count = provider.replies.length;
                        return Text(
                          '$count ${count == 1 ? 'resposta' : 'respostas'}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: OldTwitterTheme.primaryBlue,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              // Lista de respostas
              Expanded(
                child: Consumer<RepliesProvider>(
                  builder: (context, provider, child) {
                    if (provider.replies.isEmpty && provider.isLoading) {
                      return Center(
                        child: CircularProgressIndicator(
                          valueColor: const AlwaysStoppedAnimation<Color>(OldTwitterTheme.primaryBlue),
                        ),
                      );
                    }

                    if (provider.errorMessage != null && provider.replies.isEmpty) {
                      return _buildErrorView(provider.errorMessage!, theme);
                    }

                    if (provider.replies.isEmpty) {
                      return _buildEmptyView(theme);
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.only(bottom: 80),
                      itemCount: provider.replies.length,
                      itemBuilder: (context, index) {
                        final reply = provider.replies[index];
                        return ReplyCard(
                          key: ValueKey(reply['id']),
                          reply: reply,
                          tweetId: widget.tweet['id'],
                        );
                      },
                    );
                  },
                ),
              ),

              // Campo de resposta
              _buildReplyField(theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorView(String error, ThemeData theme) {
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
              'Não foi possível carregar as respostas',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: OldTwitterTheme.red,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: OldTwitterTheme.mediumGray,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _initializeReplies,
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

  Widget _buildEmptyView(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_bubble_outline,
            size: 64,
            color: OldTwitterTheme.mediumGray,
          ),
          const SizedBox(height: 16),
          Text(
            'Seja o primeiro a responder',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.brightness == Brightness.light 
                  ? OldTwitterTheme.darkGray 
                  : OldTwitterTheme.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Compartilhe seus pensamentos sobre este tweet',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: OldTwitterTheme.mediumGray,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReplyField(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 20.0,
        vertical: 12.0,
      ),
      decoration: BoxDecoration(
        color: theme.brightness == Brightness.light 
            ? OldTwitterTheme.white 
            : const Color(0xFF192734),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, -2),
            blurRadius: 4,
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _replyController,
              decoration: InputDecoration(
                hintText: 'Escreva uma resposta...',
                errorText: _error,
                hintStyle: TextStyle(
                  color: OldTwitterTheme.mediumGray,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: theme.brightness == Brightness.light 
                    ? OldTwitterTheme.lightGray 
                    : const Color(0xFF38444D),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
              maxLines: null,
              onChanged: (_) {
                if (_error != null) {
                  setState(() => _error = null);
                }
              },
            ),
          ),
          const SizedBox(width: 12),
          Container(
            decoration: BoxDecoration(
              color: OldTwitterTheme.primaryBlue,
              shape: BoxShape.circle,
            ),
            child: IconButton.filled(
              onPressed: _isSubmitting ? null : _handleSubmitReply,
              icon: _isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: OldTwitterTheme.white,
                      ),
                    )
                  : const Icon(
                      Icons.send,
                      color: OldTwitterTheme.white,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}



