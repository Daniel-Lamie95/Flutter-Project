import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:launchpathprojectfinal/core/models/student.dart';
import 'package:launchpathprojectfinal/core/services/internship_service.dart';
import 'package:launchpathprojectfinal/core/services/student_service.dart';
import 'package:launchpathprojectfinal/core/utils/student_photo_provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import 'edit_student_profile_screen.dart';

class StudentProfileScreen extends StatefulWidget {
  const StudentProfileScreen({super.key});

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
  int _currentTab = 0;
  final StudentService studentService = StudentService();
  final _internshipService = InternshipService();
  late final _internshipStream = _internshipService.streamInternships();
  late final _myApplicationsStream = _internshipService.streamMyApplications();

  Student? _student;
  bool _isLoading = true;
  String? _loadError;
  final _cvUrlController = TextEditingController();
  bool _isEditingCvUrl = false;
  bool _isSavingCvUrl = false;

  @override
  void initState() {
    super.initState();
    _loadStudentProfile();
  }

  Future<void> _loadStudentProfile() async {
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
        _cvUrlController.text = student.cvUrl ?? '';
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = 'Could not load profile: $error';
        _isLoading = false;
      });
    }
  }

  String _profileValue(String? value, String fallback) {
    final trimmedValue = value?.trim();
    return trimmedValue == null || trimmedValue.isEmpty
        ? fallback
        : trimmedValue;
  }

  String get _fullName => _profileValue(_student?.name, 'Student');
  String get _email => _profileValue(_student?.email, 'No email provided');
  String get _phone => _profileValue(_student?.phone, 'Not provided');
  String get _university => _profileValue(_student?.university, 'Not provided');
  String get _major => _profileValue(_student?.major, 'Not provided');
  String get _location => _profileValue(_student?.location, 'Not provided');
  String get _cvUrl => _student?.cvUrl?.trim() ?? '';

  @override
  void dispose() {
    _cvUrlController.dispose();
    super.dispose();
  }

  Future<void> _editDetails() async {
    final result = await Navigator.push<Map<String, String?>>(
      context,
      MaterialPageRoute(
        builder: (_) => EditStudentProfileScreen(
          fullName: _fullName,
          university: _university,
          major: _major,
          location: _location,
          photoUrl: _student?.photoUrl,
        ),
      ),
    );
    if (result != null) {
      await _loadStudentProfile();
    }
  }

  Future<void> _saveCvUrl() async {
    final student = _student;
    if (student == null) return;

    final cvUrl = _cvUrlController.text.trim();
    setState(() => _isSavingCvUrl = true);
    try {
      await studentService.updateStudentCvUrl(cvUrl);

      if (!mounted) return;
      setState(() {
        _student = Student.fromMap(
          uid: student.uid,
          data: {...student.toProfileMap(), 'cvUrl': cvUrl},
        );
        _isEditingCvUrl = false;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('CV link saved.')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not save CV link: $error')));
    } finally {
      if (mounted) setState(() => _isSavingCvUrl = false);
    }
  }

  //start of notifications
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






  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset('Skills/light_bg.jpg', fit: BoxFit.cover),
        SafeArea(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _loadError != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _loadError!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.error),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: _loadStudentProfile,
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  ),
                )
              : _student == null
              ? const Center(child: Text('Student profile unavailable.'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Image.asset(
                                'Skills/logo.png',
                                width: 30,
                                height: 30,
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'LaunchPath',
                                style: TextStyle(
                                  color: AppColors.textDark,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            onPressed: _showNotifications,
                            icon: const Icon(
                              Icons.notifications_none_rounded,
                              size: 26,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Profile',
                        style: TextStyle(
                          color: AppColors.textDark,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Text(
                        'Manage your personal information',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Header Card
                      AppCard(
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 30,
                              backgroundImage: studentPhotoProvider(
                                _student?.photoUrl,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _fullName,
                                    style: const TextStyle(
                                      color: AppColors.textDark,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    _email,
                                    style: const TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                  Text(
                                    _phone,
                                    style: const TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: _editDetails,
                              icon: const Icon(Icons.edit_outlined, size: 15),
                              label: const Text('Edit'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.primary,
                                side: const BorderSide(color: AppColors.border),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                minimumSize: const Size(0, 34),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Personal Details
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.person_rounded,
                                  color: AppColors.primary,
                                  size: 20,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Personal Details',
                                  style: TextStyle(
                                    color: AppColors.textDark,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _detailRow('Full Name', _fullName),
                            _detailRow('University', _university),
                            _detailRow('Major', _major),
                            _detailRow('Location', _location),
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: _editDetails,
                              icon: const Icon(Icons.edit_outlined, size: 16),
                              label: const Text('Edit Details'),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(double.infinity, 42),
                                foregroundColor: AppColors.textDark,
                                side: const BorderSide(color: AppColors.border),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // My CV / Resume
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.description_rounded,
                                  color: AppColors.primary,
                                  size: 20,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'My CV / Resume',
                                  style: TextStyle(
                                    color: AppColors.textDark,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            if (_isEditingCvUrl) ...[
                              TextFormField(
                                controller: _cvUrlController,
                                keyboardType: TextInputType.url,
                                maxLines: 1,
                                decoration: const InputDecoration(
                                  hintText: 'Paste your Google Drive CV link',
                                  prefixIcon: Icon(Icons.link_rounded),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: _isSavingCvUrl
                                          ? null
                                          : () => setState(() {
                                              _isEditingCvUrl = false;
                                              _cvUrlController.text = _cvUrl;
                                            }),
                                      child: const Text('Cancel'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: _isSavingCvUrl
                                          ? null
                                          : _saveCvUrl,
                                      child: _isSavingCvUrl
                                          ? const SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : const Text('Accept'),
                                    ),
                                  ),
                                ],
                              ),
                            ] else ...[
                              if (_cvUrl.isNotEmpty)
                                Row(
                                  children: [
                                    Container(
                                      width: 42,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      alignment: Alignment.center,
                                      child: const Text(
                                        'CV',
                                        style: TextStyle(
                                          color: AppColors.white,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Google Drive CV',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.textDark,
                                            ),
                                          ),
                                          Text(
                                            _cvUrl,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: AppColors.textMuted,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                )
                              else
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 8),
                                  child: Text(
                                    'No CV link saved yet.',
                                    style: TextStyle(
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 12),
                              ElevatedButton.icon(
                                onPressed: _isSavingCvUrl
                                    ? null
                                    : () {
                                        setState(() {
                                          _cvUrlController.text = _cvUrl;
                                          _isEditingCvUrl = true;
                                        });
                                      },
                                icon: const Icon(Icons.link_rounded),
                                label: Text(
                                  _cvUrl.isEmpty
                                      ? 'Upload CV link'
                                      : 'Change CV link',
                                ),
                                style: ElevatedButton.styleFrom(
                                  minimumSize: const Size(double.infinity, 44),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      const SizedBox(height: 18),
                      ElevatedButton.icon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Profile changes saved!'),
                              backgroundColor: AppColors.primary,
                            ),
                          );
                        },
                        icon: const Icon(Icons.check_rounded),
                        label: const Text('Save Changes'),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: () {
                          FirebaseAuth.instance.signOut();
                          Navigator.pushReplacementNamed(context, '/login');
                        },
                        icon: const Icon(Icons.logout_rounded),
                        label: const Text('Log Out'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 52),
                          backgroundColor: AppColors.error,
                          foregroundColor: AppColors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 13.5),
          ),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textDark,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
