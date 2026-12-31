import 'package:material_ui/material_ui.dart';

import '../providers/app_state.dart';
import '../theme/app_theme.dart';

/// Smart badge comparing the student's profile skills against an internship's
/// required skills (e.g. `3/4 skill match`).
class SkillMatchBadge extends StatelessWidget {
  const SkillMatchBadge({
    super.key,
    required this.requiredSkills,
  });

  final List<String> requiredSkills;

  @override
  Widget build(BuildContext context) {
    final profileSkills = AppStateScope.of(context)
        .profile
        .skills
        .map((s) => s.trim().toLowerCase())
        .toSet();

    final total = requiredSkills.length;
    if (total == 0) return const SizedBox.shrink();

    final matched = requiredSkills
        .where((skill) => profileSkills.contains(skill.trim().toLowerCase()))
        .length;
    final ratio = matched / total;
    final isStrong = ratio >= 0.5;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Color bg;
    final Color fg;
    final Color border;

    if (isStrong) {
      bg = isDark ? AppTheme.verifiedBadgeBgDark : AppTheme.verifiedBadgeBgLight;
      fg = isDark ? AppTheme.verifiedBadgeDark : AppTheme.verifiedBadgeLight;
      border = isDark ? const Color(0xFF065F46) : const Color(0xFFA7F3D0);
    } else if (matched > 0) {
      bg = isDark ? const Color(0xFF451A03) : const Color(0xFFFFFBEB);
      fg = isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309);
      border = isDark ? const Color(0xFF92400E) : const Color(0xFFFDE68A);
    } else {
      bg = isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9);
      fg = isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569);
      border = isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isStrong ? Icons.auto_awesome_rounded : Icons.insights_rounded,
            size: 13,
            color: fg,
          ),
          const SizedBox(width: 4),
          Text(
            '$matched/$total skill match',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
