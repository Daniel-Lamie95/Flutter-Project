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
    List<String> qualifications = const [],
    List<String> skills = const [],
    List<String> tools = const [],
    List<String> responsibilities = const [],
    List<String> resources = const [],
    List<String> milestones = const [],
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception('No authenticated company found.');

    final doc = await _db.collection('internships').add({
      'title': title,
      'company': company,
      'duration': duration,
      'location': location,
      'field': field,
      'description': description,
      'qualifications': qualifications,
      'skills': skills,
      'tools': tools,
      'responsibilities': responsibilities,
      'resources': resources,
      'milestones': milestones,
      'companyId': uid,
      'status': 'Open',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  Future<void> updateInternship({
    required String internshipId,
    required Map<String, dynamic> updates,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception('No authenticated company found.');

    final ref = _db.collection('internships').doc(internshipId);
    final snapshot = await ref.get();
    if (!snapshot.exists || snapshot.data()?['companyId'] != uid) {
      throw Exception('You can only edit your own internship postings.');
    }

    await ref.update({
      ...updates,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> streamInternships() {
    return _db
        .collection('internships')
        .where('status', isEqualTo: 'Open')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> streamCompanyInternships() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream.empty();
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
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception('No authenticated student found.');

    final studentDoc = await _db.collection('users').doc(uid).get();
    final student = studentDoc.data();
    if (student == null) throw Exception('Student profile not found.');
    if ((student['cvUrl'] as String? ?? '').trim().isEmpty) {
      throw Exception('Please add your CV link before applying.');
    }

    final internshipDoc =
        await _db.collection('internships').doc(internshipId).get();
    if (!internshipDoc.exists) throw Exception('Internship no longer exists.');
    final internship = internshipDoc.data()!;
    if (internship['status'] != 'Open') {
      throw Exception('This internship is no longer open.');
    }

    final existing = await _db
        .collection('applications')
        .where('internshipId', isEqualTo: internshipId)
        .where('studentId', isEqualTo: uid)
        .limit(1)
        .get();
    if (existing.docs.isNotEmpty) {
      throw Exception('You have already applied to this internship.');
    }

    await _db.collection('applications').add({
      'internshipId': internshipId,
      'internshipTitle': internshipTitle,
      'company': company,
      'companyId': internship['companyId'],
      'studentId': uid,
      'studentName': (student['name'] ?? studentName).toString(),
      'studentEmail': (student['email'] ?? '').toString(),
      'studentUniversity': (student['university'] ?? '').toString(),
      'studentMajor': (student['major'] ?? '').toString(),
      'studentBio': (student['bio'] ?? '').toString(),
      'studentSkills': List<String>.from(student['skills'] ?? const []),
      'cvUrl': student['cvUrl'],
      'status': 'Pending',
      'appliedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> streamMyApplications() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream.empty();
    return _db
        .collection('applications')
        .where('studentId', isEqualTo: uid)
        .snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> streamCompanyApplications({
    String? internshipId,
  }) {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream.empty();
    Query<Map<String, dynamic>> query = _db
        .collection('applications')
        .where('companyId', isEqualTo: uid);
    if (internshipId != null) {
      query = query.where('internshipId', isEqualTo: internshipId);
    }
    return query.snapshots();
  }

  Future<void> updateApplicationStatus(
    String applicationId,
    String status,
  ) async {
    const allowed = {'Pending', 'Under Review', 'Shortlisted', 'Accepted', 'Rejected'};
    if (!allowed.contains(status)) throw ArgumentError('Invalid application status.');
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception('No authenticated company found.');

    final ref = _db.collection('applications').doc(applicationId);
    final snapshot = await ref.get();
    if (!snapshot.exists || snapshot.data()?['companyId'] != uid) {
      throw Exception('You can only review applications for your company.');
    }

    await ref.update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateCompanyProfile(Map<String, dynamic> updates) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception('No authenticated company found.');
    await _db.collection('users').doc(uid).set({
      ...updates,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
