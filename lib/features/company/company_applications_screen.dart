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
                          child: const Icon(Icons.people_rounded,
                              color: AppColors.primary, size: 26),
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
                                  color: AppColors.textMuted, fontSize: 13),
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
                    child: ListView.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final item = filtered[index];
                        final isClosed = item.status == 'closed';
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                item.title,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  color: AppColors.textDark,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                            if (isClosed) ...[
                                              const SizedBox(width: 6),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 7,
                                                        vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: AppColors.error
                                                      .withValues(alpha: 0.12),
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                                child: const Text(
                                                  'Closed',
                                                  style: TextStyle(
                                                    color: AppColors.error,
                                                    fontSize: 10.5,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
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
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: AppColors.lavenderBg,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      '${item.applicantsCount} Applicants',
                                      style: const TextStyle(
                                        color: AppColors.primary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Edit Internship',
                                    onPressed: () async {
                                      final updated =
                                          await Navigator.push<bool>(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => PostInternshipScreen(
                                            existingInternship: item,
                                          ),
                                        ),
                                      );
                                      if (updated == true && mounted) {
                                        setState(() {});
                                      }
                                    },
                                    icon: const Icon(Icons.edit_outlined,
                                        color: AppColors.primary, size: 20),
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
                                        internshipId: item.id,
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
