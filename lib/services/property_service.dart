import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/property_model.dart';
import '../core/constants/app_constants.dart';

class PropertyService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Add property
  Future<String> addProperty(PropertyModel property) async {
    try {
      final docRef = await _firestore
          .collection(AppConstants.propertiesCollection)
          .add(property.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add property: $e');
    }
  }

  // Get all properties for an owner
  Stream<List<PropertyModel>> getProperties(String ownerId) {
    return _firestore
        .collection(AppConstants.propertiesCollection)
        .where('ownerId', isEqualTo: ownerId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => PropertyModel.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  // Get property by ID
  Future<PropertyModel?> getPropertyById(String propertyId) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.propertiesCollection)
          .doc(propertyId)
          .get();

      if (doc.exists) {
        return PropertyModel.fromMap(doc.id, doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get property: $e');
    }
  }

  // Update property
  Future<void> updateProperty(PropertyModel property) async {
    try {
      await _firestore
          .collection(AppConstants.propertiesCollection)
          .doc(property.id)
          .update(property.toMap());
    } catch (e) {
      throw Exception('Failed to update property: $e');
    }
  }

  // Delete property
  Future<void> deleteProperty(String propertyId) async {
    try {
      await _firestore
          .collection(AppConstants.propertiesCollection)
          .doc(propertyId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete property: $e');
    }
  }
}
