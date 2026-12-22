import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class InternshipService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  Future<String> postInternship({
    required String title,
    required String company,
    required String duration,
    required String location,
    required String field,
    required String description,
  }) async {
    final doc = await _db.collection('internships').add({
      'title': title,
      'company': company,
      'duration': duration,
      'location': location,
      'field': field,
      'description': description,
      'status': 'open',
      'companyId': _auth.currentUser?.uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  Future<void> updateInternship({
    required String internshipId,
    required String title,
    required String duration,
    required String location,
    required String field,
    required String description,
  }) async {
    await _db.collection('internships').doc(internshipId).update({
      'title': title,
      'duration': duration,
      'location': location,
      'field': field,
      'description': description,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Marks an internship as closed while keeping all existing applications.
  Future<void> closeInternship(String internshipId) async {
    await _db.collection('internships').doc(internshipId).update({
      'status': 'closed',
      'closedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> streamInternships() {
    return _db
        .collection('internships')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> streamCompanyInternships() {
    final uid = _auth.currentUser?.uid;
    return _db
        .collection('internships')
        .where('companyId', isEqualTo: uid)
        .snapshots();
  }

  Future<void> applyForInternship({
    required String internshipId,
    required String internshipTitle,
    required String company,
    required String studentName,
    String university = '',
    String major = '',
    String bio = '',
    String whyJoin = '',
    String? cvUrl,
    List<String> skills = const [],
  }) async {
    await _db.collection('applications').add({
      'internshipId': internshipId,
      'internshipTitle': internshipTitle,
      'company': company,
      'studentId': _auth.currentUser?.uid,
      'studentName': studentName,
      'university': university,
      'major': major,
      'bio': bio,
      'whyJoin': whyJoin,
      'cvUrl': cvUrl,
      'skills': skills,
      'status': 'Pending',
      'appliedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> streamMyApplications() {
    return _db
        .collection('applications')
        .where('studentId', isEqualTo: _auth.currentUser?.uid)
        .snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> streamApplicantsForInternship(
      String internshipId) {
    return _db
        .collection('applications')
        .where('internshipId', isEqualTo: internshipId)
        .snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> streamAllApplications() {
    return _db.collection('applications').snapshots();
  }

  Future<void> updateApplicationStatus(String applicationId, String status) {
    return _db
        .collection('applications')
        .doc(applicationId)
        .update({'status': status});
  }
}
