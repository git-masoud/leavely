import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vacationy/models/organization_model.dart';
import 'package:vacationy/providers/auth_provider.dart';
import 'package:vacationy/services/organization_service.dart';
import 'package:vacationy/l10n/app_localizations.dart';

class OrgSettingsScreen extends StatefulWidget {
  final String? orgId;

  const OrgSettingsScreen({super.key, this.orgId});

  @override
  State<OrgSettingsScreen> createState() => _OrgSettingsScreenState();
}

class _OrgSettingsScreenState extends State<OrgSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _organizationService = OrganizationService();
  
  bool _isLoading = false;
  OrganizationModel? _organization;
  late TextEditingController _defaultVacationDaysController;

  @override
  void initState() {
    super.initState();
    _defaultVacationDaysController = TextEditingController();
    _loadOrganization();
  }

  @override
  void dispose() {
    _defaultVacationDaysController.dispose();
    super.dispose();
  }

  Future<void> _loadOrganization() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isLoading = true);
    
    try {
      String? targetOrgId = widget.orgId;

      if (targetOrgId == null) {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        final user = authProvider.userModel;
        targetOrgId = user?.orgId;
      }
      
      if (targetOrgId != null && targetOrgId.isNotEmpty) {
        final org = await _organizationService.getOrganization(targetOrgId);
        if (org != null) {
          if (mounted) {
            setState(() {
              _organization = org;
              _defaultVacationDaysController.text = org.defaultVacationDays.toString();
            });
          }
        }
      } else {
        debugPrint('OrgSettingsScreen: targetOrgId is null or empty');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.errorLoadingSettings}: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _saveSettings() async {
    final l10n = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate() || _organization == null) return;

    setState(() => _isLoading = true);

    try {
      final updatedOrg = _organization!.copyWith(
        defaultVacationDays: int.parse(_defaultVacationDaysController.text),
        updatedAt: DateTime.now(),
      );

      await _organizationService.updateOrganization(updatedOrg);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.settingsSavedSuccessfully)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.error}: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.userModel;

    // If we don't have an organization yet, aren't loading, and the user data is now available,
    // trigger a load. This handles cases where the screen opens before AuthProvider is ready.
    if (_organization == null && !_isLoading && user?.orgId != null && widget.orgId == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadOrganization());
    }

    if (_isLoading && _organization == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.organizationSettings)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_organization == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.organizationSettings)),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(l10n.organizationNotFound),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadOrganization,
                child: Text(l10n.retry),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_organization?.name ?? l10n.organizationSettings),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.organizationSettings,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 24),
              
              // Organization Name (Read-only for now)
              TextFormField(
                initialValue: _organization!.name,
                decoration: InputDecoration(
                  labelText: l10n.organizationName,
                  border: const OutlineInputBorder(),
                  enabled: false,
                ),
              ),
              const SizedBox(height: 16),
              
              // Default Vacation Days
              TextFormField(
                controller: _defaultVacationDaysController,
                decoration: InputDecoration(
                  labelText: l10n.defaultAnnualLeaveDays,
                  helperText: l10n.defaultVacationDaysHelper,
                  border: const OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return l10n.pleaseEnterValue;
                  }
                  final days = int.tryParse(value);
                  if (days == null || days < 0) {
                    return l10n.pleaseEnterValidNumber;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isLoading ? null : _saveSettings,
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.saveChanges),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
