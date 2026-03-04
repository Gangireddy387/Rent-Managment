import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/maintenance_model.dart';
import '../core/constants/app_constants.dart';

class MaintenanceService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Add maintenance request
  Future<String> addMaintenanceRequest(MaintenanceModel maintenance) async {
    try {
      final docRef = await _firestore
          .collection(AppConstants.maintenanceCollection)
          .add(maintenance.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add maintenance request: $e');
    }
  }

  // Get maintenance requests for a property
  Stream<List<MaintenanceModel>> getMaintenanceRequests(String propertyId) {
    return _firestore
        .collection(AppConstants.maintenanceCollection)
        .where('propertyId', isEqualTo: propertyId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => MaintenanceModel.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  // Get all maintenance requests for owner's properties
  Future<List<MaintenanceModel>> getMaintenanceForProperties(
    List<String> propertyIds,
  ) async {
    try {
      if (propertyIds.isEmpty) return [];

      List<MaintenanceModel> allMaintenance = [];

      for (int i = 0; i < propertyIds.length; i += 10) {
        final batch = propertyIds.skip(i).take(10).toList();
        final snapshot = await _firestore
            .collection(AppConstants.maintenanceCollection)
            .where('propertyId', whereIn: batch)
            .get();

        allMaintenance.addAll(
          snapshot.docs
              .map((doc) => MaintenanceModel.fromMap(doc.id, doc.data())),
        );
      }

      return allMaintenance;
    } catch (e) {
      throw Exception('Failed to get maintenance requests: $e');
    }
  }

  // Update maintenance status
  Future<void> updateMaintenanceStatus(
    String maintenanceId,
    String status,
  ) async {
    try {
      await _firestore
          .collection(AppConstants.maintenanceCollection)
          .doc(maintenanceId)
          .update({'status': status});
    } catch (e) {
      throw Exception('Failed to update maintenance status: $e');
    }
  }

  // Delete maintenance request
  Future<void> deleteMaintenanceRequest(String maintenanceId) async {
    try {
      await _firestore
          .collection(AppConstants.maintenanceCollection)
          .doc(maintenanceId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete maintenance request: $e');
    }
  }
}
