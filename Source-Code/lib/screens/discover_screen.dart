import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/intern_hunt_models.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/url_sync.dart';
import '../widgets/filter_panel.dart';
import '../widgets/internship_card.dart';

enum _OrgFilter {
  all('All', null),
  companies('Companies', OrganizationType.company),
  startups('Startups', OrganizationType.startup),
  ngos('NGOs', OrganizationType.ngo);

  const _OrgFilter(this.label, this.orgType);
  final String label;
  final OrganizationType? orgType;
}

enum _SortOption {
  newest('Newest'),
  highestStipend('Highest stipend'),
  shortestDuration('Shortest duration');

  const _SortOption(this.label);
  final String label;
}

/// Discover page with hero section, keyword search bar, organization type
/// quick filter chips, and live-filtered verified internship listings.
class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounceTimer;
  String _rawQuery = '';
  String _query = '';
  InternshipFilters _filters = const InternshipFilters();
  _SortOption _sortOption = _SortOption.newest;

  @override
  void initState() {
    super.initState();
    final initial = UrlSync.readInitial();
    _rawQuery = initial.query;
    _query = initial.query;
    _searchController.text = initial.query;
    _filters = initial.filters;
    _sortOption = _SortOption.values
            .where((opt) => opt.name == initial.sortName)
            .firstOrNull ??
        _SortOption.newest;
  }

  _OrgFilter get _selectedFilter => switch (_filters.orgType) {
        null => _OrgFilter.all,
        OrganizationType.company => _OrgFilter.companies,
        OrganizationType.startup => _OrgFilter.startups,
        OrganizationType.ngo => _OrgFilter.ngos,
      };

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() => _rawQuery = value);
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      setState(() => _query = value);
    });
  }

  void _clearSearch() {
    _debounceTimer?.cancel();
    _searchController.clear();
    setState(() {
      _rawQuery = '';
      _query = '';
    });
  }

  List<Internship> _filterInternships(List<Internship> all) {
    final q = _query.trim().toLowerCase();
    final filtered = all.where((item) {
      if (!_filters.matches(item)) return false;
      if (q.isEmpty) return true;
      return item.title.toLowerCase().contains(q) ||
          item.organization.toLowerCase().contains(q) ||
          item.description.toLowerCase().contains(q) ||
          item.skills.any((s) => s.toLowerCase().contains(q));
    }).toList();

    filtered.sort((a, b) {
      return switch (_sortOption) {
        _SortOption.newest => b.deadline.compareTo(a.deadline),
        _SortOption.highestStipend =>
          _parseNumber(b.stipend).compareTo(_parseNumber(a.stipend)),
        _SortOption.shortestDuration =>
          _parseMonths(a.duration).compareTo(_parseMonths(b.duration)),
      };
    });

    return filtered;
  }

  static double _parseNumber(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(digits) ?? 0;
  }

  static int _parseMonths(String raw) {
    final match = RegExp(r'\d+').firstMatch(raw);
    return match != null ? (int.tryParse(match.group(0)!) ?? 99) : 99;
  }

  void _resetAll() {
    _debounceTimer?.cancel();
    _searchController.clear();
    setState(() {
      _rawQuery = '';
      _query = '';
      _filters = const InternshipFilters();
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final allInternships = appState.internships;
    final filtered = _filterInternships(allInternships);
    final availableSkills = allInternships
        .expand((i) => i.skills)
        .toSet()
        .toList()
      ..sort();
    final availableLocations = allInternships
        .map((i) => i.location)
        .toSet()
        .toList()
      ..sort();
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final isDesktop = MediaQuery.sizeOf(context).width >= 1024;

    final resultsSection = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              '${filtered.length} ${filtered.length == 1 ? 'internship' : 'internships'} found',
              style: textTheme.titleMedium,
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (!isDesktop)
                  OutlinedButton.icon(
                    onPressed: () => _openMobileFilterDrawer(
                      context,
                      availableSkills,
                      availableLocations,
                    ),
                    icon: const Icon(Icons.tune_rounded, size: 17),
                    label: Text(
                      _filters.activeCount > 0
                          ? 'Filters (${_filters.activeCount})'
                          : 'Filters',
                    ),
                  ),
                SizedBox(
                  width: 195,
                  child: DropdownButtonFormField<_SortOption>(
                    initialValue: _sortOption,
                    isDense: true,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.sort_rounded, size: 18),
                      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    ),
                    items: _SortOption.values
                        .map(
                          (opt) => DropdownMenuItem(
                            value: opt,
                            child: Text(opt.label, style: const TextStyle(fontSize: 13)),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _sortOption = value);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
        if (_query.isNotEmpty || _filters.hasActiveFilters) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (_query.isNotEmpty)
                InputChip(
                  label: Text('Search: $_query'),
                  onDeleted: () {
                    _searchController.clear();
                    setState(() => _query = '');
                  },
                ),
              if (_filters.orgType != null)
                InputChip(
                  label: Text('Type: ${_filters.orgType!.label}'),
                  onDeleted: () => setState(
                    () => _filters = _filters.copyWith(clearOrgType: true),
                  ),
                ),
              if (_filters.location != null)
                InputChip(
                  label: Text('Location: ${_filters.location!}'),
                  onDeleted: () => setState(
                    () => _filters = _filters.copyWith(clearLocation: true),
                  ),
                ),
              if (_filters.duration != DurationBucket.any)
                InputChip(
                  label: Text('Duration: ${_filters.duration.label}'),
                  onDeleted: () => setState(
                    () => _filters = _filters.copyWith(duration: DurationBucket.any),
                  ),
                ),
              if (_filters.minStipend > 0)
                InputChip(
                  label: Text('Stipend: ≥ ₹${_filters.minStipend.toInt()}/mo'),
                  onDeleted: () => setState(
                    () => _filters = _filters.copyWith(minStipend: 0),
                  ),
                ),
              ..._filters.selectedSkills.map(
                (skill) => InputChip(
                  label: Text(skill),
                  onDeleted: () {
                    final next = Set<String>.from(_filters.selectedSkills)
                      ..remove(skill);
                    setState(
                      () => _filters = _filters.copyWith(selectedSkills: next),
                    );
                  },
                ),
              ),
              TextButton.icon(
                onPressed: _resetAll,
                icon: const Icon(Icons.close_rounded, size: 16),
                label: const Text('Clear all filters'),
                style: TextButton.styleFrom(
                  foregroundColor: colorScheme.secondary,
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
              child: Column(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.search_off_rounded,
                      size: 28,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text('No internships match your search', style: textTheme.titleLarge),
                  const SizedBox(height: 6),
                  Text(
                    'Try adjusting your keyword or switching the filters.',
                    style: textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 18),
                  OutlinedButton.icon(
                    onPressed: _resetAll,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Reset search & filters'),
                  ),
                ],
              ),
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 16.0;
              final width = constraints.maxWidth;
              final columns = width >= 920 ? 3 : (width >= 600 ? 2 : 1);
              final cardWidth = (width - spacing * (columns - 1)) / columns;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: filtered
                    .map(
                      (internship) => SizedBox(
                        width: cardWidth,
                        child: InternshipCard(
                          internship: internship,
                          isSaved: appState.isSaved(internship.id),
                          hasApplied: appState.hasApplied(internship.id),
                          onToggleSaved: () => appState.toggleSaved(internship.id),
                          onQuickView: () => _showQuickView(context, internship, appState),
                          onApply: () {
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
                        ),
                      ),
                    )
                    .toList(growable: false),
              );
            },
          ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _HeroSection(
          controller: _searchController,
          query: _rawQuery,
          selectedFilter: _selectedFilter,
          onQueryChanged: _onSearchChanged,
          onClearQuery: _clearSearch,
          onFilterSelected: (filter) => setState(() {
            _filters = filter.orgType == null
                ? _filters.copyWith(clearOrgType: true)
                : _filters.copyWith(orgType: filter.orgType);
          }),
        ),
        const SizedBox(height: 24),
        if (isDesktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 280,
                child: InternshipFilterPanel(
                  filters: _filters,
                  availableSkills: availableSkills,
                  availableLocations: availableLocations,
                  onChanged: (next) => setState(() => _filters = next),
                  onReset: _resetAll,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(child: resultsSection),
            ],
          )
        else
          resultsSection,
      ],
    );
  }

  void _openMobileFilterDrawer(
    BuildContext context,
    List<String> availableSkills,
    List<String> availableLocations,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.78,
          minChildSize: 0.45,
          maxChildSize: 0.92,
          builder: (_, scrollController) {
            return StatefulBuilder(
              builder: (ctx, setSheetState) {
                return SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  child: InternshipFilterPanel(
                    filters: _filters,
                    availableSkills: availableSkills,
                    availableLocations: availableLocations,
                    onChanged: (next) {
                      setState(() => _filters = next);
                      setSheetState(() {});
                    },
                    onReset: () {
                      _resetAll();
                      setSheetState(() {});
                    },
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  void _showQuickView(
    BuildContext context,
    Internship internship,
    AppState appState,
  ) {
    final textTheme = Theme.of(context).textTheme;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        final hasApplied = appState.hasApplied(internship.id);
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(internship.title, style: textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(
                '${internship.organization} · ${internship.orgType.label} · ${internship.location} (${internship.workMode.label})',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              Text(internship.description, style: textTheme.bodyLarge),
              const SizedBox(height: 14),
              Text('Deadline: ${internship.deadline} · ${internship.duration} · ${internship.stipend}',
                  style: textTheme.labelLarge),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: internship.skills
                    .map((s) => Chip(label: Text(s), visualDensity: VisualDensity.compact))
                    .toList(),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: hasApplied
                      ? null
                      : () {
                          appState.submitOneTapApplication(internship.id);
                          Navigator.of(sheetContext).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Applied to ${internship.title} at ${internship.organization}',
                              ),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                  icon: Icon(hasApplied ? Icons.check_circle_outline : Icons.bolt_rounded),
                  label: Text(hasApplied ? 'Already Applied' : 'One-Tap Apply'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection({
    required this.controller,
    required this.query,
    required this.selectedFilter,
    required this.onQueryChanged,
    required this.onClearQuery,
    required this.onFilterSelected,
  });

  final TextEditingController controller;
  final String query;
  final _OrgFilter selectedFilter;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onClearQuery;
  final ValueChanged<_OrgFilter> onFilterSelected;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 768;

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryNavy, AppTheme.primarySlate],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 40 : 20,
        vertical: isWide ? 38 : 26,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.accentTeal.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppTheme.accentTealLight.withValues(alpha: 0.45),
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.verified_rounded, size: 15, color: AppTheme.accentTealLight),
                SizedBox(width: 6),
                Text(
                  'Verified Career-Specific Opportunities',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.accentTealLight,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Discover internships built for your career path',
            style: TextStyle(
              fontSize: isWide ? 34 : 26,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
              height: 1.18,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Explore verified roles across top companies, fast-growing startups, and impact-driven NGOs — and apply in one tap.',
            style: TextStyle(
              fontSize: isWide ? 16 : 14,
              height: 1.45,
              color: const Color(0xFFCBD5E1),
            ),
          ),
          const SizedBox(height: 22),
          TextField(
            controller: controller,
            onChanged: onQueryChanged,
            style: const TextStyle(color: Color(0xFF0F172A), fontSize: 15),
            decoration: InputDecoration(
              hintText: 'Search by role, company, or skill...',
              hintStyle: const TextStyle(color: Color(0xFF64748B)),
              prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.accentTeal),
              suffixIcon: query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, color: Color(0xFF64748B)),
                      tooltip: 'Clear search',
                      onPressed: onClearQuery,
                    )
                  : null,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppTheme.accentTealLight, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _OrgFilter.values.map((filter) {
              final isSelected = filter == selectedFilter;
              return ChoiceChip(
                label: Text(filter.label),
                selected: isSelected,
                onSelected: (_) => onFilterSelected(filter),
                showCheckmark: false,
                selectedColor: AppTheme.accentTeal,
                backgroundColor: Colors.white.withValues(alpha: 0.1),
                labelStyle: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : const Color(0xFFE2E8F0),
                ),
                side: BorderSide(
                  color: isSelected
                      ? AppTheme.accentTealLight
                      : Colors.white.withValues(alpha: 0.2),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _InternshipCard extends StatelessWidget {
  const _InternshipCard({
    required this.internship,
    required this.isSaved,
    required this.hasApplied,
    required this.onToggleSaved,
    required this.onApply,
  });

  final Internship internship;
  final bool isSaved;
  final bool hasApplied;
  final VoidCallback onToggleSaved;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                          Text(internship.title, style: textTheme.titleLarge),
                          if (internship.isVerified)
                            const Icon(
                              Icons.verified_rounded,
                              size: 18,
                              color: AppTheme.accentEmerald,
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${internship.organization} · ${internship.orgType.label}',
                        style: textTheme.bodyMedium,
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
            Text(internship.description, style: textTheme.bodyLarge),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                _MetaItem(icon: Icons.location_on_outlined, label: '${internship.location} (${internship.workMode.label})'),
                _MetaItem(icon: Icons.schedule_outlined, label: internship.duration),
                _MetaItem(icon: Icons.payments_outlined, label: internship.stipend),
                _MetaItem(icon: Icons.event_outlined, label: 'Deadline ${internship.deadline}'),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: internship.skills
                  .map(
                    (skill) => Chip(
                      label: Text(skill),
                      visualDensity: VisualDensity.compact,
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: hasApplied ? null : onApply,
                icon: Icon(hasApplied ? Icons.check_circle_outline : Icons.bolt_rounded, size: 18),
                label: Text(hasApplied ? 'Applied' : 'One-Tap Apply'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.icon, required this.label});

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
