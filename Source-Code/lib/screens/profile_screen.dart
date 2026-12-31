import 'package:material_ui/material_ui.dart';

import '../models/intern_hunt_models.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

/// Student Profile page where details are entered once and persisted
/// for one-tap internship applications.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _collegeController = TextEditingController();
  final _degreeController = TextEditingController();
  final _gradYearController = TextEditingController();
  final _bioController = TextEditingController();
  final _portfolioController = TextEditingController();
  final _linkedInController = TextEditingController();
  final _resumeController = TextEditingController();
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final profile = AppStateScope.of(context).profile;
    _nameController.text = profile.fullName;
    _emailController.text = profile.email;
    _collegeController.text = profile.college;
    _degreeController.text = profile.degree;
    _gradYearController.text = profile.graduationYear.toString();
    _bioController.text = profile.bio;
    _portfolioController.text = profile.portfolioUrl ?? '';
    _linkedInController.text = profile.linkedInUrl ?? '';
    _initialized = true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _collegeController.dispose();
    _degreeController.dispose();
    _gradYearController.dispose();
    _bioController.dispose();
    _portfolioController.dispose();
    _linkedInController.dispose();
    _resumeController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final appState = AppStateScope.of(context);
    final current = appState.profile;
    final gradYear = int.tryParse(_gradYearController.text.trim()) ??
        current.graduationYear;

    await appState.updateProfile(
      StudentProfile(
        id: current.id,
        fullName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        college: _collegeController.text.trim(),
        degree: _degreeController.text.trim(),
        graduationYear: gradYear,
        bio: _bioController.text.trim(),
        skills: current.skills,
        preferredLocations: current.preferredLocations,
        preferredRoles: current.preferredRoles,
        portfolioUrl: _portfolioController.text.trim().isEmpty
            ? null
            : _portfolioController.text.trim(),
        linkedInUrl: _linkedInController.text.trim().isEmpty
            ? null
            : _linkedInController.text.trim(),
      ),
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile saved for one-tap applications.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'IH';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final profile = appState.profile;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header summary card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Wrap(
              spacing: 16,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: AppTheme.primaryNavy,
                  child: Text(
                    _initials(profile.fullName),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.accentTealLight,
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(profile.fullName, style: textTheme.headlineSmall),
                    const SizedBox(height: 2),
                    Text(
                      '${profile.degree} · ${profile.college} (${profile.graduationYear})',
                      style: textTheme.bodyMedium,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Editable profile form
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Student Details', style: textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(
                    'Enter your details once and reuse them across every one-tap application.',
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Full name is required' : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email Address',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (v) =>
                        (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _collegeController,
                    decoration: const InputDecoration(
                      labelText: 'University / College',
                      prefixIcon: Icon(Icons.school_outlined),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'University is required' : null,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          controller: _degreeController,
                          decoration: const InputDecoration(
                            labelText: 'Degree / Major',
                          ),
                          validator: (v) =>
                              (v == null || v.trim().isEmpty) ? 'Major is required' : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _gradYearController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Grad Year',
                          ),
                          validator: (v) {
                            final year = int.tryParse(v?.trim() ?? '');
                            if (year == null || year < 2000 || year > 2040) {
                              return 'Invalid year';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _bioController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Short Bio',
                      hintText: 'Highlight your interests, projects, and career goals...',
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text('Links & Resume', style: textTheme.titleLarge),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _portfolioController,
                    decoration: const InputDecoration(
                      labelText: 'Portfolio / GitHub URL',
                      hintText: 'https://github.com/username',
                      prefixIcon: Icon(Icons.code_rounded),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _linkedInController,
                    decoration: const InputDecoration(
                      labelText: 'LinkedIn URL',
                      hintText: 'https://linkedin.com/in/username',
                      prefixIcon: Icon(Icons.link_rounded),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Resume upload / link placeholder
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colorScheme.outline),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.description_outlined,
                              color: colorScheme.secondary,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text('Resume Upload / Link', style: textTheme.titleMedium),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Paste a shareable PDF link or upload your resume (file upload placeholder).',
                          style: textTheme.bodyMedium?.copyWith(fontSize: 13),
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _resumeController,
                          decoration: const InputDecoration(
                            hintText: 'https://drive.google.com/.../resume.pdf',
                            prefixIcon: Icon(Icons.upload_file_rounded),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.icon(
                      onPressed: _saveProfile,
                      icon: const Icon(Icons.save_outlined, size: 18),
                      label: const Text('Save Profile'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
