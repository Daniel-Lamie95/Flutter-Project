import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:launchpathprojectfinal/core/models/student.dart';

class StudentService {

  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String getCurrentStudentId() {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('No authenticated user found.');
    }
    return user.uid;
  }

  //to get the student profile from firestore 
  Future<Student> getStudentProfile({required String id}) async {
    final doc = await _db.collection('users').doc(id).get();
    final data = doc.data();

    if (data == null) {
      throw Exception('Student profile not found.');
    }
    return Student.fromMap(uid: getCurrentStudentId(), data: data);
  }

  Stream<Student?> StreamStudentProfile() {
    return _db
          .collection('users')
          .doc(getCurrentStudentId())
          .snapshots()
          .map((doc) {
            final data = doc.data();
            if (data == null) {
              return null;
            }
            return Student.fromMap(uid: doc.id, data: data);
          });       
  }

  Future<void> updateStudentProfile({
    String? name,
    String? university,
    String? major,
    String? location,
    String? cvUrl,
    String? photoUrl,
  }) {
    final updates = <String, dynamic>{};
    if (name != null) updates['name'] = name;
    if (university != null) updates['university'] = university;
    if (major != null) updates['major'] = major;
    if (location != null) updates['location'] = location;
    if (cvUrl != null) updates['cvUrl'] = cvUrl;
    if (photoUrl != null) updates['photoUrl'] = photoUrl;
    if (updates.isEmpty) {
      throw ArgumentError('Provide at least one profile field to update.');
    }

    return _db
        .collection('users')
        .doc(getCurrentStudentId())
        .update(updates);
  }


  Future<void> updateStudentCvUrl(String cvUrl) async {
    final normalizedUrl = cvUrl.trim();
    final uri = Uri.tryParse(normalizedUrl);
    if (uri == null ||
        uri.scheme != 'https' ||
        (uri.host != 'drive.google.com' && uri.host != 'docs.google.com')) {
      throw const FormatException('Enter a valid Google Drive share link.');
    }

    await updateStudentProfile(cvUrl: normalizedUrl);
  }


Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> loadStudentApplications() async {
  final studentId = getCurrentStudentId();
  final querySnapshot = await _db
      .collection('applications')
      .where('studentId', isEqualTo: studentId)
      .get();

  return querySnapshot.docs;
}



}