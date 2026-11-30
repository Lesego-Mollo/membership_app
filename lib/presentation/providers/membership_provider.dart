import 'package:flutter/foundation.dart';

import '../../domain/models/membership.dart';
import '../../domain/repositories/membership_repository.dart';

/// Holds the list of membership tiers, e.g. for the sign-up picker.
class MembershipProvider extends ChangeNotifier {
  MembershipProvider(this._repository);

  final MembershipRepository _repository;

  List<Membership> _memberships = const [];
  List<Membership> get memberships => _memberships;

  Future<void> load() async {
    _memberships = await _repository.getMemberships();
    notifyListeners();
  }
}
