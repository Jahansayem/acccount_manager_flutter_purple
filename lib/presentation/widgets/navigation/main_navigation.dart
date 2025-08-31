import 'package:flutter/material.dart';
import 'package:account_manager/presentation/pages/dashboard/dashboard_page.dart';
import 'package:account_manager/presentation/pages/accounts/accounts_page.dart';
import 'package:account_manager/presentation/pages/customers/customers_overview_page.dart';
import 'package:account_manager/presentation/pages/expenses/expenses_overview_page.dart';
import 'package:account_manager/presentation/pages/settings/settings_page.dart';

/// Main navigation wrapper with bottom navigation bar
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const DashboardPage(),
    const AccountsPage(),
    const CustomersOverviewPage(),
    const ExpensesOverviewPage(),
    const SettingsPage(),
  ];

  final List<BottomNavigationBarItem> _navItems = [
    const BottomNavigationBarItem(
      icon: Icon(Icons.dashboard),
      label: 'Dashboard',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.account_balance_wallet),
      label: 'Accounts',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.people),
      label: 'Customers',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.money_off),
      label: 'Expenses',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.settings),
      label: 'Settings',
    ),
  ];

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.grey,
        elevation: 8,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 10,
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w400,
          fontSize: 9,
        ),
        items: _navItems,
      ),
    );
  }
}