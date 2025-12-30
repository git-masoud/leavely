import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vacationy/providers/auth_provider.dart';
import 'package:vacationy/models/models.dart';
import 'package:vacationy/services/vacation_service.dart';
import 'package:vacationy/utils/constants.dart';
import 'package:vacationy/utils/validators.dart';
import 'package:vacationy/utils/date_utils.dart' as date_utils;
import 'package:vacationy/providers/locale_provider.dart';
import 'package:vacationy/l10n/app_localizations.dart';
import 'package:vacationy/utils/localization_utils.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';

class VacationRequestFormScreen extends StatefulWidget {
  final VacationRequest? request; // For editing existing request

  const VacationRequestFormScreen({
    super.key,
    this.request,
  });

  @override
  State<VacationRequestFormScreen> createState() =>
      _VacationRequestFormScreenState();
}

class _VacationRequestFormScreenState extends State<VacationRequestFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _reasonController;

  DateTime? _startDate;
  DateTime? _endDate;
  VacationType _selectedType = VacationType.annual;
  bool _isLoading = false;
  String? _conflictWarning;

  @override
  void initState() {
    super.initState();
    _reasonController = TextEditingController(text: widget.request?.reason ?? '');
    if (widget.request != null) {
      _startDate = widget.request!.startDate;
      _endDate = widget.request!.endDate;
      _selectedType = widget.request!.type;
    }
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  // ... (Date selection methods remain same)

  Future<void> _selectStartDate(BuildContext context) async {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isPersian = localeProvider.usePersianCalendar;

    if (isPersian) {
      final picked = await showPersianDatePicker(
        context: context,
        initialDate: _startDate != null
            ? Jalali.fromDateTime(_startDate!)
            : Jalali.now(),
        firstDate: Jalali.now(),
        lastDate: Jalali.now().add(years: 1),
      );

      if (picked != null) {
        setState(() {
          _startDate = picked.toDateTime();
          _checkConflicts();
        });
      }
    } else {
      final picked = await showDatePicker(
        context: context,
        initialDate: _startDate ?? DateTime.now(),
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 365)),
      );

      if (picked != null) {
        setState(() {
          _startDate = picked;
          _checkConflicts();
        });
      }
    }
  }

  Future<void> _selectEndDate(BuildContext context) async {
    if (_startDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.selectStartDateFirst)),
      );
      return;
    }

    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isPersian = localeProvider.usePersianCalendar;

    if (isPersian) {
      final picked = await showPersianDatePicker(
        context: context,
        initialDate: _endDate != null
            ? Jalali.fromDateTime(_endDate!)
            : Jalali.fromDateTime(_startDate!),
        firstDate: Jalali.fromDateTime(_startDate!),
        lastDate: Jalali.now().add(years: 1),
      );

      if (picked != null) {
        setState(() {
          _endDate = picked.toDateTime();
          _checkConflicts();
        });
      }
    } else {
      final picked = await showDatePicker(
        context: context,
        initialDate: _endDate ?? _startDate!,
        firstDate: _startDate!,
        lastDate: DateTime.now().add(const Duration(days: 365)),
      );

      if (picked != null) {
        setState(() {
          _endDate = picked;
          _checkConflicts();
        });
      }
    }
  }

  Future<void> _checkConflicts() async {
    if (_startDate == null || _endDate == null) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userId = authProvider.firebaseUser?.id;

    if (userId == null) return;

    final vacationService = VacationService();
    final validation = await vacationService.validateRequest(
      userId: userId,
      startDate: _startDate!,
      endDate: _endDate!,
      excludeRequestId: widget.request?.id,
    );

    setState(() {
      _conflictWarning = validation.isValid ? null : AppLocalizations.of(context)!.conflictWarning;
    });
  }

  Future<void> _submitRequest() async {
    final l10n = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate()) return;
    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.selectDates)),
      );
      return;
    }

    if (_conflictWarning != null) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(AppLocalizations.of(context)!.conflictDetected),
          content: Text(_conflictWarning!),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(AppLocalizations.of(context)!.cancel),
            ),
          ],
        ),
      );

      if (confirm != true) return;
    }

    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final userId = authProvider.firebaseUser?.id;

      if (userId == null) throw Exception('User not authenticated');

      final vacationService = VacationService();
      
      if (widget.request != null) {
        // Update existing request
        final updatedRequest = widget.request!.copyWith(
          startDate: _startDate!,
          endDate: _endDate!,
          type: _selectedType,
          reason: _reasonController.text.trim(),
          totalDays: date_utils.DateUtils.calculateTotalDays(_startDate!, _endDate!),
        );
        
        await vacationService.updateRequest(updatedRequest);
      } else {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final user = authProvider.userModel;
      
      if (user == null) return;

      await vacationService.createRequest(
        userId: user.id,
        orgId: user.orgId,
        startDate: _startDate!,
        endDate: _endDate!,
        type: _selectedType,
        reason: _reasonController.text.trim(),
      );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.request != null 
              ? AppLocalizations.of(context)!.requestUpdated 
              : AppLocalizations.of(context)!.requestSubmitted),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${l10n.error}: $e'),
            backgroundColor: Colors.red,
          ),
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
    final theme = Theme.of(context);
    final localeProvider = Provider.of<LocaleProvider>(context);

    final totalDays = _startDate != null && _endDate != null
        ? date_utils.DateUtils.calculateTotalDays(_startDate!, _endDate!)
        : 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.request != null ? l10n.editRequest : l10n.newRequest),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Info Card
            Card(
              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          l10n.newRequest,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    if (totalDays > 0) ...[
                      const SizedBox(height: 8),
                      Text(
                        '${l10n.totalDays}: $totalDays',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Vacation Type
            Text(
              l10n.type,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<VacationType>(
              value: _selectedType,
              decoration: InputDecoration(
                prefixIcon: Icon(_selectedType.icon),
              ),
              items: VacationType.values.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Row(
                    children: [
                      Icon(type.icon, size: 20),
                      const SizedBox(width: 8),
                      Text(LocalizationUtils.getVacationTypeName(l10n, type)),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedType = value);
                }
              },
            ),
            const SizedBox(height: 24),

            // Start Date
            Text(
              l10n.startDate,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: () => _selectStartDate(context),
              child: InputDecorator(
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.calendar_today),
                  suffixIcon: _startDate != null
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            setState(() {
                              _startDate = null;
                              _endDate = null;
                              _conflictWarning = null;
                            });
                          },
                        )
                      : null,
                ),
                child: Text(
                  _startDate != null
                      ? date_utils.DateUtils.formatDateWithMonth(
                          _startDate!,
                          localeProvider.locale.languageCode,
                        )
                      : l10n.startDate,
                  style: _startDate != null
                      ? theme.textTheme.bodyLarge
                      : theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.5),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // End Date
            Text(
              l10n.endDate,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: () => _selectEndDate(context),
              child: InputDecorator(
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.calendar_today),
                  suffixIcon: _endDate != null
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            setState(() {
                              _endDate = null;
                              _conflictWarning = null;
                            });
                          },
                        )
                      : null,
                ),
                child: Text(
                  _endDate != null
                      ? date_utils.DateUtils.formatDateWithMonth(
                          _endDate!,
                          localeProvider.locale.languageCode,
                        )
                      : l10n.endDate,
                  style: _endDate != null
                      ? theme.textTheme.bodyLarge
                      : theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.5),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Conflict Warning
            if (_conflictWarning != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.warning, color: Colors.red),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _conflictWarning!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ),

            // Reason
            Text(
              l10n.reason,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _reasonController,
              decoration: InputDecoration(
                hintText: l10n.enterReason,
                prefixIcon: const Icon(Icons.edit_note),
              ),
              maxLines: 4,
              validator: (value) =>
                  Validators.validateRequired(value, l10n.reason),
            ),
            const SizedBox(height: 32),

            // Submit Button
            ElevatedButton(
              onPressed: _isLoading ? null : _submitRequest,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(widget.request != null ? l10n.update : l10n.submit),
            ),
          ],
        ),
      ),
    );
  }
}
