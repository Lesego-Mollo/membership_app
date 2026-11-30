/// Keys used to save data in SharedPreferences.
class StorageKeys {
  const StorageKeys._();

  /// `true` once the five sample users have been copied into storage.
  /// It is never reset, so deleted sample users never come back.
  static const String hasSeededUsers = 'has_seeded_users';

  /// Every saved profile, stored as a JSON list.
  static const String users = 'users';
}
