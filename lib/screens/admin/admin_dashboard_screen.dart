import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vacationy/providers/auth_provider.dart';
import 'package:vacationy/screens/manager/user_management_screen.dart';
import 'package:vacationy/screens/admin/org_settings_screen.dart';
import 'package:vacationy/screens/common/dashboard_tab.dart';
import 'package:vacationy/screens/manager/pending_requests_screen.dart';
import 'package:vacationy/l10n/app_localizations.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.userModel;

    if (user == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    final screens = [
      const DashboardTab(),
      const PendingRequestsScreen(),
      const UserManagementScreen(),
      const OrgSettingsScreen(),
    ];

    return Scaffold(
      body: screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.dashboard_outlined),
            selectedIcon: const Icon(Icons.dashboard),
            label: l10n.dashboard,
          ),
          NavigationDestination(
            icon: const Icon(Icons.pending_actions_outlined),
            selectedIcon: const Icon(Icons.pending_actions),
            label: l10n.pending,
          ),
          NavigationDestination(
            icon: const Icon(Icons.people_outline),
            selectedIcon: const Icon(Icons.people),
            label: l10n.users,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: l10n.settings, // Assuming 'settings' key exists or will fallback
          ),
        ],
      ),
    );
  }
}
