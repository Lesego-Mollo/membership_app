import '../models/membership.dart';

/// Read-only access to the membership tiers.
abstract interface class MembershipRepository {
  /// All tiers, ordered from lowest to highest.
  Future<List<Membership>> getMemberships();

  /// The tier with this id, or `null` if there is none.
  Future<Membership?> findById(String id);
}
