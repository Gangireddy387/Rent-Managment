class UserModel {
  final String id;
  final String name;
  final String email;
  final String? subscriptionPlan;
  final DateTime? subscriptionExpiry;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.subscriptionPlan,
    this.subscriptionExpiry,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'subscriptionPlan': subscriptionPlan,
      'subscriptionExpiry': subscriptionExpiry?.toIso8601String(),
    };
  }

  factory UserModel.fromMap(String id, Map<String, dynamic> map) {
    return UserModel(
      id: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      subscriptionPlan: map['subscriptionPlan'],
      subscriptionExpiry: map['subscriptionExpiry'] != null
          ? DateTime.parse(map['subscriptionExpiry'])
          : null,
    );
  }

  bool get hasActiveSubscription {
    if (subscriptionExpiry == null) return false;
    return subscriptionExpiry!.isAfter(DateTime.now());
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? subscriptionPlan,
    DateTime? subscriptionExpiry,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      subscriptionPlan: subscriptionPlan ?? this.subscriptionPlan,
      subscriptionExpiry: subscriptionExpiry ?? this.subscriptionExpiry,
    );
  }
}
