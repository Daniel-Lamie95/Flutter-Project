class InternshipItem {
  final String company;
  final String title;
  final String type;
  final String term;
  bool isSaved;

  InternshipItem({
    required this.company,
    required this.title,
    required this.type,
    required this.term,
    this.isSaved = false,
  });
}

class CourseItem {
  final String title;
  final double progress;

  const CourseItem({
    required this.title,
    required this.progress,
  });
}

// Mock data — easy to replace with backend API later
final List<InternshipItem> mockInternships = [
  InternshipItem(
    company: 'Google',
    title: 'Software Engineering\nInternship',
    type: 'Remote',
    term: 'Summer 2026',
  ),
  InternshipItem(
    company: 'Microsoft',
    title: 'Product Design\nInternship',
    type: 'Hybrid',
    term: 'Fall 2026',
  ),
];

const List<CourseItem> mockCourses = [
  CourseItem(title: 'Python for Beginners', progress: 0.70),
  CourseItem(title: 'Flutter UI Basics', progress: 0.45),
];
