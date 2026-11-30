import 'models/membership.dart';

/// Business rules about memberships.
class MembershipRules {
  const MembershipRules._();

  /// Tiers the user can upgrade to: every tier listed after their current
  /// one. `memberships.json` lists tiers from lowest to highest, so the
  /// order in the file is the ranking. An empty list means the user is
  /// already on the highest tier.
  static List<Membership> eligibleUpgrades({
    required Membership current,
    required List<Membership> all,
  }) {
    final currentIndex = all.indexWhere((tier) => tier.id == current.id);
    if (currentIndex == -1) return const [];
    return all.sublist(currentIndex + 1);
  }
}
