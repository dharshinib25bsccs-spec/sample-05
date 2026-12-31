import 'package:material_ui/material_ui.dart';

import '../models/intern_hunt_models.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/share_experience_modal.dart';

enum _ReviewOrgFilter {
  all('All', null),
  companies('Companies', OrganizationType.company),
  startups('Startups', OrganizationType.startup),
  ngos('NGOs', OrganizationType.ngo);

  const _ReviewOrgFilter(this.label, this.orgType);
  final String label;
  final OrganizationType? orgType;
}

enum _ReviewSortOption {
  mostRecent('Most recent'),
  highestRated('Highest rated'),
  mostHelpful('Most helpful');

  const _ReviewSortOption(this.label);
  final String label;
}

/// Dedicated Reviews page where students browse, search, and filter
/// verified intern experiences across companies, startups, and NGOs.
class ReviewsScreen extends StatefulWidget {
  const ReviewsScreen({super.key});

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  _ReviewOrgFilter _selectedFilter = _ReviewOrgFilter.all;
  _ReviewSortOption _sortOption = _ReviewSortOption.mostRecent;
  final Set<String> _upvotedReviewIds = {};
  final Map<String, int> _baseHelpfulCounts = {};

  int _helpfulCountFor(InternReview review) {
    final base = _baseHelpfulCounts.putIfAbsent(
      review.id,
      () => (review.rating * 4).round(),
    );
    return base + (_upvotedReviewIds.contains(review.id) ? 1 : 0);
  }

  void _toggleHelpful(String reviewId) {
    setState(() {
      if (_upvotedReviewIds.contains(reviewId)) {
        _upvotedReviewIds.remove(reviewId);
      } else {
        _upvotedReviewIds.add(reviewId);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    // Map internshipId -> OrganizationType for filtering
    final orgTypeById = {
      for (final item in appState.internships) item.id: item.orgType,
    };

    final q = _query.trim().toLowerCase();
    final filtered = appState.reviews.where((review) {
      final orgType = orgTypeById[review.internshipId];
      if (_selectedFilter.orgType != null && orgType != _selectedFilter.orgType) {
        return false;
      }
      if (q.isEmpty) return true;
      return review.role.toLowerCase().contains(q) ||
          review.organization.toLowerCase().contains(q);
    }).toList();

    filtered.sort((a, b) {
      return switch (_sortOption) {
        _ReviewSortOption.mostRecent => b.date.compareTo(a.date),
        _ReviewSortOption.highestRated => b.rating.compareTo(a.rating),
        _ReviewSortOption.mostHelpful =>
          _helpfulCountFor(b).compareTo(_helpfulCountFor(a)),
      };
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header banner
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.verified_user_rounded,
                          size: 24,
                          color: AppTheme.accentEmerald,
                        ),
                        const SizedBox(width: 10),
                        Text('Verified Intern Reviews', style: textTheme.headlineMedium),
                      ],
                    ),
                    FilledButton.icon(
                      onPressed: () => showShareExperienceModal(context),
                      icon: const Icon(Icons.rate_review_outlined, size: 18),
                      label: const Text('Share Your Experience'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Honest experiences from past interns across verified companies, startups, and NGOs.',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'Search reviews by role or organization...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded),
                            tooltip: 'Clear search',
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _ReviewOrgFilter.values.map((filter) {
                    final isSelected = filter == _selectedFilter;
                    return ChoiceChip(
                      label: Text(filter.label),
                      selected: isSelected,
                      onSelected: (_) => setState(() => _selectedFilter = filter),
                      showCheckmark: false,
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              '${filtered.length} verified ${filtered.length == 1 ? 'review' : 'reviews'}',
              style: textTheme.titleMedium,
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (_query.isNotEmpty || _selectedFilter != _ReviewOrgFilter.all)
                  TextButton(
                    onPressed: () {
                      _searchController.clear();
                      setState(() {
                        _query = '';
                        _selectedFilter = _ReviewOrgFilter.all;
                      });
                    },
                    child: Text(
                      'Clear filters',
                      style: TextStyle(color: colorScheme.secondary),
                    ),
                  ),
                SizedBox(
                  width: 185,
                  child: DropdownButtonFormField<_ReviewSortOption>(
                    initialValue: _sortOption,
                    isDense: true,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.sort_rounded, size: 18),
                      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    ),
                    items: _ReviewSortOption.values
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
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(36),
              child: Column(
                children: [
                  Icon(
                    Icons.rate_review_outlined,
                    size: 40,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 10),
                  Text('No reviews match your search', style: textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Try searching another role or organization.',
                    style: textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          )
        else
          ...filtered.map((review) {
            final orgType = orgTypeById[review.internshipId];
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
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
                          if (orgType != null)
                            Chip(
                              label: Text(orgType.label),
                              visualDensity: VisualDensity.compact,
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${review.role} · ${review.organization} · ${review.date}',
                        style: textTheme.bodyMedium?.copyWith(fontSize: 13),
                      ),
                      const SizedBox(height: 10),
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
                      const SizedBox(height: 10),
                      Text(review.title, style: textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(review.comment, style: textTheme.bodyLarge),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: OutlinedButton.icon(
                          onPressed: () => _toggleHelpful(review.id),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _upvotedReviewIds.contains(review.id)
                                ? colorScheme.secondary
                                : colorScheme.onSurfaceVariant,
                            side: BorderSide(
                              color: _upvotedReviewIds.contains(review.id)
                                  ? colorScheme.secondary
                                  : colorScheme.outline,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            minimumSize: Size.zero,
                          ),
                          icon: Icon(
                            _upvotedReviewIds.contains(review.id)
                                ? Icons.thumb_up_rounded
                                : Icons.thumb_up_outlined,
                            size: 16,
                          ),
                          label: Text(
                            'Helpful (${_helpfulCountFor(review)})',
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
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
