import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/rent_model.dart';
import '../core/constants/app_constants.dart';

class RentService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Mark rent as paid
  Future<void> markRentAsPaid(String rentId) async {
    try {
      await _firestore
          .collection(AppConstants.rentsCollection)
          .doc(rentId)
          .update({
        'paid': true,
        'paidDate': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to mark rent as paid: $e');
    }
  }

  // Get rents for a tenant
  Stream<List<RentModel>> getRentsForTenant(String tenantId) {
    return _firestore
        .collection(AppConstants.rentsCollection)
        .where('tenantId', isEqualTo: tenantId)
        .orderBy('month', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => RentModel.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  // Create rent record for a month
  Future<String> createRentRecord(String tenantId, DateTime month) async {
    try {
      // Check if rent record already exists
      final existing = await _firestore
          .collection(AppConstants.rentsCollection)
          .where('tenantId', isEqualTo: tenantId)
          .where('month', isEqualTo: month.toIso8601String())
          .get();

      if (existing.docs.isNotEmpty) {
        return existing.docs.first.id;
      }

      final rent = RentModel(
        id: '',
        tenantId: tenantId,
        month: month,
        paid: false,
      );

      final docRef = await _firestore
          .collection(AppConstants.rentsCollection)
          .add(rent.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create rent record: $e');
    }
  }

  // Get unpaid rents for a tenant
  Future<List<RentModel>> getUnpaidRents(String tenantId) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.rentsCollection)
          .where('tenantId', isEqualTo: tenantId)
          .where('paid', isEqualTo: false)
          .get();

      return snapshot.docs
          .map((doc) => RentModel.fromMap(doc.id, doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get unpaid rents: $e');
    }
  }

  // Get all rents for multiple tenants (for owner)
  Future<List<RentModel>> getRentsForTenants(List<String> tenantIds) async {
    try {
      if (tenantIds.isEmpty) return [];

      // Firestore 'in' query limit is 10, so we need to batch if needed
      List<RentModel> allRents = [];
      
      for (int i = 0; i < tenantIds.length; i += 10) {
        final batch = tenantIds.skip(i).take(10).toList();
        final snapshot = await _firestore
            .collection(AppConstants.rentsCollection)
            .where('tenantId', whereIn: batch)
            .get();

        allRents.addAll(
          snapshot.docs.map((doc) => RentModel.fromMap(doc.id, doc.data())),
        );
      }

      return allRents;
    } catch (e) {
      throw Exception('Failed to get rents: $e');
    }
  }
}
