import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import 'edit_student_profile_screen.dart';

class StudentProfileScreen extends StatefulWidget {
  final String studentName;

  const StudentProfileScreen({super.key, this.studentName = 'Mina'});

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
  
  late String _fullName = widget.studentName;
  String _email = 'mina@example.com';
  String _phone = '+20 010 1234 5678';
  String _university = 'AASTMT';
  String _major = 'Computer Science';
  String _location = 'Cairo, Egypt';
  String? _cvName = 'Mina_CV.pdf';
  final List<String> _skills = [
    'Python',
    'C++',
    'React',
    'Flutter',
    'DSA',
    'Problem Solving',
  ];

  Future<void> _editDetails() async {
    final result = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(
        builder: (_) => EditStudentProfileScreen(
          fullName: _fullName,
          university: _university,
          major: _major,
          location: _location,
        ),
      ),
    );
    if (result != null) {
      setState(() {
        _fullName = result['fullName'] ?? _fullName;
        _university = result['university'] ?? _university;
        _major = result['major'] ?? _major;
        _location = result['location'] ?? _location;
      });
    }
  }

  void _addSkill() {
    final skillCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Skill'),
        content: TextField(
          controller: skillCtrl,
          decoration: const InputDecoration(hintText: 'e.g. Firebase'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (skillCtrl.text.trim().isNotEmpty) {
                setState(() => _skills.add(skillCtrl.text.trim()));
              }
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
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
                  icon: const Icon(Icons.notifications_none_rounded, size: 26),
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
              'Manage your personal information',
              style: TextStyle(color: AppColors.textMuted, fontSize: 14),
            ),
            const SizedBox(height: 16),

            // Header Card
            AppCard(
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundImage: AssetImage('Skills/student_pfp.jpg'),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _fullName,
                          style: const TextStyle(
                            color: AppColors.textDark,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(_email,
                            style: const TextStyle(
                                color: AppColors.textMuted, fontSize: 12.5)),
                        Text(_phone,
                            style: const TextStyle(
                                color: AppColors.textMuted, fontSize: 12.5)),
                      ],
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: _editDetails,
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

            // Personal Details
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
                        'Personal Details',
                        style: TextStyle(
                          color: AppColors.textDark,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _detailRow('Full Name', _fullName),
                  _detailRow('University', _university),
                  _detailRow('Major', _major),
                  _detailRow('Location', _location),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _editDetails,
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Edit Details'),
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

            // My CV / Resume
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.description_rounded,
                          color: AppColors.primary, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'My CV / Resume',
                        style: TextStyle(
                          color: AppColors.textDark,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_cvName != null)
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            'PDF',
                            style: TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_cvName!,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textDark)),
                              const Text('Updated: Dec 1, 2026 • 1.2 MB',
                                  style: TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 12)),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Viewing $_cvName')),
                            );
                          },
                          icon: const Icon(Icons.visibility_outlined,
                              color: AppColors.primary),
                        ),
                        IconButton(
                          onPressed: () => setState(() => _cvName = null),
                          icon: const Icon(Icons.delete_outline_rounded,
                              color: AppColors.error),
                        ),
                      ],
                    )
                  else
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'No CV uploaded yet. Upload your CV to attach it when applying.',
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                    ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() => _cvName = 'Mina_Updated_CV.pdf');
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('CV uploaded! It will be attached to applications.'),
                          backgroundColor: AppColors.primary,
                        ),
                      );
                    },
                    icon: const Icon(Icons.cloud_upload_outlined),
                    label: Text(_cvName == null ? 'Upload CV' : 'Replace CV'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 44),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Skills
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.star_rounded,
                              color: AppColors.primary, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Skills',
                            style: TextStyle(
                              color: AppColors.textDark,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      TextButton.icon(
                        onPressed: _addSkill,
                        icon: const Icon(Icons.edit_outlined, size: 16),
                        label: const Text('Edit'),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: _skills
                        .map(
                          (s) => Chip(
                            label: Text(s, style: const TextStyle(fontSize: 12.5)),
                            backgroundColor: AppColors.lavenderBg,
                            side: BorderSide.none,
                            onDeleted: () => setState(() => _skills.remove(s)),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Profile changes saved!'),
                    backgroundColor: AppColors.primary,
                  ),
                );
              },
              icon: const Icon(Icons.check_rounded),
              label: const Text('Save Changes'),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () {
                FirebaseAuth.instance.signOut();
                Navigator.pushReplacementNamed(context, '/login');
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
              style: const TextStyle(color: AppColors.textMuted, fontSize: 13.5)),
          Text(value,
              style: const TextStyle(
                  color: AppColors.textDark,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
