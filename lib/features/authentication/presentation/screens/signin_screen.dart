import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:oldtwitter/features/authentication/presentation/screens/signup_screen.dart';
import 'package:oldtwitter/features/authentication/presentation/providers/user_auth_provider.dart';
import 'package:oldtwitter/core/app_theme.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _errorMessage;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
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
      begin: const Offset(0, 0.3),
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
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;
    
    return Scaffold(
      backgroundColor: OldTwitterTheme.black,
      body: Container(
        height: size.height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              OldTwitterTheme.black,
              OldTwitterTheme.primaryBlue.withOpacity(0.1),
            ],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          const SizedBox(height: 24),
                          // Logo e título no topo
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: OldTwitterTheme.primaryBlue.withOpacity(0.2),
                              border: Border.all(
                                color: OldTwitterTheme.primaryBlue,
                                width: 3,
                              ),
                            ),
                            child: Icon(
                              Icons.alternate_email,
                              size: 36,
                              color: OldTwitterTheme.primaryBlue,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Old Twitter',
                            style: theme.textTheme.headlineLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: OldTwitterTheme.white,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Entre na conversa',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: OldTwitterTheme.mediumGray,
                            ),
                          ),
                          const SizedBox(height: 24),
                          // Card de login
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: OldTwitterTheme.cardBackground,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: OldTwitterTheme.primaryBlue.withOpacity(0.3),
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: OldTwitterTheme.primaryBlue.withOpacity(0.1),
                                  blurRadius: 15,
                                  spreadRadius: 0,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Entrar',
                                  style: theme.textTheme.headlineMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: OldTwitterTheme.white,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Digite suas credenciais para continuar',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: OldTwitterTheme.mediumGray,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 16),
                                // Campo de username
                                TextFormField(
                                  controller: _usernameController,
                                  style: const TextStyle(color: OldTwitterTheme.white),
                                  decoration: InputDecoration(
                                    labelText: 'Username',
                                    hintText: 'Digite seu username',
                                    prefixIcon: Icon(
                                      Icons.person_outline,
                                      color: OldTwitterTheme.primaryBlue,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      borderSide: BorderSide.none,
                                    ),
                                    filled: true,
                                    fillColor: OldTwitterTheme.inputBackground,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                    labelStyle: const TextStyle(color: OldTwitterTheme.white),
                                    hintStyle: const TextStyle(color: OldTwitterTheme.mediumGray),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Username é obrigatório';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 12),
                                // Campo de senha
                                TextFormField(
                                  controller: _passwordController,
                                  style: const TextStyle(color: OldTwitterTheme.white),
                                  decoration: InputDecoration(
                                    labelText: 'Senha',
                                    hintText: 'Digite sua senha',
                                    prefixIcon: Icon(
                                      Icons.lock_outline,
                                      color: OldTwitterTheme.primaryBlue,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      borderSide: BorderSide.none,
                                    ),
                                    filled: true,
                                    fillColor: OldTwitterTheme.inputBackground,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                    labelStyle: const TextStyle(color: OldTwitterTheme.white),
                                    hintStyle: const TextStyle(color: OldTwitterTheme.mediumGray),
                                  ),
                                  obscureText: true,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Senha é obrigatória';
                                    }
                                    return null;
                                  },
                                ),
                                if (_errorMessage != null) ...[
                                  const SizedBox(height: 12),
                                  Container(
                                    padding: const EdgeInsets.all(16),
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
                                            style: TextStyle(
                                              color: OldTwitterTheme.red,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 16),
                                // Botão de login
                                Consumer<UserAuthProvider>(
                                  builder: (context, auth, child) {
                                    return ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: OldTwitterTheme.primaryBlue,
                                        foregroundColor: OldTwitterTheme.white,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                      ),
                                      onPressed: auth.isLoading
                                          ? null
                                          : () async {
                                              if (_formKey.currentState!.validate()) {
                                                try {
                                                  await auth.signIn(
                                                    _usernameController.text,
                                                    _passwordController.text,
                                                  );
                                                  if (mounted) {
                                                    Navigator.pushReplacementNamed(context, '/main');
                                                  }
                                                } catch (e) {
                                                  setState(() {
                                                    _errorMessage = 'Credenciais inválidas. Tente novamente.';
                                                  });
                                                }
                                              }
                                            },
                                      child: auth.isLoading
                                          ? const SizedBox(
                                              height: 24,
                                              width: 24,
                                              child: CircularProgressIndicator(
                                                color: OldTwitterTheme.white,
                                              ),
                                            )
                                          : Text(
                                              'ENTRAR',
                                              style: theme.textTheme.titleMedium?.copyWith(
                                                fontWeight: FontWeight.bold,
                                                color: OldTwitterTheme.white,
                                              ),
                                            ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Link para cadastro
                          TextButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const SignUpScreen(),
                                ),
                              );
                            },
                            icon: Icon(
                              Icons.person_add_outlined,
                              color: OldTwitterTheme.white,
                            ),
                            label: Text(
                              'Criar nova conta',
                              style: TextStyle(
                                color: OldTwitterTheme.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
