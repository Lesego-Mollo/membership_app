import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/session_provider.dart';
import '../../widgets/membership_card.dart';

/// Shows the current membership's name and its included features.
class MembershipTab extends StatelessWidget {
  const MembershipTab({super.key});

  @override
  Widget build(BuildContext context) {
    final membership = context.watch<SessionProvider>().currentMembership;
    if (membership == null) return const SizedBox.shrink();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        MembershipCard(
          membership: membership,
          subtitle: 'Your current membership',
        ),
      ],
    );
  }
}
