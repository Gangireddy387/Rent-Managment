class MaintenanceModel {
  final String id;
  final String propertyId;
  final String title;
  final String description;
  final String status;
  final DateTime createdAt;

  MaintenanceModel({
    required this.id,
    required this.propertyId,
    required this.title,
    required this.description,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'propertyId': propertyId,
      'title': title,
      'description': description,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory MaintenanceModel.fromMap(String id, Map<String, dynamic> map) {
    return MaintenanceModel(
      id: id,
      propertyId: map['propertyId'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      status: map['status'] ?? 'Pending',
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
    );
  }
}
