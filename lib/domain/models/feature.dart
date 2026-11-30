class Feature {
  const Feature({required this.id, required this.name});

  factory Feature.fromJson(Map<String, dynamic> json) {
    return Feature(id: json['id'] as String, name: json['name'] as String);
  }

  final String id;
  final String name;
}
