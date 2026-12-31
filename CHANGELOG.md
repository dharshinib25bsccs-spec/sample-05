# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [5b838e8] - 2026-12-31 15:36:38 IST

- **Progression**: `193c195` --> `f844ff6` --> `5b838e8`
- **Old Commit Hash**: `193c195`
- **New Commit Hash**: `5b838e8`
- **Timestamp (IST)**: `2026-12-31 15:36:38 IST`
- **Commit Message**: `Documentation & github README`

### Progression Summary
Rewrote `README.md` with a clear overview of **InternHunt**, a career-specific internship discovery platform.
Documented key features: smart discovery & multi-filtering, one-tap apply & duplicate prevention, application tracker dashboard, verified intern reviews, and student profile & skill matching.
Added local setup instructions (`flutter pub get`, `flutter analyze`, `flutter run`) and a complete project folder structure tree.
Tracked the updated keylogger log `setup/keylogger/Windows/logs/2026-12-31__15-00-00.log`.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__15-00-00.log` gained 3 new lines from this session window.
The commit changes match the user's request to update `README.md` with the InternHunt overview, key features, local setup instructions, and project folder structure.
The commit builder was invoked with commit message `Documentation & github README`.
No unrelated edits were included in this commit.

---

## [193c195] - 2026-12-31 15:32:03 IST

- **Progression**: `0de3058` --> `0b794d6` --> `193c195`
- **Old Commit Hash**: `0de3058`
- **New Commit Hash**: `193c195`
- **Timestamp (IST)**: `2026-12-31 15:32:03 IST`
- **Commit Message**: `error boundaries skeleton and build check`

### Progression Summary
Added `Source-Code/lib/widgets/skeleton_loader.dart` implementing `SkeletonBox` and `InternshipSkeletonGrid` with subtle fade-pulsing animations.
Updated `Source-Code/lib/screens/discover_screen.dart` to display `InternshipSkeletonGrid(count: 3)` while `!appState.isLoaded`.
Attempted `flutter analyze` to verify compilation; `flutter` CLI was not on `PATH` in this environment.
Tracked the updated keylogger log `setup/keylogger/Windows/logs/2026-12-31__15-00-00.log`.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__15-00-00.log` gained 3 new lines from this session window.
The commit changes match the user's request for subtle skeleton loading states and build check.
The commit builder was invoked with commit message `error boundaries skeleton and build check`.
No unrelated edits were included in this commit.

---

## [0de3058] - 2026-12-31 15:27:54 IST

- **Progression**: `7c6be49` --> `794cb7f` --> `0de3058`
- **Old Commit Hash**: `7c6be49`
- **New Commit Hash**: `0de3058`
- **Timestamp (IST)**: `2026-12-31 15:27:54 IST`
- **Commit Message**: `status simulation and notes`

### Progression Summary
Updated `Source-Code/lib/screens/applications_screen.dart` to support toggling between a clean **Table** view and a **Status Pipeline** view.
Implemented `_ApplicationsTableView` with a horizontally scrollable `DataTable` displaying Role, Organization, Applied Date, Status pill, and View action.
Implemented `_ApplicationsPipelineView` grouping applications by stage: **Applied**, **Under Review**, **Interview**, **Offer**, and **Rejected**.
Tracked the updated keylogger log `setup/keylogger/Windows/logs/2026-12-31__15-00-00.log`.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__15-00-00.log` gained 3 new lines from this session window.
The commit changes match the user's request for an application tracking view supporting both a table list and a stage-grouped pipeline view.
The commit builder was invoked with commit message `status simulation and notes`.
No unrelated edits were included in this commit.

---

## [7c6be49] - 2026-12-31 15:22:30 IST

- **Progression**: `676d966` --> `ff63b22` --> `7c6be49`
- **Old Commit Hash**: `676d966`
- **New Commit Hash**: `7c6be49`
- **Timestamp (IST)**: `2026-12-31 15:22:30 IST`
- **Commit Message**: `application tracker dashboard`

### Progression Summary
Added `Source-Code/lib/screens/applications_screen.dart` implementing the Applications tracker dashboard.
Displayed dynamic summary metric cards at the top: **Total Applied**, **In Review**, **Shortlisted**, and **Offers Received**, calculated from `AppStateScope`.
Listed submitted applications with title, organization, applied date, notes, color-coded status pills, and a **View** button opening `InternshipDetailScreen`.
Wired `ApplicationsScreen` into `Source-Code/lib/app.dart` for `AppRoute.applications` and tracked the updated keylogger log.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__15-00-00.log` gained 3 new lines from this session window.
The commit changes match the user's request for an Applications page with dynamic summary metric cards.
The commit builder was invoked with commit message `application tracker dashboard`.
No unrelated edits were included in this commit.

