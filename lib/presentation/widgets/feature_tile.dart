import 'package:material_ui/material_ui.dart';

import '../../domain/models/feature.dart';

/// One row showing a feature's icon and name. Used on the Home tab
/// (tappable) and inside membership cards (not tappable).
class FeatureTile extends StatelessWidget {
  const FeatureTile({super.key, required this.feature, this.onTap});

  final Feature feature;

  /// When `null`, the tile is display-only and shows no arrow.
  final VoidCallback? onTap;

  /// Picks an icon for a feature id, with a safe default for new ones.
  static IconData iconFor(String featureId) {
    return switch (featureId) {
      'browse_catalogue' => Icons.menu_book_outlined,
      'starter_guides' => Icons.school_outlined,
      'member_offers' => Icons.local_offer_outlined,
      'priority_support' => Icons.support_agent_outlined,
      _ => Icons.star_outline,
    };
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(iconFor(feature.id)),
      title: Text(feature.name),
      trailing: onTap == null ? null : const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
