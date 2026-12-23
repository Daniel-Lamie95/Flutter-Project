import 'package:flutter/material.dart';

import '../../core/models/student_data.dart';
import '../../core/models/internship.dart';
import '../../core/services/internship_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import 'internship_details_screen.dart';

class InternshipsScreen extends StatefulWidget {
  const InternshipsScreen({super.key});

  @override
  State<InternshipsScreen> createState() => _InternshipsScreenState();
}

class _InternshipsScreenState extends State<InternshipsScreen> {
  final _service = InternshipService();
  String _selectedFilter = 'All';
  bool _showSearch = false;
  String _searchQuery = '';

  List<InternshipItem> _filteredInternships(List<InternshipItem> available) {
    final filtered = available.where((i) {
      if (i.isApplied) return false;
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return i.title.toLowerCase().contains(q) ||
          i.company.toLowerCase().contains(q) ||
          i.location.toLowerCase().contains(q);
    });
    if (_selectedFilter == 'All') return filtered.toList();
    if (_selectedFilter == 'Saved') {
      return filtered.where((i) => i.isSaved).toList();
    }
    return filtered.where((i) => i.type == _selectedFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: studentDataVersion,
      builder: (context, _, _) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Internships',
                      style: TextStyle(
                        color: AppColors.textDark,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          _showSearch = !_showSearch;
                          if (!_showSearch) _searchQuery = '';
                        });
                      },
                      icon: Icon(
                        _showSearch
                            ? Icons.close_rounded
                            : Icons.search_rounded,
                        size: 26,
                      ),
                    ),
                  ],
                ),
                const Text(
                  'Find the perfect opportunity',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 14),
                ),
                if (_showSearch) ...[
                  const SizedBox(height: 12),
                  TextField(
                    autofocus: true,
                    onChanged: (val) => setState(() => _searchQuery = val),
                    decoration: InputDecoration(
                      hintText: 'Search internships, companies...',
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
                ],
                const SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final filter in [
                        'All',
                        'Remote',
                        'On-site',
                        'Saved',
                      ]) ...[
                        ChoiceChip(
                          label: Text(filter),
                          selected: _selectedFilter == filter,
                          selectedColor: AppColors.primary,
                          backgroundColor: AppColors.lavenderBg,
                          labelStyle: TextStyle(
                            color: _selectedFilter == filter
                                ? AppColors.white
                                : AppColors.textDark,
                            fontWeight: FontWeight.w600,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide.none,
                          ),
                          onSelected: (_) =>
                              setState(() => _selectedFilter = filter),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: StreamBuilder<List<Internship>>(
                    stream: _service.streamInternships(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(
                          child: Text(
                            'Could not load internships: ${snapshot.error}',
                          ),
                        );
                      }
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final internships = snapshot.data!.map((internship) {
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
                          requirements: requirements.isEmpty
                              ? const ['Currently enrolled in a relevant field']
                              : requirements,
                        );
                      }).toList();
                      final filtered = _filteredInternships(internships);
                      if (filtered.isEmpty) {
                        return const Center(
                          child: Text(
                            'No internships match your filters.',
                            style: TextStyle(color: AppColors.textMuted),
                          ),
                        );
                      }
                      return ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 14),
                        itemBuilder: (context, index) =>
                            _buildCard(filtered[index]),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCard(InternshipItem item) {
    return AppCard(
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
                      item.title,
                      style: const TextStyle(
                        color: AppColors.textDark,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      item.company,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {
                  setState(() => item.isSaved = !item.isSaved);
                  notifyStudentDataChanged();
                },
                icon: Icon(
                  item.isSaved
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: item.isSaved ? AppColors.primary : AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 16,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          item.location,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 15,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          item.term,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => InternshipDetailsScreen(internship: item),
                    ),
                  );
                  if (mounted) setState(() {});
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(86, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                ),
                child: const Text('Apply', style: TextStyle(fontSize: 13.5)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
