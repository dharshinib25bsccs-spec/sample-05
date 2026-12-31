import 'package:material_ui/material_ui.dart';

import '../models/intern_hunt_models.dart';
import '../theme/app_theme.dart';
import 'skill_match_badge.dart';

/// Reusable internship card component for InternHunt listings.
///
/// Displays organization name, type badge (Company/Startup/NGO), role title,
/// location (with Remote/Hybrid/On-site), duration, stipend, top 3 skill tags,
/// bookmark toggle, and quick view button.
class InternshipCard extends StatelessWidget {
  const InternshipCard({
    super.key,
    required this.internship,
    required this.isSaved,
    required this.onToggleSaved,
    required this.onQuickView,
    this.hasApplied = false,
    this.onApply,
  });

  final Internship internship;
  final bool isSaved;
  final VoidCallback onToggleSaved;
  final VoidCallback onQuickView;
  final bool hasApplied;
  final VoidCallback? onApply;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final topSkills = internship.skills.take(3).toList(growable: false);
    final extraSkills = internship.skills.length - topSkills.length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Organization name, type badge, and bookmark toggle
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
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
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          if (internship.isVerified)
                            const Icon(
                              Icons.verified_rounded,
                              size: 16,
                              color: AppTheme.accentEmerald,
                            ),
                          _OrgTypeBadge(orgType: internship.orgType),
                          SkillMatchBadge(requiredSkills: internship.skills),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        internship.title,
                        style: textTheme.titleLarge,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onToggleSaved,
                  tooltip: isSaved ? 'Remove bookmark' : 'Save internship',
                  icon: Icon(
                    isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                    color: isSaved ? colorScheme.secondary : colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Metadata row: Location (with mode), duration, stipend
            Wrap(
              spacing: 14,
              runSpacing: 8,
              children: [
                _MetaBadge(
                  icon: Icons.location_on_outlined,
                  label: '${internship.location} · ${internship.workMode.label}',
                ),
                _MetaBadge(
                  icon: Icons.schedule_outlined,
                  label: internship.duration,
                ),
                _MetaBadge(
                  icon: Icons.payments_outlined,
                  label: internship.stipend,
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Top 3 skill tags
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                ...topSkills.map(
                  (skill) => Chip(
                    label: Text(skill),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
                if (extraSkills > 0)
                  Chip(
                    label: Text('+$extraSkills more'),
                    visualDensity: VisualDensity.compact,
                    backgroundColor: colorScheme.surfaceContainerHighest,
                    side: BorderSide(color: colorScheme.outline),
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            // Actions: Quick View + optional Apply
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: onQuickView,
                  icon: const Icon(Icons.visibility_outlined, size: 17),
                  label: const Text('Quick View'),
                ),
                if (onApply != null) ...[
                  const SizedBox(width: 10),
                  FilledButton.icon(
                    onPressed: hasApplied ? null : onApply,
                    icon: Icon(
                      hasApplied ? Icons.check_circle_outline : Icons.bolt_rounded,
                      size: 17,
                    ),
                    label: Text(hasApplied ? 'Applied' : 'One-Tap Apply'),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OrgTypeBadge extends StatelessWidget {
  const _OrgTypeBadge({required this.orgType});

  final OrganizationType orgType;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    late final Color bg;
    late final Color fg;
    late final Color border;

    switch (orgType) {
      case OrganizationType.company:
        bg = isDark ? const Color(0xFF1E3A52) : const Color(0xFFEFF6FF);
        fg = isDark ? const Color(0xFF93C5FD) : const Color(0xFF1D4ED8);
        border = isDark ? const Color(0xFF2563EB) : const Color(0xFFBFDBFE);
      case OrganizationType.startup:
        bg = isDark ? const Color(0xFF3B1E54) : const Color(0xFFF5F3FF);
        fg = isDark ? const Color(0xFFC4B5FD) : const Color(0xFF6D28D9);
        border = isDark ? const Color(0xFF7C3AED) : const Color(0xFFDDD6FE);
      case OrganizationType.ngo:
        bg = isDark ? AppTheme.verifiedBadgeBgDark : AppTheme.verifiedBadgeBgLight;
        fg = isDark ? AppTheme.verifiedBadgeDark : AppTheme.verifiedBadgeLight;
        border = isDark ? const Color(0xFF065F46) : const Color(0xFFA7F3D0);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Text(
        orgType.label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}

class _MetaBadge extends StatelessWidget {
  const _MetaBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(fontSize: 13, color: colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
