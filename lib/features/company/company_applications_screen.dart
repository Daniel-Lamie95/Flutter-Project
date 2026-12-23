import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../core/models/company_data.dart';
import '../../core/models/internship.dart';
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
      stream: InternshipService().streamCompanyInternships(),
      builder: (context, internSnap) {
        final firestoreInternships = (internSnap.data?.docs ?? []).map((doc) {
          final d = doc.data();
          return CompanyInternship(
            id: doc.id,
            title: (d['title'] ?? 'Internship').toString(),
            company: (d['company'] ?? 'Company').toString(),
            logoAsset: 'Skills/google_logo.jpg',
            duration: (d['duration'] ?? '3 Months').toString(),
            location: (d['location'] ?? 'Remote').toString(),
            field: (d['field'] ?? 'Software Engineering').toString(),
            description: (d['description'] ?? '').toString(),
            status: (d['status'] ?? 'open').toString(),
            applicantsCount: 0,
          );
        }).toList();

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: InternshipService().streamAllApplications(),
          builder: (context, appSnap) {
            final appDocs = appSnap.data?.docs ?? [];
            for (final item in firestoreInternships) {
              item.applicantsCount = appDocs
                  .where((a) => a.data()['internshipId'] == item.id)
                  .length;
            }

            final allInternships = firestoreInternships.isNotEmpty
                ? firestoreInternships
                : mockCompanyInternships;
            final totalApplications = firestoreInternships.isNotEmpty
                ? firestoreInternships.fold<int>(
                    0, (sum, i) => sum + i.applicantsCount)
                : mockCompanyInternships.fold<int>(
                    0, (sum, i) => sum + i.applicantsCount);

            final filtered = _searchQuery.isEmpty
                ? allInternships
                : allInternships
                    .where((i) =>
                        i.title
                            .toLowerCase()
                            .contains(_searchQuery.toLowerCase()) ||
                        i.company
                            .toLowerCase()
                            .contains(_searchQuery.toLowerCase()))
                    .toList();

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

          // Total Applications Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.lavenderBg,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.people_rounded,
                    color: AppColors.primary,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '124',
                      style: TextStyle(
                        color: AppColors.textDark,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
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
                    onChanged: (val) => setState(() => _searchQuery = val),
                    decoration: InputDecoration(
                      hintText: 'Search internships...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      filled: true,
                      fillColor: AppColors.lavenderBg,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

          Expanded(
            child: StreamBuilder<List<Internship>>(
              stream: _service.streamCompanyInternships(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Could not load postings: ${snapshot.error}'),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                var items = snapshot.data!.map((internship) {
                  return CompanyInternship(
                    id: internship.id,
                    title: internship.title.isEmpty
                        ? 'Internship'
                        : internship.title,
                    company: internship.company.isEmpty
                        ? 'Company'
                        : internship.company,
                    logoAsset: 'Skills/google_logo.jpg',
                    duration: internship.duration.isEmpty
                        ? '3 Months'
                        : internship.duration,
                    location: internship.location.isEmpty
                        ? 'Remote'
                        : internship.location,
                    field: internship.field,
                    description: internship.description,
                    applicantsCount: 0,
                  );
                }).toList();
                if (_searchQuery.isNotEmpty) {
                  final q = _searchQuery.toLowerCase();
                  items = items
                      .where(
                        (i) =>
                            i.title.toLowerCase().contains(q) ||
                            i.company.toLowerCase().contains(q),
                      )
                      .toList();
                }
                if (items.isEmpty) {
                  return const Center(
                    child: Text(
                      'No internship postings yet.',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  );
                }
                return ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return AppCard(
                      child: Column(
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
                              IconButton(
                                tooltip: 'Edit Internship',
                                onPressed: () async {
                                  final updated = await Navigator.push<bool>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => PostInternshipScreen(
                                        existingInternship: item,
                                      ),
                                    ),
                                  );
                                  if (updated == true) setState(() {});
                                },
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
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ApplicantsListScreen(
                                    internshipTitle: item.title,
                                  ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 42),
                            ),
                            child: const Text('View Applicants →'),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
