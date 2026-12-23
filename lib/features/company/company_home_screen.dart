import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/auth_service.dart';
import '../../core/widgets/app_card.dart';
import 'company_applications_screen.dart';
import 'edit_company_profile_screen.dart';
import 'post_internship_screen.dart';

class CompanyHomeScreen extends StatefulWidget {
  final String companyName;
  final String location;

  const CompanyHomeScreen({
    super.key,
    this.companyName = 'Google',
    this.location = 'Mountain View, CA, USA',
  });

  @override
  State<CompanyHomeScreen> createState() => _CompanyHomeScreenState();
}

class _CompanyHomeScreenState extends State<CompanyHomeScreen> {
  int _currentTab = 0;
  late String _companyName = widget.companyName;
  late String _location = widget.location;
  String _tagline = 'Innovating for a better tomorrow';
  String _email = 'google@company.com';
  String _phone = '+1 (650) 253-0000';
  String _linkedin = 'linkedin.com/company/google';
  String _website = 'www.google.com';

  Future<void> _editProfile() async {
    final result = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(
        builder: (_) => EditCompanyProfileScreen(
          companyName: _companyName,
          email: _email,
          location: _location,
          phone: _phone,
          linkedin: _linkedin,
        ),
      ),
    );
    if (result != null) {
      setState(() {
        _companyName = result['companyName'] ?? _companyName;
        _email = result['email'] ?? _email;
        _location = result['location'] ?? _location;
        _phone = result['phone'] ?? _phone;
        _linkedin = result['linkedin'] ?? _linkedin;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      _buildHomeBody(),
      const CompanyApplicationsScreen(),
      PostInternshipScreen(
        onPublished: () => setState(() => _currentTab = 1),
      ),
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
        onTap: (index) => setState(() => _currentTab = index),
        backgroundColor: AppColors.white,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textMuted,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people_outline_rounded),
            label: 'Applications',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_box_outlined),
            label: 'Post Internship',
          ),
        ],
      ),
    );
  }

  Widget _buildHomeBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Image.asset('Skills/logo.png', width: 32, height: 32),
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
                onPressed: () {},
                icon: const Icon(Icons.notifications_none_rounded, size: 26),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Company Profile Card
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(
                        'Skills/google_logo.jpg',
                        width: 54,
                        height: 54,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                _companyName,
                                style: const TextStyle(
                                  color: AppColors.textDark,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(Icons.verified_rounded,
                                  color: AppColors.primary, size: 18),
                            ],
                          ),
                          Text(
                            _tagline,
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
                const SizedBox(height: 16),
                _infoRow(Icons.mail_outline_rounded, _email),
                _infoRow(Icons.location_on_outlined, _location),
                _infoRow(Icons.phone_outlined, _phone),
                _infoRow(Icons.link_rounded, _linkedin),
                _infoRow(Icons.language_rounded, _website),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: _editProfile,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit Profile'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 44),
                    foregroundColor: AppColors.textDark,
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Stats Row
          Row(
            children: [
              Expanded(
                child: _statCard(
                    Icons.work_outline_rounded, '3', 'Total\nInternships'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _statCard(
                    Icons.people_outline_rounded, '124', 'Applications'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _statCard(Icons.check_rounded, '2', 'Active\nInternships',
                    iconColor: Colors.green),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Post Internship CTA
          ElevatedButton(
            onPressed: () => setState(() => _currentTab = 2),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_circle_outline_rounded, size: 20),
                    SizedBox(width: 8),
                    Text('Post Internship'),
                  ],
                ),
                SizedBox(height: 2),
                Text(
                  'Create a new internship opportunity',
                  style: TextStyle(fontSize: 11.5, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () async {
              await AuthService().signOut();
              if (!context.mounted) return;
              Navigator.pushNamedAndRemoveUntil(context, '/', (r) => false);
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
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 17, color: AppColors.textMuted),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: AppColors.textDark, fontSize: 13.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(IconData icon, String value, String label,
      {Color iconColor = AppColors.primary}) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textDark,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}
