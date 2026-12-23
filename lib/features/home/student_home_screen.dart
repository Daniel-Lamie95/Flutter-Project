import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:launchpathprojectfinal/core/models/internship.dart';
import 'package:launchpathprojectfinal/core/models/student.dart';
import 'package:launchpathprojectfinal/core/services/student_service.dart';
import 'package:launchpathprojectfinal/core/utils/student_photo_provider.dart';
import 'package:percent_indicator/percent_indicator.dart';

import '../../core/models/student_data.dart';
import '../../core/services/internship_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import '../applications/student_applications_screen.dart';
import '../courses/course_player_screen.dart';
import '../courses/courses_screen.dart';
import '../internships/internship_details_screen.dart';
import '../internships/internships_screen.dart';
import '../profile/student_profile_screen.dart';

class StudentHomeScreen extends StatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {
  int _currentTab = 0;
  final Set<String> _appliedInternshipIds = {};

  final StudentService studentService = StudentService();
  final InternshipService _internshipService = InternshipService();
  late final _internshipStream = _internshipService.streamInternships();
  late final _myApplicationsStream = _internshipService.streamMyApplications();

  Student? _student;
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadStudentData();
  }

  Future<void> _loadStudentData() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final student = await studentService.getStudentProfile(
        id: studentService.getCurrentStudentId(),
      );
      if (!mounted) return;

      setState(() {
        _student = student;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = 'Could not load student profile: $error';
        _isLoading = false;
      });
    }
  }

  String get _studentGreetingName {
    final name = _student?.name.trim();
    if (name == null || name.isEmpty) return 'there';
    return '${name[0].toUpperCase()}${name.substring(1)}';
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: studentDataVersion,
      builder: (context, _, _) {
        final tabs = [
          _buildHomeBody(),
          const InternshipsScreen(),
          const CoursesScreen(),
          const StudentApplicationsScreen(),
          const StudentProfileScreen(),
        ];

        return Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset('Skills/light_bg.jpg', fit: BoxFit.cover),
              SafeArea(
                child: Stack(
                  children: List.generate(tabs.length, (i) {
                    final active = _currentTab == i;
                    return IgnorePointer(
                      ignoring: !active,
                      child: AnimatedOpacity(
                        opacity: active ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 160),
                        child: tabs[i],
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _currentTab,
            onTap: (index) {
              setState(() => _currentTab = index);
              if (index == 0) _loadStudentData();
            },
            type: BottomNavigationBarType.fixed,
            backgroundColor: AppColors.white,
            selectedItemColor: AppColors.primary,
            unselectedItemColor: AppColors.textMuted,
            selectedFontSize: 12,
            unselectedFontSize: 12,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.work_outline_rounded),
                label: 'Internships',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.menu_book_rounded),
                label: 'Courses',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.assignment_turned_in_outlined),
                label: 'Applications',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline_rounded),
                label: 'Profile',
              ),
            ],
          ),
        );
      },
    );
  }

  void _showNotifications() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SizedBox(
        height: MediaQuery.sizeOf(sheetContext).height * 0.65,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Notifications',
                style: TextStyle(
                  color: AppColors.textDark,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: _myApplicationsStream,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Center(
                        child: Text(
                          'Could not load application updates. Please try again.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                      );
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final applications = snapshot.data!.docs.toList()
                      ..sort((a, b) {
                        final aDate =
                            (a.data()['updatedAt'] as Timestamp?) ??
                            (a.data()['appliedAt'] as Timestamp?);
                        final bDate =
                            (b.data()['updatedAt'] as Timestamp?) ??
                            (b.data()['appliedAt'] as Timestamp?);
                        if (aDate == null) return bDate == null ? 0 : 1;
                        if (bDate == null) return -1;
                        return bDate.compareTo(aDate);
                      });

                    if (applications.isEmpty) {
                      return const Center(
                        child: Text(
                          'Updates about your internship applications will appear here.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                      );
                    }

                    return ListView.separated(
                      itemCount: applications.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final application = applications[index].data();
                        final status =
                            application['status'] as String? ?? 'Pending';
                        final company =
                            application['company'] as String? ?? 'Company';
                        final title =
                            application['internshipTitle'] as String? ??
                            'Internship';
                        final updatedAt =
                            (application['updatedAt'] as Timestamp?) ??
                            (application['appliedAt'] as Timestamp?);
                        final statusColor = _applicationStatusColor(status);

                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: statusColor.withValues(
                              alpha: 0.12,
                            ),
                            child: Icon(
                              _applicationStatusIcon(status),
                              color: statusColor,
                            ),
                          ),
                          title: Text(
                            'Application $status',
                            style: const TextStyle(
                              color: AppColors.textDark,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: Text(
                            '$company • $title'
                            '${updatedAt == null ? '' : '\nUpdated ${_formatNotificationDate(updatedAt)}'}',
                          ),
                          isThreeLine: updatedAt != null,
                          onTap: () {
                            Navigator.pop(sheetContext);
                            setState(() => _currentTab = 3);
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _applicationStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'accepted':
      case 'shortlisted':
        return Colors.green;
      case 'rejected':
        return AppColors.error;
      case 'under review':
      case 'invited':
        return Colors.orange;
      default:
        return AppColors.primary;
    }
  }

  IconData _applicationStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'accepted':
      case 'shortlisted':
        return Icons.check_circle_rounded;
      case 'rejected':
        return Icons.cancel_rounded;
      case 'under review':
        return Icons.visibility_rounded;
      case 'invited':
        return Icons.mail_outline_rounded;
      default:
        return Icons.notifications_active_outlined;
    }
  }

  String _formatNotificationDate(Timestamp timestamp) {
    final date = timestamp.toDate();
    return '${date.day}/${date.month}/${date.year}';
  }

  Widget _buildHomeBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top bar: logo + notification + avatar
          Row(
            children: [
              Image.asset('Skills/logo.png', width: 30, height: 30),
              const SizedBox(width: 8),
              const Text(
                'LaunchPath',
                style: TextStyle(
                  color: AppColors.textDark,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: _showNotifications,
                icon: const Icon(
                  Icons.notifications_none_rounded,
                  color: AppColors.textDark,
                  size: 26,
                ),
              ),
              const SizedBox(width: 4),
              GestureDetector(
                onTap: () => setState(() => _currentTab = 4),
                child: CircleAvatar(
                  radius: 20,
                  backgroundImage: studentPhotoProvider(_student?.photoUrl),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_isLoading)
            const Text(
              'Loading profile...',
              style: TextStyle(color: AppColors.textMuted, fontSize: 16),
            )
          else if (_loadError != null)
            Row(
              children: [
                Expanded(
                  child: Text(
                    _loadError!,
                    style: const TextStyle(color: AppColors.error),
                  ),
                ),
                TextButton(
                  onPressed: _loadStudentData,
                  child: const Text('Retry'),
                ),
              ],
            )
          else
            Text(
              'Hello, $_studentGreetingName!',
              style: const TextStyle(
                color: AppColors.textDark,
                fontSize: 26,
                fontWeight: FontWeight.w800,
              ),
            ),
          const SizedBox(height: 4),
          const Text(
            "Keep going! You're on track.",
            style: TextStyle(color: AppColors.textMuted, fontSize: 14),
          ),
          const SizedBox(height: 20),

          // Learning Progress Card (synced with started courses)
          Builder(
            builder: (context) {
              final started = mockCourses
                  .where((c) => c.completedLessons > 0)
                  .toList();
              final completed = started.fold<int>(
                0,
                (sum, c) => sum + c.completedLessons,
              );
              final total = started.fold<int>(
                0,
                (sum, c) => sum + c.totalLessons,
              );
              final percent = total == 0
                  ? 0.0
                  : (completed / total).clamp(0.0, 1.0);
              final percentText = '${(percent * 100).round()}%';

              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.22),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Your Learning Progress',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            total == 0
                                ? 'Start a course\nto track progress'
                                : '$completed of $total lessons\ncompleted',
                            style: const TextStyle(
                              color: AppColors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              height: 1.25,
                            ),
                          ),
                        ],
                      ),
                    ),
                    CircularPercentIndicator(
                      radius: 38,
                      lineWidth: 8,
                      percent: percent,
                      animation: true,
                      circularStrokeCap: CircularStrokeCap.round,
                      progressColor: AppColors.white,
                      backgroundColor: Colors.white.withValues(alpha: 0.22),
                      center: Text(
                        percentText,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 24),

          // Recommended for You
          _buildSectionHeader(
            'Recommended for You',
            onSeeAll: () {
              setState(() => _currentTab = 1);
            },
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 200,
            child: StreamBuilder<List<Internship>>(
              stream: _internshipStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Could not load internships: ${snapshot.error}',
                      style: const TextStyle(color: AppColors.textMuted),
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final recommended = snapshot.data!
                    .map((internship) {
                      final location = internship.location.isEmpty
                          ? 'Remote'
                          : internship.location;
                      final requirements = [
                        ...internship.qualifications,
                        ...internship.skills,
                      ];
                      return InternshipItem(
                        id: internship.id,
                        company: internship.company.isEmpty
                            ? 'Company'
                            : internship.company,
                        logoAsset: 'Skills/google_logo.jpg',
                        title: internship.title.isEmpty
                            ? 'Internship'
                            : internship.title,
                        type: location.toLowerCase().contains('on-site')
                            ? 'On-site'
                            : 'Remote',
                        location: location,
                        term: internship.duration.isEmpty
                            ? '3 Months'
                            : internship.duration,
                        description: internship.description,
                        isApplied: _appliedInternshipIds.contains(
                          internship.id,
                        ),
                        requirements: requirements.isEmpty
                            ? const ['Currently enrolled in a relevant field']
                            : requirements,
                      );
                    })
                    .where((internship) => !internship.isApplied)
                    .toList();
                if (recommended.isEmpty) {
                  return const Center(
                    child: Text(
                      'No internships available right now.',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  );
                }
                return ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: recommended.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 14),
                  itemBuilder: (context, index) =>
                      _buildInternshipCard(recommended[index]),
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          // Continue Learning (courses the user started)
          _buildSectionHeader(
            'Continue Learning',
            onSeeAll: () {
              setState(() => _currentTab = 2);
            },
          ),
          const SizedBox(height: 12),
          Builder(
            builder: (context) {
              final started = mockCourses
                  .where((c) => c.completedLessons > 0)
                  .toList();
              if (started.isEmpty) {
                return const Text(
                  'No courses started yet. Browse Courses to begin!',
                  style: TextStyle(color: AppColors.textMuted),
                );
              }
              return Column(
                children: [
                  for (final course in started) ...[
                    _buildCourseCard(course),
                    const SizedBox(height: 12),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, {required VoidCallback onSeeAll}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textDark,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        GestureDetector(
          onTap: onSeeAll,
          child: const Text(
            'See all →',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInternshipCard(InternshipItem item) {
    return AppCard(
      width: 265,
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => InternshipDetailsScreen(internship: item),
          ),
        );
        if (mounted) setState(() {});
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  item.logoAsset,
                  width: 44,
                  height: 44,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.company,
                      style: const TextStyle(
                        color: AppColors.textDark,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildTag(item.type),
              const SizedBox(width: 8),
              _buildTag(item.term),
            ],
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () async {
                    try {
                      await _internshipService.applyForInternship(
                        internshipId: item.id,
                      );
                      if (!mounted) return;
                      setState(() => _appliedInternshipIds.add(item.id));
                      notifyStudentDataChanged();
                    } catch (error) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(error.toString()),
                          backgroundColor: AppColors.error,
                        ),
                      );
                      return;
                    }
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Applied to ${item.company}!'),
                        backgroundColor: AppColors.primary,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 42),
                  ),
                  child: const Text(
                    'Apply Now',
                    style: TextStyle(fontSize: 14),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              IconButton(
                onPressed: () {
                  setState(() => item.isSaved = !item.isSaved);
                  notifyStudentDataChanged();
                },
                icon: Icon(
                  item.isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: AppColors.primary,
                ),
                style: IconButton.styleFrom(
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.lavenderBg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.textDark,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildCourseCard(CourseItem course) {
    final percent = (course.progress * 100).round();
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => CoursePlayerScreen(course: course)),
        );
        if (mounted) setState(() {});
      },
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.asset(
              course.logoAsset,
              width: 64,
              height: 64,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  course.title,
                  style: const TextStyle(
                    color: AppColors.textDark,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: LinearPercentIndicator(
                        padding: EdgeInsets.zero,
                        lineHeight: 8,
                        percent: course.progress,
                        animation: true,
                        barRadius: const Radius.circular(99),
                        backgroundColor: AppColors.lavenderBg,
                        progressColor: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '$percent%',
                      style: const TextStyle(
                        color: AppColors.textDark,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
