import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:account_manager/presentation/providers/auth_provider.dart';
import 'package:go_router/go_router.dart';

/// Clean login form widget for user authentication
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
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    print('🚀 LOGIN: Starting login process...');
    
    if (!_formKey.currentState!.validate()) {
      print('❌ LOGIN: Form validation failed');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final email = _emailController.text.trim();
    final password = _passwordController.text;
    
    print('🚀 LOGIN: Email: $email, Password length: ${password.length}');
    print('🚀 LOGIN: Calling signIn...');

    try {
      await ref.read(authNotifierProvider.notifier).signIn(
            email: email,
            password: password,
          );
      
      print('✅ LOGIN: signIn completed without exception');
      // Navigation will be handled by auth state listener
    } catch (e) {
      if (mounted) {
        String errorMessage = 'Login failed. ';
        
        // Check for specific error types
        final errorString = e.toString().toLowerCase();
        if (errorString.contains('invalid login credentials') || 
            errorString.contains('invalid email or password')) {
          errorMessage += 'Please check your email and password.';
        } else if (errorString.contains('email not confirmed')) {
          errorMessage += 'Please check your email and confirm your account.';
        } else if (errorString.contains('network') || 
                   errorString.contains('connection') ||
                   errorString.contains('timeout')) {
          errorMessage += 'Please check your internet connection.';
        } else if (errorString.contains('supabase client not initialized')) {
          errorMessage += 'App configuration error. Please contact support.';
        } else {
          errorMessage += 'Please try again. If the problem persists, contact support.';
        }
        
        _showErrorMessage(errorMessage);
        print('Login error: $e'); // For debugging
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleDemoLogin() async {
    print('🎭 DEMO LOGIN: Starting demo login...');
    
    setState(() {
      _isLoading = true;
    });

    try {
      // Simulate network delay
      await Future.delayed(const Duration(seconds: 1));
      
      print('🎭 DEMO LOGIN: Simulated delay completed');
      _showSuccessMessage('Demo login successful!');
      
      print('🎭 DEMO LOGIN: Navigating to /accounts');
      // Navigate directly to accounts page
      Future.microtask(() {
        if (mounted) {
          GoRouter.of(context).go('/accounts');
        }
      });
      
    } catch (e) {
      print('❌ DEMO LOGIN: Error: $e');
      if (mounted) {
        _showErrorMessage('Demo login failed');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red[600],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green[600],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);

    // Listen for auth state changes
    ref.listen<AsyncValue<dynamic>>(authNotifierProvider, (previous, next) {
      next.when(
        data: (user) {
          if (user != null && mounted) {
            _showSuccessMessage('Welcome back!');
            // Navigate to accounts page instead of root to avoid navigation loop
            Future.microtask(() {
              if (mounted) {
                GoRouter.of(context).go('/accounts');
              }
            });
          }
        },
        error: (error, stackTrace) {
          if (mounted) {
            String errorMessage = 'Login failed. ';
            if (error.toString().contains('Invalid login credentials')) {
              errorMessage += 'Please check your email and password.';
            } else if (error.toString().contains('network')) {
              errorMessage += 'Please check your internet connection.';
            } else {
              errorMessage += 'Please try again or contact support.';
            }
            _showErrorMessage(errorMessage);
          }
        },
        loading: () {},
      );
    });

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Welcome Back',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Sign in to your account',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),

          // Email Field
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            enabled: !_isLoading,
            decoration: InputDecoration(
              labelText: 'Email Address',
              hintText: 'Enter your email',
              prefixIcon: const Icon(Icons.email_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.deepPurple, width: 2),
              ),
              filled: true,
              fillColor: Colors.grey[50],
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Email is required';
              }
              if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value.trim())) {
                return 'Please enter a valid email address';
              }
              return null;
            },
          ),
          const SizedBox(height: 20),

          // Password Field
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            enabled: !_isLoading,
            onFieldSubmitted: (_) => _handleLogin(),
            decoration: InputDecoration(
              labelText: 'Password',
              hintText: 'Enter your password',
              prefixIcon: const Icon(Icons.lock_outlined),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                ),
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.deepPurple, width: 2),
              ),
              filled: true,
              fillColor: Colors.grey[50],
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Password is required';
              }
              if (value.length < 6) {
                return 'Password must be at least 6 characters';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),

          // Forgot Password Link
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _isLoading ? null : () {
                // TODO: Implement forgot password functionality
                _showErrorMessage('Forgot password feature coming soon');
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.deepPurple,
                padding: const EdgeInsets.symmetric(horizontal: 4),
              ),
              child: const Text(
                'Forgot Password?',
                style: TextStyle(fontSize: 14),
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // Demo Login Button (temporary)
          SizedBox(
            height: 50,
            child: OutlinedButton(
              onPressed: _isLoading ? null : _handleDemoLogin,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.deepPurple),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Demo Login (Testing)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.deepPurple,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Login Button
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: (_isLoading || authState.isLoading) ? null : _handleLogin,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey[300],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
              ),
              child: (_isLoading || authState.isLoading)
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text(
                      'Sign In',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}