---

## [676d966] - 2026-12-31 15:17:03 IST

- **Progression**: `c4b4000` --> `db7f306` --> `676d966`
- **Old Commit Hash**: `c4b4000`
- **New Commit Hash**: `676d966`
- **Timestamp (IST)**: `2026-12-31 15:17:03 IST`
- **Commit Message**: `Applied state & duplicate prevention`

### Progression Summary
Updated `Source-Code/lib/providers/app_state.dart` to guard `submitOneTapApplication(...)` against duplicate submissions when an active application already exists.
Updated `Source-Code/lib/screens/internship_detail_screen.dart` so submitted internships show a disabled **Applied** state and a **View Snapshot** button.
Added the **Submitted Application Snapshot** dialog displaying status, applied date, last updated date, applicant profile summary, and submission notes.
Tracked the updated keylogger log `setup/keylogger/Windows/logs/2026-12-31__15-00-00.log`.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__15-00-00.log` gained 3 new lines from this session window.
The commit changes match the user's request for disabled applied state, duplicate prevention, and viewing the submitted snapshot from the detail page.
The commit builder was invoked with commit message `Applied state & duplicate prevention`.
No unrelated edits were included in this commit.

---

## [c4b4000] - 2026-12-31 15:12:49 IST

- **Progression**: `d2a412e` --> `b7f910c` --> `c4b4000`
- **Old Commit Hash**: `d2a412e`
- **New Commit Hash**: `c4b4000`
- **Timestamp (IST)**: `2026-12-31 15:12:49 IST`
- **Commit Message**: `One tap application action`

### Progression Summary
Added `Source-Code/lib/utils/one_tap_apply.dart` implementing `isProfileReadyForOneTap(profile)` and `handleOneTapApply(context, internship)`.
If a student's profile is incomplete, displays a dialog prompting them to finish it with a **Finish Profile** button navigating to `ProfileScreen`.
If complete, submits the application immediately using saved profile data and shows a floating confirmation toast.
Updated `Source-Code/lib/screens/discover_screen.dart` and `Source-Code/lib/screens/internship_detail_screen.dart` to use `handleOneTapApply`, and tracked the updated keylogger log.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__15-00-00.log` gained 1 new line from this session window.
The commit changes match the user's request for the One-Tap Apply button with profile completeness check, redirect prompt, and confirmation toast.
The commit builder was invoked with commit message `One tap application action`.
No unrelated edits were included in this commit.

---

## [d2a412e] - 2026-12-31 15:05:40 IST

- **Progression**: `36f9f41` --> `25fbe08` --> `d2a412e`
- **Old Commit Hash**: `36f9f41`
- **New Commit Hash**: `d2a412e`
- **Timestamp (IST)**: `2026-12-31 15:05:40 IST`
- **Commit Message**: `skill match indicator`

### Progression Summary
Added `Source-Code/lib/widgets/skill_match_badge.dart` implementing a smart `SkillMatchBadge` comparing student profile skills with internship required skills (`X/Y skill match`).
Color-coded badges for strong matches (`>= 50%` emerald/teal), partial matches (amber), and zero matches (neutral slate) with light/dark mode support.
Added `SkillMatchBadge` to both `Source-Code/lib/widgets/internship_card.dart` and `Source-Code/lib/screens/internship_detail_screen.dart`.
Tracked the updated keylogger log `setup/keylogger/Windows/logs/2026-12-31__15-00-00.log`.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__15-00-00.log` gained 4 new lines from this session window.
The commit changes match the user's request for a smart matching badge on internship cards and the detail view comparing profile vs. required skills.
The commit builder was invoked with commit message `skill match indicator`.
No unrelated edits were included in this commit.

---

## [36f9f41] - 2026-12-31 15:01:53 IST

- **Progression**: `f9d5a09` --> `e8e994a` --> `36f9f41`
- **Old Commit Hash**: `f9d5a09`
- **New Commit Hash**: `36f9f41`
- **Timestamp (IST)**: `2026-12-31 15:01:53 IST`
- **Commit Message**: `Interactive skills manager & completion meter`

### Progression Summary
Updated `Source-Code/lib/screens/profile_screen.dart` to add a dynamic **Profile Strength** progress bar calculating completion percentage across 10 profile fields.
Added an interactive **Skills Tag Manager** allowing students to add and remove technical and soft skill tags, plus one-tap quick-add suggestions.
Connected skill tag changes directly to the Profile Strength meter and persisted them via `AppState.updateProfile(...)`.
Tracked the updated keylogger logs (`2026-12-31__14-20-34.log` and `2026-12-31__15-00-00.log`).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__15-00-00.log` is newly created and empty (0 bytes) for the latest session window.
The prior log, `setup/keylogger/Windows/logs/2026-12-31__14-20-34.log`, gained 5 new lines from earlier activity.
The commit changes match the user's request for an interactive skills tag manager and dynamic profile strength progress bar.
The commit builder was invoked with commit message `Interactive skills manager & completion meter`.

