import 'package:cloud_firestore/cloud_firestore.dart';

class Internship {
  final String id;
  final String title;
  final String company;
  final String duration;
  final String location;
  final String field;
  final String description;
  final List<String> qualifications;
  final List<String> skills;
  final List<String> tools;
  final List<String> responsibilities;
  final List<String> resources;
  final List<String> milestones;
  final String companyId;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Internship({
    required this.id,
    required this.title,
    required this.company,
    required this.duration,
    required this.location,
    required this.field,
    required this.description,
    required this.companyId,
    this.qualifications = const [],
    this.skills = const [],
    this.tools = const [],
    this.responsibilities = const [],
    this.resources = const [],
    this.milestones = const [],
    this.status = 'Open',
    this.createdAt,
    this.updatedAt,
  });

  factory Internship.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data();
    if (data == null) {
      throw StateError('Internship ${snapshot.id} has no data.');
    }

    return Internship(
      id: snapshot.id,
      title: _string(data['title']),
      company: _string(data['company']),
      duration: _string(data['duration']),
      location: _string(data['location']),
      field: _string(data['field']),
      description: _string(data['description']),
      companyId: _string(data['companyId']),
      qualifications: _stringList(data['qualifications']),
      skills: _stringList(data['skills']),
      tools: _stringList(data['tools']),
      responsibilities: _stringList(data['responsibilities']),
      resources: _stringList(data['resources']),
      milestones: _stringList(data['milestones']),
      status: _string(data['status'], fallback: 'Open'),
      createdAt: _dateTime(data['createdAt']),
      updatedAt: _dateTime(data['updatedAt']),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'title': title.trim(),
    'company': company.trim(),
    'duration': duration.trim(),
    'location': location.trim(),
    'field': field.trim(),
    'description': description.trim(),
    'qualifications': qualifications,
    'skills': skills,
    'tools': tools,
    'responsibilities': responsibilities,
    'resources': resources,
    'milestones': milestones,
    'companyId': companyId,
    'status': status,
    'createdAt': createdAt == null
        ? FieldValue.serverTimestamp()
        : Timestamp.fromDate(createdAt!),
    'updatedAt': FieldValue.serverTimestamp(),
  };

  static String _string(dynamic value, {String fallback = ''}) =>
      value is String ? value : fallback;

  static List<String> _stringList(dynamic value) => value is Iterable
      ? value.whereType<String>().toList(growable: false)
      : const [];

  static DateTime? _dateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }
}
