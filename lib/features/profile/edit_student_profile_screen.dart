import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/student_service.dart';

class EditStudentProfileScreen extends StatefulWidget {
  final String fullName;
  final String university;
  final String major;
  final String location;

  const EditStudentProfileScreen({
    super.key,
    required this.fullName,
    required this.university,
    required this.major,
    required this.location,
  });

  @override
  State<EditStudentProfileScreen> createState() =>
      _EditStudentProfileScreenState();
}

class _EditStudentProfileScreenState extends State<EditStudentProfileScreen> {
  late final _nameCtrl = TextEditingController(text: widget.fullName);
  late final _locationCtrl = TextEditingController(text: widget.location);
  late String _university = widget.university;
  late String _major = widget.major;
  bool _isSaving = false;

  final _universities = const ['AASTMT', 'Cairo University', 'AUC', 'GUC'];
  final _majors = const [
    'Computer Science',
    'Software Engineering',
    'Data Science',
    'Business',
  ];

  Future<void> _saveProfile() async {
    setState(() => _isSaving = true);

    try {
      final name = _nameCtrl.text.trim();
      final location = _locationCtrl.text.trim();

      await StudentService().updateStudentProfile(
        name: name,
        university: _university,
        major: _major,
        location: location,
      );

      if (!mounted) return;
      Navigator.pop(context, {
        'fullName': name,
        'university': _university,
        'major': _major,
        'location': location,
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save profile: $error')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  

  @override
  void dispose() {
    _nameCtrl.dispose();
    _locationCtrl.dispose();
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
                        'Edit Personal Details',
                        style: TextStyle(
                          color: AppColors.textDark,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Column(
                      children: [
                        Stack(
                          children: [
                            const CircleAvatar(
                              radius: 46,
                              backgroundImage:
                                  AssetImage('Skills/student_pfp.jpg'),
                            ),
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: CircleAvatar(
                                radius: 16,
                                backgroundColor: AppColors.primary,
                                child: const Icon(Icons.camera_alt_rounded,
                                    size: 16, color: AppColors.white),
                              ),
                            ),
                          ],
                        ),
                        TextButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Photo updated (mockup)')),
                            );
                          },
                          child: const Text(
                            'Change Photo',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _label('Full Name *'),
                  TextField(controller: _nameCtrl),
                  const SizedBox(height: 14),
                  _label('University *'),
                  DropdownButtonFormField<String>(
                    initialValue: _universities.contains(_university)
                        ? _university
                        : _universities.first,
                    items: _universities
                        .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                        .toList(),
                    onChanged: (val) =>
                        setState(() => _university = val ?? _university),
                  ),
                  const SizedBox(height: 14),
                  _label('Major *'),
                  DropdownButtonFormField<String>(
                    initialValue: _majors.contains(_major)
                        ? _major
                        : _majors.first,
                    items: _majors
                        .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                        .toList(),
                    onChanged: (val) => setState(() => _major = val ?? _major),
                  ),
                  const SizedBox(height: 14),
                  _label('Location *'),
                  TextField(controller: _locationCtrl),
                  const SizedBox(height: 28),
                  ElevatedButton(
                    onPressed: _isSaving ? null : _saveProfile,
                    child: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Save Changes'),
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
