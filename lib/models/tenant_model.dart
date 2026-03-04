class TenantModel {
  final String id;
  final String ownerId;
  final String propertyId;
  final String name;
  final String phone;
  final int rentDueDate; // Day of month (1-31)

  TenantModel({
    required this.id,
    required this.ownerId,
    required this.propertyId,
    required this.name,
    required this.phone,
    required this.rentDueDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'propertyId': propertyId,
      'name': name,
      'phone': phone,
      'rentDueDate': rentDueDate,
    };
  }

  factory TenantModel.fromMap(String id, Map<String, dynamic> map) {
    return TenantModel(
      id: id,
      ownerId: map['ownerId'] ?? '',
      propertyId: map['propertyId'] ?? '',
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      rentDueDate: map['rentDueDate'] ?? 1,
    );
  }

  DateTime getNextDueDate() {
    final now = DateTime.now();
    final dueDate = DateTime(now.year, now.month, rentDueDate);
    
    if (dueDate.isBefore(now)) {
      // If due date has passed this month, return next month
      if (now.month == 12) {
        return DateTime(now.year + 1, 1, rentDueDate);
      } else {
        return DateTime(now.year, now.month + 1, rentDueDate);
      }
    }
    return dueDate;
  }
}
