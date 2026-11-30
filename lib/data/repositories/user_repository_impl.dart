import '../../core/errors/app_exception.dart';
import '../../core/utils/validators.dart';
import '../../domain/models/user.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/asset_data_source.dart';
import '../datasources/local_store.dart';

/// Stores users in SharedPreferences (through [LocalStore]).
///
/// After the first launch, storage is the only source of truth:
/// `users.json` is read once to seed it and never again.
class UserRepositoryImpl implements UserRepository {
  UserRepositoryImpl({required this._assets, required this._store});

  final AssetDataSource _assets;
  final LocalStore _store;

  @override
  Future<void> seedIfNeeded() async {
    if (_store.hasSeededUsers) return;
    final sampleUsers = await _assets.loadUsers();
    await _store.saveUsers(sampleUsers);
    await _store.markUsersSeeded();
  }

  @override
  Future<User?> findByEmail(String email) async {
    final wanted = Validators.normalizeEmail(email);
    for (final user in _store.readUsers()) {
      if (Validators.normalizeEmail(user.email) == wanted) return user;
    }
    return null;
  }

  @override
  Future<User> createUser({
    required String name,
    required String email,
    required String membershipId,
  }) async {
    if (await findByEmail(email) != null) {
      throw const DuplicateEmailException();
    }
    final user = User(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      email: Validators.normalizeEmail(email),
      membershipId: membershipId,
    );
    await _store.saveUsers([..._store.readUsers(), user]);
    return user;
  }

  @override
  Future<User> updateMembership({
    required String userId,
    required String membershipId,
  }) async {
    final users = _store.readUsers();
    final index = users.indexWhere((user) => user.id == userId);
    if (index == -1) throw const UserNotFoundException();

    final updated = users[index].copyWith(membershipId: membershipId);
    users[index] = updated;
    await _store.saveUsers(users);
    return updated;
  }

  @override
  Future<void> deleteUser(String userId) async {
    final users = _store.readUsers()..removeWhere((user) => user.id == userId);
    await _store.saveUsers(users);
  }
}
