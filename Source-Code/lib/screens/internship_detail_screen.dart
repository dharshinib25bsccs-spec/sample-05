import 'package:material_ui/material_ui.dart';

import '../models/intern_hunt_models.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

/// Dedicated detail page for an individual internship listing.
///
/// Displays the full role description, responsibilities, required vs.
/// nice-to-have skills, perks, application deadline, and organization overview.
class InternshipDetailScreen extends StatelessWidget {
  const InternshipDetailScreen({
    super.key,
    required this.internship,
  });

  final Internship internship;

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final isSaved = appState.isSaved(internship.id);
    final hasApplied = appState.hasApplied(internship.id);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    final orgReviews = appState.reviews
        .where((r) => r.organization == internship.organization)
        .toList(growable: false);
    final avgRating = orgReviews.isEmpty
        ? null
        : orgReviews.map((r) => r.rating).reduce((a, b) => a + b) /
            orgReviews.length;

    final requiredSkills = internship.skills.take(3).toList(growable: false);
    final niceToHaveSkills = internship.skills.skip(3).toList(growable: false);

    final responsibilities = _buildResponsibilities(internship);
    final perks = _buildPerks(internship);

    return Scaffold(
      appBar: AppBar(
        title: Text(internship.organization),
        actions: [
          IconButton(
            onPressed: () => appState.toggleSaved(internship.id),
            tooltip: isSaved ? 'Remove bookmark' : 'Save internship',
            icon: Icon(
              isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: isSaved ? colorScheme.secondary : null,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              internship.organization,
                              style: textTheme.labelLarge?.copyWith(
                                color: colorScheme.secondary,
                              ),
                            ),
                            if (internship.isVerified)
                              const Icon(
                                Icons.verified_rounded,
                                size: 17,
                                color: AppTheme.accentEmerald,
                              ),
                            Chip(
                              label: Text(internship.orgType.label),
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(internship.title, style: textTheme.headlineMedium),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 16,
                          runSpacing: 10,
                          children: [
                            _InfoPill(
                              icon: Icons.location_on_outlined,
                              label: '${internship.location} · ${internship.workMode.label}',
                            ),
                            _InfoPill(
                              icon: Icons.schedule_outlined,
                              label: internship.duration,
                            ),
                            _InfoPill(
                              icon: Icons.payments_outlined,
                              label: internship.stipend,
                            ),
                            _InfoPill(
                              icon: Icons.event_outlined,
                              label: 'Apply by ${internship.deadline}',
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Wrap(
                          spacing: 12,
                          runSpacing: 10,
                          children: [
                            FilledButton.icon(
                              onPressed: hasApplied
                                  ? null
                                  : () {
                                      appState.submitOneTapApplication(internship.id);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Applied to ${internship.title} at ${internship.organization}',
                                          ),
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    },
                              icon: Icon(
                                hasApplied
                                    ? Icons.check_circle_outline
                                    : Icons.bolt_rounded,
                              ),
                              label: Text(hasApplied ? 'Applied' : 'One-Tap Apply'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => appState.toggleSaved(internship.id),
                              icon: Icon(
                                isSaved
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_border_rounded,
                              ),
                              label: Text(isSaved ? 'Saved' : 'Save for later'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Role Description
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Role Description', style: textTheme.titleLarge),
                        const SizedBox(height: 10),
                        Text(internship.description, style: textTheme.bodyLarge),
                        const SizedBox(height: 20),
                        Text('Responsibilities', style: textTheme.titleLarge),
                        const SizedBox(height: 10),
                        ...responsibilities.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 18,
                                  color: colorScheme.secondary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(child: Text(item, style: textTheme.bodyLarge)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Required vs Nice-to-Have Skills
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Required Skills', style: textTheme.titleLarge),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: requiredSkills
                              .map((s) => Chip(label: Text(s)))
                              .toList(),
                        ),
                        const SizedBox(height: 18),
                        Text('Nice-to-Have Skills', style: textTheme.titleLarge),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: (niceToHaveSkills.isEmpty
                                  ? const ['Strong communication', 'Curiosity to learn']
                                  : niceToHaveSkills)
                              .map(
                                (s) => Chip(
                                  label: Text(s),
                                  backgroundColor: colorScheme.surfaceContainerHighest,
                                  side: BorderSide(color: colorScheme.outline),
                                  labelStyle: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Perks & Benefits
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Perks & Benefits', style: textTheme.titleLarge),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: perks
                              .map(
                                (perk) => _InfoPill(
                                  icon: Icons.star_outline_rounded,
                                  label: perk,
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Organization Overview
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Organization Overview', style: textTheme.titleLarge),
                        const SizedBox(height: 8),
                        Text(
                          '${internship.organization} is a verified ${internship.orgType.label.toLowerCase()} offering structured mentorship, real-world project ownership, and career-focused internship experiences based out of ${internship.location}.',
                          style: textTheme.bodyLarge,
                        ),
                        if (avgRating != null) ...[
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 18,
                                color: Color(0xFFF59E0B),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${avgRating.toStringAsFixed(1)} / 5.0 from ${orgReviews.length} verified ${orgReviews.length == 1 ? 'review' : 'reviews'}',
                                style: textTheme.labelLarge,
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<String> _buildResponsibilities(Internship item) {
    return [
      'Collaborate with mentors and teammates to deliver core ${item.title.toLowerCase()} milestones.',
      'Document progress clearly, participate in weekly check-ins, and iterate on feedback.',
      'Contribute to practical workflows using ${item.skills.take(2).join(' and ')}.',
      'Present a final summary of impact and key learnings at the end of the ${item.duration} term.',
    ];
  }

  List<String> _buildPerks(Internship item) {
    return [
      'Certificate of completion',
      '1-on-1 mentorship',
      'Letter of recommendation',
      if (item.workMode == WorkMode.remote) 'Flexible remote hours',
      if (item.orgType != OrganizationType.ngo) 'Pre-placement offer opportunity',
    ];
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colorScheme.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: colorScheme.secondary),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
