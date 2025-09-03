import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:account_manager/core/services/supabase_service.dart';
import 'package:account_manager/presentation/pages/auth/login_page.dart';
import 'package:account_manager/presentation/pages/auth/signup_page.dart';
import 'package:account_manager/presentation/pages/accounts/accounts_page.dart';
import 'package:account_manager/presentation/widgets/auth/auth_wrapper.dart';
import 'package:account_manager/presentation/providers/auth_provider.dart';
import 'package:account_manager/presentation/pages/accounts/account_detail_page.dart';
import 'package:account_manager/presentation/pages/accounts/account_form_page.dart';
import 'package:account_manager/presentation/pages/customers/customer_form_page.dart';
import 'package:account_manager/presentation/pages/customers/customer_list_page.dart';
import 'package:account_manager/presentation/pages/expenses/expense_list_page.dart';
import 'package:account_manager/presentation/pages/expenses/expense_form_page.dart';
import 'package:account_manager/presentation/pages/reports/reports_page.dart';
import 'package:account_manager/presentation/pages/settings/settings_page.dart';
import 'package:account_manager/domain/entities/account_entity.dart';
import 'package:account_manager/domain/entities/customer_entity.dart';
import 'package:account_manager/domain/entities/expense_entity.dart';
import 'package:account_manager/domain/entities/financial_record_entity.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:account_manager/core/services/onesignal_service.dart';
import 'package:flutter/foundation.dart';
import 'package:account_manager/core/services/hive_service.dart';
import 'package:account_manager/core/constants/app_constants.dart';
import 'package:account_manager/domain/entities/user_entity.dart'
    as user_entity;
import 'package:account_manager/domain/entities/platform_entity.dart';
import 'package:account_manager/domain/entities/customer_note_entity.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Register only the basic enum adapters to get app running
  try {
    // Only register enum adapters that don't need .g.dart files
    Hive.registerAdapter(AccountTypeAdapter());
    Hive.registerAdapter(AccountStatusAdapter());
    Hive.registerAdapter(RecordTypeAdapter());

    // Register customer note adapter (we have this .g.dart file)
    Hive.registerAdapter(CustomerNoteEntityAdapter());
    
    // Register platform adapter (we have this .g.dart file)
    Hive.registerAdapter(PlatformEntityAdapter());

    print('✅ [BOOT] Basic Hive adapters registered successfully');
  } catch (e) {
    print('⚠️ [BOOT] Error registering Hive adapters: $e');
  }

  // Open Hive Boxes with error handling
  try {
    await Hive.openBox<CustomerNoteEntity>('customer_notes');
    await Hive.openBox<PlatformEntity>('platforms');
    print('✅ [BOOT] Customer notes and platforms Hive boxes opened');

    // Try to open other boxes, but don't fail if they have issues
    try {
      await Hive.openBox('accounts');
      await Hive.openBox('customers');
      await Hive.openBox('expenses');
      await Hive.openBox('financialRecords');
      print('✅ [BOOT] All Hive boxes opened');
    } catch (e) {
      print('⚠️ [BOOT] Some Hive boxes failed to open: $e');
    }
  } catch (e) {
    print('❌ [BOOT] Critical Hive error: $e');
  }

  await SupabaseService.initialize(enableLogging: true);
  // Diagnostics: confirm Supabase initialized
  // Avoid printing full keys; just lengths to confirm presence
  // ignore: avoid_print
  print('[BOOT] Supabase initialized: '
      '${SupabaseService.isInitialized} | '
      'currentUser: ${SupabaseService.currentUser != null}');

  // OneSignal initialization (only for mobile platforms)
  if (!kIsWeb) {
    try {
      OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
      OneSignal.initialize(AppConstants.oneSignalAppId);
      OneSignal.Notifications.requestPermission(true).then((accepted) {
        print('Accepted permission: $accepted');
      });

      final container = ProviderContainer();
      final oneSignalService = container.read(oneSignalServiceProvider);
      await oneSignalService.initPlatformState();

      // For testing: check for unpaid customers after a short delay
      Future.delayed(const Duration(seconds: 5),
          oneSignalService.checkUnpaidCustomers);
    } catch (e) {
      print('⚠️ [BOOT] OneSignal initialization failed: $e');
    }
  } else {
    print('ℹ️ [BOOT] OneSignal skipped on web platform');
  }

  runApp(const ProviderScope(child: MyApp()));
}

