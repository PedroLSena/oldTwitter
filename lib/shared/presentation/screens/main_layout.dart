import 'package:flutter/material.dart';
import 'package:oldtwitter/shared/presentation/widgets/sidebar.dart';
import 'package:oldtwitter/features/feed/presentation/screens/timeline_screen.dart';
import 'package:oldtwitter/features/profile/presentation/screens/user_profile_screen.dart';
import 'package:oldtwitter/core/app_theme.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _selectedIndex = 0;
  bool _isSidebarOpen = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OldTwitterTheme.black,
      body: Row(
        children: [
          // Sidebar
          if (_isSidebarOpen) Sidebar(
            selectedIndex: 0,
            onItemSelected: _onItemSelected,
          ),
          
          // Conteúdo principal
          Expanded(
            child: Column(
              children: [
                // Header com botão de toggle da sidebar
                Container(
                  height: 60,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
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
                        onPressed: () {
                          setState(() {
                            _isSidebarOpen = !_isSidebarOpen;
                          });
                        },
                        icon: Icon(
                          _isSidebarOpen ? Icons.menu_open : Icons.menu,
                          color: OldTwitterTheme.white,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        _getPageTitle(),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: OldTwitterTheme.white,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Conteúdo da página centralizado
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 600),
                      child: _getPageContent(),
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

  void _onItemSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  String _getPageTitle() {
    switch (_selectedIndex) {
      case 0:
        return 'Início';
      case 1:
        return 'Explorar';
      case 2:
        return 'Notificações';
      case 3:
        return 'Mensagens';
      case 4:
        return 'Itens salvos';
      case 5:
        return 'Listas';
      case 6:
        return 'Perfil';
      case 7:
        return 'Mais';
      default:
        return 'Old Twitter';
    }
  }

  Widget _getPageContent() {
    switch (_selectedIndex) {
      case 0:
        return const TimelineScreen();
      case 1:
        return _buildComingSoon('Explorar');
      case 2:
        return _buildComingSoon('Notificações');
      case 3:
        return _buildComingSoon('Mensagens');
      case 4:
        return _buildComingSoon('Itens salvos');
      case 5:
        return _buildComingSoon('Listas');
      case 6:
        return const UserProfileScreen();
      case 7:
        return _buildComingSoon('Mais');
      default:
        return const TimelineScreen();
    }
  }

  Widget _buildComingSoon(String feature) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.construction,
            size: 64,
            color: OldTwitterTheme.mediumGray,
          ),
          const SizedBox(height: 16),
          Text(
            '$feature em breve',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: OldTwitterTheme.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Esta funcionalidade será implementada em breve.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: OldTwitterTheme.mediumGray,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
