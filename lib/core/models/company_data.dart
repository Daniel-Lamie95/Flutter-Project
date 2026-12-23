class CompanyInternship {
  String id;
  String title;
  String company;
  String logoAsset;
  String duration;
  String location;
  String field;
  String description;
  String status;
  int applicantsCount;

  CompanyInternship({
    this.id = '',
    required this.title,
    required this.company,
    required this.logoAsset,
    this.duration = '3 Months',
    this.location = 'Remote',
    this.field = 'Software Engineering',
    this.description = '',
    this.status = 'open',
    required this.applicantsCount,
  });
}

class ApplicantItem {
  final String name;
  final String university;
  final String major;
  final String appliedFor;
  final String appliedOn;
  final String bio;
  final String whyJoin;
  final String? cvUrl;
  final List<String> skills;

  const ApplicantItem({
    required this.name,
    required this.university,
    required this.major,
    required this.appliedFor,
    required this.appliedOn,
    required this.bio,
    this.whyJoin = '',
    this.cvUrl,
    required this.skills,
  });
}

final List<CompanyInternship> mockCompanyInternships = [
  CompanyInternship(
    title: 'Software Engineering Intern',
    company: 'Google',
    logoAsset: 'Skills/google_logo.jpg',
    duration: '3 Months',
    location: 'Remote • Worldwide',
    field: 'Software Engineering',
    description: 'Build scalable products with Google engineering teams.',
    applicantsCount: 12,
  ),
  CompanyInternship(
    title: 'Data Science Intern',
    company: 'Microsoft',
    logoAsset: 'Skills/microsoft_logo.png',
    duration: '3 Months',
    location: 'Remote • USA',
    field: 'Data Science',
    description: 'Work on ML & analytics pipelines at Microsoft.',
    applicantsCount: 8,
  ),
  CompanyInternship(
    title: 'Product Engineering Intern',
    company: 'Meta',
    logoAsset: 'Skills/meta_logo.png',
    duration: '6 Months',
    location: 'On-site • USA',
    field: 'Product Engineering',
    description: 'Develop high-impact mobile & web experiences.',
    applicantsCount: 15,
  ),
];

const List<ApplicantItem> mockApplicants = [
  ApplicantItem(
    name: 'Ahmed Mohamed',
    university: 'Cairo University',
    major: 'Computer Science',
    appliedFor: 'Software Engineering Intern',
    appliedOn: 'Nov 28, 2026',
    bio: 'Passionate computer science student with a strong interest in software engineering and backend development.',
    skills: ['Python', 'Java', 'React', 'Problem Solving'],
  ),
  ApplicantItem(
    name: 'Sara Hassan',
    university: 'AASTMT',
    major: 'Software Engineering',
    appliedFor: 'Software Engineering Intern',
    appliedOn: 'Nov 29, 2026',
    bio: 'Mobile & Flutter developer focused on clean architecture and responsive UI.',
    skills: ['Flutter', 'Dart', 'Firebase', 'UI/UX'],
  ),
  ApplicantItem(
    name: 'Omar Khaled',
    university: 'Ain Shams University',
    major: 'Data Science',
    appliedFor: 'Data Science Intern',
    appliedOn: 'Dec 1, 2026',
    bio: 'Enthusiastic about machine learning, data pipelines, and statistical modeling.',
    skills: ['Python', 'SQL', 'Pandas', 'TensorFlow'],
  ),
  ApplicantItem(
    name: 'Nour El-Din',
    university: 'GUC',
    major: 'Computer Engineering',
    appliedFor: 'Product Engineering Intern',
    appliedOn: 'Dec 2, 2026',
    bio: 'Full-stack builder who loves shipping fast, user-centric products.',
    skills: ['React', 'TypeScript', 'Node.js', 'Git'],
  ),
];
