class Student {
  final String uid;
  final String name;
  final String email;
  final String major;
  final String country;
  final String university;
  final String location;
  final String phone;
  final String bio;
  final List<String> skills;
  final String? photoUrl;
  final String? resumeUrl;

  Student({
    required this.uid,
    required this.name,
    required this.email,
    this.major = '',
    this.country = '',
    this.university = '',
    this.location = '',
    this.phone = '',
    this.bio = '',
    List<String> skills = const [],
    this.photoUrl,
    this.resumeUrl,
  }) : skills = List.unmodifiable(skills);

  factory Student.fromMap({
    required String uid,
    required Map<String, dynamic> data,
  }) {
    final rawSkills = data['skills'];

    return Student(
      uid: uid,
      name: (data['name'] ?? '').toString(),
      email: (data['email'] ?? '').toString(),
      major: (data['major'] ?? '').toString(),
      country: (data['country'] ?? '').toString(),
      university: (data['university'] ?? '').toString(),
      location: (data['location'] ?? '').toString(),
      phone: (data['phone'] ?? '').toString(),
      bio: (data['bio'] ?? '').toString(),
      skills: rawSkills is List ? rawSkills.whereType<String>().toList() : const [],
      photoUrl: data['photoUrl'] as String?,
      resumeUrl: data['resumeUrl'] as String?,
    );
  }

  Map<String, dynamic> toProfileMap() => {
        'name': name,
        'email': email,
        'major': major,
        'country': country,
        'university': university,
        'location': location,
        'phone': phone,
        'bio': bio,
        'skills': skills,
        'photoUrl': photoUrl,
        'resumeUrl': resumeUrl,
      };
}
