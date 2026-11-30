import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../domain/models/membership.dart';
import '../../providers/session_provider.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/membership_card.dart';
import '../../widgets/show_message.dart';

/// Lists higher tiers the user can upgrade to, or explains that they are
/// already on the highest tier.
class UpgradeTab extends StatelessWidget {
  const UpgradeTab({super.key});

  Future<void> _confirmUpgrade(
    BuildContext context, {
    required Membership from,
    required Membership to,
  }) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Upgrade to ${to.name}?',
      message: 'Your membership will change from ${from.name} to ${to.name}.',
      confirmLabel: 'Upgrade',
    );
    if (!confirmed || !context.mounted) return;

    final session = context.read<SessionProvider>();
    final success = await session.upgrade(to.id);
    if (!context.mounted) return;

    showMessage(
      context,
      success
          ? 'You are now on ${to.name}.'
          : session.errorMessage ?? 'Upgrade failed.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final current = session.currentMembership;
    if (current == null) return const SizedBox.shrink();

    if (session.isOnHighestTier) {
      return _HighestTierMessage(membershipName: current.name);
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('You are on ${current.name}. Choose a higher tier:'),
        const SizedBox(height: 8),
        for (final tier in session.eligibleUpgrades)
          MembershipCard(
            membership: tier,
            action: FilledButton(
              onPressed: session.isBusy
                  ? null
                  : () => _confirmUpgrade(context, from: current, to: tier),
              child: Text('Upgrade to ${tier.name}'),
            ),
          ),
      ],
    );
  }
}

class _HighestTierMessage extends StatelessWidget {
  const _HighestTierMessage({required this.membershipName});

  final String membershipName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.workspace_premium,
              size: 64,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              "You're on our highest tier",
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              '$membershipName is our top membership, so there is nothing '
              'to upgrade to.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
