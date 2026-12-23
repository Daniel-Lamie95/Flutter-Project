import 'package:flutter/material.dart';

import '../../core/models/company_data.dart';
import '../../core/services/internship_service.dart';
import '../../core/theme/app_theme.dart';
import 'internship_posted_screen.dart';

class PostInternshipScreen extends StatefulWidget {
  final VoidCallback? onPublished;
  final CompanyInternship? existingInternship;
  final String companyName;

  const PostInternshipScreen({
    super.key,
    this.onPublished,
    this.existingInternship,
    this.companyName = 'Google',
  });

  @override
  State<PostInternshipScreen> createState() => _PostInternshipScreenState();
}

class _PostInternshipScreenState extends State<PostInternshipScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _titleController = TextEditingController(
    text: widget.existingInternship?.title ?? '',
  );
  late final _locationController = TextEditingController(
    text: widget.existingInternship?.location ?? '',
  );
  late final _fieldController = TextEditingController(
    text: widget.existingInternship?.field ?? '',
  );
  late final _descriptionController = TextEditingController(
    text: widget.existingInternship?.description ?? '',
  );
  late String _duration = widget.existingInternship?.duration ?? '3 Months';
  bool _isLoading = false;

  bool get _isEditing => widget.existingInternship != null;

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _fieldController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _publish() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isLoading = true);
    final title = _titleController.text.trim();
    final location = _locationController.text.trim().isEmpty
        ? 'Remote'
        : _locationController.text.trim();
    final field = _fieldController.text.trim().isEmpty
        ? 'Software Engineering'
        : _fieldController.text.trim();
    final description = _descriptionController.text.trim();

    if (_isEditing) {
      setState(() => _isLoading = true);
      final item = widget.existingInternship!;
      item.title = title;
      item.duration = _duration;
      item.location = location;
      item.field = field;
      item.description = description;
      if (item.id != null) {
        try {
          await InternshipService().updateInternship(
            internshipId: item.id!,
            title: title,
            duration: _duration,
            location: location,
            field: field,
            description: description,
          );
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text('Error updating: $e'),
                  backgroundColor: AppColors.error),
            );
          }
        }
      }
      if (!mounted) return;
      setState(() => _isLoading = false);
      Navigator.pop(context, true);
      return;
    }

    setState(() => _isLoading = true);
    String? createdId;
    try {
      createdId = await InternshipService().postInternship(
        title: title,
        company: widget.companyName,
        duration: _duration,
        location: location,
        field: field,
        description: description,
      );
    } catch (_) {}

    try {
      final service = InternshipService();
      if (_isEditing) {
        final item = widget.existingInternship!;
        if (item.id.isEmpty) {
          throw StateError(
            'This internship cannot be edited because it has no ID.',
          );
        }
        await service.updateInternship(
          internshipId: item.id,
          title: title,
          duration: _duration,
          location: location,
          field: field,
          description: description,
        );
        item.title = title;
        item.duration = _duration;
        item.location = location;
        item.field = field;
        item.description = description;
        if (mounted) Navigator.pop(context, true);
        return;
      }

      await service.postInternship(
        title: title,
        duration: _duration,
        location: location,
        field: field,
        description: description,
        qualifications: const ["Currently pursuing a Bachelor's degree"],
        skills: const ['Strong fundamentals in the field'],
      );
      if (!mounted) return;
      _titleController.clear();
      _locationController.clear();
      _fieldController.clear();
      _descriptionController.clear();
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => InternshipPostedScreen(onDone: widget.onPublished),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      final message = error.toString().replaceFirst('Bad state: ', '');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _closeInternship() async {
    final item = widget.existingInternship;
    if (item == null) return;
    setState(() => _isLoading = true);
    item.status = 'closed';
    if (item.id != null) {
      try {
        await InternshipService().closeInternship(item.id!);
      } catch (_) {}
    }
    if (!mounted) return;
    setState(() => _isLoading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Internship closed (applications preserved).'),
        backgroundColor: AppColors.primary,
      ),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final content = SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (_isEditing)
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 20,
                    ),
                  ),
                Text(
                  _isEditing ? 'Edit Internship' : 'Post Internship',
                  style: const TextStyle(
                    color: AppColors.textDark,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 22),
              decoration: BoxDecoration(
                color: AppColors.lavenderBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.image_outlined,
                    color: AppColors.primary,
                    size: 30,
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Add Internship Image',
                    style: TextStyle(
                      color: AppColors.textDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Optional',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                hintText: 'e.g. Software Engineering Intern',
                prefixIcon: Icon(Icons.work_outline_rounded),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter a title' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue:
                  const ['2 Months', '3 Months', '6 Months'].contains(_duration)
                  ? _duration
                  : '3 Months',
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.access_time_rounded),
              ),
              items: const [
                '2 Months',
                '3 Months',
                '6 Months',
              ].map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
              onChanged: (val) => setState(() => _duration = val ?? '3 Months'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(
                hintText: 'Remote, On-site or Hybrid',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _fieldController,
              decoration: const InputDecoration(
                hintText: 'Field / Industry (e.g. Software Engineering)',
                prefixIcon: Icon(Icons.business_center_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Tell us more about the internship...',
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isLoading ? null : _publish,
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(_isEditing ? 'Save Changes' : 'Publish Internship'),
            ),
            if (_isEditing && widget.existingInternship?.status != 'closed') ...[
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _closeInternship,
                icon: const Icon(Icons.lock_outline_rounded),
                label: const Text('Close Internship'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  backgroundColor: AppColors.error,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],
            if (!_isEditing) ...[
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Internship saved as draft!'),
                      backgroundColor: AppColors.primary,
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  backgroundColor: AppColors.lavenderBg,
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary, width: 1.2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Save as Draft',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ],
        ),
      ),
    );

    if (_isEditing) {
      return Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(child: content),
      );
    }
    return content;
  }
}
