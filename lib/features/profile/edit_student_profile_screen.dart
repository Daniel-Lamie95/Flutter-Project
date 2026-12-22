import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/services/student_service.dart';
import '../../core/utils/student_photo_provider.dart';

import 'package:path/path.dart' as p;

class EditStudentProfileScreen extends StatefulWidget {
  final String fullName;
  final String university;
  final String major;
  final String location;
  final String? photoUrl;

  const EditStudentProfileScreen({
    super.key,
    required this.fullName,
    required this.university,
    required this.major,
    required this.location,
    required this.photoUrl,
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
  late String? _photoUrl = widget.photoUrl; // Default photo URL
  bool _isSaving = false;
  final ImagePicker picker = ImagePicker();
  String? _pickedPath;

  final _universities = const ['AASTMT', 'Cairo University', 'AUC', 'GUC'];
  final _majors = const [
    'Computer Science',
    'Software Engineering',
    'Data Science',
    'Business',
  ];

  ImageProvider get _avatarImage =>
      studentPhotoProvider(_pickedPath ?? _photoUrl);

  Future<void> _saveProfile() async {
    setState(() => _isSaving = true);

    try {
      final name = _nameCtrl.text.trim();
      final location = _locationCtrl.text.trim();

      if (_pickedPath != null) {
        final dir = await getApplicationDocumentsDirectory();
        final fileName =
            'pfp_${DateTime.now().millisecondsSinceEpoch}${p.extension(_pickedPath!)}';
        final saved = await File(_pickedPath!).copy(p.join(dir.path, fileName));
        _photoUrl = saved.path; // complete full path
      }

      await StudentService().updateStudentProfile(
        name: name,
        university: _university,
        major: _major,
        location: location,
        photoUrl: _photoUrl,
      );

      if (!mounted) return;
      Navigator.pop(context, {
        'fullName': name,
        'university': _university,
        'major': _major,
        'location': location,
        'photoUrl': _photoUrl,
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not save profile: $error')));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        imageQuality: 85,
      );

      if (image == null || !mounted) return;

      setState(() => _pickedPath = image.path);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not select photo: $error')));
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
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 20,
                        ),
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
                            CircleAvatar(
                              radius: 46,
                              backgroundImage: _avatarImage,
                            ),
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: CircleAvatar(
                                radius: 16,
                                backgroundColor: AppColors.primary,
                                child: const Icon(
                                  Icons.camera_alt_rounded,
                                  size: 16,
                                  color: AppColors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        TextButton(
                          onPressed: _isSaving ? null : _pickImage,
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
