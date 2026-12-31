import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Top-level navigation routes for the InternHunt application shell.
enum AppRoute {
  discover(label: 'Discover', icon: Icons.explore_outlined, activeIcon: Icons.explore),
  applications(label: 'Applications', icon: Icons.work_outline, activeIcon: Icons.work),
  reviews(label: 'Reviews', icon: Icons.rate_review_outlined, activeIcon: Icons.rate_review),
  profile(label: 'Profile', icon: Icons.person_outline, activeIcon: Icons.person);

  const AppRoute({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// Main responsive application layout shell with a top navigation bar,
/// mobile drawer, scrollable page body, and clean footer.
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.selectedRoute,
    required this.onRouteSelected,
    required this.child,
  });

  final AppRoute selectedRoute;
  final ValueChanged<AppRoute> onRouteSelected;
  final Widget child;

  static const double _desktopBreakpoint = 768;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= _desktopBreakpoint;

    return Scaffold(
      appBar: _TopNavBar(
        selectedRoute: selectedRoute,
        onRouteSelected: onRouteSelected,
        isDesktop: isDesktop,
      ),
      drawer: isDesktop
          ? null
          : _MobileNavDrawer(
              selectedRoute: selectedRoute,
              onRouteSelected: (route) {
                Navigator.of(context).pop();
                onRouteSelected(route);
              },
            ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 32 : 16,
                      vertical: 24,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1200),
                        child: child,
                      ),
                    ),
                  ),
                  _AppFooter(
                    selectedRoute: selectedRoute,
                    onRouteSelected: onRouteSelected,
                    isDesktop: isDesktop,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _InternHuntLogo extends StatelessWidget {
  const _InternHuntLogo({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: isDark ? AppTheme.accentTealLight : AppTheme.primaryNavy,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.work_rounded,
                size: 19,
                color: isDark ? const Color(0xFF042F2E) : AppTheme.accentTealLight,
              ),
            ),
            const SizedBox(width: 10),
            RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                  color: colorScheme.onSurface,
                ),
                children: [
                  const TextSpan(text: 'Intern'),
                  TextSpan(
                    text: 'Hunt',
                    style: TextStyle(color: colorScheme.secondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopNavBar extends StatelessWidget implements PreferredSizeWidget {
  const _TopNavBar({
    required this.selectedRoute,
    required this.onRouteSelected,
    required this.isDesktop,
  });

  final AppRoute selectedRoute;
  final ValueChanged<AppRoute> onRouteSelected;
  final bool isDesktop;

  @override
  Size get preferredSize => const Size.fromHeight(68);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: colorScheme.surface,
      child: Container(
        height: preferredSize.height,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: colorScheme.outline),
          ),
        ),
        padding: EdgeInsets.symmetric(horizontal: isDesktop ? 32 : 12),
        child: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Row(
                children: [
                  if (!isDesktop)
                    IconButton(
                      icon: const Icon(Icons.menu_rounded),
                      tooltip: 'Open navigation menu',
                      onPressed: () => Scaffold.of(context).openDrawer(),
                    ),
                  _InternHuntLogo(
                    onTap: () => onRouteSelected(AppRoute.discover),
                  ),
                  const Spacer(),
                  if (isDesktop)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: AppRoute.values.map((route) {
                        final isActive = route == selectedRoute;
                        return Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: _DesktopNavLink(
                            route: route,
                            isActive: isActive,
                            onTap: () => onRouteSelected(route),
                          ),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DesktopNavLink extends StatelessWidget {
  const _DesktopNavLink({
    required this.route,
    required this.isActive,
    required this.onTap,
  });

  final AppRoute route;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final activeBg = colorScheme.secondaryContainer.withValues(alpha: 0.75);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: isActive ? activeBg : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: isActive
              ? Border.all(color: colorScheme.secondary.withValues(alpha: 0.35))
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? route.activeIcon : route.icon,
              size: 18,
              color: isActive ? colorScheme.secondary : colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 7),
            Text(
              route.label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? colorScheme.secondary : colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MobileNavDrawer extends StatelessWidget {
  const _MobileNavDrawer({
    required this.selectedRoute,
    required this.onRouteSelected,
  });

  final AppRoute selectedRoute;
  final ValueChanged<AppRoute> onRouteSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Drawer(
      backgroundColor: colorScheme.surface,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: _InternHuntLogo(
                onTap: () => onRouteSelected(AppRoute.discover),
              ),
            ),
            Divider(color: colorScheme.outline, height: 1),
            const SizedBox(height: 8),
            ...AppRoute.values.map((route) {
              final isActive = route == selectedRoute;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  selected: isActive,
                  selectedTileColor: colorScheme.secondaryContainer.withValues(alpha: 0.75),
                  leading: Icon(
                    isActive ? route.activeIcon : route.icon,
                    color: isActive ? colorScheme.secondary : colorScheme.onSurfaceVariant,
                  ),
                  title: Text(
                    route.label,
                    style: TextStyle(
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                      color: isActive ? colorScheme.secondary : colorScheme.onSurface,
                    ),
                  ),
                  onTap: () => onRouteSelected(route),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _AppFooter extends StatelessWidget {
  const _AppFooter({
    required this.selectedRoute,
    required this.onRouteSelected,
    required this.isDesktop,
  });

  final AppRoute selectedRoute;
  final ValueChanged<AppRoute> onRouteSelected;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final links = AppRoute.values.map((route) {
      final isActive = route == selectedRoute;
      return TextButton(
        onPressed: () => onRouteSelected(route),
        style: TextButton.styleFrom(
          foregroundColor: isActive ? colorScheme.secondary : colorScheme.onSurfaceVariant,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Text(
          route.label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      );
    }).toList();

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          top: BorderSide(color: colorScheme.outline),
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 32 : 16,
        vertical: 20,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: isDesktop
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _InternHuntLogo(
                          onTap: () => onRouteSelected(AppRoute.discover),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Career-specific internship discovery platform.',
                          style: textTheme.bodyMedium?.copyWith(fontSize: 13),
                        ),
                      ],
                    ),
                    Wrap(spacing: 4, children: links),
                    Text(
                      '© 2026 InternHunt',
                      style: textTheme.bodyMedium?.copyWith(fontSize: 12),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _InternHuntLogo(
                      onTap: () => onRouteSelected(AppRoute.discover),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Career-specific internship discovery platform.',
                      style: textTheme.bodyMedium?.copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    Wrap(spacing: 6, runSpacing: 4, children: links),
                    const SizedBox(height: 12),
                    Text(
                      '© 2026 InternHunt',
                      style: textTheme.bodyMedium?.copyWith(fontSize: 12),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