---

## [f9d5a09] - 2026-12-31 14:55:40 IST

- **Progression**: `0eb0d84` --> `c4ed643` --> `f9d5a09`
- **Old Commit Hash**: `0eb0d84`
- **New Commit Hash**: `f9d5a09`
- **Timestamp (IST)**: `2026-12-31 14:55:40 IST`
- **Commit Message**: `Student portfolio builder page`

### Progression Summary
Added `Source-Code/lib/screens/profile_screen.dart` implementing the student profile builder page for one-tap applications.
Included validated fields for Full Name, Email, University/College, Degree/Major, Graduation Year, Bio, Portfolio/GitHub URL, LinkedIn URL, and a Resume Upload/Link placeholder.
Connected the form to `AppStateScope.of(context).updateProfile(...)` so student details persist locally across reloads.
Wired `ProfileScreen` into `Source-Code/lib/app.dart` for `AppRoute.profile` and tracked the updated keylogger log.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__14-20-34.log` gained 3 new lines from this session window.
The commit changes match the user's request for a profile page with name, university/major, graduation year, bio, portfolio/GitHub/LinkedIn links, and resume placeholder.
The commit builder was invoked with commit message `Student portfolio builder page`.
No unrelated edits were included in this commit.

---

## [0eb0d84] - 2026-12-31 14:51:31 IST

- **Progression**: `eb4c4ff` --> `1ed555a` --> `0eb0d84`
- **Old Commit Hash**: `eb4c4ff`
- **New Commit Hash**: `0eb0d84`
- **Timestamp (IST)**: `2026-12-31 14:51:31 IST`
- **Commit Message**: `Helpful votes & review sorting`

### Progression Summary
Updated `Source-Code/lib/screens/reviews_screen.dart` to add interactive **Helpful** upvote buttons with live counts to every intern review card.
Added a `_ReviewSortOption` dropdown supporting **Most recent**, **Highest rated**, and **Most helpful**.
Highlighted upvoted buttons with the emerald/teal accent palette and dynamically reordered reviews when sorting changes.
Tracked the updated keylogger log `setup/keylogger/Windows/logs/2026-12-31__14-20-34.log`.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__14-20-34.log` gained 1 new line from this session window.
The commit changes match the user's request for Helpful upvote buttons and a sort dropdown for `Most recent`, `Highest rated`, and `Most helpful`.
The commit builder was invoked with commit message `Helpful votes & review sorting`.
No unrelated edits were included in this commit.

---

## [eb4c4ff] - 2026-12-31 14:47:40 IST

- **Progression**: `b552711` --> `ad6d885` --> `eb4c4ff`
- **Old Commit Hash**: `b552711`
- **New Commit Hash**: `eb4c4ff`
- **Timestamp (IST)**: `2026-12-31 14:47:40 IST`
- **Commit Message**: `submit review form`

