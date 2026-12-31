import 'package:material_ui/material_ui.dart';

import '../models/intern_hunt_models.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import 'internship_detail_screen.dart';

enum _ApplicationsViewMode { list, pipeline }

/// Applications dashboard displaying dynamic summary metric cards and
/// switchable Table/List and Status Pipeline views grouped by stage.
class ApplicationsScreen extends StatefulWidget {
  const ApplicationsScreen({super.key});

  @override
  State<ApplicationsScreen> createState() => _ApplicationsScreenState();
}

class _ApplicationsScreenState extends State<ApplicationsScreen> {
  _ApplicationsViewMode _viewMode = _ApplicationsViewMode.list;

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

        // Section Header + View Switcher
        Wrap(
          spacing: 12,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('Submitted Applications ($totalApplied)', style: textTheme.titleLarge),
            SegmentedButton<_ApplicationsViewMode>(
              segments: const [
                ButtonSegment(
                  value: _ApplicationsViewMode.list,
                  icon: Icon(Icons.table_rows_outlined, size: 17),
                  label: Text('Table'),
                ),
                ButtonSegment(
                  value: _ApplicationsViewMode.pipeline,
                  icon: Icon(Icons.view_kanban_outlined, size: 17),
                  label: Text('Pipeline'),
                ),
              ],
              selected: {_viewMode},
              onSelectionChanged: (selection) {
                setState(() => _viewMode = selection.first);
              },
            ),
          ],
        ),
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
        else if (_viewMode == _ApplicationsViewMode.list)
          _ApplicationsTableView(
            applications: submitted,
            internshipById: internshipById,
          )
        else
          _ApplicationsPipelineView(
            applications: submitted,
            internshipById: internshipById,
          ),
      ],
    );
  }
}

class _ApplicationsTableView extends StatelessWidget {
  const _ApplicationsTableView({
    required this.applications,
    required this.internshipById,
  });

  final List<InternshipApplication> applications;
  final Map<String, Internship> internshipById;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingTextStyle: textTheme.labelLarge,
          columns: const [
            DataColumn(label: Text('Role')),
            DataColumn(label: Text('Organization')),
            DataColumn(label: Text('Applied')),
            DataColumn(label: Text('Status')),
            DataColumn(label: Text('Action')),
          ],
          rows: applications.map((app) {
            final internship = internshipById[app.internshipId];
            return DataRow(
              cells: [
                DataCell(Text(internship?.title ?? 'Internship Role')),
                DataCell(Text(internship?.organization ?? 'Organization')),
                DataCell(Text(app.appliedDate)),
                DataCell(_StatusPill(status: app.status)),
                DataCell(
                  internship == null
                      ? const SizedBox.shrink()
                      : TextButton(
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
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _ApplicationsPipelineView extends StatelessWidget {
  const _ApplicationsPipelineView({
    required this.applications,
    required this.internshipById,
  });

  final List<InternshipApplication> applications;
  final Map<String, Internship> internshipById;

  @override
  Widget build(BuildContext context) {
    final stages = [
      (
        title: 'Applied',
        color: const Color(0xFF1D4ED8),
        items: applications
            .where((a) => a.status == ApplicationStatus.applied)
            .toList(),
      ),
      (
        title: 'Under Review',
        color: const Color(0xFF4338CA),
        items: applications
            .where((a) => a.status == ApplicationStatus.underReview)
            .toList(),
      ),
      (
        title: 'Interview',
        color: const Color(0xFFD97706),
        items: applications
            .where(
              (a) =>
                  a.status == ApplicationStatus.shortlisted ||
                  a.status == ApplicationStatus.interviewing,
            )
            .toList(),
      ),
      (
        title: 'Offer',
        color: AppTheme.verifiedBadgeLight,
        items: applications
            .where((a) => a.status == ApplicationStatus.offered)
            .toList(),
      ),
      (
        title: 'Rejected',
        color: const Color(0xFFB91C1C),
        items: applications
            .where((a) => a.status == ApplicationStatus.rejected)
            .toList(),
      ),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: stages.map((stage) {
          return Container(
            width: 240,
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Theme.of(context).colorScheme.outline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: stage.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      stage.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Spacer(),
                    Text(
                      '${stage.items.length}',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (stage.items.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      'No applications',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  ...stage.items.map((app) {
                    final internship = internshipById[app.internshipId];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest
                            .withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Theme.of(context).colorScheme.outline),
                      ),
                      child: InkWell(
                        onTap: internship == null
                            ? null
                            : () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => InternshipDetailScreen(
                                      internship: internship,
                                    ),
                                  ),
                                );
                              },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              internship?.title ?? 'Internship Role',
                              style: Theme.of(context).textTheme.labelLarge,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              internship?.organization ?? 'Organization',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(fontSize: 12),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Applied ${app.appliedDate}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
          );
        }).toList(),
      ),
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
