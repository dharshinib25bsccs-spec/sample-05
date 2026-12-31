import 'package:material_ui/material_ui.dart';

import '../models/intern_hunt_models.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import 'internship_detail_screen.dart';

/// Applications dashboard displaying dynamic summary metric cards
/// (Total Applied, In Review, Shortlisted, Offers Received) and the
/// list of submitted internship applications.
class ApplicationsScreen extends StatelessWidget {
  const ApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    final internshipById = {
      for (final item in appState.internships) item.id: item,
    };

    final submitted = appState.applications
        .where((a) => a.status != ApplicationStatus.saved)
        .toList(growable: false);

    final totalApplied = submitted.length;
    final inReview = submitted
        .where((a) => a.status == ApplicationStatus.underReview)
        .length;
    final shortlisted = submitted
        .where(
          (a) =>
              a.status == ApplicationStatus.shortlisted ||
              a.status == ApplicationStatus.interviewing,
        )
        .length;
    final offers =
        submitted.where((a) => a.status == ApplicationStatus.offered).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('My Applications', style: textTheme.headlineMedium),
        const SizedBox(height: 4),
        Text(
          'Track every internship you applied to using One-Tap Apply.',
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: 20),

        // Summary Metric Cards
        LayoutBuilder(
          builder: (context, constraints) {
            const spacing = 14.0;
            final width = constraints.maxWidth;
            final columns = width >= 900 ? 4 : (width >= 500 ? 2 : 1);
            final cardWidth = (width - spacing * (columns - 1)) / columns;

            final metrics = [
              _MetricData(
                label: 'Total Applied',
                value: totalApplied,
                icon: Icons.send_rounded,
                accent: AppTheme.primaryNavy,
              ),
              _MetricData(
                label: 'In Review',
                value: inReview,
                icon: Icons.hourglass_top_rounded,
                accent: const Color(0xFF2563EB),
              ),
              _MetricData(
                label: 'Shortlisted',
                value: shortlisted,
                icon: Icons.star_rounded,
                accent: const Color(0xFFD97706),
              ),
              _MetricData(
                label: 'Offers Received',
                value: offers,
                icon: Icons.verified_rounded,
                accent: AppTheme.accentEmerald,
              ),
            ];

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: metrics
                  .map(
                    (m) => SizedBox(
                      width: cardWidth,
                      child: _MetricCard(data: m),
                    ),
                  )
                  .toList(growable: false),
            );
          },
        ),
        const SizedBox(height: 24),

        Text('Submitted Applications ($totalApplied)', style: textTheme.titleLarge),
        const SizedBox(height: 12),

        if (submitted.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(36),
              child: Column(
                children: [
                  Icon(
                    Icons.work_outline_rounded,
                    size: 40,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 10),
                  Text('No applications yet', style: textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Explore internships on the Discover page and apply in one tap.',
                    style: textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          )
        else
          ...submitted.map((app) {
            final internship = internshipById[app.internshipId];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            internship?.title ?? 'Internship Role',
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${internship?.organization ?? 'Organization'} · Applied ${app.appliedDate}',
                            style: textTheme.bodyMedium?.copyWith(fontSize: 13),
                          ),
                          if (app.notes != null && app.notes!.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              app.notes!,
                              style: textTheme.bodyMedium?.copyWith(fontSize: 12),
                            ),
                          ],
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _StatusPill(status: app.status),
                          if (internship != null) ...[
                            const SizedBox(width: 8),
                            OutlinedButton(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => InternshipDetailScreen(
                                      internship: internship,
                                    ),
                                  ),
                                );
                              },
                              child: const Text('View'),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _MetricData {
  const _MetricData({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color accent;
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.data});

  final _MetricData data;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: data.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(data.icon, color: data.accent, size: 22),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${data.value}',
                  style: textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colorScheme.onSurface,
                  ),
                ),
                Text(
                  data.label,
                  style: textTheme.bodyMedium?.copyWith(fontSize: 13),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final ApplicationStatus status;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = switch (status) {
      ApplicationStatus.applied => (const Color(0xFFEFF6FF), const Color(0xFF1D4ED8)),
      ApplicationStatus.underReview => (const Color(0xFFEEF2FF), const Color(0xFF4338CA)),
      ApplicationStatus.shortlisted => (const Color(0xFFFFFBEB), const Color(0xFFB45309)),
      ApplicationStatus.interviewing => (const Color(0xFFF5F3FF), const Color(0xFF6D28D9)),
      ApplicationStatus.offered => (AppTheme.verifiedBadgeBgLight, AppTheme.verifiedBadgeLight),
      ApplicationStatus.rejected => (const Color(0xFFFEF2F2), const Color(0xFFB91C1C)),
      ApplicationStatus.saved => (const Color(0xFFF1F5F9), const Color(0xFF475569)),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        status.label,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }
}
