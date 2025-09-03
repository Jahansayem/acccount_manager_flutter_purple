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
    
    print('🔒 AUTH_WRAPPER: Building AuthWrapper');
    print('🔒 AUTH_WRAPPER: Auth state: $authState');
    print('🔒 AUTH_WRAPPER: Auth state type: ${authState.runtimeType}');
    print('🔒 AUTH_WRAPPER: Current route: ${GoRouter.of(context).routeInformationProvider.value.uri}');
    
    return authState.when(
      loading: () {
        print('⏳ AUTH_WRAPPER: LOADING state - showing loading screen');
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
        print('❌ AUTH_WRAPPER: ERROR state - $error');
        print('❌ AUTH_WRAPPER: Showing LoginPage due to auth error');
        return const LoginPage();
      },
      data: (user) {
        print('📊 AUTH_WRAPPER: DATA state');
        print('📊 AUTH_WRAPPER: User: $user');
        print('📊 AUTH_WRAPPER: User is null: ${user == null}');
        
        if (user != null) {
          print('✅ AUTH_WRAPPER: User authenticated - showing MainNavigation');
          print('✅ AUTH_WRAPPER: User ID: ${user.id}');
          print('✅ AUTH_WRAPPER: User email: ${user.email}');
          return const MainNavigation();
        } else {
          print('🔄 AUTH_WRAPPER: No user - showing LoginPage');
          return const LoginPage();
        }
      },
    );
  }
}