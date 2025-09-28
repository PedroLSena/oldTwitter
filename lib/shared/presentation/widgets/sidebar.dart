import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:oldtwitter/features/authentication/presentation/providers/user_auth_provider.dart';
import 'package:oldtwitter/features/profile/presentation/screens/user_profile_screen.dart';
import 'package:oldtwitter/features/feed/presentation/screens/compose_tweet_screen.dart';
import 'package:oldtwitter/core/app_theme.dart';

class Sidebar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;

  const Sidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentUser = context.watch<UserAuthProvider>().currentUser;

    return Container(
      width: 280,
      decoration: BoxDecoration(
        color: OldTwitterTheme.cardBackground,
        border: Border(
          right: BorderSide(
            color: OldTwitterTheme.mediumGray.withOpacity(0.2),
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          // Logo e título
          Container(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: OldTwitterTheme.primaryBlue,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.alternate_email,
                    color: OldTwitterTheme.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Old Twitter',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: OldTwitterTheme.white,
                  ),
                ),
              ],
            ),
          ),
          
          // Menu de navegação
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              children: [
                _buildMenuItem(
                  context,
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home,
                  title: 'Início',
                  index: 0,
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.person_outline,
                  activeIcon: Icons.person,
                  title: 'Perfil',
                  index: 6,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const UserProfileScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          
          // Informações do usuário
          if (currentUser != null)
            Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Botão de tweetar
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ComposeTweetScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: OldTwitterTheme.primaryBlue,
                        foregroundColor: OldTwitterTheme.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('Tweetar'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Perfil do usuário
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const UserProfileScreen(),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: OldTwitterTheme.mediumGray.withOpacity(0.1),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: OldTwitterTheme.primaryBlue,
                            child: Text(
                              currentUser['username'][0].toUpperCase(),
                              style: const TextStyle(
                                color: OldTwitterTheme.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  currentUser['displayName'] ?? currentUser['username'],
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: OldTwitterTheme.white,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  '@${currentUser['username']}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: OldTwitterTheme.mediumGray,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.more_horiz,
                            color: OldTwitterTheme.mediumGray,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required IconData activeIcon,
    required String title,
    required int index,
    VoidCallback? onTap,
  }) {
    final isSelected = selectedIndex == index;
    
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      child: InkWell(
        onTap: onTap ?? () => onItemSelected(index),
        borderRadius: BorderRadius.circular(25),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            color: isSelected 
                ? OldTwitterTheme.primaryBlue.withOpacity(0.1)
                : Colors.transparent,
          ),
          child: Row(
            children: [
              Icon(
                isSelected ? activeIcon : icon,
                color: isSelected 
                    ? OldTwitterTheme.primaryBlue
                    : OldTwitterTheme.white,
                size: 24,
              ),
              const SizedBox(width: 16),
              Text(
                title,
                style: TextStyle(
                  color: isSelected 
                      ? OldTwitterTheme.primaryBlue
                      : OldTwitterTheme.white,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
