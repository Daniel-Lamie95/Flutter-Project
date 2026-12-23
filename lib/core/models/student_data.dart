import 'package:flutter/foundation.dart';

final ValueNotifier<int> studentDataVersion = ValueNotifier<int>(0);
void notifyStudentDataChanged() => studentDataVersion.value++;

class InternshipItem {
  final String id;
  final String company;
  final String logoAsset;
  final String title;
  final String type;
  final String location;
  final String term;
  final String description;
  final List<String> requirements;
  bool isSaved;
  bool isApplied;
  String status;

  InternshipItem({
    this.id = '',
    required this.company,
    required this.logoAsset,
    required this.title,
    required this.type,
    required this.location,
    required this.term,
    required this.description,
    required this.requirements,
    this.isSaved = false,
    this.isApplied = false,
    this.status = 'Pending',
  });
}

class CourseItem {
  final String title;
  final String logoAsset;
  final String thumbnailAsset;
  final String category;
  final String level;
  final String rating;
  int completedLessons;
  final String currentLessonTitle;
  final int totalLessons;
  final String overview;

  CourseItem({
    required this.title,
    required this.logoAsset,
    required this.thumbnailAsset,
    required this.category,
    required this.level,
    required this.rating,
    this.completedLessons = 0,
    required this.currentLessonTitle,
    required this.totalLessons,
    required this.overview,
  });

  double get progress =>
      totalLessons == 0 ? 0 : (completedLessons / totalLessons).clamp(0.0, 1.0);
}

// Mock data — easy to replace with backend API later
final List<InternshipItem> mockInternships = [
  InternshipItem(
    company: 'Google',
    logoAsset: 'Skills/google_logo.jpg',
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
    isApplied: true,
    status: 'Under Review',
  ),
  InternshipItem(
    company: 'Microsoft',
    logoAsset: 'Skills/microsoft_logo.png',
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
    logoAsset: 'Skills/meta_logo.png',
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
  InternshipItem(
    company: 'Riot Games',
    logoAsset: 'Skills/riot_logo.png',
    title: 'Game Engineering Intern',
    type: 'On-site',
    location: 'On-site • Los Angeles',
    term: 'Summer 2026',
    description:
        'Collaborate with Riot engineers on gameplay systems, tools, and live services.',
    requirements: const [
      'Strong C++ or C# fundamentals',
      'Passion for multiplayer games',
      'Currently pursuing CS or Game Dev degree',
    ],
  ),
];

final List<CourseItem> mockCourses = [
  CourseItem(
    title: 'Python for Beginners',
    logoAsset: 'Skills/course_python.png',
    thumbnailAsset: 'Skills/python_thumb.jpg',
    category: 'Programming',
    level: 'Beginner',
    rating: '4.5 (12k)',
    completedLessons: 5,
    currentLessonTitle: 'Introduction to Python',
    totalLessons: 8,
    overview:
        'Learn Python from scratch: variables, data types, loops, functions, and writing clean scripts. By the end of this course you will build your own command-line mini-projects.',
  ),
  CourseItem(
    title: 'DSA with Python',
    logoAsset: 'Skills/dsa_logo.png',
    thumbnailAsset: 'Skills/dsa_thumb.jpg',
    category: 'Data Science',
    level: 'Intermediate',
    rating: '4.7 (8k)',
    completedLessons: 0,
    currentLessonTitle: 'Arrays & Linked Lists',
    totalLessons: 12,
    overview:
        'Master essential Data Structures & Algorithms in Python including arrays, linked lists, stacks, queues, trees, and Big-O analysis to ace technical internship interviews.',
  ),
  CourseItem(
    title: 'Web Development with Flutter',
    logoAsset: 'Skills/flutter_logo.png',
    thumbnailAsset: 'Skills/flutter_thumb.jpg',
    category: 'Programming',
    level: 'Beginner',
    rating: '4.6 (6k)',
    completedLessons: 0,
    currentLessonTitle: 'Responsive Layouts in Flutter',
    totalLessons: 10,
    overview:
        'Build fast, responsive cross-platform web and mobile interfaces with Flutter. Learn widgets, state management, navigation, and clean UI architecture.',
  ),
];
