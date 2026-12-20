import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class InternshipService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  Future<void> postInternship({
    required String title,
    required String company,
    required String duration,
    required String location,
    required String field,
    required String description,
  }) async {
    await _db.collection('internships').add({
      'title': title,
      'company': company,
      'duration': duration,
      'location': location,
      'field': field,
      'description': description,
      'companyId': _auth.currentUser?.uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> streamInternships() {
    return _db
        .collection('internships')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> applyForInternship({
    required String internshipId,
    required String internshipTitle,
    required String company,
    required String studentName,
  }) async {
    await _db.collection('applications').add({
      'internshipId': internshipId,
      'internshipTitle': internshipTitle,
      'company': company,
      'studentId': _auth.currentUser?.uid,
      'studentName': studentName,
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

  Future<void> updateApplicationStatus(String applicationId, String status) {
    return _db
        .collection('applications')
        .doc(applicationId)
        .update({'status': status});
  }
}
