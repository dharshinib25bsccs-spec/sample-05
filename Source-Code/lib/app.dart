import 'package:material_ui/material_ui.dart';

import 'providers/app_state.dart';
import 'screens/applications_screen.dart';
import 'screens/discover_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/reviews_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/app_shell.dart';

class RainWaterApp extends StatefulWidget {
  const RainWaterApp({super.key});

  @override
  State<RainWaterApp> createState() => _RainWaterAppState();
}

class _RainWaterAppState extends State<RainWaterApp> {
  final ThemeMode _themeMode = ThemeMode.system;
  final AppState _appState = AppState();
  AppRoute _selectedRoute = AppRoute.discover;

  @override
  void initState() {
    super.initState();
    _appState.load();
  }

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      state: _appState,
      child: MaterialApp(
        title: 'InternHunt',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: _themeMode,
        home: AppShell(
          selectedRoute: _selectedRoute,
          onRouteSelected: (route) => setState(() => _selectedRoute = route),
          child: switch (_selectedRoute) {
            AppRoute.discover => const DiscoverScreen(),
            AppRoute.applications => const ApplicationsScreen(),
            AppRoute.reviews => const ReviewsScreen(),
            AppRoute.profile => const ProfileScreen(),
          },
        ),
      ),
    );
  }
}

class _RoutePlaceholderView extends StatelessWidget {
  const _RoutePlaceholderView({required this.route});

  final AppRoute route;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(route.activeIcon, color: colorScheme.secondary, size: 26),
                const SizedBox(width: 10),
                Text(route.label, style: textTheme.headlineMedium),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'You are viewing the ${route.label} page in InternHunt.',
              style: textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
