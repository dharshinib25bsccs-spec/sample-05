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
  final _skillController = TextEditingController();
  List<String> _skills = [];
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
    _skills = List<String>.from(profile.skills);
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
    _skillController.dispose();
    super.dispose();
  }

  void _addSkill([String? preset]) {
    final skill = (preset ?? _skillController.text).trim();
    if (skill.isEmpty) return;
    if (_skills.any((s) => s.toLowerCase() == skill.toLowerCase())) {
      _skillController.clear();
      return;
    }
    setState(() {
      _skills.add(skill);
      if (preset == null) _skillController.clear();
    });
  }

  void _removeSkill(String skill) {
    setState(() => _skills.remove(skill));
  }

  double _calculateProfileStrength() {
    final checks = [
      _nameController.text.trim().isNotEmpty,
      _emailController.text.trim().contains('@'),
      _collegeController.text.trim().isNotEmpty,
      _degreeController.text.trim().isNotEmpty,
      _gradYearController.text.trim().isNotEmpty,
      _bioController.text.trim().isNotEmpty,
      _portfolioController.text.trim().isNotEmpty,
      _linkedInController.text.trim().isNotEmpty,
      _resumeController.text.trim().isNotEmpty,
      _skills.isNotEmpty,
    ];
    final completed = checks.where((done) => done).length;
    return completed / checks.length;
  }

  String _strengthLabel(int percent) {
    if (percent >= 90) return 'All-star profile — ready for one-tap apply!';
    if (percent >= 70) return 'Strong profile — add a resume link to hit 100%.';
    if (percent >= 40) return 'Good progress — keep adding your details.';
    return 'Getting started — fill in your profile details.';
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
        skills: List<String>.from(_skills),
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

    final strength = _calculateProfileStrength();
    final strengthPercent = (strength * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header summary card + Profile Strength meter
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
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
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Profile Strength', style: textTheme.titleMedium),
                    Text(
                      '$strengthPercent%',
                      style: textTheme.titleMedium?.copyWith(
                        color: colorScheme.secondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: strength,
                    minHeight: 8,
                    backgroundColor: colorScheme.surfaceContainerHighest,
                    color: AppTheme.accentEmerald,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _strengthLabel(strengthPercent),
                  style: textTheme.bodyMedium?.copyWith(fontSize: 13),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Interactive Skills Tag Manager
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Skills Tag Manager', style: textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  'Add or remove technical and soft skills to match relevant internships.',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _skillController,
                        onSubmitted: (_) => _addSkill(),
                        decoration: const InputDecoration(
                          hintText: 'Add a skill (e.g. Python, Leadership)...',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton.icon(
                      onPressed: _addSkill,
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Add'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _skills
                      .map(
                        (skill) => InputChip(
                          label: Text(skill),
                          onDeleted: () => _removeSkill(skill),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 12),
                Text('Quick add:', style: textTheme.labelMedium),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: const [
                    'Communication',
                    'Teamwork',
                    'Problem Solving',
                    'Python',
                    'React',
                    'UI/UX',
                  ]
                      .where((s) => !_skills.contains(s))
                      .map(
                        (preset) => ActionChip(
                          label: Text('+ $preset'),
                          visualDensity: VisualDensity.compact,
                          onPressed: () => _addSkill(preset),
                        ),
                      )
                      .toList(),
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
