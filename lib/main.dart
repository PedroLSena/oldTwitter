import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:oldtwitter/core/app_theme.dart';
import 'package:oldtwitter/features/authentication/presentation/screens/signin_screen.dart';
import 'package:oldtwitter/shared/presentation/screens/main_layout.dart';
import 'package:oldtwitter/features/authentication/presentation/providers/user_auth_provider.dart';
import 'package:oldtwitter/features/feed/presentation/providers/tweets_provider.dart';
import 'package:oldtwitter/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:oldtwitter/features/tweet_details/presentation/providers/tweet_details_provider.dart';
import 'package:oldtwitter/features/replies/presentation/providers/replies_provider.dart';
import 'package:timeago/timeago.dart' as timeago;

void main() {
  // Configura a localização em português
  timeago.setLocaleMessages('pt_BR', timeago.PtBrMessages());
  timeago.setDefaultLocale('pt_BR');

  runApp(const OldTwitterApp());
}

class OldTwitterApp extends StatelessWidget {
  const OldTwitterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserAuthProvider()),
        ChangeNotifierProvider(create: (_) => TweetsProvider()),
        ChangeNotifierProvider(create: (_) => UserProfileProvider()),
        ChangeNotifierProvider(create: (_) => TweetDetailsProvider()),
        ChangeNotifierProvider(create: (_) => RepliesProvider()),
      ],
      child: MaterialApp(
        title: 'Old Twitter',
        debugShowCheckedModeBanner: false,
        theme: OldTwitterTheme.lightTheme,
        darkTheme: OldTwitterTheme.darkTheme,
        themeMode: ThemeMode.system,
        initialRoute: '/signin',
        routes: {
          '/signin': (context) => const SignInScreen(),
          '/main': (context) => const MainLayout(),
        },
        onGenerateRoute: (settings) {
          // Redireciona qualquer rota não encontrada para signin
          return MaterialPageRoute(
            builder: (context) => const SignInScreen(),
          );
        },
      ),
    );
  }
}