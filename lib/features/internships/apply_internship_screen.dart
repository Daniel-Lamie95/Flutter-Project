import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../core/models/student.dart';
import '../../core/models/student_data.dart';
import '../../core/services/internship_service.dart';
import '../../core/services/student_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';

class ApplyInternshipScreen extends StatefulWidget {
  final InternshipItem internship;
  final String? internshipId;

  const ApplyInternshipScreen({
    super.key,
    required this.internship,
    this.internshipId,
  });

  @override
  State<ApplyInternshipScreen> createState() => _ApplyInternshipScreenState();
}

class _ApplyInternshipScreenState extends State<ApplyInternshipScreen> {
  final _formKey = GlobalKey<FormState>();
  final _aboutController = TextEditingController();
  final _whyJoinController = TextEditingController();

  Student? _student;
  bool _isLoadingProfile = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadStudentProfile();
  }

  @override
  void dispose() {
    _aboutController.dispose();
    _whyJoinController.dispose();
    super.dispose();
  }

  Future<void> _loadStudentProfile() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        final student = await StudentService().getStudentProfile(id: uid);
        if (!mounted) return;
        setState(() {
          _student = student;
          if (student.bio.isNotEmpty) {
            _aboutController.text = student.bio;
          }
          _isLoadingProfile = false;
        });
        return;
      }
    } catch (_) {}
    if (mounted) setState(() => _isLoadingProfile = false);
  }

  Future<void> _submitApplication() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);
    final item = widget.internship;
    final student = _student;
    final studentName = (student?.name.isNotEmpty ?? false)
        ? student!.name
        : (FirebaseAuth.instance.currentUser?.email ?? 'Student');

    try {
      await InternshipService().applyForInternship(
        internshipId: widget.internshipId ?? '${item.company}_${item.title}',
        internshipTitle: item.title,
        company: item.company,
        studentName: studentName,
        university: student?.university ?? '',
        major: student?.major ?? '',
        bio: _aboutController.text.trim(),
        whyJoin: _whyJoinController.text.trim(),
        cvUrl: student?.cvUrl,
      );
      item.isApplied = true;
      notifyStudentDataChanged();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('CV & Application submitted to ${item.company}!'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to submit application: $e'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.internship;
    final cvUrl = _student?.cvUrl;
    final hasCv = cvUrl != null && cvUrl.trim().isNotEmpty;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text(
          'Submit Application',
          style: TextStyle(
            color: AppColors.textDark,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('Skills/light_bg.jpg', fit: BoxFit.cover),
          SafeArea(
            child: _isLoadingProfile
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppCard(
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.asset(
                                    item.logoAsset,
                                    width: 48,
                                    height: 48,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        style: const TextStyle(
                                          color: AppColors.textDark,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        '${item.company} • ${item.location}',
                                        style: const TextStyle(
                                          color: AppColors.textMuted,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // CV Status Card
                          AppCard(
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: hasCv
                                        ? const Color(0xFFE8F5E9)
                                        : AppColors.lavenderBg,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    hasCv
                                        ? Icons.check_circle_rounded
                                        : Icons.description_outlined,
                                    color: hasCv
                                        ? Colors.green
                                        : AppColors.primary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        hasCv
                                            ? 'CV Submitted & Attached'
                                            : 'No CV Linked Yet',
                                        style: const TextStyle(
                                          color: AppColors.textDark,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        hasCv
                                            ? cvUrl
                                            : 'Add your CV link in Profile to attach it automatically.',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: AppColors.textMuted,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          const Text(
                            'About You *',
                            style: TextStyle(
                              color: AppColors.textDark,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _aboutController,
                            maxLines: 4,
                            decoration: const InputDecoration(
                              hintText:
                                  'Write a short description about yourself, your skills, and projects...',
                            ),
                            validator: (val) =>
                                (val == null || val.trim().isEmpty)
                                    ? 'Please write a short description about yourself'
                                    : null,
                          ),
                          const SizedBox(height: 18),

                          Text(
                            'Why do you want to join ${item.company}? *',
                            style: const TextStyle(
                              color: AppColors.textDark,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _whyJoinController,
                            maxLines: 4,
                            decoration: InputDecoration(
                              hintText:
                                  'Explain why you are interested in ${item.company} and this role...',
                            ),
                            validator: (val) =>
                                (val == null || val.trim().isEmpty)
                                    ? 'Please tell us why you want to join'
                                    : null,
                          ),
                          const SizedBox(height: 26),

                          ElevatedButton(
                            onPressed:
                                _isSubmitting ? null : _submitApplication,
                            child: _isSubmitting
                                ? const CircularProgressIndicator(
                                    color: Colors.white)
                                : const Text('Submit Application'),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
