import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/session_provider.dart';
import '../../widgets/feature_tile.dart';
import '../feature_screen.dart';

/// Shows the features included in the user's current membership.
class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final user = session.currentUser;
    final membership = session.currentMembership;
    if (user == null || membership == null) return const SizedBox.shrink();

    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Welcome, ${user.name}', style: textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text('Your ${membership.name} features'),
        const SizedBox(height: 16),
        if (session.features.isEmpty)
          const Text('Your membership has no features yet.')
        else
          Card(
            child: Column(
              children: [
                for (final feature in session.features)
                  FeatureTile(
                    feature: feature,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => FeatureScreen(feature: feature),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
