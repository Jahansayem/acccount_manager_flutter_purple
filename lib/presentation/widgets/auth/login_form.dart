import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:account_manager/domain/repositories/auth_repository.dart';
import 'package:account_manager/presentation/providers/auth_provider.dart';
import 'package:account_manager/domain/entities/user_entity.dart';
import 'package:go_router/go_router.dart';

/// Login form widget for user authentication
class LoginForm extends ConsumerStatefulWidget {
  /// Creates a login form
  const LoginForm({super.key});

  @override
  ConsumerState<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends ConsumerState<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    print('🔑 LOGIN: Starting login process...');

    if (!_formKey.currentState!.validate()) {
      print('❌ LOGIN: Form validation failed');
      return;
    }

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    print('🔑 LOGIN: Form validated. Email: $email');
    print('🔑 LOGIN: Calling signIn...');

    try {
      await ref.read(authNotifierProvider.notifier).signIn(
            email: email,
            password: password,
          );
      print('🔑 LOGIN: signIn call completed (no exception)');
    } catch (e, stackTrace) {
      print('❌ LOGIN: Exception during signIn: $e');
      print('❌ LOGIN: StackTrace: $stackTrace');
    }
  }

  Future<void> _handleBypassLogin() async {
    print('🔑 BYPASS: Starting bypass login for testing...');
    
    try {
      // Create a fake user for testing purposes
      final fakeUser = UserEntity(
        id: 'test-user-123',
        email: 'test@example.com',
        name: 'Test User',
        emailConfirmed: true,
        createdAt: DateTime.now(),
        lastSignInAt: DateTime.now(),
      );
      
      // Manually set the auth state to logged in
      ref.read(authNotifierProvider.notifier).state = AsyncValue.data(fakeUser);
      print('✅ BYPASS: Fake user created and set in auth state');
    } catch (e, stackTrace) {
      print('❌ BYPASS: Exception during bypass login: $e');
      print('❌ BYPASS: StackTrace: $stackTrace');
      _showErrorSnackBar('Bypass login failed: $e');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);

    // Listen to auth state changes
    ref.listen<AsyncValue<dynamic>>(authNotifierProvider, (previous, next) {
      print('🔄 AUTH_LISTENER: Auth state changed');
      print('🔄 AUTH_LISTENER: Previous state: $previous');
      print('🔄 AUTH_LISTENER: Next state: $next');

      next.whenOrNull(
        error: (error, stackTrace) {
          print('❌ AUTH_LISTENER: Error state - $error');
          String message = 'Login failed: ';
          if (error is AuthException) {
            message += error.message;
            print('❌ AUTH_LISTENER: AuthException message: ${error.message}');
          } else if (error is ArgumentError) {
            message += error.message ?? 'Invalid input';
            print('❌ AUTH_LISTENER: ArgumentError message: ${error.message}');
          } else {
            message += error.toString();
            print('❌ AUTH_LISTENER: Unknown error type: ${error.runtimeType}');
          }
          _showErrorSnackBar(message);
        },
        data: (user) {
          print('✅ AUTH_LISTENER: Data state - User: $user');
          if (user != null) {
            print('✅ AUTH_LISTENER: User authenticated successfully');
            print('✅ AUTH_LISTENER: User ID: ${user.id}');
            print('✅ AUTH_LISTENER: User Email: ${user.email}');
            // Ensure navigation to root so AuthWrapper can show main app
            try {
              if (mounted) {
                GoRouter.of(context).go('/');
              }
            } catch (e) {
              // ignore: avoid_print
              print('AUTH_LISTENER: Navigation to root failed: $e');
            }
          } else {
            print('⚠️ AUTH_LISTENER: User is null in data state');
          }
        },
        loading: () {
          print('⏳ AUTH_LISTENER: Loading state');
        },
      );
    });

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Email Field
          TextFormField(
            key: const Key("emailField"),
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Email',
              hintText: 'Enter your email',
              prefixIcon: Icon(Icons.email),
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Email is required';
              }
              if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value)) {
                return 'Please enter a valid email';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Password Field
          TextFormField(
            key: const Key("passwordField"),
            controller: _passwordController,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _handleLogin(),
            decoration: InputDecoration(
              labelText: 'Password',
              hintText: 'Enter your password',
              prefixIcon: const Icon(Icons.lock),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility : Icons.visibility_off,
                ),
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
              ),
              border: const OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Password is required';
              }
              return null;
            },
          ),
          const SizedBox(height: 8),

          // Forgot Password Link
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              key: const Key("forgotPasswordButton"),
              onPressed: () {
                // TODO: Implement forgot password
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Forgot password feature coming soon"),
                  ),
                );
              },
              child: const Text("Forgot Password?"),
            ),
          ),
          const SizedBox(height: 24),

          // Login Button
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: authState.isLoading ? null : _handleLogin,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: authState.isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text(
                      'Login',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          
          // Bypass Button for Testing
          SizedBox(
            height: 48,
            child: OutlinedButton(
              onPressed: authState.isLoading ? null : _handleBypassLogin,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.deepPurple),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Skip Login (Testing)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.deepPurple,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
