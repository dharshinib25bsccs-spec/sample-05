import 'package:material_ui/material_ui.dart';

import '../models/intern_hunt_models.dart';
import '../providers/app_state.dart';

/// Opens the interactive "Share Your Experience" modal dialog.
Future<void> showShareExperienceModal(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (_) => const _ShareExperienceDialog(),
  );
}

class _ShareExperienceDialog extends StatefulWidget {
  const _ShareExperienceDialog();

  @override
  State<_ShareExperienceDialog> createState() => _ShareExperienceDialogState();
}

class _ShareExperienceDialogState extends State<_ShareExperienceDialog> {
  final _formKey = GlobalKey<FormState>();
  final _organizationController = TextEditingController();
  final _roleController = TextEditingController();
  final _durationController = TextEditingController();
  final _titleController = TextEditingController();
  final _prosController = TextEditingController();
  final _consController = TextEditingController();
  int _rating = 5;

  @override
  void dispose() {
    _organizationController.dispose();
    _roleController.dispose();
    _durationController.dispose();
    _titleController.dispose();
    _prosController.dispose();
    _consController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final appState = AppStateScope.of(context);
    final orgName = _organizationController.text.trim();
    final role = _roleController.text.trim();
    final duration = _durationController.text.trim();
    final pros = _prosController.text.trim();
    final cons = _consController.text.trim();
    final today = DateTime.now().toIso8601String().split('T').first;

    final matchedInternship = appState.internships
        .where((i) => i.organization.toLowerCase() == orgName.toLowerCase())
        .firstOrNull;

    final newReview = InternReview(
      id: 'rev-${DateTime.now().millisecondsSinceEpoch}',
      internshipId: matchedInternship?.id ?? '',
      organization: orgName,
      reviewerName: appState.profile.fullName,
      role: role,
      rating: _rating.toDouble(),
      title: _titleController.text.trim(),
      comment: 'Duration: $duration\nPros: $pros\nCons: $cons',
      date: today,
    );

    appState.addReview(newReview);
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Thanks for sharing your verified intern experience!'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String? _required(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AlertDialog(
      title: const Text('Share Your Experience'),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Overall Rating', style: textTheme.labelLarge),
                const SizedBox(height: 6),
                Row(
                  children: List.generate(5, (index) {
                    final star = index + 1;
                    return IconButton(
                      onPressed: () => setState(() => _rating = star),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                      icon: Icon(
                        star <= _rating ? Icons.star_rounded : Icons.star_border_rounded,
                        color: const Color(0xFFF59E0B),
                        size: 28,
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _organizationController,
                  decoration: const InputDecoration(
                    labelText: 'Organization',
                    hintText: 'e.g. Vertex Cloud Systems',
                  ),
                  validator: (v) => _required(v, 'Organization'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _roleController,
                  decoration: const InputDecoration(
                    labelText: 'Role Taken',
                    hintText: 'e.g. Frontend Engineering Intern',
                  ),
                  validator: (v) => _required(v, 'Role'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _durationController,
                  decoration: const InputDecoration(
                    labelText: 'Duration',
                    hintText: 'e.g. 3 months',
                  ),
                  validator: (v) => _required(v, 'Duration'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Headline',
                    hintText: 'Summarize your experience',
                  ),
                  validator: (v) => _required(v, 'Headline'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _prosController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Pros',
                    hintText: 'What did you enjoy or learn?',
                  ),
                  validator: (v) => _required(v, 'Pros'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _consController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Cons',
                    hintText: 'What could be improved?',
                  ),
                  validator: (v) => _required(v, 'Cons'),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Submit Review'),
        ),
      ],
    );
  }
}
