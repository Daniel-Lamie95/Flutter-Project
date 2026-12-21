import 'package:flutter_test/flutter_test.dart';
import 'package:launchpathprojectfinal/core/models/student.dart';

void main() {
  group('Student', () {
    test('converts profile data to and from a map', () {
      final student = Student(
        uid: 'student-123',
        name: 'Sara Hassan',
        email: 'sara@example.com',
        major: 'Software Engineering',
        country: 'Egypt',
        university: 'AASTMT',
        location: 'Alexandria',
        phone: '+20 100 000 0000',
        bio: 'Flutter developer',
        skills: const ['Dart', 'Firebase'],
        photoUrl: 'https://example.com/photo.jpg',
        resumeUrl: 'https://example.com/resume.pdf',
      );

      final restored = Student.fromMap(
        uid: student.uid,
        data: student.toProfileMap(),
      );

      expect(restored.uid, student.uid);
      expect(restored.name, student.name);
      expect(restored.email, student.email);
      expect(restored.major, student.major);
      expect(restored.country, student.country);
      expect(restored.university, student.university);
      expect(restored.location, student.location);
      expect(restored.phone, student.phone);
      expect(restored.bio, student.bio);
      expect(restored.skills, student.skills);
      expect(restored.photoUrl, student.photoUrl);
      expect(restored.resumeUrl, student.resumeUrl);
    });

    test('uses empty profile values when optional fields are absent', () {
      final student = Student.fromMap(
        uid: 'student-123',
        data: {'name': 'Sara Hassan', 'email': 'sara@example.com'},
      );

      expect(student.major, isEmpty);
      expect(student.skills, isEmpty);
      expect(student.photoUrl, isNull);
    });
  });
}
