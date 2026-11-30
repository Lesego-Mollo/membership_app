import 'package:flutter/foundation.dart';

import '../../core/errors/app_exception.dart';
import '../../domain/membership_rules.dart';
import '../../domain/models/feature.dart';
import '../../domain/models/membership.dart';
import '../../domain/models/user.dart';
import '../../domain/repositories/membership_repository.dart';
import '../../domain/repositories/user_repository.dart';

/// Holds the signed-in user, their current membership and its features.
///
/// Every screen that shows user data listens to this one object, so when
/// something changes (like an upgrade) every screen updates together.
class SessionProvider extends ChangeNotifier {
  SessionProvider({
    required this._userRepository,
    required this._membershipRepository,
  });

  final UserRepository _userRepository;
  final MembershipRepository _membershipRepository;

  User? _currentUser;
  Membership? _currentMembership;
  List<Membership> _eligibleUpgrades = const [];
  bool _isBusy = false;
  String? _errorMessage;

  User? get currentUser => _currentUser;
  Membership? get currentMembership => _currentMembership;
  List<Feature> get features => _currentMembership?.features ?? const [];
  List<Membership> get eligibleUpgrades => _eligibleUpgrades;
  bool get isSignedIn => _currentUser != null;
  bool get isOnHighestTier => isSignedIn && _eligibleUpgrades.isEmpty;

  /// `true` while a save or lookup is running; screens disable buttons.
  bool get isBusy => _isBusy;

  /// A friendly message from the last failed action, or `null`.
  String? get errorMessage => _errorMessage;

  /// Runs once when the app starts.
  Future<void> initialize() => _userRepository.seedIfNeeded();

  Future<bool> signIn(String email) {
    return _run(() async {
      final user = await _userRepository.findByEmail(email);
      if (user == null) throw const UserNotFoundException();
      await _setCurrentUser(user);
    });
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String membershipId,
  }) {
    return _run(() async {
      final user = await _userRepository.createUser(
        name: name,
        email: email,
        membershipId: membershipId,
      );
      await _setCurrentUser(user);
    });
  }

  Future<bool> upgrade(String membershipId) {
    return _run(() async {
      final user = _currentUser;
      final isEligible = _eligibleUpgrades.any(
        (tier) => tier.id == membershipId,
      );
      if (user == null || !isEligible) throw const InvalidUpgradeException();

      final updated = await _userRepository.updateMembership(
        userId: user.id,
        membershipId: membershipId,
      );
      await _setCurrentUser(updated);
    });
  }

  Future<bool> deleteProfile() {
    return _run(() async {
      final user = _currentUser;
      if (user == null) return;
      await _userRepository.deleteUser(user.id);
      _clearSession();
    });
  }

  void signOut() {
    _clearSession();
    notifyListeners();
  }

  Future<void> _setCurrentUser(User user) async {
    final membership = await _membershipRepository.findById(user.membershipId);
    if (membership == null) throw const MembershipNotFoundException();

    _currentUser = user;
    _currentMembership = membership;
    _eligibleUpgrades = MembershipRules.eligibleUpgrades(
      current: membership,
      all: await _membershipRepository.getMemberships(),
    );
  }

  void _clearSession() {
    _currentUser = null;
    _currentMembership = null;
    _eligibleUpgrades = const [];
    _errorMessage = null;
  }

  /// Shared wrapper for every action: shows "busy", catches errors,
  /// and tells listeners to rebuild. Returns `true` on success.
  Future<bool> _run(Future<void> Function() action) async {
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on AppException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (error) {
      debugPrint('Unexpected error: $error');
      _errorMessage = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }
}
