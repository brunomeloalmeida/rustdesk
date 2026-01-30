import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../common.dart';
import '../consts.dart';
import '../models/platform_model.dart';

enum AuthState { idle, loading, error, success }

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late TextEditingController _usernameController;
  late TextEditingController _passwordController;
  AuthState _authState = AuthState.idle;
  String _errorMessage = '';
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    // Validação básica
    if (_usernameController.text.isEmpty) {
      setState(() {
        _authState = AuthState.error;
        _errorMessage = 'Please enter your username';
      });
      return;
    }

    if (_passwordController.text.isEmpty) {
      setState(() {
        _authState = AuthState.error;
        _errorMessage = 'Please enter your password';
      });
      return;
    }

    setState(() {
      _authState = AuthState.loading;
      _errorMessage = '';
    });

    try {
      // Chamar autenticação via FFI/Rust
      // Por enquanto, simulamos o comportamento
      final result = await _authenticate(
        _usernameController.text,
        _passwordController.text,
      );

      if (result) {
        setState(() {
          _authState = AuthState.success;
        });
        // Aguardar um pouco e navegar para home
        await Future.delayed(const Duration(milliseconds: 500));
        if (mounted) {
          _navigateToHome();
        }
      } else {
        setState(() {
          _authState = AuthState.error;
          _errorMessage = 'Invalid credentials. Please try again.';
        });
      }
    } catch (e) {
      setState(() {
        _authState = AuthState.error;
        _errorMessage = 'Authentication failed: ${e.toString()}';
      });
      debugPrint('Login error: $e');
    }
  }

  Future<bool> _authenticate(String username, String password) async {
    try {
      // Call the Rust FFI authenticate method
      final resultJson = await platformFFI.ffiBind.mainAuthenticate(
        username: username,
        password: password,
      );
      
      // Parse response
      final response = jsonDecode(resultJson) as Map<String, dynamic>;
      final success = response['success'] as bool? ?? false;
      
      if (!success) {
        _errorMessage = response['message'] as String? ?? 'Authentication failed';
      }
      
      return success;
    } catch (e) {
      debugPrint('Auth error: $e');
      rethrow;
    }
  }

  void _navigateToHome() {
    // Use GetX named navigation to avoid stacking pages
    Get.offNamed('/home');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: screenSize.height - 
                    (isDesktop ? 0 : MediaQuery.of(context).padding.vertical),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Logo ou título
                  SizedBox(
                    height: isDesktop ? 60 : 80,
                    child: Center(
                      child: Text(
                        'RustDesk',
                        style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFFFC681D), // RustDesk orange
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Subtitle
                  Text(
                    'Sign In',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Username field
                  TextField(
                    controller: _usernameController,
                    enabled: _authState != AuthState.loading,
                    decoration: InputDecoration(
                      labelText: 'Username',
                      hintText: 'Enter your username',
                      prefixIcon: const Icon(Icons.person_outline),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 16,
                      ),
                      errorText: _authState == AuthState.error &&
                          _usernameController.text.isEmpty
                          ? 'Username is required'
                          : null,
                    ),
                    onChanged: (_) {
                      if (_authState == AuthState.error) {
                        setState(() {
                          _authState = AuthState.idle;
                          _errorMessage = '';
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 16),

                  // Password field
                  TextField(
                    controller: _passwordController,
                    enabled: _authState != AuthState.loading,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      hintText: 'Enter your password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 16,
                      ),
                      errorText: _authState == AuthState.error &&
                          _passwordController.text.isEmpty
                          ? 'Password is required'
                          : null,
                    ),
                    onChanged: (_) {
                      if (_authState == AuthState.error) {
                        setState(() {
                          _authState = AuthState.idle;
                          _errorMessage = '';
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 24),

                  // Error message
                  if (_errorMessage.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        border: Border.all(color: Colors.red.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: Colors.red.shade700,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _errorMessage,
                              style: TextStyle(
                                color: Colors.red.shade700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (_errorMessage.isNotEmpty) const SizedBox(height: 16),

                  // Login button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _authState == AuthState.loading
                          ? null
                          : _handleLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFC681D), // RustDesk orange
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.grey.shade400,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: _authState == AuthState.loading
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Signing in...',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelLarge
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w500,
                                      ),
                                ),
                              ],
                            )
                          : Text(
                              'Sign In',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Footer info
                  if (isDesktop)
                    Text(
                      'RustDesk Client',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade600,
                      ),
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
