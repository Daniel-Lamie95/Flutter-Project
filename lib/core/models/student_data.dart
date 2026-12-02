class InternshipItem {
  final String company;
  final String title;
  final String type;
  final String location;
  final String term;
  final String description;
  final List<String> requirements;
  bool isSaved;

  InternshipItem({
    required this.company,
    required this.title,
    required this.type,
    required this.location,
    required this.term,
    required this.description,
    required this.requirements,
    this.isSaved = false,
  });
}

class CourseItem {
  final String title;
  final String category;
  final String level;
  final String rating;
  final double progress;
  final String currentLessonTitle;
  final int totalLessons;
  final String overview;

  const CourseItem({
    required this.title,
    required this.category,
    required this.level,
    required this.rating,
    required this.progress,
    required this.currentLessonTitle,
    required this.totalLessons,
    required this.overview,
  });
}

// Mock data — easy to replace with backend API later
final List<InternshipItem> mockInternships = [
  InternshipItem(
    company: 'Google',
    title: 'Software Engineering Intern',
    type: 'Remote',
    location: 'Remote • Worldwide',
    term: 'Summer 2026',
    description:
        'Join Google and work on products used by billions of people worldwide.',
    requirements: const [
      "Currently pursuing a Bachelor's degree",
      'Strong programming skills',
      'Relevant coursework',
    ],
  ),
  InternshipItem(
    company: 'Microsoft',
    title: 'Data Science Intern',
    type: 'Remote',
    location: 'Remote • USA',
    term: 'Summer 2026',
    description:
        'Work with Microsoft AI & Data teams to build scalable analytics models.',
    requirements: const [
      'Experience with Python and SQL',
      'Strong statistical foundations',
      'Currently enrolled in CS or Data Science',
    ],
  ),
  InternshipItem(
    company: 'Meta',
    title: 'Product Engineering Intern',
    type: 'On-site',
    location: 'On-site • USA',
    term: 'Summer 2026',
    description:
        'Build fast, reliable user experiences for Meta apps at global scale.',
    requirements: const [
      'Proficiency in mobile or web frameworks',
      'Problem-solving mindset',
      'Strong communication skills',
    ],
  ),
];

const List<CourseItem> mockCourses = [
  CourseItem(
    title: 'Python for Beginners',
    category: 'Programming',
    level: 'Beginner',
    rating: '4.5 (12k)',
    progress: 0.70,
    currentLessonTitle: 'Introduction to Python',
    totalLessons: 8,
    overview:
        'Get started with Python programming and write your first program!',
  ),
  CourseItem(
    title: 'DSA with Python',
    category: 'Data Science',
    level: 'Intermediate',
    rating: '4.7 (8k)',
    progress: 0.45,
    currentLessonTitle: 'Arrays & Linked Lists',
    totalLessons: 12,
    overview:
        'Master core data structures and algorithms for technical interviews.',
  ),
  CourseItem(
    title: 'Web Development with Flutter',
    category: 'Programming',
    level: 'Beginner',
    rating: '4.6 (6k)',
    progress: 0.30,
    currentLessonTitle: 'Responsive Layouts in Flutter',
    totalLessons: 10,
    overview:
        'Build modern responsive web and mobile apps using a single Flutter codebase.',
  ),
];