### Progression Summary
Added `Source-Code/lib/widgets/share_experience_modal.dart` implementing the interactive **Share Your Experience** review submission dialog.
Included an interactive 1–5 star rating picker and validated fields for Organization, Role Taken, Duration, Headline, Pros, and Cons.
Updated `Source-Code/lib/providers/app_state.dart` to store mutable reviews and added `addReview(InternReview)` to immediately append new reviews to state.
Added a **Share Your Experience** button to `Source-Code/lib/screens/reviews_screen.dart` and tracked the updated keylogger log.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__14-20-34.log` gained 4 new lines from this session window.
The commit changes match the user's request for an interactive review submission modal with validation and immediate state append.
The commit builder was invoked with commit message `submit review form`.
No unrelated edits were included in this commit.

---

## [b552711] - 2026-12-31 14:43:22 IST

- **Progression**: `e45db7e` --> `a828d3b` --> `b552711`
- **Old Commit Hash**: `e45db7e`
- **New Commit Hash**: `b552711`
- **Timestamp (IST)**: `2026-12-31 14:43:22 IST`
- **Commit Message**: `Standalonne reviews/insights page`

### Progression Summary
Added `Source-Code/lib/screens/reviews_screen.dart` implementing a dedicated Reviews page for browsing verified intern experiences.
Added live search by role or organization and filter chips for `All`, `Companies`, `Startups`, and `NGOs`.
Displayed review cards with **Verified Intern** badges, organization type chips, 5-star ratings, titles, and full comments.
Wired `ReviewsScreen` into `Source-Code/lib/app.dart` for `AppRoute.reviews` and tracked the updated keylogger logs.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__14-20-34.log` is newly created and empty (0 bytes) for the latest session window.
The prior log, `setup/keylogger/Windows/logs/2026-12-31__13-00-16.log`, gained 4 new lines from earlier activity.
The commit changes match the user's request for a standalone Reviews page searchable by role/organization and filterable by org type.
The commit builder was invoked with commit message `Standalonne reviews/insights page`.

---

## [e45db7e] - 2026-12-31 13:31:04 IST

- **Progression**: `0de8c94` --> `72c48bf` --> `e45db7e`
- **Old Commit Hash**: `0de8c94`
- **New Commit Hash**: `e45db7e`
- **Timestamp (IST)**: `2026-12-31 13:31:04 IST`
- **Commit Message**: `verified intern experiences section`

### Progression Summary
Updated `Source-Code/lib/screens/internship_detail_screen.dart` to add a **Verified Intern Experiences** section below Organization Overview.
Displayed matching past intern reviews with reviewer name, prominent emerald/teal **Verified Intern** badge, role taken, tenure, and 5-star ratings.
Added review titles, comments, and **Pros** / **Cons** highlights plus an empty-state note when no reviews exist yet.
Tracked the updated keylogger log `setup/keylogger/Windows/logs/2026-12-31__13-00-16.log`.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__13-00-16.log` gained 3 new lines from this session window.
The commit changes match the user's request for a Verified Intern Experiences section inside the internship detail view with star ratings, role, tenure, pros/cons, and verified badge.
The commit builder was invoked with commit message `verified intern experiences section`.
No unrelated edits were included in this commit.

---

## [0de8c94] - 2026-12-31 13:26:33 IST

- **Progression**: `3a1d6db` --> `7200d58` --> `0de8c94`
- **Old Commit Hash**: `3a1d6db`
- **New Commit Hash**: `0de8c94`
- **Timestamp (IST)**: `2026-12-31 13:26:33 IST`
- **Commit Message**: `Internship detail view/routine`

### Progression Summary
Added `Source-Code/lib/screens/internship_detail_screen.dart` implementing a dedicated detail page for individual internships.
Displayed the full role description, responsibilities, required vs. nice-to-have skills, perks & benefits, application deadline, and organization overview with verified review ratings.
Included persistent bookmark toggle and One-Tap Apply actions synced with `AppStateScope`.
Updated `Source-Code/lib/screens/discover_screen.dart` so Quick View navigates to `InternshipDetailScreen` and tracked the updated keylogger log.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__13-00-16.log` gained 3 new lines from this session window.
The commit changes match the user's request for a dedicated internship detail view with full description, responsibilities, skills split, perks, deadline, and organization overview.
The commit builder was invoked with commit message `Internship detail view/routine`.
No unrelated edits were included in this commit.

---

## [3a1d6db] - 2026-12-31 13:21:09 IST

- **Progression**: `2b87fcb` --> `7796681` --> `3a1d6db`
- **Old Commit Hash**: `2b87fcb`
- **New Commit Hash**: `3a1d6db`
- **Timestamp (IST)**: `2026-12-31 13:21:09 IST`
- **Commit Message**: `Real time search & URL sync`

