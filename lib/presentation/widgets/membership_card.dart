import 'package:material_ui/material_ui.dart';

import '../../domain/models/membership.dart';
import 'feature_tile.dart';

/// A card showing a membership's name and its features. Used on the
/// Membership tab and, with an upgrade button, on the Upgrade tab.
class MembershipCard extends StatelessWidget {
  const MembershipCard({
    super.key,
    required this.membership,
    this.subtitle,
    this.action,
  });

  final Membership membership;
  final String? subtitle;

  /// Optional button shown at the bottom of the card.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final subtitle = this.subtitle;
    final action = this.action;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(membership.name, style: textTheme.headlineSmall),
            if (subtitle != null) Text(subtitle, style: textTheme.bodyMedium),
            const SizedBox(height: 16),
            Text('Included features', style: textTheme.titleSmall),
            for (final feature in membership.features)
              FeatureTile(feature: feature),
            if (action != null) ...[
              const SizedBox(height: 8),
              Align(alignment: Alignment.centerRight, child: action),
            ],
          ],
        ),
      ),
    );
  }
}
