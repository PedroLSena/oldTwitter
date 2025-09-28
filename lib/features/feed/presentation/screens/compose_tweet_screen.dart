import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:oldtwitter/features/feed/presentation/providers/tweets_provider.dart';
import 'package:oldtwitter/core/app_theme.dart';

class ComposeTweetScreen extends StatefulWidget {
  const ComposeTweetScreen({super.key});

  @override
  State<ComposeTweetScreen> createState() => _ComposeTweetScreenState();
}

class _ComposeTweetScreenState extends State<ComposeTweetScreen> with TickerProviderStateMixin {
  final _contentController = TextEditingController();
  String? _errorMessage;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  bool get _isComposing => _contentController.text.isNotEmpty;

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
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: OldTwitterTheme.black,
      appBar: AppBar(
        backgroundColor: OldTwitterTheme.black,
        foregroundColor: OldTwitterTheme.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'Compor Tweet',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Consumer<TweetsProvider>(
            builder: (context, tweetsProvider, child) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: tweetsProvider.isLoading
                    ? Center(
                        child: SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: const AlwaysStoppedAnimation<Color>(OldTwitterTheme.primaryBlue),
                          ),
                        ),
                      )
                    : FadeTransition(
                        opacity: _fadeAnimation,
                        child: ElevatedButton(
                          onPressed: _isComposing
                              ? () async {
                                  try {
                                    await tweetsProvider.createTweet(
                                      _contentController.text.trim(),
                                    );
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: const Text('Tweet publicado com sucesso!'),
                                          backgroundColor: OldTwitterTheme.green,
                                          behavior: SnackBarBehavior.floating,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                        ),
                                      );
                                      Navigator.pop(context);
                                    }
                                  } catch (e) {
                                    setState(() {
                                      _errorMessage = e.toString();
                                    });
                                  }
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _isComposing 
                                ? OldTwitterTheme.primaryBlue 
                                : OldTwitterTheme.mediumGray,
                            foregroundColor: OldTwitterTheme.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                          ),
                          child: Text(
                            'Tweetar',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: _isComposing
                                  ? OldTwitterTheme.white
                                  : OldTwitterTheme.white.withOpacity(0.6),
                            ),
                          ),
                        ),
                      ),
              );
            },
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Column(
            children: [
              Expanded(
                child: Container(
                  margin: const EdgeInsets.all(20.0),
                  padding: const EdgeInsets.all(24.0),
                  decoration: BoxDecoration(
                    color: OldTwitterTheme.cardBackground,
                    border: Border.all(
                      color: OldTwitterTheme.primaryBlue.withOpacity(0.3),
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: OldTwitterTheme.primaryBlue.withOpacity(0.1),
                        blurRadius: 10,
                        spreadRadius: 0,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _contentController,
                    style: const TextStyle(color: OldTwitterTheme.white),
                    decoration: InputDecoration(
                      hintText: 'O que está acontecendo?',
                      hintStyle: const TextStyle(color: OldTwitterTheme.mediumGray),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      counterText: '',
                    ),
                    maxLines: null,
                    maxLength: 280,
                    autofocus: true,
                    onChanged: (value) => setState(() {
                      if (_errorMessage != null) {
                        _errorMessage = null;
                      }
                    }),
                  ),
                ),
              ),
              if (_errorMessage != null)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20.0),
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: OldTwitterTheme.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: OldTwitterTheme.red.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: OldTwitterTheme.red,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: OldTwitterTheme.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Container(
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  color: OldTwitterTheme.cardBackground,
                  border: Border(
                    top: BorderSide(
                      color: OldTwitterTheme.primaryBlue.withOpacity(0.3),
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.alternate_email,
                          color: OldTwitterTheme.primaryBlue,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '280 caracteres',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: OldTwitterTheme.mediumGray,
                          ),
                        ),
                      ],
                    ),
                    Consumer<TweetsProvider>(
                      builder: (context, tweetsProvider, child) {
                        final remaining = 280 - _contentController.text.length;
                        final color = remaining < 20
                            ? OldTwitterTheme.red
                            : remaining < 50
                                ? OldTwitterTheme.yellow
                                : OldTwitterTheme.mediumGray;
                        
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: color.withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            '$remaining',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: color,
                              fontWeight: remaining < 20 ? FontWeight.bold : null,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