### Progression Summary
Added `Source-Code/lib/utils/url_sync.dart` to parse and serialize active search queries, filters, and sort order (`q`, `type`, `loc`, `dur`, `stipend`, `skills`, `sort`) via URL query parameters.
Updated `Source-Code/lib/screens/discover_screen.dart` with a 250ms debounced search `Timer` and instant clear handling.
Expanded search matching across internship titles, organizations, descriptions, and required skills.
Restored initial Discover page search/filter/sort state from `UrlSync.readInitial()` and tracked the updated keylogger log.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__13-00-16.log` gained 3 new lines from this session window.
The commit changes match the user's request for real-time debounced search across titles, descriptions, and skills plus URL query parameter sync.
The commit builder was invoked with commit message `Real time search & URL sync`.
No unrelated edits were included in this commit.

---

## [2b87fcb] - 2026-12-31 13:16:06 IST

- **Progression**: `bfbdec1` --> `f8a826e` --> `2b87fcb`
- **Old Commit Hash**: `bfbdec1`
- **New Commit Hash**: `2b87fcb`
- **Timestamp (IST)**: `2026-12-31 13:16:06 IST`
- **Commit Message**: `Sorting & Active filter chips`

### Progression Summary
Updated `Source-Code/lib/screens/discover_screen.dart` to add a `_SortOption` dropdown supporting **Newest**, **Highest stipend**, and **Shortest duration**.
Added an active filter chips bar above the listing grid displaying removable `InputChip` tags with `'x'` remove buttons for search query, org type, location, duration, minimum stipend, and selected skills.
Added a **Clear all filters** action right alongside the active chips to reset search and filters in one tap.
Tracked the updated keylogger log `setup/keylogger/Windows/logs/2026-12-31__13-00-16.log`.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__13-00-16.log` gained 1 new line from this session window.
The commit changes match the user's request for sorting controls (`Newest`, `Highest stipend`, `Shortest duration`) and removable active filter chips with a clear-all action.
The commit builder was invoked with commit message `Sorting & Active filter chips`.
No unrelated edits were included in this commit.

---

## [bfbdec1] - 2026-12-31 13:10:17 IST

- **Progression**: `2381506` --> `2292593` --> `bfbdec1`
- **Old Commit Hash**: `2381506`
- **New Commit Hash**: `bfbdec1`
- **Timestamp (IST)**: `2026-12-31 13:10:17 IST`
- **Commit Message**: `Multi-filter sidebar/drawer`

### Progression Summary
Added `Source-Code/lib/widgets/filter_panel.dart` implementing `InternshipFilterPanel`, `InternshipFilters`, and `DurationBucket` (`1–3`, `3–6`, `6+` months).
Included multi-select skill chips, organization type chips, location dropdown, duration chips, minimum stipend range slider, active filter badge, and **Clear all**.
Updated `Source-Code/lib/screens/discover_screen.dart` to show the panel as a `280px` left sidebar on desktop and a collapsible bottom sheet drawer on mobile/tablet.
Synced the hero section's quick organization type chips with the filter state and tracked the updated keylogger log.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__13-00-16.log` gained 3 new lines from this session window.
The commit changes match the user's request for a desktop sidebar / mobile collapsible filter drawer across skills, organization type, location, duration, and stipend.
The commit builder was invoked with commit message `Multi-filter sidebar/drawer`.
No unrelated edits were included in this commit.

---

## [2381506] - 2026-12-31 13:01:22 IST

- **Progression**: `3f7d634` --> `0d62da8` --> `2381506`
- **Old Commit Hash**: `3f7d634`
- **New Commit Hash**: `2381506`
- **Timestamp (IST)**: `2026-12-31 13:01:22 IST`
- **Commit Message**: `Responsive Internship grid`

