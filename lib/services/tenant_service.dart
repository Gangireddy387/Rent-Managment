import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/tenant_model.dart';
import '../core/constants/app_constants.dart';

class TenantService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Add tenant
  Future<String> addTenant(TenantModel tenant) async {
    try {
      final docRef = await _firestore
          .collection(AppConstants.tenantsCollection)
          .add(tenant.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add tenant: $e');
    }
  }

  // Get all tenants for an owner
  Stream<List<TenantModel>> getTenants(String ownerId) {
    return _firestore
        .collection(AppConstants.tenantsCollection)
        .where('ownerId', isEqualTo: ownerId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => TenantModel.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  // Get tenants for a property
  Stream<List<TenantModel>> getTenantsByProperty(String propertyId) {
    return _firestore
        .collection(AppConstants.tenantsCollection)
        .where('propertyId', isEqualTo: propertyId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => TenantModel.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  // Get tenant by ID
  Future<TenantModel?> getTenantById(String tenantId) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.tenantsCollection)
          .doc(tenantId)
          .get();

      if (doc.exists) {
        return TenantModel.fromMap(doc.id, doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get tenant: $e');
    }
  }

  // Update tenant
  Future<void> updateTenant(TenantModel tenant) async {
    try {
      await _firestore
          .collection(AppConstants.tenantsCollection)
          .doc(tenant.id)
          .update(tenant.toMap());
    } catch (e) {
      throw Exception('Failed to update tenant: $e');
    }
  }

  // Delete tenant
  Future<void> deleteTenant(String tenantId) async {
    try {
      await _firestore
          .collection(AppConstants.tenantsCollection)
          .doc(tenantId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete tenant: $e');
    }
  }
}
