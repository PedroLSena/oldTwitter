import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:oldtwitter/features/authentication/presentation/providers/user_auth_provider.dart';
import 'package:oldtwitter/core/app_theme.dart';

class FollowingListScreen extends StatefulWidget {
  const FollowingListScreen({super.key});

  @override
  State<FollowingListScreen> createState() => _FollowingListScreenState();
}

class _FollowingListScreenState extends State<FollowingListScreen> {
  @override
  void initState() {
    super.initState();
    final currentUser = context.read<UserAuthProvider>().currentUser;
    if (currentUser != null) {
      context.read<UserAuthProvider>().fetchFollowers(currentUser['username']);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final followers = context.watch<UserAuthProvider>().followers;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Seguidores',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: OldTwitterTheme.white,
          ),
        ),
        backgroundColor: OldTwitterTheme.primaryBlue,
        foregroundColor: OldTwitterTheme.white,
        elevation: 0,
      ),
      body: followers.isEmpty
          ? Center(
              child: Text(
                'Este usuário ainda não tem seguidores.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: OldTwitterTheme.mediumGray,
                ),
              ),
            )
          : ListView.builder(
              itemCount: followers.length,
              itemBuilder: (context, index) {
                final user = followers[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: OldTwitterTheme.primaryBlue,
                    child: Text(
                      user['login'][0].toUpperCase(),
                      style: const TextStyle(
                        color: OldTwitterTheme.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    user['name'],
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    '@${user['login']}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: OldTwitterTheme.mediumGray,
                    ),
                  ),
                );
              },
            ),
    );
  }
}
