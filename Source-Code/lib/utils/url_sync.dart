import '../models/intern_hunt_models.dart';
import '../widgets/filter_panel.dart';

/// Parsed filter & search state restored from URL query parameters.
class DiscoverQueryParams {
  const DiscoverQueryParams({
    this.query = '',
    this.filters = const InternshipFilters(),
    this.sortName = 'newest',
  });

  final String query;
  final InternshipFilters filters;
  final String sortName;
}

/// Reads and serializes Discover page search/filter state to URL query parameters.
///
/// Query keys:
/// - `q`: search keyword
/// - `type`: organization type (`company`, `startup`, `ngo`)
/// - `loc`: location string
/// - `dur`: duration bucket (`any`, `oneToThree`, `threeToSix`, `sixPlus`)
/// - `stipend`: minimum stipend (integer)
/// - `skills`: comma-separated skill tags
/// - `sort`: sort option name (`newest`, `highestStipend`, `shortestDuration`)
abstract final class UrlSync {
  static DiscoverQueryParams readInitial() {
    final params = Uri.base.queryParameters;
    final query = params['q'] ?? '';

    final typeName = params['type'];
    final orgType = typeName == null
        ? null
        : OrganizationType.values
            .where((t) => t.name == typeName)
            .firstOrNull;

    final loc = params['loc'];
    final location = (loc == null || loc.isEmpty) ? null : loc;

    final durName = params['dur'];
    final duration = DurationBucket.values
            .where((d) => d.name == durName)
            .firstOrNull ??
        DurationBucket.any;

    final minStipend = double.tryParse(params['stipend'] ?? '') ?? 0;

    final skillsRaw = params['skills'] ?? '';
    final selectedSkills = skillsRaw
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toSet();

    final sortName = params['sort'] ?? 'newest';

    return DiscoverQueryParams(
      query: query,
      filters: InternshipFilters(
        orgType: orgType,
        location: location,
        duration: duration,
        minStipend: minStipend,
        selectedSkills: selectedSkills,
      ),
      sortName: sortName,
    );
  }

  /// Builds a shareable query string representing the active search and filters.
  static Map<String, String> toQueryMap({
    required String query,
    required InternshipFilters filters,
    required String sortName,
  }) {
    final map = <String, String>{};
    if (query.trim().isNotEmpty) map['q'] = query.trim();
    if (filters.orgType != null) map['type'] = filters.orgType!.name;
    if (filters.location != null) map['loc'] = filters.location!;
    if (filters.duration != DurationBucket.any) map['dur'] = filters.duration.name;
    if (filters.minStipend > 0) map['stipend'] = filters.minStipend.toInt().toString();
    if (filters.selectedSkills.isNotEmpty) {
      map['skills'] = filters.selectedSkills.join(',');
    }
    if (sortName != 'newest') map['sort'] = sortName;
    return map;
  }

  /// Builds the full shareable URI with the current query parameters.
  static Uri buildShareableUri({
    required String query,
    required InternshipFilters filters,
    required String sortName,
  }) {
    final map = toQueryMap(
      query: query,
      filters: filters,
      sortName: sortName,
    );
    return Uri.base.replace(queryParameters: map.isEmpty ? null : map);
  }
}
