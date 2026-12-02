import 'package:flutter/material.dart';
import '../../core/models/student_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import 'internship_details_screen.dart';

class InternshipsScreen extends StatefulWidget {
  const InternshipsScreen({super.key});

  @override
  State<InternshipsScreen> createState() => _InternshipsScreenState();
}

class _InternshipsScreenState extends State<InternshipsScreen> {
  String _selectedFilter = 'All';

  List<InternshipItem> get _filteredInternships {
    if (_selectedFilter == 'All') return mockInternships;
    return mockInternships.where((i) => i.type == _selectedFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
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
                  onPressed: () {},
                  icon: const Icon(Icons.search_rounded, size: 26),
                ),
              ],
            ),
            const Text(
              'Find the perfect opportunity',
              style: TextStyle(color: AppColors.textMuted, fontSize: 14),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                for (final filter in ['All', 'Remote', 'On-site']) ...[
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
                    onSelected: (_) => setState(() => _selectedFilter = filter),
                  ),
                  const SizedBox(width: 8),
                ],
                const Spacer(),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.tune_rounded, color: AppColors.textDark),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.separated(
                itemCount: _filteredInternships.length,
                separatorBuilder: (_, _) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final item = _filteredInternships[index];
                  return _buildCard(item);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(InternshipItem item) {
    return AppCard(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => InternshipDetailsScreen(internship: item),
          ),
        );
      },
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.lavenderBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    item.company[0],
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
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
                  onPressed: () => setState(() => item.isSaved = !item.isSaved),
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
                          const Icon(Icons.location_on_outlined,
                              size: 16, color: AppColors.textMuted),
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
                          const Icon(Icons.calendar_today_outlined,
                              size: 15, color: AppColors.textMuted),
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
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            InternshipDetailsScreen(internship: item),
                      ),
                    );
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
