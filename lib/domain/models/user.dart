/// A member's profile. [membershipId] links to a [Membership.id].
class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.membershipId,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      membershipId: json['membershipId'] as String,
    );
  }

  final String id;
  final String name;
  final String email;
  final String membershipId;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'membershipId': membershipId,
    };
  }

  /// Returns a new [User] with some fields changed. Models are immutable,
  /// so we never edit a user in place; we make an updated copy instead.
  User copyWith({String? name, String? email, String? membershipId}) {
    return User(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      membershipId: membershipId ?? this.membershipId,
    );
  }
}
