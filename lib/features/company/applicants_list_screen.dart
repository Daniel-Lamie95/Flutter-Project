import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../core/models/company_data.dart';
import '../../core/services/internship_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import 'application_details_screen.dart';

class ApplicantsListScreen extends StatelessWidget {
  final String? internshipId;
  final String internshipTitle;

  const ApplicantsListScreen({
    super.key,
    this.internshipId,
    required this.internshipTitle,
  });

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'accepted':
        return Colors.green;
      case 'invited':
        return Colors.blue;
      case 'rejected':
        return AppColors.error;
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          internshipTitle,
          style: const TextStyle(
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
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Applicants',
                    style: TextStyle(
                      color: AppColors.textDark,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Text(
                    'Tap a candidate to view full details',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: internshipId == null
                        ? _buildMockList(context)
                        : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                            stream: InternshipService()
                                .streamApplicantsForInternship(internshipId!),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const Center(
                                  child: CircularProgressIndicator(),
                                );
                              }
                              final docs = snapshot.data?.docs ?? [];
                              if (docs.isEmpty) {
                                return const Center(
                                  child: Text(
                                    'No applicants yet for this internship.',
                                    style: TextStyle(
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                );
                              }
                              return ListView.separated(
                                itemCount: docs.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final doc = docs[index];
                                  final data = doc.data();
                                  final name =
                                      (data['studentName'] ?? 'Student')
                                          .toString();
                                  final status = (data['status'] ?? 'Pending')
                                      .toString();
                                  final rawSkills =
                                      data['studentSkills'] ?? data['skills'];
                                  final applicant = ApplicantItem(
                                    name: name,
                                    university:
                                        (data['studentUniversity'] ??
                                                data['university'] ??
                                                'University')
                                            .toString(),
                                    major:
                                        (data['studentMajor'] ??
                                                data['major'] ??
                                                'Computer Science')
                                            .toString(),
                                    appliedFor: internshipTitle,
                                    appliedOn: 'Recently',
                                    bio:
                                        (data['studentBio'] ??
                                                data['bio'] ??
                                                'Student applicant on LaunchPath.')
                                            .toString(),
                                    whyJoin: (data['whyJoin'] ?? '').toString(),
                                    cvUrl: data['cvUrl'] as String?,
                                    skills: rawSkills is List
                                        ? rawSkills.whereType<String>().toList()
                                        : const ['Flutter', 'Dart', 'Git'],
                                  );
                                  return _buildApplicantCard(
                                    context,
                                    applicant: applicant,
                                    status: status,
                                    applicationId: doc.id,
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
        ],
      ),
    );
  }

  Widget _buildMockList(BuildContext context) {
    return ListView.separated(
      itemCount: mockApplicants.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return _buildApplicantCard(
          context,
          applicant: mockApplicants[index],
          status: 'Pending',
        );
      },
    );
  }

  Widget _buildApplicantCard(
    BuildContext context, {
    required ApplicantItem applicant,
    required String status,
    String? applicationId,
  }) {
    final color = _statusColor(status);
    return AppCard(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ApplicationDetailsScreen(
              applicant: applicant,
              applicationId: applicationId,
            ),
          ),
        );
      },
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.lavenderBg,
            child: Text(
              applicant.name.isNotEmpty ? applicant.name[0].toUpperCase() : 'S',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  applicant.name,
                  style: const TextStyle(
                    color: AppColors.textDark,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${applicant.university} • ${applicant.major}',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              status,
              style: TextStyle(
                color: color,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right_rounded, color: AppColors.primary),
        ],
      ),
    );
  }
}
