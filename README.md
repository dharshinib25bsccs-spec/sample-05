# InternHunt

**InternHunt** is a career-specific internship discovery platform built with Flutter. It helps students discover verified internships across **Companies**, **Startups**, and **NGOs**, compare their skills against role requirements, read verified past-intern reviews, apply in one tap, and track every application from a single dashboard.

---

## Key Features

- **Smart Discovery & Multi-Filtering**
  - Responsive **1 / 2 / 3-column** internship grid with live debounced search across titles, organizations, descriptions, and skills.
  - Desktop sidebar / mobile collapsible drawer to filter by **organization type**, **location**, **duration** (`1–3`, `3–6`, `6+` months), **minimum stipend**, and **multi-select skill tags**.
  - Sorting controls (**Newest**, **Highest stipend**, **Shortest duration**), removable active filter chips, and URL query parameter sync (`q`, `type`, `loc`, `dur`, `stipend`, `skills`, `sort`).
- **One-Tap Apply & Duplicate Prevention**
  - Checks whether the student's profile is complete before applying and prompts them to finish it if needed.
  - Immediately submits applications using saved profile data, shows a confirmation toast, disables duplicate submissions, and lets students inspect the **Submitted Application Snapshot** on the detail page.
- **Application Tracker Dashboard**
  - Dynamic summary metric cards: **Total Applied**, **In Review**, **Shortlisted**, and **Offers Received**.
  - Switchable **Table** list view and **Status Pipeline** view grouped by stage: **Applied**, **Under Review**, **Interview**, **Offer**, and **Rejected**.
- **Verified Intern Reviews**
  - Dedicated Reviews page searchable by role or organization and filterable by org type.
  - Verified intern badges, 5-star ratings, pros/cons highlights, **Helpful** upvote buttons, sorting (**Most recent**, **Highest rated**, **Most helpful**), and an interactive **Share Your Experience** submission modal.
- **Student Profile & Skill Matching**
  - Save profile details once (name, email, university, major, graduation year, bio, portfolio/GitHub, LinkedIn, resume link) with local persistence via `SharedPreferences`.
  - Interactive **Skills Tag Manager** with a live **Profile Strength** completion meter and **Skill Match** badges (`X/Y skill match`) on every card and detail view.

---

## Local Setup Instructions

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (`^3.14.3` or compatible)
- Chrome (for web) or an Android emulator / device

### Steps
```bash
# 1. Navigate to the Flutter app directory
cd Source-Code

# 2. Install dependencies
flutter pub get

# 3. Run static analysis
flutter analyze

# 4. Run the app (web or mobile)
flutter run -d chrome
# or
flutter run
```

---

## Project Folder Structure

```text
sample-05/
├── README.md
├── CHANGELOG.md
├── assets/
└── Source-Code/
    ├── pubspec.yaml
    ├── lib/
    │   ├── main.dart
    │   ├── app.dart
    │   ├── theme/
    │   │   └── app_theme.dart              # Deep navy/slate & emerald/teal theme
    │   ├── models/
    │   │   └── intern_hunt_models.dart     # Internship, Profile, Application, Review schemas
    │   ├── data/
    │   │   └── mock_data.dart              # 16 internships, 1 profile, 6 apps, 12 reviews
    │   ├── providers/
    │   │   └── app_state.dart              # Centralized state + SharedPreferences persistence
    │   ├── utils/
    │   │   ├── one_tap_apply.dart          # Profile check + One-Tap Apply handler
    │   │   └── url_sync.dart               # URL query parameter read/write helper
    │   ├── widgets/
    │   │   ├── app_shell.dart              # Responsive top nav, drawer & footer
    │   │   ├── internship_card.dart        # Reusable internship listing card
    │   │   ├── filter_panel.dart           # Multi-filter sidebar/drawer panel
    │   │   ├── skill_match_badge.dart      # Smart profile vs. role skill match badge
    │   │   ├── share_experience_modal.dart # Interactive review submission modal
    │   │   └── skeleton_loader.dart        # Subtle animated skeleton placeholders
    │   └── screens/
    │       ├── discover_screen.dart        # Hero, search, filters, sort & grid
    │       ├── internship_detail_screen.dart # Full details, snapshot & reviews
    │       ├── applications_screen.dart    # Metrics, Table & Pipeline views
    │       ├── reviews_screen.dart         # Verified reviews browser, upvotes & sort
    │       └── profile_screen.dart         # Profile form, skills manager & strength bar
    └── test/
        └── widget_test.dart
```
