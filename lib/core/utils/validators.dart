/// Form validators. Each returns an error message, or `null` when the
/// value is valid (this is the contract Flutter's `TextFormField` expects).
class Validators {
  const Validators._();

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? name(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Please enter your name.';
    if (name.length < 2) return 'Name must be at least 2 characters.';
    return null;
  }

  static String? email(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Please enter your email address.';
    if (!_emailPattern.hasMatch(email)) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  /// Emails are compared after trimming spaces and lower-casing, so
  /// "Naledi@Example.com " and "naledi@example.com" count as the same.
  static String normalizeEmail(String email) => email.trim().toLowerCase();
}
