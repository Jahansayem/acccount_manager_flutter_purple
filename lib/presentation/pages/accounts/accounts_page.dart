import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:account_manager/presentation/providers/account_provider.dart';
import 'package:account_manager/presentation/widgets/accounts/account_statistics_card.dart';
import 'package:account_manager/presentation/widgets/accounts/account_list.dart';
import 'package:account_manager/domain/entities/account_entity.dart';

/// Accounts page providing overview of business metrics and quick actions  
class AccountsPage extends ConsumerWidget {
  /// Creates an accounts page
  const AccountsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    print('📱 ACCOUNTS_PAGE: build() method called');
    print('📱 ACCOUNTS_PAGE: Building AccountsPage widget');
    
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.account_balance_wallet,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Text('Account Manager'),
          ],
        ),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.notifications_outlined),
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.red[600],
                      borderRadius: BorderRadius.circular(6),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 12,
                      minHeight: 12,
                    ),
                    child: const Text(
                      '2',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('📋 2 accounts expiring soon!'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              switch (value) {
                case 'settings':
                  GoRouter.of(context).push('/settings');
                  break;
                case 'backup':
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('💾 Data backup completed!')),
                  );
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: [
                    Icon(Icons.settings, size: 20),
                    SizedBox(width: 12),
                    Text('Settings'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'backup',
                child: Row(
                  children: [
                    Icon(Icons.backup, size: 20),
                    SizedBox(width: 12),
                    Text('Backup Data'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Section
            Text(
              'Welcome back!',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Here\'s an overview of your business',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            const SizedBox(height: 24),

            // Statistics Card
            const AccountStatisticsCard(),
            const SizedBox(height: 24),

            // Quick Actions
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.3,
              children: [
                _buildActionCard(
                  context,
                  'Add Account',
                  Icons.account_balance_wallet,
                  Colors.blue,
                  () {
                    print('🔗 Navigation: Attempting to navigate to /accounts/create');
                    try {
                      GoRouter.of(context).push('/accounts/create');
                      print('✅ Navigation: Successfully called push to /accounts/create');
                    } catch (e) {
                      print('❌ Navigation error: $e');
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Navigation error: $e')),
                      );
                    }
                  },
                ),
                _buildActionCard(
                  context,
                  'Add Customer',
                  Icons.person_add,
                  Colors.green,
                  () {
                    // TODO: Navigate to customer creation with account selection
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Select an account first')),
                    );
                  },
                ),
                _buildActionCard(
                  context,
                  'Add Expense',
                  Icons.money_off,
                  Colors.red,
                  () {
                    // TODO: Navigate to expense creation
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Select an account first')),
                    );
                  },
                ),
                _buildActionCard(
                  context,
                  'View Reports',
                  Icons.bar_chart,
                  Colors.purple,
                  () => GoRouter.of(context).go('/reports'),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // My Accounts Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'My Accounts',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                TextButton.icon(
                  onPressed: () {
                    GoRouter.of(context).push('/accounts/create');
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Add Account'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Accounts List
            Consumer(
              builder: (context, ref, child) {
                print('📋 ACCOUNTS_PAGE: Consumer builder called');
                final accountsAsync = ref.watch(accountNotifierProvider);
                print('📋 ACCOUNTS_PAGE: Watched accountNotifierProvider, state: $accountsAsync');
                print('📋 ACCOUNTS_PAGE: AsyncValue type: ${accountsAsync.runtimeType}');
                
                return accountsAsync.when(
                  data: (accounts) {
                    print('📊 ACCOUNTS_PAGE: DATA state received');
                    print('📊 ACCOUNTS_PAGE: Accounts list: $accounts');
                    print('📊 ACCOUNTS_PAGE: Number of accounts: ${accounts.length}');
                    print('📊 ACCOUNTS_PAGE: Accounts isEmpty: ${accounts.isEmpty}');
                    
                    if (accounts.isNotEmpty) {
                      print('📊 ACCOUNTS_PAGE: Account details:');
                      for (int i = 0; i < accounts.length; i++) {
                        final account = accounts[i];
                        print('📊 ACCOUNTS_PAGE:   [$i] ID: ${account.id}, Email: ${account.email}, Platform: ${account.platform?.name ?? 'null'}');
                      }
                    }
                    
                    if (accounts.isEmpty) {
                      print('📊 ACCOUNTS_PAGE: Accounts list is EMPTY - showing empty state card');
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            children: [
                              Icon(
                                Icons.account_balance_wallet_outlined,
                                size: 48,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No accounts yet',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      color: Colors.grey[600],
                                    ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Create your first account to get started',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: Colors.grey[500],
                                    ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: () {
                                  GoRouter.of(context).push('/accounts/create');
                                },
                                icon: const Icon(Icons.add),
                                label: const Text('Create Account'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    
                    print('📊 ACCOUNTS_PAGE: Accounts list has ${accounts.length} items - showing AccountList widget');
                    return SizedBox(
                      height: 400, // Fixed height for the list
                      child: AccountList(
                        accounts: accounts,
                        onAccountTap: (account) {
                          GoRouter.of(context).push(
                            '/accounts/detail',
                            extra: account.id,
                          );
                        },
                        onAccountEdit: (account) {
                          GoRouter.of(context).push(
                            '/accounts/edit',
                            extra: account,
                          );
                        },
                        onAccountDelete: (account) {
                          _showDeleteDialog(context, ref, account);
                        },
                      ),
                    );
                  },
                  loading: () {
                    print('⏳ ACCOUNTS_PAGE: LOADING state - showing loading indicator');
                    return const SizedBox(
                      height: 200,
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    );
                  },
                  error: (error, stackTrace) {
                    print('❌ ACCOUNTS_PAGE: ERROR state - $error');
                    print('❌ ACCOUNTS_PAGE: Stack trace: $stackTrace');
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 48,
                              color: Colors.red[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Failed to load accounts',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: Colors.red[600],
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              error.toString(),
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Colors.grey[500],
                                  ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () {
                                ref.read(accountNotifierProvider.notifier).refresh();
                              },
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, WidgetRef ref, AccountEntity account) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Account'),
          content: Text(
            'Are you sure you want to delete "${account.email}"?\nThis action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                ref.read(accountNotifierProvider.notifier).deleteAccount(account.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Account "${account.email}" deleted'),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildActionCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 28,
                  color: color,
                ),
              ),
              const SizedBox(height: 8),
              Flexible(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
