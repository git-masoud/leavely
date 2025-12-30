import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vacationy/providers/auth_provider.dart';
import 'package:vacationy/services/vacation_service.dart';
import 'package:vacationy/services/user_service.dart';
import 'package:vacationy/models/models.dart';
import 'package:vacationy/screens/manager/pending_requests_screen.dart';
import 'package:vacationy/screens/common/calendar_screen.dart';
import 'package:vacationy/screens/common/notifications_screen.dart';
import 'package:vacationy/services/notification_service.dart';
import 'package:vacationy/l10n/app_localizations.dart';
import 'package:vacationy/utils/localization_utils.dart';
import 'package:vacationy/utils/constants.dart';

class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.userModel;

    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.dashboard),
        actions: [
          StreamBuilder<int>(
            stream: NotificationService().getUnreadCount(authProvider.firebaseUser!.id),
            builder: (context, snapshot) {
              final count = snapshot.data ?? 0;
              return IconButton(
                icon: Badge(
                  isLabelVisible: count > 0,
                  label: Text('$count'),
                  child: const Icon(Icons.notifications),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const NotificationsScreen(),
                    ),
                  );
                },
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.calendar_month),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CalendarScreen(isTeamView: true),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => authProvider.logout(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Refresh data
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.welcomeUser(user.name),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        user.role == UserRole.admin ? l10n.userRole_admin : l10n.managerDashboard,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.6),
                            ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Stats Row
              _buildStatsRow(context, authProvider, l10n),
              const SizedBox(height: 24),

              // Pending Requests Preview
              Card(
                margin: const EdgeInsets.all(0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.pendingRequests,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const PendingRequestsScreen(),
                                ),
                              );
                            },
                            child: Text(l10n.viewAll),
                          ),
                        ],
                      ),
                    ),
                    _buildPendingRequests(context, authProvider),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Team Overview
              Text(
                l10n.teamOverview,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              _buildTeamOverview(context, authProvider),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context, AuthProvider authProvider, AppLocalizations l10n) {
    final user = authProvider.userModel;
    if (user == null) return const SizedBox.shrink();

    final vacationService = VacationService();
    final userService = UserService();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(0),
          child: Row(
            children: [
              Expanded(
                child: StreamBuilder<List<VacationRequest>>(
                  stream: vacationService.getPendingRequests(user.orgId),
                  builder: (context, snapshot) {
                    final count = snapshot.data?.length ?? 0;
                    return _buildStatCard(
                      context,
                      l10n.pending,
                      count.toString(),
                      Icons.pending_actions,
                      Colors.orange,
                    );
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: StreamBuilder<List<UserModel>>(
                  stream: userService.getAllUsers(user.orgId),
                  builder: (context, snapshot) {
                    final count = snapshot.data?.length ?? 0;
                    return _buildStatCard(
                      context,
                      l10n.employees,
                      count.toString(),
                      Icons.people,
                      Colors.blue,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPendingRequests(BuildContext context, AuthProvider authProvider) {
    final vacationService = VacationService();
    final l10n = AppLocalizations.of(context)!;
    final user = authProvider.userModel;
    
    if (user == null) return const SizedBox.shrink();

    return StreamBuilder<List<VacationRequest>>(
      stream: vacationService.getPendingRequests(user.orgId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  l10n.noPendingRequests,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.6),
                      ),
                ),
              ),
            ),
          );
        }

        // Show only first 3 requests
        final requests = snapshot.data!.take(3).toList();

        return Column(
          children: requests.map((request) {
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: request.status.color.withValues(alpha: 0.2),
                  child: Icon(
                    request.type.icon,
                    color: request.status.color,
                    size: 20,
                  ),
                ),
                title: Text(LocalizationUtils.getVacationTypeName(l10n, request.type)),
                subtitle: Text('${request.totalDays} ${l10n.vacationDays}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PendingRequestsScreen(),
                    ),
                  );
                },
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildTeamOverview(BuildContext context, AuthProvider authProvider) {
    final userService = UserService();
    final l10n = AppLocalizations.of(context)!;
    final user = authProvider.userModel;

    if (user == null) return const SizedBox.shrink();

    return StreamBuilder<List<UserModel>>(
      stream: userService.getAllUsers(user.orgId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  l10n.noEmployeesFound,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.6),
                      ),
                ),
              ),
            ),
          );
        }

        // Show only first 5 users
        final users = snapshot.data!.take(5).toList();

        return Column(
          children: users.map((user) {
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  child: Text(user.name[0].toUpperCase()),
                ),
                title: Text(user.name),
                subtitle: Text(LocalizationUtils.getUserRoleName(l10n, user.role)),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      l10n.daysRemaining(user.remainingDays.toInt().toString()),
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
