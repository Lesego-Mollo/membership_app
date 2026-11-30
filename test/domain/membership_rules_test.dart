import 'package:flutter_test/flutter_test.dart';
import 'package:membership_app/domain/membership_rules.dart';
import 'package:membership_app/domain/models/membership.dart';

void main() {
  const starter = Membership(id: 'starter', name: 'Starter', features: []);
  const plus = Membership(id: 'plus', name: 'Plus', features: []);
  const premium = Membership(id: 'premium', name: 'Premium', features: []);
  const all = [starter, plus, premium];

  List<String> upgradeIdsFor(Membership current) {
    return MembershipRules.eligibleUpgrades(
      current: current,
      all: all,
    ).map((tier) => tier.id).toList();
  }

  group('MembershipRules.eligibleUpgrades', () {
    test('Starter can upgrade to Plus or Premium', () {
      expect(upgradeIdsFor(starter), ['plus', 'premium']);
    });

    test('Plus can upgrade to Premium only', () {
      expect(upgradeIdsFor(plus), ['premium']);
    });

    test('Premium has no upgrades', () {
      expect(upgradeIdsFor(premium), isEmpty);
    });
  });
}
