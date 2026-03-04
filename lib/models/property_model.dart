class PropertyModel {
  final String id;
  final String ownerId;
  final String name;
  final String address;
  final double rentAmount;

  PropertyModel({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.address,
    required this.rentAmount,
  });

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'name': name,
      'address': address,
      'rentAmount': rentAmount,
    };
  }

  factory PropertyModel.fromMap(String id, Map<String, dynamic> map) {
    return PropertyModel(
      id: id,
      ownerId: map['ownerId'] ?? '',
      name: map['name'] ?? '',
      address: map['address'] ?? '',
      rentAmount: (map['rentAmount'] ?? 0.0).toDouble(),
    );
  }
}
