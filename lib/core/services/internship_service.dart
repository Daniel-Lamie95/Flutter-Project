import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/internship.dart';

class InternshipService {
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  InternshipService({FirebaseFirestore? db, FirebaseAuth? auth})
    : _db = db ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  Future<String> postInternship({
    required String title,
    String? company,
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
    final user = await _requireUserWithRole('company');
    final companyName = (user['companyName'] as String? ?? '').trim();
    if (companyName.isEmpty) {
      throw StateError('Complete your company profile before posting.');
    }
    if (title.trim().isEmpty) {
      throw ArgumentError('Internship title is required.');
    }

    final internship = Internship(
      id: '',
      title: title,
      company: companyName,
      duration: duration,
      location: location,
      field: field,
      description: description,
      companyId: _auth.currentUser!.uid,
      qualifications: qualifications,
      skills: skills,
      tools: tools,
      responsibilities: responsibilities,
      resources: resources,
      milestones: milestones,
    );
    final doc = await _db
        .collection('internships')
        .add(internship.toFirestore());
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
    await _requireUserWithRole('company');
    if (title.trim().isEmpty) {
      throw ArgumentError('Internship title is required.');
    }

    final uid = _auth.currentUser!.uid;
    final ref = _db.collection('internships').doc(internshipId);
    final snapshot = await ref.get();
    if (!snapshot.exists || snapshot.data()?['companyId'] != uid) {
      throw StateError('You can only edit your own internship postings.');
    }

    await ref.update({
      'title': title.trim(),
      'duration': duration.trim(),
      'location': location.trim(),
      'field': field.trim(),
      'description': description.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<Internship>> streamInternships() {
    return _db
        .collection('internships')
        .where('status', isEqualTo: 'Open')
        .snapshots()
        .map((snapshot) {
          final internships = snapshot.docs
              .map(Internship.fromFirestore)
              .toList();
          internships.sort((a, b) {
            final aDate = a.createdAt;
            final bDate = b.createdAt;
            if (aDate == null) return bDate == null ? 0 : 1;
            if (bDate == null) return -1;
            return bDate.compareTo(aDate);
          });
          return internships;
        });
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
    String? internshipTitle,
    String? studentName,
    String? company,
    String? university,
    String? major,
    String? bio,
    String? whyJoin,
    String? cvUrl,
  }) async {
    final student = await _requireUserWithRole('student');
    final uid = _auth.currentUser!.uid;
    final profileCvUrl = (student['cvUrl'] as String? ?? '').trim();
    final applicationCvUrl = profileCvUrl.isNotEmpty
        ? profileCvUrl
        : (cvUrl ?? '').trim();
    if (applicationCvUrl.isEmpty) {
      throw StateError('Please add your CV link before applying.');
    }

    final internshipRef = _db.collection('internships').doc(internshipId);
    final applicationRef = _db
        .collection('applications')
        .doc('${internshipId}_$uid');

    await _db.runTransaction((transaction) async {
      final internshipSnapshot = await transaction.get(internshipRef);
      if (!internshipSnapshot.exists) {
        throw StateError('Internship no longer exists.');
      }
      final internship = Internship.fromFirestore(internshipSnapshot);
      if (internship.status != 'Open') {
        throw StateError('This internship is no longer open.');
      }

      final existingApplication = await transaction.get(applicationRef);
      if (existingApplication.exists) {
        throw StateError('You have already applied to this internship.');
      }

      transaction.set(applicationRef, {
        'internshipId': internship.id,
        'internshipTitle': internship.title,
        'company': internship.company,
        'companyId': internship.companyId,
        'studentId': uid,
        'studentName': (student['name'] as String? ?? studentName ?? '').trim(),
        'studentEmail': (student['email'] as String? ?? '').trim(),
        'studentUniversity':
            (student['university'] as String? ?? university ?? '').trim(),
        'studentMajor': (student['major'] as String? ?? major ?? '').trim(),
        'studentBio': (student['bio'] as String? ?? bio ?? '').trim(),
        'whyJoin': (whyJoin ?? '').trim(),
        'studentSkills': _stringList(student['skills']),
        'cvUrl': applicationCvUrl,
        'status': 'Pending',
        'appliedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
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

  Stream<QuerySnapshot<Map<String, dynamic>>> streamAllApplications() =>
      streamCompanyApplications();

  Stream<QuerySnapshot<Map<String, dynamic>>> streamApplicantsForInternship(
    String internshipId,
  ) => streamCompanyApplications(internshipId: internshipId);

  Future<void> closeInternship(String internshipId) async {
    await _requireUserWithRole('company');
    final uid = _auth.currentUser!.uid;
    final ref = _db.collection('internships').doc(internshipId);
    final snapshot = await ref.get();
    if (!snapshot.exists || snapshot.data()?['companyId'] != uid) {
      throw StateError('You can only close your own internship postings.');
    }
    await ref.update({
      'status': 'closed',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateApplicationStatus(
    String applicationId,
    String status,
  ) async {
    const allowed = {
      'Pending',
      'Under Review',
      'Shortlisted',
      'Invited',
      'Accepted',
      'Rejected',
    };
    if (!allowed.contains(status)) {
      throw ArgumentError('Invalid application status.');
    }
    await _requireUserWithRole('company');

    final uid = _auth.currentUser!.uid;
    final ref = _db.collection('applications').doc(applicationId);
    final snapshot = await ref.get();
    if (!snapshot.exists || snapshot.data()?['companyId'] != uid) {
      throw StateError('You can only review applications for your company.');
    }

    await ref.update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateCompanyProfile(Map<String, dynamic> updates) async {
    await _requireUserWithRole('company');
    const allowedFields = {'companyName', 'location', 'phone', 'linkedin'};
    if (updates.keys.any((key) => !allowedFields.contains(key))) {
      throw ArgumentError('Company profile contains unsupported fields.');
    }
    await _db.collection('users').doc(_auth.currentUser!.uid).update({
      ...updates,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<Map<String, dynamic>> _requireUserWithRole(String role) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw StateError('Please sign in first.');
    final snapshot = await _db.collection('users').doc(uid).get();
    final data = snapshot.data();
    if (data == null || data['role'] != role) {
      throw StateError('A $role account is required for this action.');
    }
    return data;
  }

  static List<String> _stringList(dynamic value) => value is Iterable
      ? value.whereType<String>().toList(growable: false)
      : const [];
}
