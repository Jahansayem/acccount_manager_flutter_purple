import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:account_manager/presentation/providers/auth_provider.dart';
import 'package:account_manager/presentation/pages/auth/login_page.dart';
import 'package:account_manager/presentation/widgets/navigation/main_navigation.dart';

/// Authentication wrapper that handles app-wide authentication state
class AuthWrapper extends ConsumerWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    
    print('🔐 AUTH_WRAPPER: Building with auth state: $authState');
    print('🔐 AUTH_WRAPPER: Auth state type: ${authState.runtimeType}');
    authState.whenOrNull(
      data: (user) => print('🔐 AUTH_WRAPPER: Data state user: ${user?.email ?? 'null'}'),
      loading: () => print('🔐 AUTH_WRAPPER: Loading state detected'),
      error: (error, stackTrace) => print('🔐 AUTH_WRAPPER: Error state: $error'),
    );
    
    return authState.when(
      loading: () {
        print('⏳ AUTH_WRAPPER: Loading state - showing splash');
        return const Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Loading...'),
              ],
            ),
          ),
        );
      },
      error: (error, stackTrace) {
        print('❌ AUTH_WRAPPER: Error state - $error');
        return const LoginPage();
      },
      data: (user) {
        print('✅ AUTH_WRAPPER: Data state - User: $user');
        if (user != null) {
          print('✅ AUTH_WRAPPER: User authenticated, showing main navigation');
          return const MainNavigation();
        } else {
          print('⚠️ AUTH_WRAPPER: No user, showing login page');
          return const LoginPage();
        }
      },
    );
  }
}