import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vacationy/models/organization_model.dart';
import 'package:vacationy/providers/auth_provider.dart';
import 'package:vacationy/services/organization_service.dart';
import 'package:vacationy/services/user_service.dart';
import 'package:vacationy/screens/admin/org_settings_screen.dart'; // Reuse for editing
import 'package:vacationy/l10n/app_localizations.dart';

class SuperAdminDashboardScreen extends StatefulWidget {
  const SuperAdminDashboardScreen({super.key});

  @override
  State<SuperAdminDashboardScreen> createState() => _SuperAdminDashboardScreenState();
}

class _SuperAdminDashboardScreenState extends State<SuperAdminDashboardScreen> {
  final _organizationService = OrganizationService();
  final _userService = UserService();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.userModel;

    if (user==null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.superAdminDashboard),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => authProvider.logout(),
          ),
        ],
      ),
      body: StreamBuilder<List<OrganizationModel>>(
        stream: _organizationService.getAllOrganizations(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('${l10n.error}: ${snapshot.error}'));
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text(l10n.noOrganizationsFound));
          }

          final organizations = snapshot.data!;

          return ListView.builder(
            itemCount: organizations.length,
            itemBuilder: (context, index) {
              final org = organizations[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(org.name.isNotEmpty ? org.name[0].toUpperCase() : '?'),
                  ),
                  title: Text(org.name),
                  subtitle: Text(l10n.adminIdLabel(org.adminId)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showOrgDetails(context, org, l10n),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showOrgDetails(BuildContext context, OrganizationModel org, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(org.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ID: ${org.id}'),
            const SizedBox(height: 8),
            Text('${l10n.vacationDays}: ${org.defaultVacationDays}'),
            const SizedBox(height: 8),
            Text('${l10n.createdAt}: ${org.createdAt.toString().split(' ')[0]}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _resetAdminPassword(context, org, l10n);
            },
            child: Text(l10n.resetAdminPassword, style: const TextStyle(color: Colors.orange)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => OrgSettingsScreen(orgId: org.id),
                ),
              );
            },
            child: Text(l10n.edit),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _showDeleteConfirmation(context, org, l10n);
            },
            child: Text(l10n.delete, style: const TextStyle(color: Colors.red)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
        ],
      ),
    );
  }

  Future<void> _resetAdminPassword(BuildContext context, OrganizationModel org, AppLocalizations l10n) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.resetPassword),
        content: Text(l10n.confirmResetAdminPassword(org.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.resetPassword),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      try {
        final adminUser = await _userService.getUserById(org.adminId);
        if (adminUser != null) {
          final authProvider = Provider.of<AuthProvider>(context, listen: false);
          await authProvider.resetPassword(adminUser.email);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.passwordResetSent(adminUser.email))),
            );
          }
        } else {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.adminUserNotFound)),
            );
          }
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${l10n.error}: $e')),
          );
        }
      }
    }
  }

  Future<void> _showDeleteConfirmation(BuildContext context, OrganizationModel org, AppLocalizations l10n) async {
    debugPrint('SuperAdminDashboard: Showing delete confirmation for ${org.name}');
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteOrganization),
        content: Text(l10n.confirmDeleteOrganization(org.name)),
        actions: [
          TextButton(
            onPressed: () {
              debugPrint('SuperAdminDashboard: Cancelled delete');
              Navigator.pop(context, false);
            },
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              debugPrint('SuperAdminDashboard: Confirmed delete');
              Navigator.pop(context, true);
            },
            child: Text(l10n.delete, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    debugPrint('SuperAdminDashboard: Dialog closed. Confirm: $confirm, Mounted: $mounted');

    if (confirm == true && context.mounted) {
      try {
        debugPrint('SuperAdminDashboard: Calling deleteOrganization...');
        await _organizationService.deleteOrganization(org.id);
        debugPrint('SuperAdminDashboard: deleteOrganization returned.');
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.organizationDeleted)),
          );
        }
      } catch (e) {
        debugPrint('SuperAdminDashboard: Error caught: $e');
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${l10n.error}: $e')),
          );
        }
      }
    }
  }
}
