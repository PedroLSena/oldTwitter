import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:oldtwitter/features/authentication/presentation/providers/user_auth_provider.dart';
import 'package:oldtwitter/features/authentication/presentation/screens/signin_screen.dart';
import 'package:oldtwitter/core/app_theme.dart';

class EditUserProfileScreen extends StatefulWidget {
  const EditUserProfileScreen({super.key});

  @override
  State<EditUserProfileScreen> createState() => _EditUserProfileScreenState();
}

class _EditUserProfileScreenState extends State<EditUserProfileScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _displayNameController;
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  String? _errorMessage;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _displayNameController = TextEditingController(
      text: context.read<UserAuthProvider>().currentUser?['displayName'],
    );
    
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
    _displayNameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: theme.brightness == Brightness.light 
          ? OldTwitterTheme.lightGray 
          : OldTwitterTheme.darkGray,
      appBar: AppBar(
        backgroundColor: theme.brightness == Brightness.light 
            ? OldTwitterTheme.white 
            : OldTwitterTheme.darkGray,
        foregroundColor: theme.brightness == Brightness.light 
            ? OldTwitterTheme.darkGray 
            : OldTwitterTheme.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'Editar Perfil',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Consumer<UserAuthProvider>(
            builder: (context, auth, child) {
              if (auth.isLoading) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(OldTwitterTheme.primaryBlue),
                    ),
                  ),
                );
              }
              return TextButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    try {
                      await auth.updateUserProfile(
                        _displayNameController.text,
                        newPassword: _passwordController.text.isNotEmpty
                            ? _passwordController.text
                            : null,
                      );
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Perfil atualizado com sucesso!'),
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
                },
                child: Text(
                  'Salvar',
                  style: TextStyle(
                    color: OldTwitterTheme.primaryBlue,
                    fontWeight: FontWeight.bold,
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
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  // Card principal
                  Container(
                    padding: const EdgeInsets.all(24.0),
                    decoration: BoxDecoration(
                      color: theme.brightness == Brightness.light 
                          ? OldTwitterTheme.white 
                          : const Color(0xFF192734),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          spreadRadius: 0,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Avatar
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: OldTwitterTheme.primaryBlue,
                          child: Text(
                            context.read<UserAuthProvider>().currentUser?['username'][0].toUpperCase() ?? '?',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: OldTwitterTheme.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '@${context.read<UserAuthProvider>().currentUser?['username'] ?? ''}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: OldTwitterTheme.mediumGray,
                          ),
                        ),
                        const SizedBox(height: 32),
                        // Campo de nome
                        TextFormField(
                          controller: _displayNameController,
                          decoration: InputDecoration(
                            labelText: 'Nome de exibição',
                            hintText: 'Digite seu nome completo',
                            prefixIcon: Icon(
                              Icons.person_outline,
                              color: OldTwitterTheme.primaryBlue,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: theme.brightness == Brightness.light 
                                ? OldTwitterTheme.lightGray 
                                : const Color(0xFF38444D),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 16,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Nome é obrigatório';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        // Campo de senha
                        TextFormField(
                          controller: _passwordController,
                          decoration: InputDecoration(
                            labelText: 'Nova senha (opcional)',
                            hintText: 'Deixe em branco para manter a atual',
                            prefixIcon: Icon(
                              Icons.lock_outline,
                              color: OldTwitterTheme.primaryBlue,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: theme.brightness == Brightness.light 
                                ? OldTwitterTheme.lightGray 
                                : const Color(0xFF38444D),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 16,
                            ),
                          ),
                          obscureText: true,
                        ),
                        const SizedBox(height: 20),
                        // Campo de confirmação de senha
                        TextFormField(
                          controller: _confirmPasswordController,
                          decoration: InputDecoration(
                            labelText: 'Confirmar nova senha',
                            hintText: 'Digite a senha novamente',
                            prefixIcon: Icon(
                              Icons.lock_outline,
                              color: OldTwitterTheme.primaryBlue,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: theme.brightness == Brightness.light 
                                ? OldTwitterTheme.lightGray 
                                : const Color(0xFF38444D),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 16,
                            ),
                          ),
                          obscureText: true,
                          validator: (value) {
                            if (_passwordController.text.isNotEmpty &&
                                value != _passwordController.text) {
                              return 'As senhas não coincidem';
                            }
                            return null;
                          },
                        ),
                        if (_errorMessage != null) ...[
                          const SizedBox(height: 20),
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
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Botão de excluir conta
                  Consumer<UserAuthProvider>(
                    builder: (context, auth, child) {
                      if (auth.isLoading) {
                        return const CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(OldTwitterTheme.primaryBlue),
                        );
                      }
                      return Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: OldTwitterTheme.red.withOpacity(0.3),
                          ),
                        ),
                        child: ElevatedButton(
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Excluir conta'),
                                content: const Text(
                                  'Tem certeza que deseja excluir sua conta? Esta ação não pode ser desfeita.',
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Cancelar'),
                                  ),
                                  TextButton(
                                    onPressed: () async {
                                      try {
                                        await auth.deleteUserAccount();
                                        if (mounted) {
                                          Navigator.of(context).pushAndRemoveUntil(
                                            MaterialPageRoute(
                                              builder: (context) => const SignInScreen(),
                                            ),
                                            (route) => false,
                                          );
                                        }
                                      } catch (e) {
                                        setState(() {
                                          _errorMessage = e.toString();
                                        });
                                        Navigator.pop(context);
                                      }
                                    },
                                    style: TextButton.styleFrom(
                                      foregroundColor: OldTwitterTheme.red,
                                    ),
                                    child: const Text('Excluir'),
                                  ),
                                ],
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: OldTwitterTheme.red.withOpacity(0.1),
                            foregroundColor: OldTwitterTheme.red,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text(
                            'Excluir Conta',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
