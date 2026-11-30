import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:membership_app/core/errors/app_exception.dart';
import 'package:membership_app/data/datasources/asset_data_source.dart';
import 'package:membership_app/data/datasources/local_store.dart';
import 'package:membership_app/data/repositories/user_repository_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // Lets tests read the real JSON files listed in pubspec.yaml.
  TestWidgetsFlutterBinding.ensureInitialized();

  const naledi = 'naledi.mokoena@example.com';
  const thabo = 'thabo.dlamini@example.com';

  // Builds a repository on top of the shared fake storage. Calling it a
  // second time is like restarting the app: memory is fresh, but the
  // saved data is still there.
  Future<UserRepositoryImpl> openRepository() async {
    final prefs = await SharedPreferences.getInstance();
    final repository = UserRepositoryImpl(
      assets: AssetDataSource(rootBundle),
      store: LocalStore(prefs),
    );
    await repository.seedIfNeeded();
    return repository;
  }

  setUp(() {
    // Start every test with empty storage, like a fresh install.
    SharedPreferences.setMockInitialValues({});
  });

  test('first launch loads the five sample users', () async {
    final repository = await openRepository();

    final user = await repository.findByEmail(naledi);
    expect(user?.name, 'Naledi Mokoena');
    expect(user?.membershipId, 'starter');
  });

  test('sign-in lookup ignores letter case and spaces', () async {
    final repository = await openRepository();

    final user = await repository.findByEmail('  Naledi.Mokoena@Example.com ');
    expect(user?.id, 'usr_1001');
  });

  test('sign-up rejects an email that is already registered', () async {
    final repository = await openRepository();

    expect(
      () => repository.createUser(
        name: 'Someone Else',
        email: 'NALEDI.MOKOENA@example.com',
        membershipId: 'plus',
      ),
      throwsA(isA<DuplicateEmailException>()),
    );
  });

  test('an upgrade is still saved after a restart', () async {
    final first = await openRepository();
    final user = (await first.findByEmail(naledi))!;
    await first.updateMembership(userId: user.id, membershipId: 'premium');

    final afterRestart = await openRepository();
    final reloaded = await afterRestart.findByEmail(naledi);
    expect(reloaded?.membershipId, 'premium');
  });

  test('upgrading one user does not change another', () async {
    final repository = await openRepository();
    final user = (await repository.findByEmail(naledi))!;
    await repository.updateMembership(userId: user.id, membershipId: 'premium');

    final other = await repository.findByEmail(thabo);
    expect(other?.membershipId, 'plus');
  });

  test('a deleted user stays deleted after a restart, others remain', () async {
    final first = await openRepository();
    final user = (await first.findByEmail(naledi))!;
    await first.deleteUser(user.id);

    final afterRestart = await openRepository();
    expect(await afterRestart.findByEmail(naledi), isNull);
    expect(await afterRestart.findByEmail(thabo), isNotNull);
  });

  test('sample users are not re-added after everyone is deleted', () async {
    final first = await openRepository();
    for (final id in [
      'usr_1001',
      'usr_1002',
      'usr_1003',
      'usr_1004',
      'usr_1005',
    ]) {
      await first.deleteUser(id);
    }

    final afterRestart = await openRepository();
    expect(await afterRestart.findByEmail(naledi), isNull);
  });

  test('a deleted user can sign up again as a new profile', () async {
    final repository = await openRepository();
    final user = (await repository.findByEmail(naledi))!;
    await repository.deleteUser(user.id);

    final newUser = await repository.createUser(
      name: 'Naledi Mokoena',
      email: naledi,
      membershipId: 'plus',
    );
    expect(newUser.id, isNot(user.id));
    expect((await repository.findByEmail(naledi))?.membershipId, 'plus');
  });
}
