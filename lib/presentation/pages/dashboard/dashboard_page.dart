import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:account_manager/presentation/providers/account_provider.dart';
import 'package:account_manager/presentation/widgets/accounts/account_statistics_card.dart';
import 'package:account_manager/presentation/widgets/accounts/account_list.dart';
import 'package:account_manager/presentation/widgets/accounts/account_search_bar.dart';
import 'package:account_manager/presentation/widgets/accounts/account_filter_chips.dart';
import 'package:account_manager/core/constants/enums.dart';
import 'package:go_router/go_router.dart';

/// Dashboard page providing overview of business metrics and quick actions
class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  final _searchController = TextEditingController();
  AccountType? _selectedType;
  AccountStatus? _selectedStatus;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    if (query.trim().isEmpty) {
      ref.read(accountNotifierProvider.notifier).resetFilter();
    } else {
      ref.read(accountNotifierProvider.notifier).searchAccounts(query);
    }
  }

  void _onFilterByType(AccountType? type) {
    setState(() {
      _selectedType = type;
      _selectedStatus = null;
    });

    if (type == null) {
      ref.read(accountNotifierProvider.notifier).resetFilter();
    } else {
      ref.read(accountNotifierProvider.notifier).filterByType(type);
    }
  }

  void _onFilterByStatus(AccountStatus? status) {
    setState(() {
      _selectedStatus = status;
      _selectedType = null;
    });

    if (status == null) {
      ref.read(accountNotifierProvider.notifier).resetFilter();
    } else {
      ref.read(accountNotifierProvider.notifier).filterByStatus(status);
    }
  }

  void _onRefresh() {
    ref.read(accountNotifierProvider.notifier).refresh();
  }

  void _onAddAccount() async {
    await GoRouter.of(context).push('/accounts/create');
    _onRefresh();
  }

  void _onEditAccount(account) async {
    await GoRouter.of(context).push('/accounts/create', extra: account);
    _onRefresh();
  }

  void _onDeleteAccount(account) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: Text('Are you sure you want to delete ${account.email}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ref.read(accountNotifierProvider.notifier).deleteAccount(account.id);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${account.email} deleted successfully')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error deleting account: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  int _getFilledSlots(account) {
    // Get the actual customer count for this account
    final customersAsync = ref.read(customersForAccountProvider(account.id));
    return customersAsync.when(
      data: (customers) => customers.length,
      loading: () => 0,
      error: (_, __) => 0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final accountsState = ref.watch(accountNotifierProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _onRefresh,
            tooltip: "Refresh",
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // Search Bar
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: AccountSearchBar(
                controller: _searchController,
                onSearch: _onSearch,
              ),
            ),
          ),

          // Filter Chips
          SliverToBoxAdapter(
            child: AccountFilterChips(
              selectedType: _selectedType,
              selectedStatus: _selectedStatus,
              onTypeSelected: _onFilterByType,
              onStatusSelected: _onFilterByStatus,
            ),
          ),

          // Accounts List
          SliverFillRemaining(
            child: accountsState.when(
              data: (accounts) {
                if (accounts.isEmpty) {
                  return _buildEmptyState();
                }
                return AccountList(
                  accounts: accounts,
                  onAccountTap: (account) {
                    GoRouter.of(context).push(
                      '/customers/by-account',
                      extra: account.id,
                    );
                  },
                  onAccountEdit: _onEditAccount,
                  onAccountDelete: _onDeleteAccount,
                  getFilledSlots: _getFilledSlots,
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),
              error: (error, stackTrace) => _buildErrorState(error),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _onAddAccount,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.account_balance_wallet_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No accounts found',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create your first account to get started',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[500],
                ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _onAddAccount,
            icon: const Icon(Icons.add),
            label: const Text('Add Account'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(Object error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 80,
            color: Colors.red[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Error loading accounts',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.red[600],
                ),
          ),
          const SizedBox(height: 8),
          Text(
            error.toString(),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _onRefresh,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}