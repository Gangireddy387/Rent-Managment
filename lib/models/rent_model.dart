class RentModel {
  final String id;
  final String tenantId;
  final DateTime month;
  final bool paid;
  final DateTime? paidDate;

  RentModel({
    required this.id,
    required this.tenantId,
    required this.month,
    required this.paid,
    this.paidDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'tenantId': tenantId,
      'month': month.toIso8601String(),
      'paid': paid,
      'paidDate': paidDate?.toIso8601String(),
    };
  }

  factory RentModel.fromMap(String id, Map<String, dynamic> map) {
    return RentModel(
      id: id,
      tenantId: map['tenantId'] ?? '',
      month: DateTime.parse(map['month']),
      paid: map['paid'] ?? false,
      paidDate: map['paidDate'] != null ? DateTime.parse(map['paidDate']) : null,
    );
  }

  bool get isOverdue {
    if (paid) return false;
    final now = DateTime.now();
    return month.isBefore(DateTime(now.year, now.month));
  }
}
