import 'feature.dart';

/// A membership tier (Starter, Plus or Premium) and its features.
class Membership {
  const Membership({
    required this.id,
    required this.name,
    required this.features,
  });

  factory Membership.fromJson(Map<String, dynamic> json) {
    final featureList = json['features'] as List<dynamic>;
    return Membership(
      id: json['id'] as String,
      name: json['name'] as String,
      features: featureList
          .map((item) => Feature.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  final String id;
  final String name;
  final List<Feature> features;
}
