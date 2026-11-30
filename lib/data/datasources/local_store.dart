import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/storage_keys.dart';
import '../../core/errors/app_exception.dart';
import '../../domain/models/user.dart';

/// The only class that talks to SharedPreferences.
class LocalStore {
  const LocalStore(this._prefs);

  final SharedPreferences _prefs;

  bool get hasSeededUsers =>
      _prefs.getBool(StorageKeys.hasSeededUsers) ?? false;

  Future<void> markUsersSeeded() async {
    await _prefs.setBool(StorageKeys.hasSeededUsers, true);
  }

  /// Reads every saved user. Throws [StorageException] if the saved text
  /// is not valid JSON, instead of crashing the app.
  List<User> readUsers() {
    final text = _prefs.getString(StorageKeys.users);
    if (text == null) return [];
    try {
      final items = jsonDecode(text) as List<dynamic>;
      return items
          .map((item) => User.fromJson(item as Map<String, dynamic>))
          .toList();
    } on Object {
      throw const StorageException();
    }
  }

  Future<void> saveUsers(List<User> users) async {
    final text = jsonEncode(users.map((user) => user.toJson()).toList());
    await _prefs.setString(StorageKeys.users, text);
  }
}
