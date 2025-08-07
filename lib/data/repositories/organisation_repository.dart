import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/organisation.dart';

class OrganisationRepository {
  final FirebaseFirestore _firestore;

  OrganisationRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<Organisation?> getOrganisationById(String organisationId) async {
    try {
      final doc = await _firestore.collection('organisations').doc(organisationId).get();
      if (doc.exists) {
        return Organisation.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      throw Exception("Failed to fetch organisation: $e");
    }
  }
}
