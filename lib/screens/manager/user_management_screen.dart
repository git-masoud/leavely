import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vacationy/providers/auth_provider.dart';
import 'package:vacationy/services/user_service.dart';
import 'package:vacationy/services/organization_service.dart';
import 'package:vacationy/models/models.dart';
import 'package:vacationy/utils/constants.dart';
import 'package:vacationy/utils/validators.dart';
import 'package:vacationy/l10n/app_localizations.dart';
import 'package:vacationy/utils/localization_utils.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final _userService = UserService();
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.userModel;

    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.users),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddUserDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: l10n.searchUsers,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
              ),
              onChanged: (value) {
                setState(() => _searchQuery = value);
              },
            ),
          ),

          // Users List
          Expanded(
            child: StreamBuilder<List<UserModel>>(
              stream: _userService.getAllUsers(user.orgId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.people_outline,
                          size: 64,
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.noUsers,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                var users = snapshot.data!;

                // Filter by search query
                if (_searchQuery.isNotEmpty) {
                  users = users.where((user) {
                    return user.name
                            .toLowerCase()
                            .contains(_searchQuery.toLowerCase()) ||
                        user.email
                            .toLowerCase()
                            .contains(_searchQuery.toLowerCase());
                  }).toList();
                }

                return ListView.builder(
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final user = users[index];
                    return _buildUserCard(context, user);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserCard(BuildContext context, UserModel user) {
    final theme = Theme.of(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final isCurrentUser = authProvider.firebaseUser?.id == user.id;
    final l10n = AppLocalizations.of(context)!;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: user.role == UserRole.manager
              ? theme.colorScheme.primary
              : theme.colorScheme.secondary,
          child: Icon(
            user.role == UserRole.manager ? Icons.admin_panel_settings : Icons.person,
            color: Colors.white,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                user.name,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (isCurrentUser) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  l10n.you,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
        subtitle: Text(LocalizationUtils.getUserRoleName(l10n, user.role)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${user.remainingDays.toInt()} ${l10n.vacationDays}',
                  style: theme.textTheme.labelLarge,
                ),
                Text(
                  l10n.remaining,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
            if (!isCurrentUser) ...[
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert),
                onSelected: (value) {
                  if (value == 'edit') {
                    _showEditUserDialog(context, user);
                  } else if (value == 'reset_password') {
                    _showResetPasswordConfirmation(context, user);
                  } else if (value == 'delete') {
                    _showDeleteConfirmation(context, user);
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'edit',
                    child: ListTile(
                      leading: const Icon(Icons.edit),
                      title: Text(l10n.edit),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  PopupMenuItem(
                    value: 'reset_password',
                    child: ListTile(
                      leading: const Icon(Icons.lock_reset, color: Colors.orange),
                      title: Text(l10n.resetPassword),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: ListTile(
                      leading: const Icon(Icons.delete, color: Colors.red),
                      title: Text(l10n.delete),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showResetPasswordConfirmation(BuildContext context, UserModel user) {
    final l10n = AppLocalizations.of(context)!;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.resetPassword),
        content: Text(l10n.sendPasswordReset(user.email)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final authProvider = Provider.of<AuthProvider>(context, listen: false);
              final success = await authProvider.resetPassword(user.email);
              
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(success 
                      ? l10n.passwordResetSentSimple 
                      : (authProvider.errorMessage ?? l10n.failedToSendEmail)),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            child: Text(l10n.sendEmail),
          ),
        ],
      ),
    );
  }

  Future<void> _showDeleteConfirmation(BuildContext context, UserModel user) async {
    final l10n = AppLocalizations.of(context)!;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteUser),
        content: Text(l10n.confirmDelete),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      try {
        await _userService.deleteUser(user.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.userDeleted),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${l10n.errorDeletingUser}: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _showAddUserDialog(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final currentUser = authProvider.userModel;
    
    if (currentUser == null) return;

    // Fetch organization default vacation days
    int defaultVacationDays = AppConstants.defaultVacationDaysPerYear;
    try {
      final orgService = OrganizationService();
      final org = await orgService.getOrganization(currentUser.orgId);
      if (org != null) {
        defaultVacationDays = org.defaultVacationDays;
      }
    } catch (e) {
      debugPrint('Error fetching org settings: $e');
    }

    if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (context) => _UserDialog(
        title: l10n.addUser,
        defaultVacationDays: defaultVacationDays,
        onSave: (name, email, password, role, vacationDays) async {
          try {
            final success = await authProvider.register(
              email: email,
              password: password,
              name: name,
              role: role,
              orgId: currentUser.orgId,
              vacationDaysPerYear: vacationDays,
            );

            if (context.mounted) {
              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(l10n.userAdded),
                    backgroundColor: Colors.green,
                  ),
                );
              } else {
                // Show the actual error from AuthProvider
                final errorMsg = authProvider.errorMessage ?? l10n.failedToCreateUser;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${l10n.error}: $errorMsg'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            }
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${l10n.error}: $e'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          }
        },
      ),
    );
  }

  void _showEditUserDialog(BuildContext context, UserModel user) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => _UserDialog(
        title: l10n.editUser,
        user: user,
        onSave: (name, email, password, role, vacationDays) async {
          try {
            final updatedUser = user.copyWith(
              name: name,
              role: role,
              vacationDaysPerYear: vacationDays,
              updatedAt: DateTime.now(),
            );

            await _userService.updateUser(updatedUser);

            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.userUpdated),
                  backgroundColor: Colors.green,
                ),
              );
            }
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${l10n.error}: $e'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          }
        },
      ),
    );
  }
}

class _UserDialog extends StatefulWidget {
  final String title;
  final UserModel? user;
  final int? defaultVacationDays;
  final Function(String name, String email, String password, UserRole role, int vacationDays) onSave;

  const _UserDialog({
    required this.title,
    this.user,
    this.defaultVacationDays,
    required this.onSave,
  });

  @override
  State<_UserDialog> createState() => _UserDialogState();
}

class _UserDialogState extends State<_UserDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  late UserRole _role;
  late int _vacationDays;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user?.name);
    _emailController = TextEditingController(text: widget.user?.email);
    _passwordController = TextEditingController();
    _role = widget.user?.role ?? UserRole.user;
    _vacationDays = widget.user?.vacationDaysPerYear ?? widget.defaultVacationDays ?? AppConstants.defaultVacationDaysPerYear;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: l10n.name),
                validator: (value) => Validators.validateName(value, l10n.name),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(labelText: l10n.email),
                enabled: widget.user == null, // Cannot edit email
                validator: (value) => Validators.validateEmail(value, l10n.email),
              ),
              const SizedBox(height: 16),
              if (widget.user == null) ...[
                TextFormField(
                  controller: _passwordController,
                  decoration: InputDecoration(labelText: l10n.password),
                  obscureText: true,
                  validator: (value) => Validators.validatePassword(value, l10n.password),
                ),
                const SizedBox(height: 16),
              ],
              DropdownButtonFormField<UserRole>(
                value: _role,
                decoration: InputDecoration(labelText: l10n.role),
                items: UserRole.values
                    .where((role) => role != UserRole.superAdmin)
                    .map((role) {
                  return DropdownMenuItem(
                    value: role,
                    child: Text(LocalizationUtils.getUserRoleName(l10n, role)),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _role = value);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: _vacationDays.toString(),
                decoration: InputDecoration(labelText: l10n.vacationDays),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  if (value.isNotEmpty) {
                    setState(() => _vacationDays = int.tryParse(value) ?? AppConstants.defaultVacationDaysPerYear);
                  }
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        ElevatedButton(
          onPressed: _isLoading
              ? null
              : () async {
                  if (_formKey.currentState!.validate()) {
                    setState(() => _isLoading = true);
                    await widget.onSave(
                      _nameController.text.trim(),
                      _emailController.text.trim(),
                      _passwordController.text,
                      _role,
                      _vacationDays,
                    );
                    if (mounted) Navigator.pop(context);
                  }
                },
          child: _isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.save),
        ),
      ],
    );
  }
}