### Progression Summary
Updated `Source-Code/lib/screens/discover_screen.dart` to render `InternshipCard` components from the mock dataset in a responsive grid layout.
Configured breakpoints using `LayoutBuilder` and `Wrap`: 3 columns on desktop (`>= 1024px`), 2 columns on tablet (`>= 680px`), and 1 column on mobile.
Enhanced the empty-state UI when no internships match search or filters, adding a circular icon, message, and **Reset search & filters** button.
Tracked the updated keylogger logs (`2026-12-31__12-06-11.log` and `2026-12-31__13-00-16.log`).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__13-00-16.log` is newly created and empty (0 bytes) for the latest session window.
The prior log, `setup/keylogger/Windows/logs/2026-12-31__12-06-11.log`, gained 5 new lines from the preceding VS Code session.
No new text for the responsive grid request had flushed into the empty newest log file yet.
Staged changes match the responsive grid layout and empty-state UI enhancement in `discover_screen.dart`.

---

## [3f7d634] - 2026-12-31 12:54:22 IST

- **Progression**: `c8b120f` --> `a1ba1f7` --> `3f7d634`
- **Old Commit Hash**: `c8b120f`
- **New Commit Hash**: `3f7d634`
- **Timestamp (IST)**: `2026-12-31 12:54:22 IST`
- **Commit Message**: `internship listing card component`

### Progression Summary
Added reusable `Source-Code/lib/widgets/internship_card.dart` displaying organization name, verified icon, color-coded type badge (`Company` / `Startup` / `NGO`), and role title.
Included metadata for location (with `Remote`/`Hybrid`/`On-site`), duration, stipend, top 3 skill tags (with `+N more` indicator), bookmark toggle, and Quick View button.
Updated `Source-Code/lib/screens/discover_screen.dart` to use `InternshipCard` and added a Quick View modal bottom sheet with full details and One-Tap Apply.
Tracked the updated keylogger log `setup/keylogger/Windows/logs/2026-12-31__12-06-11.log`.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__12-06-11.log` gained 3 new lines capturing the prompt for a reusable internship card component.
It records requesting organization name, type badge, role title, location, duration, stipend, top 3 skill tags, bookmark toggle, and Quick View button.
It also logs running `git add .` and invoking the commit builder with commit message `internship listing card component`.
The recorded activity directly matches the new `InternshipCard` widget and `discover_screen.dart` update in this commit.

---

## [c8b120f] - 2026-12-31 12:38:48 IST

- **Progression**: `3e23ddb` --> `7d5c781` --> `c8b120f`
- **Old Commit Hash**: `3e23ddb`
- **New Commit Hash**: `c8b120f`
- **Timestamp (IST)**: `2026-12-31 12:38:48 IST`
- **Commit Message**: `landing/Hero section`

### Progression Summary
Added `Source-Code/lib/screens/discover_screen.dart` implementing the Discover page hero section with a verified badge, bold headline, and supporting subtitle.
Built a live keyword search bar (filtering by role, company, or skill) and quick filter chips for `All`, `Companies`, `Startups`, and `NGOs`.
Displayed filtered internship cards from `AppStateScope` with verified badges, metadata, skill tags, bookmark toggle, and one-tap apply actions.
Wired `DiscoverScreen` into `Source-Code/lib/app.dart` for `AppRoute.discover` and tracked the updated keylogger log.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__12-06-11.log` gained 3 new lines capturing the prompt for the Discover page hero section.
It records requesting a clear headline, keyword search bar by role/company/skill, and filter chips for `All`, `Companies`, `Startups`, and `NGOs`.
It also logs running `git add .` and invoking the commit builder with commit message `landing/Hero section`.
The recorded activity directly matches the new `DiscoverScreen` and `app.dart` update in this commit.

---

## [3e23ddb] - 2026-12-31 12:32:40 IST

- **Progression**: `0a132ed` --> `e85ea25` --> `3e23ddb`
- **Old Commit Hash**: `0a132ed`
- **New Commit Hash**: `3e23ddb`
- **Timestamp (IST)**: `2026-12-31 12:32:40 IST`
- **Commit Message**: `state management & persistence`

### Progression Summary
Added `Source-Code/lib/providers/app_state.dart` implementing a centralized `AppState` store (`ChangeNotifier`) and `AppStateScope` (`InheritedNotifier`) for InternHunt.
Managed student profile updates, saved/bookmarked internships, one-tap application submissions, and application status updates with `SharedPreferences` persistence.
Wired `AppState` into `Source-Code/lib/app.dart` to load persisted state on startup and expose it to the entire widget tree.
Tracked the updated keylogger log `setup/keylogger/Windows/logs/2026-12-31__12-06-11.log`.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__12-06-11.log` gained 2 new lines capturing the prompt for a centralized state layer with local storage persistence.
It records requesting management of student profile, saved/bookmarked internships, one-tap applications, and application status updates.
It also logs running `git add .` and invoking the commit builder with commit message `state management & persistence`.
The logged activity directly matches the new `AppState` provider and `app.dart` wiring in this commit.

