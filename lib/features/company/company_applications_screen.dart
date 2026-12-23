import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../core/models/company_data.dart';
import '../../core/services/internship_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import 'applicants_list_screen.dart';
import 'post_internship_screen.dart';

class CompanyApplicationsScreen extends StatefulWidget {
  const CompanyApplicationsScreen({super.key});

  @override
  State<CompanyApplicationsScreen> createState() =>
      _CompanyApplicationsScreenState();
}

class _CompanyApplicationsScreenState extends State<CompanyApplicationsScreen> {
  final _service = InternshipService();
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _service.streamCompanyInternships(),
      builder: (context, internshipSnapshot) {
        if (internshipSnapshot.hasError) {
          return Center(
            child: Text('Could not load postings: ${internshipSnapshot.error}'),
          );
        }
        if (!internshipSnapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final internships = internshipSnapshot.data!.docs.map((doc) {
          final data = doc.data();
          return CompanyInternship(
            id: doc.id,
            title: (data['title'] ?? 'Internship').toString(),
            company: (data['company'] ?? 'Company').toString(),
            logoAsset: 'Skills/google_logo.jpg',
            duration: (data['duration'] ?? '3 Months').toString(),
            location: (data['location'] ?? 'Remote').toString(),
            field: (data['field'] ?? '').toString(),
            description: (data['description'] ?? '').toString(),
            status: (data['status'] ?? 'Open').toString(),
            applicantsCount: 0,
          );
        }).toList();

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _service.streamAllApplications(),
          builder: (context, applicationSnapshot) {
            if (applicationSnapshot.hasError) {
              return Center(
                child: Text(
                  'Could not load applications: ${applicationSnapshot.error}',
                ),
              );
            }
            final applications = applicationSnapshot.data?.docs ?? [];
            for (final internship in internships) {
              internship.applicantsCount = applications
                  .where((doc) => doc.data()['internshipId'] == internship.id)
                  .length;
            }

            final query = _searchQuery.trim().toLowerCase();
            final filtered = internships.where((internship) {
              return query.isEmpty ||
                  internship.title.toLowerCase().contains(query) ||
                  internship.company.toLowerCase().contains(query);
            }).toList();
            final totalApplications = applications.length;

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Applications',
                    style: TextStyle(
                      color: AppColors.textDark,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Text(
                    'All applications across your internships',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 14),
                  ),
                  const SizedBox(height: 16),
                  AppCard(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.people_rounded,
                          color: AppColors.primary,
                          size: 28,
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$totalApplications',
                              style: const TextStyle(
                                color: AppColors.textDark,
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Text(
                              'Total Applications',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    onChanged: (value) => setState(() => _searchQuery = value),
                    decoration: InputDecoration(
                      hintText: 'Search internships...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      filled: true,
                      fillColor: AppColors.lavenderBg,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: filtered.isEmpty
                        ? const Center(
                            child: Text(
                              'No internship postings yet.',
                              style: TextStyle(color: AppColors.textMuted),
                            ),
                          )
                        : ListView.separated(
                            itemCount: filtered.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final item = filtered[index];
                              return AppCard(
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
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
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item.title,
                                                style: const TextStyle(
                                                  color: AppColors.textDark,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              Text(
                                                item.company,
                                                style: const TextStyle(
                                                  color: AppColors.textMuted,
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Text('${item.applicantsCount}'),
                                        IconButton(
                                          tooltip: 'Edit Internship',
                                          onPressed: () => Navigator.push<bool>(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  PostInternshipScreen(
                                                    existingInternship: item,
                                                  ),
                                            ),
                                          ),
                                          icon: const Icon(
                                            Icons.edit_outlined,
                                            color: AppColors.primary,
                                            size: 20,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    ElevatedButton(
                                      onPressed: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => ApplicantsListScreen(
                                            internshipId: item.id,
                                            internshipTitle: item.title,
                                          ),
                                        ),
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        minimumSize: const Size(
                                          double.infinity,
                                          42,
                                        ),
                                      ),
                                      child: const Text('View Applicants'),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
