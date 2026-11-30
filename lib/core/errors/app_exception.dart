/// Base class for errors we expect and can explain to the user.
///
/// Each subclass carries a friendly [message] that the UI can show as is.
sealed class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

class DuplicateEmailException extends AppException {
  const DuplicateEmailException()
    : super('An account with this email already exists. Please sign in.');
}

class UserNotFoundException extends AppException {
  const UserNotFoundException()
    : super('No account found with this email. Please sign up first.');
}

class MembershipNotFoundException extends AppException {
  const MembershipNotFoundException()
    : super('This account has a membership that no longer exists.');
}

class InvalidUpgradeException extends AppException {
  const InvalidUpgradeException()
    : super('You can only upgrade to a higher membership tier.');
}

class StorageException extends AppException {
  const StorageException()
    : super('Saved data could not be read. Please reinstall the app.');
}
