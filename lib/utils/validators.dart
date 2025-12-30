class Validators {
  // Email validation
  static String? validateEmail(String? value, [String? fieldName]) {
    if (value == null || value.isEmpty) {
      return '${fieldName ?? 'Email'} is required';
    }
    
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email';
    }
    
    return null;
  }

  // Password validation
  static String? validatePassword(String? value, [String? fieldName]) {
    if (value == null || value.isEmpty) {
      return '${fieldName ?? 'Password'} is required';
    }
    
    if (value.length < 6) {
      return '${fieldName ?? 'Password'} must be at least 6 characters';
    }
    
    return null;
  }

  // Name validation
  static String? validateName(String? value, [String? fieldName]) {
    if (value == null || value.isEmpty) {
      return '${fieldName ?? 'Name'} is required';
    }
    
    if (value.length < 2) {
      return '${fieldName ?? 'Name'} must be at least 2 characters';
    }
    
    return null;
  }

  // Required field validation
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  // Number validation
  static String? validateNumber(String? value, {int? min, int? max}) {
    if (value == null || value.isEmpty) {
      return 'This field is required';
    }
    
    final number = int.tryParse(value);
    if (number == null) {
      return 'Please enter a valid number';
    }
    
    if (min != null && number < min) {
      return 'Minimum value is $min';
    }
    
    if (max != null && number > max) {
      return 'Maximum value is $max';
    }
    
    return null;
  }

  // Date range validation
  static String? validateDateRange(DateTime? start, DateTime? end) {
    if (start == null || end == null) {
      return 'Both start and end dates are required';
    }
    
    if (start.isAfter(end)) {
      return 'Start date must be before end date';
    }
    
    return null;
  }

  // Vacation days validation
  static String? validateVacationDays(int requestedDays, double availableDays) {
    if (requestedDays <= 0) {
      return 'Invalid number of days';
    }
    
    if (requestedDays > availableDays) {
      return 'Insufficient vacation days';
    }
    
    return null;
  }

  // Future date validation
  static String? validateFutureDate(DateTime? date) {
    if (date == null) {
      return 'Date is required';
    }
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    if (date.isBefore(today)) {
      return 'Date must be in the future';
    }
    
    return null;
  }

  // Past or today date validation
  static String? validatePastOrTodayDate(DateTime? date) {
    if (date == null) {
      return 'Date is required';
    }
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    if (date.isAfter(today)) {
      return 'Date cannot be in the future';
    }
    
    return null;
  }
}
