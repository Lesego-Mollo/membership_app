import '../models/user.dart';

/// What the app needs to do with user profiles.
///
/// This is a contract only. The rest of the app depends on this, not on
/// SharedPreferences, so storage can change without touching the UI.
abstract interface class UserRepository {
  /// Copies the sample users into storage the very first time the app runs.
  Future<void> seedIfNeeded();

  /// Returns the user with this email, or `null` if there is none.
  Future<User?> findByEmail(String email);

  /// Saves a new user. Throws [DuplicateEmailException] if the email is taken.
  Future<User> createUser({
    required String name,
    required String email,
    required String membershipId,
  });

  /// Saves a new membership for one user and returns the updated user.
  Future<User> updateMembership({
    required String userId,
    required String membershipId,
  });

  /// Permanently removes one user. Other users are not affected.
  Future<void> deleteUser(String userId);
}
