import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/internship_service.dart';

class EditCompanyProfileScreen extends StatefulWidget {
  final String companyName;
  final String email;
  final String location;
  final String phone;
  final String linkedin;

  const EditCompanyProfileScreen({
    super.key,
    required this.companyName,
    required this.email,
    required this.location,
    required this.phone,
    required this.linkedin,
  });

  @override
  State<EditCompanyProfileScreen> createState() =>
      _EditCompanyProfileScreenState();
}

class _EditCompanyProfileScreenState extends State<EditCompanyProfileScreen> {
  late final _nameCtrl = TextEditingController(text: widget.companyName);
  late final _emailCtrl = TextEditingController(text: widget.email);
  late final _locationCtrl = TextEditingController(text: widget.location);
  late final _phoneCtrl = TextEditingController(text: widget.phone);
  late final _linkedinCtrl = TextEditingController(text: widget.linkedin);

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _locationCtrl.dispose();
    _phoneCtrl.dispose();
    _linkedinCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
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
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_ios_new_rounded,
                            size: 20),
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        'Edit Company Profile',
                        style: TextStyle(
                          color: AppColors.textDark,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Center(
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Image.asset(
                            'Skills/google_logo.jpg',
                            width: 84,
                            height: 84,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 8),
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
                            minimumSize: const Size(0, 34),
                          ),
                          child: const Text('Change Logo'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _label('Company Name *'),
                  TextField(controller: _nameCtrl),
                  const SizedBox(height: 12),
                  _label('Email *'),
                  TextField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress),
                  const SizedBox(height: 12),
                  _label('Location *'),
                  TextField(controller: _locationCtrl),
                  const SizedBox(height: 12),
                  _label('Phone *'),
                  TextField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone),
                  const SizedBox(height: 12),
                  _label('LinkedIn *'),
                  TextField(controller: _linkedinCtrl),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () async {
                      final updates = {
                        'companyName': _nameCtrl.text.trim(),
                        'email': _emailCtrl.text.trim(),
                        'location': _locationCtrl.text.trim(),
                        'phone': _phoneCtrl.text.trim(),
                        'linkedin': _linkedinCtrl.text.trim(),
                      };
                      try {
                        await InternshipService().updateCompanyProfile(updates);
                        if (!mounted) return;
                        Navigator.pop(context, updates);
                      } catch (error) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Could not save profile: $error')),
                        );
                      }
                    },
                    child: const Text('Save Changes'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.textDark,
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
