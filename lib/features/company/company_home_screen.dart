import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/company_service.dart';
import '../../core/services/internship_service.dart';
import '../../core/theme/app_theme.dart';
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
  String _tagline = '';
  String _email = '';
  String _phone = '';
  String _linkedin = '';
  String _website = '';

  @override
  void initState() {
    super.initState();
    _loadCompanyProfile();
  }

  Future<void> _loadCompanyProfile() async {
    try {
      final data = await CompanyService().getCompanyProfile();
      if (data == null || !mounted) return;
      setState(() {
        if ((data['companyName'] ?? '').toString().isNotEmpty) {
          _companyName = data['companyName'].toString();
        }
        if ((data['email'] ?? '').toString().isNotEmpty) {
          _email = data['email'].toString();
        }
        if ((data['location'] ?? '').toString().isNotEmpty) {
          _location = data['location'].toString();
        }
        if ((data['phone'] ?? '').toString().isNotEmpty) {
          _phone = data['phone'].toString();
        }
        if ((data['linkedin'] ?? '').toString().isNotEmpty) {
          _linkedin = data['linkedin'].toString();
        }
        if ((data['tagline'] ?? '').toString().isNotEmpty) {
          _tagline = data['tagline'].toString();
        }
        if ((data['website'] ?? '').toString().isNotEmpty) {
          _website = data['website'].toString();
        }
      });
    } catch (_) {}
  }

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
      final updatedName = result['companyName'] ?? _companyName;
      final updatedEmail = result['email'] ?? _email;
      final updatedLocation = result['location'] ?? _location;
      final updatedPhone = result['phone'] ?? _phone;
      final updatedLinkedin = result['linkedin'] ?? _linkedin;

      setState(() {
        _companyName = updatedName;
        _email = updatedEmail;
        _location = updatedLocation;
        _phone = updatedPhone;
        _linkedin = updatedLinkedin;
      });

      try {
        await CompanyService().updateCompanyProfile(
          companyName: updatedName,
          email: updatedEmail,
          location: updatedLocation,
          phone: updatedPhone,
          linkedin: updatedLinkedin,
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Company profile saved to Firestore!'),
            backgroundColor: AppColors.primary,
          ),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not save profile: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      _buildHomeBody(),
      const CompanyApplicationsScreen(),
      PostInternshipScreen(
        companyName: _companyName,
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
                              Flexible(
                                child: Text(
                                  _companyName,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.textDark,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(Icons.verified_rounded,
                                  color: AppColors.primary, size: 18),
                            ],
                          ),
                          if (_tagline.isNotEmpty)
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
                if (_email.isNotEmpty) _infoRow(Icons.mail_outline_rounded, _email),
                if (_location.isNotEmpty) _infoRow(Icons.location_on_outlined, _location),
                if (_phone.isNotEmpty) _infoRow(Icons.phone_outlined, _phone),
                if (_linkedin.isNotEmpty) _infoRow(Icons.link_rounded, _linkedin),
                if (_website.isNotEmpty) _infoRow(Icons.language_rounded, _website),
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

          // Live Stats Row from Firestore
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: InternshipService().streamCompanyInternships(),
            builder: (context, internSnap) {
              final internships = internSnap.data?.docs ?? [];
              final totalInternships = internships.length;
              final activeInternships = internships
                  .where((d) => (d.data()['status'] ?? 'open') != 'closed')
                  .length;
              final internshipIds = internships.map((d) => d.id).toSet();

              return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: InternshipService().streamAllApplications(),
                builder: (context, appSnap) {
                  final apps = appSnap.data?.docs ?? [];
                  final totalApps = apps
                      .where((a) =>
                          internshipIds.contains(a.data()['internshipId']))
                      .length;

                  return Row(
                    children: [
                      Expanded(
                        child: _statCard(Icons.work_outline_rounded,
                            '$totalInternships', 'Total\nInternships'),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _statCard(Icons.people_outline_rounded,
                            '$totalApps', 'Applications'),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _statCard(Icons.check_rounded,
                            '$activeInternships', 'Active\nInternships',
                            iconColor: Colors.green),
                      ),
                    ],
                  );
                },
              );
            },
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
