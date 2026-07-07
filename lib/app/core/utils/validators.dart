class Validators {
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters long';
    }
    return null;
  }

  static String? employeeIdOrEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email or employee ID';
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    final empIdRegex = RegExp(r'^[A-Za-z0-9_-]{3,}$');

    if (!emailRegex.hasMatch(value.trim()) &&
        !empIdRegex.hasMatch(value.trim())) {
      return 'Enter a valid email or employee ID';
    }
    return null;
  }
}
