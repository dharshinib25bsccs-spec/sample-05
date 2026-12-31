import 'package:material_ui/material_ui.dart';

import '../models/intern_hunt_models.dart';
import '../providers/app_state.dart';
import '../screens/profile_screen.dart';

/// Returns true when the student has completed the core profile fields
/// needed for a one-tap internship application.
bool isProfileReadyForOneTap(StudentProfile profile) {
  return profile.fullName.trim().isNotEmpty &&
      profile.email.trim().contains('@') &&
      profile.college.trim().isNotEmpty &&
      profile.degree.trim().isNotEmpty &&
      profile.skills.isNotEmpty;
}

/// Executes the One-Tap Apply flow:
/// - If the student's profile is incomplete, prompts them to finish it.
/// - Otherwise, immediately submits the application using saved profile data
///   and displays a confirmation toast.
Future<void> handleOneTapApply(
  BuildContext context,
  Internship internship,
) async {
  final appState = AppStateScope.of(context);
  final profile = appState.profile;

  if (!isProfileReadyForOneTap(profile)) {
    final goToProfile = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Complete Your Profile'),
        content: const Text(
          'Please add your name, email, university, major, and at least one skill before using One-Tap Apply.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Later'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Finish Profile'),
          ),
        ],
      ),
    );

    if (goToProfile == true && context.mounted) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Complete Profile')),
            body: const SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: ProfileScreen(),
            ),
          ),
        ),
      );
    }
    return;
  }

  await appState.submitOneTapApplication(
    internship.id,
    notes: 'Applied with saved profile (${profile.fullName}, ${profile.email}).',
  );

  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        'Applied to ${internship.title} at ${internship.organization} using your saved profile!',
      ),
      behavior: SnackBarBehavior.floating,
    ),
  );
}
