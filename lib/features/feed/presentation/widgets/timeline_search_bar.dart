import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:oldtwitter/features/feed/presentation/providers/tweets_provider.dart';
import 'package:oldtwitter/core/app_theme.dart';

class TimelineSearchBar extends StatefulWidget {
  const TimelineSearchBar({super.key});

  @override
  State<TimelineSearchBar> createState() => _TimelineSearchBarState();
}

class _TimelineSearchBarState extends State<TimelineSearchBar> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _performSearch(String query) {
    if (query.trim().isEmpty) {
      // Se a busca estiver vazia, carrega o feed normal
      context.read<TweetsProvider>().loadTweets(
        searchQuery: null,
        refresh: true,
      );
    } else {
      // Realiza a busca
      context.read<TweetsProvider>().loadTweets(
        searchQuery: query.trim(),
        refresh: true,
      );
    }
  }

  void _clearSearch() {
    _searchController.clear();
    _searchFocusNode.unfocus();
    setState(() {
      _isSearching = false;
    });
    _performSearch('');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: OldTwitterTheme.inputBackground,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: _isSearching 
              ? OldTwitterTheme.primaryBlue 
              : OldTwitterTheme.mediumGray.withOpacity(0.3),
          width: _isSearching ? 2 : 1,
        ),
      ),
      child: TextField(
        controller: _searchController,
        focusNode: _searchFocusNode,
        onChanged: (value) {
          setState(() {
            _isSearching = value.isNotEmpty;
          });
        },
        onSubmitted: _performSearch,
        decoration: InputDecoration(
          hintText: 'Buscar tweets...',
          hintStyle: TextStyle(
            color: OldTwitterTheme.mediumGray,
            fontSize: 16,
          ),
          prefixIcon: Icon(
            Icons.search,
            color: _isSearching 
                ? OldTwitterTheme.primaryBlue 
                : OldTwitterTheme.mediumGray,
          ),
          suffixIcon: _isSearching
              ? IconButton(
                  icon: Icon(
                    Icons.clear,
                    color: OldTwitterTheme.mediumGray,
                  ),
                  onPressed: _clearSearch,
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 12,
          ),
        ),
        style: const TextStyle(
          color: OldTwitterTheme.white,
          fontSize: 16,
        ),
      ),
    );
  }
}
