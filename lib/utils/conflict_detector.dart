import 'package:vacationy/models/models.dart';
import 'package:vacationy/utils/date_utils.dart' as date_utils;
import 'package:vacationy/utils/constants.dart';

class ConflictDetector {
  // Check if a vacation request conflicts with existing requests
  static bool hasConflict(
    DateTime startDate,
    DateTime endDate,
    List<VacationRequest> existingRequests, {
    String? excludeRequestId,
  }) {
    for (final request in existingRequests) {
      // Skip the request being edited
      if (excludeRequestId != null && request.id == excludeRequestId) {
        continue;
      }

      // Only check approved or pending requests
      if (request.status != VacationStatus.approved &&
          request.status != VacationStatus.pending) {
        continue;
      }

      // Check for overlap
      if (date_utils.DateUtils.datesOverlap(
        startDate,
        endDate,
        request.startDate,
        request.endDate,
      )) {
        return true;
      }
    }

    return false;
  }

  // Get conflicting requests
  static List<VacationRequest> getConflictingRequests(
    DateTime startDate,
    DateTime endDate,
    List<VacationRequest> existingRequests, {
    String? excludeRequestId,
  }) {
    final conflicts = <VacationRequest>[];

    for (final request in existingRequests) {
      // Skip the request being edited
      if (excludeRequestId != null && request.id == excludeRequestId) {
        continue;
      }

      // Only check approved or pending requests
      if (request.status != VacationStatus.approved &&
          request.status != VacationStatus.pending) {
        continue;
      }

      // Check for overlap
      if (date_utils.DateUtils.datesOverlap(
        startDate,
        endDate,
        request.startDate,
        request.endDate,
      )) {
        conflicts.add(request);
      }
    }

    return conflicts;
  }

  // Check if user has sufficient vacation days
  static bool hasSufficientDays(
    int requestedDays,
    double availableDays,
  ) {
    return requestedDays <= availableDays;
  }

  // Validate vacation request
  static ValidationResult validateRequest({
    required DateTime startDate,
    required DateTime endDate,
    required int totalDays,
    required double availableDays,
    required List<VacationRequest> existingRequests,
    String? excludeRequestId,
  }) {
    final errors = <String>[];

    // Check date range
    if (startDate.isAfter(endDate)) {
      errors.add('Start date must be before end date');
    }

    // Check if dates are in the past
    if (date_utils.DateUtils.isInPast(startDate)) {
      errors.add('Start date cannot be in the past');
    }

    // Check for conflicts
    if (hasConflict(
      startDate,
      endDate,
      existingRequests,
      excludeRequestId: excludeRequestId,
    )) {
      errors.add('This request conflicts with existing vacation');
    }

    // Check sufficient days
    if (!hasSufficientDays(totalDays, availableDays)) {
      errors.add('Insufficient vacation days');
    }

    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
    );
  }
}

// Validation result model
class ValidationResult {
  final bool isValid;
  final List<String> errors;

  ValidationResult({
    required this.isValid,
    required this.errors,
  });
}
