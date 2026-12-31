import 'package:material_ui/material_ui.dart';

import '../models/intern_hunt_models.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/one_tap_apply.dart';
import '../widgets/skill_match_badge.dart';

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
    final application = appState.applicationFor(internship.id);
    final hasApplied = application != null && application.status != ApplicationStatus.saved;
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
                            SkillMatchBadge(requiredSkills: internship.skills),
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
                                  : () => handleOneTapApply(context, internship),
                              icon: Icon(
                                hasApplied
                                    ? Icons.check_circle_outline
                                    : Icons.bolt_rounded,
                              ),
                              label: Text(hasApplied ? 'Applied' : 'One-Tap Apply'),
                            ),
                            if (hasApplied)
                              OutlinedButton.icon(
                                onPressed: () => _showApplicationSnapshot(
                                  context,
                                  application,
                                  appState.profile,
                                ),
                                icon: const Icon(Icons.receipt_long_outlined, size: 18),
                                label: const Text('View Snapshot'),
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
                const SizedBox(height: 16),

                // Verified Intern Experiences
                _VerifiedInternExperiencesSection(
                  reviews: orgReviews,
                  tenureLabel: internship.duration,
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

  void _showApplicationSnapshot(
    BuildContext context,
    InternshipApplication application,
    StudentProfile profile,
  ) {
    final textTheme = Theme.of(context).textTheme;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Submitted Application Snapshot'),
        content: SizedBox(
          width: 440,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${internship.title} · ${internship.organization}',
                  style: textTheme.titleMedium),
              const SizedBox(height: 12),
              _SnapshotRow(label: 'Status', value: application.status.label),
              _SnapshotRow(label: 'Applied Date', value: application.appliedDate),
              _SnapshotRow(label: 'Last Updated', value: application.lastUpdated),
              const Divider(height: 20),
              _SnapshotRow(label: 'Applicant', value: profile.fullName),
              _SnapshotRow(label: 'Email', value: profile.email),
              _SnapshotRow(label: 'College', value: profile.college),
              _SnapshotRow(
                label: 'Degree',
                value: '${profile.degree} (${profile.graduationYear})',
              ),
              if (application.notes != null && application.notes!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text('Notes', style: textTheme.labelMedium),
                const SizedBox(height: 2),
                Text(application.notes!, style: textTheme.bodyMedium),
              ],
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _SnapshotRow extends StatelessWidget {
  const _SnapshotRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: textTheme.labelMedium),
          ),
          Expanded(
            child: Text(value, style: textTheme.bodyMedium),
          ),
        ],
      ),
    );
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

class _VerifiedInternExperiencesSection extends StatelessWidget {
  const _VerifiedInternExperiencesSection({
    required this.reviews,
    required this.tenureLabel,
  });

  final List<InternReview> reviews;
  final String tenureLabel;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.verified_user_rounded,
                  size: 20,
                  color: AppTheme.accentEmerald,
                ),
                const SizedBox(width: 8),
                Text('Verified Intern Experiences', style: textTheme.titleLarge),
              ],
            ),
            const SizedBox(height: 14),
            if (reviews.isEmpty)
              Text(
                'No verified intern reviews yet for this organization.',
                style: textTheme.bodyMedium,
              )
            else
              ...reviews.map(
                (review) => Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colorScheme.outline),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(review.reviewerName, style: textTheme.titleMedium),
                          if (review.isVerified)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.verifiedBadgeBgLight,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFA7F3D0)),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.verified_rounded,
                                    size: 13,
                                    color: AppTheme.verifiedBadgeLight,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Verified Intern',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.verifiedBadgeLight,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${review.role} · Tenure: $tenureLabel · ${review.date}',
                        style: textTheme.bodyMedium?.copyWith(fontSize: 12),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          ...List.generate(5, (index) {
                            final filled = index < review.rating.round();
                            return Icon(
                              filled ? Icons.star_rounded : Icons.star_border_rounded,
                              size: 17,
                              color: const Color(0xFFF59E0B),
                            );
                          }),
                          const SizedBox(width: 6),
                          Text(
                            review.rating.toStringAsFixed(1),
                            style: textTheme.labelLarge,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(review.title, style: textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(review.comment, style: textTheme.bodyLarge),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 16,
                        runSpacing: 8,
                        children: [
                          _ProsConsBox(
                            title: 'Pros',
                            text: 'Supportive mentors, real project ownership, and clear feedback loops.',
                            color: AppTheme.verifiedBadgeLight,
                            icon: Icons.thumb_up_outlined,
                          ),
                          _ProsConsBox(
                            title: 'Cons',
                            text: 'Fast-paced sprint cycles can feel busy around release deadlines.',
                            color: const Color(0xFFB45309),
                            icon: Icons.thumb_down_outlined,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ProsConsBox extends StatelessWidget {
  const _ProsConsBox({
    required this.title,
    required this.text,
    required this.color,
    required this.icon,
  });

  final String title;
  final String text;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: 13,
                  height: 1.35,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                children: [
                  TextSpan(
                    text: '$title: ',
                    style: TextStyle(fontWeight: FontWeight.w700, color: color),
                  ),
                  TextSpan(text: text),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