class _RouteLogger extends NavigatorObserver {
  void _log(
      String event, Route<dynamic>? route, Route<dynamic>? previousRoute) {
    // ignore: avoid_print
    print('🚦 [NAV] $event');
    print(
        '🚦 [NAV] TO: ${route?.settings.name ?? route?.settings.arguments ?? route}');
    print('🚦 [NAV] FROM: ${previousRoute?.settings.name ?? previousRoute}');
    print('🚦 [NAV] Route arguments: ${route?.settings.arguments}');
    print('🚦 [NAV] ==========================================');
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _log('PUSH', route, previousRoute);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _log('POP', route, previousRoute);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _log('REPLACE', newRoute, oldRoute);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _log('REMOVE', route, previousRoute);
}

// Global router reference for provider access
GoRouter? _routerInstance;

final _router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) {
        // ignore: avoid_print
        print('[ROUTE] Building AuthWrapper for "/"');
        return const AuthWrapper();
      },
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) {
        // ignore: avoid_print
        print('[ROUTE] Building LoginPage for "/login"');
        return const LoginPage();
      },
    ),
    GoRoute(
      path: '/signup',
      builder: (context, state) {
        // ignore: avoid_print
        print('[ROUTE] Building SignUpPage for "/signup"');
        return const SignUpPage();
      },
    ),
    GoRoute(
      path: '/accounts',
      builder: (context, state) {
        // ignore: avoid_print
        print('[ROUTE] Building AccountsPage for "/accounts"');
        return const AccountsPage();
      },
    ),
    GoRoute(
      path: '/accounts/create',
      builder: (context, state) => const AccountFormPage(),
    ),
    GoRoute(
      path: '/accounts/detail',
      builder: (context, state) => AccountDetailPage(
        accountId: state.extra! as String,
      ),
    ),
    GoRoute(
      path: '/accounts/edit',
      builder: (context, state) => AccountFormPage(
        account: state.extra! as AccountEntity,
      ),
    ),
    GoRoute(
      path: '/customers/create',
      builder: (context, state) => CustomerFormPage(
        accountId: state.extra! as String,
      ),
    ),
    GoRoute(
      path: '/customers/edit',
      builder: (context, state) => CustomerFormPage(
        accountId:
            (state.extra! as Map<String, dynamic>)['accountId'] as String,
        customer: (state.extra! as Map<String, dynamic>)['customer']
            as CustomerEntity,
      ),
    ),
    GoRoute(
      path: '/accounts/detail/customers',
      builder: (context, state) => CustomerListPage(
        accountId: state.extra! as String,
      ),
    ),
    GoRoute(
      path: '/customers/by-account',
      builder: (context, state) => CustomerListPage(
        accountId: state.extra! as String,
      ),
    ),
    GoRoute(
      path: '/expenses',
      builder: (context, state) => ExpenseListPage(
        accountId: state.extra! as String,
      ),
    ),
    GoRoute(
      path: '/expenses/create',
      builder: (context, state) => ExpenseFormPage(
        accountId: state.extra! as String,
      ),
    ),
    GoRoute(
      path: '/expenses/edit',
      builder: (context, state) => ExpenseFormPage(
        accountId:
            (state.extra! as Map<String, dynamic>)['accountId'] as String,
        expense:
            (state.extra! as Map<String, dynamic>)['expense'] as ExpenseEntity,
      ),
    ),
    GoRoute(
      path: '/reports',
      builder: (context, state) => const ReportsPage(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsPage(),
    ),
  ],
  observers: [
    _RouteLogger(),
  ],
);

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ignore: avoid_print
    print('[BOOT] Building MyApp (MaterialApp.router)');

    return MaterialApp.router(
      title: 'Account Manager',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      routerConfig: _router,
    );
  }
}
