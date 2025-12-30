import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vacationy/providers/auth_provider.dart';
import 'package:vacationy/services/vacation_service.dart';
import 'package:vacationy/models/models.dart';
import 'package:vacationy/utils/constants.dart';
import 'package:vacationy/screens/user/vacation_request_form_screen.dart';
import 'package:vacationy/screens/common/calendar_screen.dart';
import 'package:vacationy/screens/common/notifications_screen.dart';
import 'package:vacationy/services/notification_service.dart';
import 'package:vacationy/l10n/app_localizations.dart';
import 'package:vacationy/utils/localization_utils.dart';

class UserDashboardScreen extends StatelessWidget {
  const UserDashboardScreen({super.key});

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
                  builder: (context) => const CalendarScreen(),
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
                        'Welcome, ${user.name}!',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              context,
                              l10n.remainingDays,
                              user.remainingDays.toStringAsFixed(0),
                              Icons.event_note,
                              Colors.blue,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildStatCard(
                              context,
                              l10n.vacationDaysPerYear,
                              user.vacationDaysPerYear.toString(),
                              Icons.calendar_today,
                              Colors.purple,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Upcoming Vacations
              Text(
                l10n.upcomingVacations,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              _buildUpcomingVacations(context, user.id),

              const SizedBox(height: 24),

              // Recent Requests
              Text(
                l10n.recentRequests,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              _buildRecentRequests(context, user.id),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const VacationRequestFormScreen(),
            ),
          );
          // Refresh if request was created
          if (result == true) {
            // Data will auto-refresh via StreamBuilder
          }
        },
        icon: const Icon(Icons.add),
        label: Text(l10n.newRequest),
      ),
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
        color: color.withValues(alpha: 0.5),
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

  Widget _buildUpcomingVacations(BuildContext context, String userId) {
    final vacationService = VacationService();
    final l10n = AppLocalizations.of(context)!;

    return FutureBuilder<List<VacationRequest>>(
      future: vacationService.getUpcomingVacations(userId),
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
                  'No upcoming vacations',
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

        return Column(
          children: snapshot.data!.map((request) {
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Icon(
                  request.type.icon,
                  color: request.status.color,
                ),
                title: Text(LocalizationUtils.getVacationTypeName(l10n, request.type)),
                subtitle: Text('${request.totalDays} ${l10n.vacationDays}'),
                trailing: Text(LocalizationUtils.getVacationStatusName(l10n, request.status)),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildRecentRequests(BuildContext context, String userId) {
    final vacationService = VacationService();
    final l10n = AppLocalizations.of(context)!;

    return StreamBuilder<List<VacationRequest>>(
      stream: vacationService.getUserRequests(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          debugPrint('Error loading requests: ${snapshot.error}');
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'Error loading requests. Check console for details.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                ),
              ),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'No requests yet',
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

        final recentRequests = snapshot.data!.take(5).toList();

        return Column(
          children: recentRequests.map((request) {
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: request.status.color.withValues(alpha: 0.1),
                  child: Icon(
                    request.type.icon,
                    color: request.status.color,
                    size: 20,
                  ),
                ),
                title: Text(LocalizationUtils.getVacationTypeName(l10n, request.type)),
                subtitle: Text(
                  '${request.totalDays} ${l10n.vacationDays} - ${LocalizationUtils.getVacationStatusName(l10n, request.status)}',
                ),
                trailing: request.status == VacationStatus.pending
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      VacationRequestFormScreen(request: request),
                                ),
                              );
                              // Refresh handled by StreamBuilder
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.cancel, color: Colors.red),
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: Text(AppLocalizations.of(context)!.cancelRequest),
                                  content: Text(
                                      AppLocalizations.of(context)!.confirmCancelRequest),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, false),
                                      child: Text(AppLocalizations.of(context)!.no),
                                    ),
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, true),
                                      child: Text(AppLocalizations.of(context)!.yes,
                                          style: const TextStyle(color: Colors.red)),
                                    ),
                                  ],
                                ),
                              );

                              if (confirm == true) {
                                await vacationService.cancelRequest(request.id, userId);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(AppLocalizations.of(context)!.requestCancelled),
                                    ),
                                  );
                                }
                              }
                            },
                          ),
                        ],
                      )
                    : const Icon(Icons.chevron_right),
                onTap: () {
                  // Navigate to request details if needed
                },
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
