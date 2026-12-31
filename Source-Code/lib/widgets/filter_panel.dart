import 'package:material_ui/material_ui.dart';

import '../models/intern_hunt_models.dart';
import '../theme/app_theme.dart';

/// Duration filter buckets for internship filtering.
enum DurationBucket {
  any('Any'),
  oneToThree('1–3 months'),
  threeToSix('3–6 months'),
  sixPlus('6+ months');

  const DurationBucket(this.label);
  final String label;

  bool matches(String durationText) {
    if (this == DurationBucket.any) return true;
    final match = RegExp(r'\d+').firstMatch(durationText);
    if (match == null) return true;
    final months = int.tryParse(match.group(0)!) ?? 0;
    return switch (this) {
      DurationBucket.any => true,
      DurationBucket.oneToThree => months >= 1 && months <= 3,
      DurationBucket.threeToSix => months > 3 && months <= 6,
      DurationBucket.sixPlus => months >= 6,
    };
  }
}

/// Immutable filter state used by [InternshipFilterPanel] and DiscoverScreen.
class InternshipFilters {
  const InternshipFilters({
    this.orgType,
    this.selectedSkills = const {},
    this.location,
    this.duration = DurationBucket.any,
    this.minStipend = 0,
  });

  final OrganizationType? orgType;
  final Set<String> selectedSkills;
  final String? location;
  final DurationBucket duration;
  final double minStipend;

  bool get hasActiveFilters =>
      orgType != null ||
      selectedSkills.isNotEmpty ||
      location != null ||
      duration != DurationBucket.any ||
      minStipend > 0;

  int get activeCount {
    var count = 0;
    if (orgType != null) count++;
    if (selectedSkills.isNotEmpty) count += selectedSkills.length;
    if (location != null) count++;
    if (duration != DurationBucket.any) count++;
    if (minStipend > 0) count++;
    return count;
  }

  InternshipFilters copyWith({
    OrganizationType? orgType,
    bool clearOrgType = false,
    Set<String>? selectedSkills,
    String? location,
    bool clearLocation = false,
    DurationBucket? duration,
    double? minStipend,
  }) {
    return InternshipFilters(
      orgType: clearOrgType ? null : (orgType ?? this.orgType),
      selectedSkills: selectedSkills ?? this.selectedSkills,
      location: clearLocation ? null : (location ?? this.location),
      duration: duration ?? this.duration,
      minStipend: minStipend ?? this.minStipend,
    );
  }

  bool matches(Internship item) {
    if (orgType != null && item.orgType != orgType) return false;
    if (location != null && item.location != location) return false;
    if (!duration.matches(item.duration)) return false;
    if (minStipend > 0 && _parseStipend(item.stipend) < minStipend) return false;
    if (selectedSkills.isNotEmpty) {
      final itemSkills = item.skills.map((s) => s.toLowerCase()).toSet();
      final matchesAny = selectedSkills.any((s) => itemSkills.contains(s.toLowerCase()));
      if (!matchesAny) return false;
    }
    return true;
  }

  static double _parseStipend(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(digits) ?? 0;
  }
}

/// Reusable filter panel for desktop sidebar and mobile collapsible drawer.
class InternshipFilterPanel extends StatelessWidget {
  const InternshipFilterPanel({
    super.key,
    required this.filters,
    required this.availableSkills,
    required this.availableLocations,
    required this.onChanged,
    required this.onReset,
  });

  final InternshipFilters filters;
  final List<String> availableSkills;
  final List<String> availableLocations;
  final ValueChanged<InternshipFilters> onChanged;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              children: [
                Icon(Icons.tune_rounded, size: 18, color: colorScheme.secondary),
                const SizedBox(width: 8),
                Text('Filters', style: textTheme.titleMedium),
                if (filters.activeCount > 0) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.accentTeal,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${filters.activeCount}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
                const Spacer(),
                if (filters.hasActiveFilters)
                  TextButton(
                    onPressed: onReset,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Clear all',
                      style: TextStyle(fontSize: 12, color: colorScheme.secondary),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Divider(color: colorScheme.outline, height: 1),
            const SizedBox(height: 16),

            // Organization Type
            Text('Organization Type', style: textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: filters.orgType == null,
                  onSelected: (_) => onChanged(filters.copyWith(clearOrgType: true)),
                  showCheckmark: false,
                ),
                ...OrganizationType.values.map(
                  (type) => ChoiceChip(
                    label: Text(type.label),
                    selected: filters.orgType == type,
                    onSelected: (_) => onChanged(filters.copyWith(orgType: type)),
                    showCheckmark: false,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Location
            Text('Location', style: textTheme.labelLarge),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: filters.location ?? '',
              isExpanded: true,
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              items: [
                const DropdownMenuItem(value: '', child: Text('All locations')),
                ...availableLocations.map(
                  (loc) => DropdownMenuItem(value: loc, child: Text(loc)),
                ),
              ],
              onChanged: (value) {
                if (value == null || value.isEmpty) {
                  onChanged(filters.copyWith(clearLocation: true));
                } else {
                  onChanged(filters.copyWith(location: value));
                }
              },
            ),
            const SizedBox(height: 18),

            // Duration
            Text('Duration', style: textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: DurationBucket.values.map(
                (bucket) => ChoiceChip(
                  label: Text(bucket.label),
                  selected: filters.duration == bucket,
                  onSelected: (_) => onChanged(filters.copyWith(duration: bucket)),
                  showCheckmark: false,
                ),
              ).toList(),
            ),
            const SizedBox(height: 18),

            // Minimum Stipend Range
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Minimum Stipend', style: textTheme.labelLarge),
                Text(
                  filters.minStipend == 0
                      ? 'Any'
                      : '₹${filters.minStipend.toInt()}/mo',
                  style: textTheme.labelMedium?.copyWith(color: colorScheme.secondary),
                ),
              ],
            ),
            Slider(
              value: filters.minStipend,
              min: 0,
              max: 40000,
              divisions: 8,
              activeColor: AppTheme.accentTeal,
              label: filters.minStipend == 0
                  ? 'Any'
                  : '₹${filters.minStipend.toInt()}/mo',
              onChanged: (val) => onChanged(filters.copyWith(minStipend: val)),
            ),
            const SizedBox(height: 10),

            // Skills (multi-select tags)
            Text('Skills', style: textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: availableSkills.map((skill) {
                final isSelected = filters.selectedSkills.contains(skill);
                return FilterChip(
                  label: Text(skill),
                  selected: isSelected,
                  onSelected: (selected) {
                    final next = Set<String>.from(filters.selectedSkills);
                    if (selected) {
                      next.add(skill);
                    } else {
                      next.remove(skill);
                    }
                    onChanged(filters.copyWith(selectedSkills: next));
                  },
                  visualDensity: VisualDensity.compact,
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
