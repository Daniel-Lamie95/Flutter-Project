import 'package:flutter/material.dart';
import '../../core/models/student_data.dart';
import '../../core/theme/app_theme.dart';

class CoursePlayerScreen extends StatefulWidget {
  final CourseItem course;

  const CoursePlayerScreen({super.key, required this.course});

  @override
  State<CoursePlayerScreen> createState() => _CoursePlayerScreenState();
}

class _CoursePlayerScreenState extends State<CoursePlayerScreen> {
  bool _isPlaying = false;
  int _selectedTab = 0; // 0 = Overview, 1 = Comments
  late int _lessonNumber = (widget.course.completedLessons + 1)
      .clamp(1, widget.course.totalLessons);

  @override
  void initState() {
    super.initState();
    // Mark course as started as soon as the user opens it
    if (widget.course.completedLessons == 0) {
      widget.course.completedLessons = 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final course = widget.course;
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          // Video Player Area
          Container(
            height: 270,
            decoration: BoxDecoration(
              color: AppColors.darkNavy,
              image: DecorationImage(
                image: AssetImage(course.thumbnailAsset),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                  Colors.black.withValues(alpha: 0.55),
                  BlendMode.darken,
                ),
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back_ios_new_rounded,
                              color: AppColors.white, size: 20),
                        ),
                        IconButton(
                          onPressed: () {},
                          icon: const Icon(Icons.fullscreen_rounded,
                              color: AppColors.white),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => setState(() => _isPlaying = !_isPlaying),
                    icon: Icon(
                      _isPlaying
                          ? Icons.pause_circle_filled_rounded
                          : Icons.play_circle_filled_rounded,
                      color: AppColors.white,
                      size: 64,
                    ),
                  ),
                  const Spacer(),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: const LinearProgressIndicator(
                            value: 0.25,
                            minHeight: 4,
                            backgroundColor: Colors.white24,
                            valueColor:
                                AlwaysStoppedAnimation(AppColors.primaryLight),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '02:14 / 12:30',
                              style: TextStyle(
                                color: AppColors.white,
                                fontSize: 12,
                              ),
                            ),
                            Row(
                              children: [
                                Icon(Icons.settings_outlined,
                                    color: AppColors.white, size: 18),
                                SizedBox(width: 12),
                                Icon(Icons.fullscreen_rounded,
                                    color: AppColors.white, size: 20),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Lesson Details
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.currentLessonTitle,
                    style: const TextStyle(
                      color: AppColors.textDark,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Lesson $_lessonNumber of ${course.totalLessons}',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      _buildTab('Overview', 0),
                      const SizedBox(width: 24),
                      _buildTab('Comments', 1),
                    ],
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  const SizedBox(height: 16),
                  Expanded(
                    child: _selectedTab == 0
                        ? Text(
                            course.overview,
                            style: const TextStyle(
                              color: AppColors.textDark,
                              fontSize: 15,
                              height: 1.5,
                            ),
                          )
                        : const Center(
                            child: Text(
                              'No comments yet. Start the discussion!',
                              style: TextStyle(color: AppColors.textMuted),
                            ),
                          ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        if (widget.course.completedLessons <
                            widget.course.totalLessons) {
                          widget.course.completedLessons++;
                        }
                        if (_lessonNumber < course.totalLessons) {
                          _lessonNumber++;
                        }
                      });
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(_lessonNumber >= course.totalLessons
                            ? 'Course Completed ✓'
                            : 'Next Lesson'),
                        if (_lessonNumber < course.totalLessons) ...[
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward_rounded, size: 20),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(String label, int index) {
    final isSelected = _selectedTab == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedTab = index),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: isSelected ? AppColors.primary : AppColors.textMuted,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 3,
            width: 64,
            color: isSelected ? AppColors.primary : Colors.transparent,
          ),
        ],
      ),
    );
  }
}
