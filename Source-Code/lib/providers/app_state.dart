import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/mock_data.dart';
import '../models/intern_hunt_models.dart';

/// Centralized state store for InternHunt backed by [SharedPreferences].
///
/// Manages:
/// - Student profile
/// - Saved / bookmarked internships
/// - Submitted one-tap applications
/// - Application status updates
class AppState extends ChangeNotifier {
  static const String _profileKey = 'internhunt_profile_v1';
  static const String _savedKey = 'internhunt_saved_ids_v1';
  static const String _applicationsKey = 'internhunt_applications_v1';

  StudentProfile _profile = MockData.studentProfile;
  Set<String> _savedInternshipIds = {};
  List<InternshipApplication> _applications = List<InternshipApplication>.from(
    MockData.applications,
  );
  List<InternReview> _reviews = List<InternReview>.from(MockData.reviews);
  bool _isLoaded = false;

  StudentProfile get profile => _profile;
  Set<String> get savedInternshipIds => Set.unmodifiable(_savedInternshipIds);
  List<InternshipApplication> get applications => List.unmodifiable(_applications);
  List<Internship> get internships => MockData.internships;
  List<InternReview> get reviews => List.unmodifiable(_reviews);
  bool get isLoaded => _isLoaded;

  List<Internship> get savedInternships => internships
      .where((item) => _savedInternshipIds.contains(item.id))
      .toList(growable: false);

  /// Loads persisted state from local storage.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();

    final profileRaw = prefs.getString(_profileKey);
    if (profileRaw != null) {
      final map = jsonDecode(profileRaw) as Map<String, dynamic>;
      _profile = StudentProfile(
        id: map['id'] as String? ?? MockData.studentProfile.id,
        fullName: map['fullName'] as String? ?? MockData.studentProfile.fullName,
        email: map['email'] as String? ?? MockData.studentProfile.email,
        college: map['college'] as String? ?? MockData.studentProfile.college,
        degree: map['degree'] as String? ?? MockData.studentProfile.degree,
        graduationYear:
            map['graduationYear'] as int? ?? MockData.studentProfile.graduationYear,
        bio: map['bio'] as String? ?? MockData.studentProfile.bio,
        skills: (map['skills'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            MockData.studentProfile.skills,
        preferredLocations: (map['preferredLocations'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            MockData.studentProfile.preferredLocations,
        preferredRoles: (map['preferredRoles'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            MockData.studentProfile.preferredRoles,
        portfolioUrl: map['portfolioUrl'] as String?,
        linkedInUrl: map['linkedInUrl'] as String?,
      );
    }

    final savedList = prefs.getStringList(_savedKey);
    if (savedList != null) {
      _savedInternshipIds = savedList.toSet();
    } else {
      _savedInternshipIds = _applications
          .where((a) => a.status == ApplicationStatus.saved)
          .map((a) => a.internshipId)
          .toSet();
    }

    final appsRaw = prefs.getString(_applicationsKey);
    if (appsRaw != null) {
      final decoded = jsonDecode(appsRaw) as List<dynamic>;
      _applications = decoded.map((entry) {
        final map = entry as Map<String, dynamic>;
        final statusName = map['status'] as String? ?? ApplicationStatus.applied.name;
        final status = ApplicationStatus.values.firstWhere(
          (value) => value.name == statusName,
          orElse: () => ApplicationStatus.applied,
        );
        return InternshipApplication(
          id: map['id'] as String,
          internshipId: map['internshipId'] as String,
          status: status,
          appliedDate: map['appliedDate'] as String,
          lastUpdated: map['lastUpdated'] as String,
          notes: map['notes'] as String?,
        );
      }).toList();
    }

    _isLoaded = true;
    notifyListeners();
  }

  /// Updates the student profile and persists it.
  Future<void> updateProfile(StudentProfile updated) async {
    _profile = updated;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(_profile.toJson()));
  }

  /// Returns whether an internship is saved/bookmarked.
  bool isSaved(String internshipId) => _savedInternshipIds.contains(internshipId);

  /// Toggles the saved/bookmarked state of an internship and persists it.
  Future<void> toggleSaved(String internshipId) async {
    if (_savedInternshipIds.contains(internshipId)) {
      _savedInternshipIds.remove(internshipId);
    } else {
      _savedInternshipIds.add(internshipId);
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_savedKey, _savedInternshipIds.toList());
  }

  /// Returns the application for a given internship ID, if one exists.
  InternshipApplication? applicationFor(String internshipId) {
    for (final app in _applications) {
      if (app.internshipId == internshipId) return app;
    }
    return null;
  }

  /// Returns true if the student has actively submitted an application.
  bool hasApplied(String internshipId) {
    final app = applicationFor(internshipId);
    return app != null && app.status != ApplicationStatus.saved;
  }

  /// Submits a one-tap application for the given internship and persists it.
  Future<void> submitOneTapApplication(
    String internshipId, {
    String? notes,
  }) async {
    final today = DateTime.now().toIso8601String().split('T').first;
    final existingIndex = _applications.indexWhere(
      (a) => a.internshipId == internshipId,
    );

    if (existingIndex >= 0) {
      final existing = _applications[existingIndex];
      // Prevent duplicate submissions once already applied.
      if (existing.status != ApplicationStatus.saved) {
        return;
      }
      _applications[existingIndex] = InternshipApplication(
        id: existing.id,
        internshipId: internshipId,
        status: ApplicationStatus.applied,
        appliedDate: today,
        lastUpdated: today,
        notes: notes ?? existing.notes,
      );
    } else {
      _applications.insert(
        0,
        InternshipApplication(
          id: 'app-${DateTime.now().millisecondsSinceEpoch}',
          internshipId: internshipId,
          status: ApplicationStatus.applied,
          appliedDate: today,
          lastUpdated: today,
          notes: notes ?? 'Submitted via one-tap apply.',
        ),
      );
    }

    notifyListeners();
    await _persistApplications();
  }

  /// Updates an application's status and persists it.
  Future<void> updateApplicationStatus(
    String internshipId,
    ApplicationStatus newStatus, {
    String? notes,
  }) async {
    final today = DateTime.now().toIso8601String().split('T').first;
    final index = _applications.indexWhere((a) => a.internshipId == internshipId);
    if (index < 0) return;

    final existing = _applications[index];
    _applications[index] = InternshipApplication(
      id: existing.id,
      internshipId: internshipId,
      status: newStatus,
      appliedDate: existing.appliedDate,
      lastUpdated: today,
      notes: notes ?? existing.notes,
    );

    notifyListeners();
    await _persistApplications();
  }

  /// Prepends a newly submitted intern review to state immediately.
  void addReview(InternReview review) {
    _reviews.insert(0, review);
    notifyListeners();
  }

  /// Resets local storage back to initial mock data.
  Future<void> resetDemoData() async {
    _profile = MockData.studentProfile;
    _applications = List<InternshipApplication>.from(MockData.applications);
    _savedInternshipIds = _applications
        .where((a) => a.status == ApplicationStatus.saved)
        .map((a) => a.internshipId)
        .toSet();
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_profileKey);
    await prefs.remove(_savedKey);
    await prefs.remove(_applicationsKey);
  }

  Future<void> _persistApplications() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_applications.map((a) => a.toJson()).toList());
    await prefs.setString(_applicationsKey, encoded);
  }
}

/// Provides [AppState] to the widget tree with automatic rebuilds on changes.
class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope not found in widget tree.');
    return scope!.notifier!;
  }
}