---

## [0a132ed] - 2026-12-31 12:21:28 IST

- **Progression**: `df6c516` --> `f9b4449` --> `0a132ed`
- **Old Commit Hash**: `df6c516`
- **New Commit Hash**: `0a132ed`
- **Timestamp (IST)**: `2026-12-31 12:21:28 IST`
- **Commit Message**: `data schemas & mock database`

### Progression Summary
Added `Source-Code/lib/models/intern_hunt_models.dart` with strongly typed Dart models (`Internship`, `StudentProfile`, `InternshipApplication`, `InternReview`) and `toJson()` serialization.
Defined enums for `OrganizationType` (`company`, `startup`, `ngo`), `WorkMode` (`remote`, `hybrid`, `onsite`), and `ApplicationStatus`.
Added `Source-Code/lib/data/mock_data.dart` containing 16 internships across companies, startups, and NGOs, 1 student profile, 6 initial application statuses, and 12 verified intern reviews.
Tracked the updated session keylogger log `setup/keylogger/Windows/logs/2026-12-31__12-06-11.log`.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__12-06-11.log` gained 3 new lines capturing the prompt for structured schemas and rich mock data.
It records requesting 15+ internships across companies, startups, and NGOs, 1 student profile, initial application statuses, and 10+ verified intern reviews.
It also logs running `git add .` and invoking the commit builder with commit message `data schemas & mock database`.
The recorded activity directly matches the new model and mock data files in this commit.

---

## [df6c516] - 2026-12-31 12:11:40 IST

- **Progression**: `df5e13a` --> `5387cce` --> `df6c516`
- **Old Commit Hash**: `df5e13a`
- **New Commit Hash**: `df6c516`
- **Timestamp (IST)**: `2026-12-31 12:11:40 IST`
- **Commit Message**: `navigation shell & layout`

### Progression Summary
Added `Source-Code/lib/widgets/app_shell.dart` implementing the responsive InternHunt layout shell with a top navigation bar, mobile drawer, and clean footer.
Configured the `AppRoute` enum for Discover, Applications, Reviews, and Profile with active route highlighting using the emerald/teal accent palette.
Updated `Source-Code/lib/app.dart` to use `AppShell`, set the app title to `InternHunt`, and wire route switching across placeholder pages.
Updated `Source-Code/test/widget_test.dart` to verify the new navigation labels and tracked the latest keylogger log files.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__12-06-11.log` is newly created and empty (0 bytes) for this session window.
The prior log, `setup/keylogger/Windows/logs/2026-12-31__11-50-12.log`, gained 6 additional lines from earlier VS Code activity.
No new typed prompt for the InternHunt shell was flushed to the latest log file yet.
Staged changes match the requested responsive navigation shell, footer, and active route highlighting update.

---

## [df5e13a] - 2026-12-31 11:56:16 IST

- **Progression**: `072135f` --> `df5e13a`
- **Old Commit Hash**: `072135f`
- **New Commit Hash**: `df5e13a`
- **Timestamp (IST)**: `2026-12-31 11:56:16 IST`
- **Commit Message**: `design system and theme config`

### Progression Summary
Updated `Source-Code/lib/theme/app_theme.dart` with the global design system and theme config for Intentional, a career-specific internship discovery platform.
Defined light and dark palettes featuring deep navy/slate primaries (`#0F2537` / `#1E293B`), vibrant emerald/teal accents (`#0D9488` / `#10B981`), and crisp neutral surfaces.
Added clean typography, verified badge color tokens, and consistent component themes for buttons, cards, chips, inputs, app bar, and bottom navigation.
Tracked the session keylogger log `setup/keylogger/Windows/logs/2026-12-31__11-50-12.log` alongside the theme update.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-31__11-50-12.log` (1.5 KB) captures this session across Google Chrome and VS Code on `sample-05`.
It records the user typing the prompt requesting the Intentional global stylesheet and theme config with deep navy/slate, emerald/teal accents, and clean typography.
It also shows running `git add .` and invoking the commit builder command with commit message `design system and theme config`.
The keylogger activity closely matches the staged theme update in `app_theme.dart`.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
