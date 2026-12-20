import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import 'edit_company_profile_screen.dart';

class CompanyProfileScreen extends StatefulWidget {
  final String initialCompanyName;
  final String initialLocation;

  const CompanyProfileScreen({
    super.key,
    this.initialCompanyName = 'TechNova',
    this.initialLocation = 'Cairo, Egypt',
  });

  @override
  State<CompanyProfileScreen> createState() => _CompanyProfileScreenState();
}

class _CompanyProfileScreenState extends State<CompanyProfileScreen> {
  late String _companyName = widget.initialCompanyName;
  String _email = 'technova@example.com';
  late String _location = widget.initialLocation;
  String _phone = '+20 111 222 3333';
  String _linkedin = 'linkedin.com/company/technova';

  Future<void> _openEdit() async {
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
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset('Skills/light_bg.jpg', fit: BoxFit.cover),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Image.asset('Skills/logo.png', width: 30, height: 30),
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
                      icon: const Icon(Icons.notifications_none_rounded,
                          size: 26),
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
                  'Manage your company information',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 14),
                ),
                const SizedBox(height: 16),

                // Header Card
                AppCard(
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 29,
                        backgroundImage: AssetImage('Skills/google_logo.jpg'),
                        backgroundColor: AppColors.white,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _companyName,
                              style: const TextStyle(
                                color: AppColors.textDark,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(_email,
                                style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 12.5)),
                            Text(_phone,
                                style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 12.5)),
                          ],
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: _openEdit,
                        icon: const Icon(Icons.edit_outlined, size: 15),
                        label: const Text('Edit'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.border),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          minimumSize: const Size(0, 34),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Company Details Card
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.person_rounded,
                              color: AppColors.primary, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Company Details',
                            style: TextStyle(
                              color: AppColors.textDark,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _detailRow('Company Name', _companyName),
                      _detailRow('Email', _email),
                      _detailRow('Location', _location),
                      _detailRow('Phone', _phone),
                      _detailRow('LinkedIn', _linkedin),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: _openEdit,
                        icon: const Icon(Icons.edit_outlined, size: 16),
                        label: const Text('Edit Profile'),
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

                // Logo Card
                AppCard(
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          'Skills/google_logo.jpg',
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _companyName,
                          style: const TextStyle(
                            color: AppColors.textDark,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      OutlinedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Logo updated (mockup)')),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textDark,
                          side: const BorderSide(color: AppColors.border),
                          minimumSize: const Size(0, 36),
                        ),
                        child: const Text('Change Logo'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Company profile saved!'),
                        backgroundColor: AppColors.primary,
                      ),
                    );
                  },
                  child: const Text('Save Changes'),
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
          Text(label,
              style:
                  const TextStyle(color: AppColors.textMuted, fontSize: 13.5)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textDark,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
