import 'package:material_ui/material_ui.dart';

import '../../domain/models/feature.dart';
import '../widgets/feature_tile.dart';

/// Placeholder page for a feature. The brief allows placeholders.
class FeatureScreen extends StatelessWidget {
  const FeatureScreen({super.key, required this.feature});

  final Feature feature;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(feature.name)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(FeatureTile.iconFor(feature.id), size: 64),
              const SizedBox(height: 16),
              Text(feature.name, style: textTheme.headlineSmall),
              const SizedBox(height: 8),
              const Text('This feature is coming soon.'),
            ],
          ),
        ),
      ),
    );
  }
}
