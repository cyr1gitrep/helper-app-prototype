# Project Audit: Helper App

**Date:** 2026-07-04
**Scope:** Full repository — `Z:\helper-app-prtp` (all source, config, docs, and rules)
**Stack detected:** Flutter (Dart) + Firebase (Auth, Firestore, Storage) + Riverpod + GoRouter

## Executive Summary

This is a polished UI prototype with a consistent glass-themed design system, but it is **not a functional MVP**. The codebase has zero backend integration despite Firebase packages being listed in `pubspec.yaml` — every screen runs on hardcoded mock data and the login flow is a simple string check that routes based on whether the email contains the word "helper". The project structure and component architecture are well-organized, which makes the missing functionality easier to add, but as it stands the app cannot register real users, write bookings to Firestore, process payments, or send notifications. The gap between the extensive development plan and the actual implementation is significant.

## Findings by Priority

### Critical

**Fake authentication — no Firebase Auth integration** — `lib/features/auth/presentation/screens/login_screen.dart:99-104`
The login screen checks `if (_emailController.text.contains('helper'))` and routes to either `/helper/dashboard` or `/customer/home`. No call to `FirebaseAuth.instance.signInWithEmailAndPassword()`, no token handling, no session persistence, no error handling for invalid credentials. The `firebase_auth` package is in `pubspec.yaml` but is never imported or used anywhere in the codebase. This means:
- There is no real user identity.
- The Firestore security rules (which rely on `request.auth`) will block all real reads/writes once backend integration is attempted.
- Role-based routing is purely client-side and trivially bypassable.

**Fix:** Implement `FirebaseAuth.instance.signInWithEmailAndPassword()` (and `createUserWithEmailAndPassword()` in registration screens). Persist auth state with a Riverpod provider. Add GoRouter `redirect` logic that checks auth state and role before allowing route access.

---

**All data is hardcoded mock data — zero Firestore usage** — pervasive across all `lib/features/*/presentation/screens/*.dart`
Despite `cloud_firestore: ^6.6.0` being in `pubspec.yaml`, no screen imports or uses `FirebaseFirestore`. Every list (helpers, jobs, bookings, history) is a static Dart list. The timeline entries are generated in `initState` or `build` with mock data. The booking flow does not write to Firestore. The review screen does not submit to Firestore. This means the app is a clickable UI shell, not a marketplace.

**Fix:** Create a repository layer (`lib/features/*/data/repositories/`) using Firestore. Replace all static lists with `StreamBuilder` or Riverpod `AsyncValue` wrappers around Firestore queries. Start with the `bookings` collection since it's the core of the marketplace loop.

---

**No auth-aware routing or route guards** — `lib/core/router/app_router.dart:23-143`
GoRouter is configured with no `redirect` logic. Every route is openly accessible. The dev plan explicitly calls for middleware that redirects unauthenticated or wrong-role users to `/login`. None of that exists. A user can type `/helper/dashboard` directly and reach the helper dashboard without any login.

**Fix:** Add a `redirect` callback to `GoRouter` that reads an auth state provider. Redirect to `/login` if unauthenticated, and redirect to the correct role dashboard if the user hits a route for the wrong role.

### High

**Firebase config only supports Web — mobile platforms will crash on startup** — `lib/firebase_options.dart:19-53`
`DefaultFirebaseOptions.currentPlatform` throws `UnsupportedError` for Android, iOS, macOS, Windows, and Linux. Only the `web` config is populated. The project has `android/`, `ios/`, `windows/`, `macos/`, and `linux/` directories, meaning cross-platform builds were intended. Running `flutter run` on any mobile/desktop target will crash at `Firebase.initializeApp()`.

**Fix:** Run `flutterfire configure` to generate platform-specific Firebase configs for all intended targets, or remove the unsupported platform directories from the repo if the MVP is web-only.

---

**`.gitignore` is from the old Next.js project — Flutter artifacts are committed** — `/.gitignore`
The `.gitignore` file ignores `/node_modules`, `/.next/`, `/build` (the Next.js build dir), and `.env*`, but it does not ignore `.dart_tool/`, `.idea/`, `.flutter-plugins-dependencies`, `build/` (Flutter's build dir on some platforms), or `ios/Pods/` and `android/.gradle/`. These directories are already present in the repo and will bloat git history and cause merge conflicts.

**Fix:** Replace the `.gitignore` with a standard Flutter `.gitignore` (e.g., from `flutter create`). Remove already-committed generated directories: `.dart_tool/`, `.idea/`, `.flutter-plugins-dependencies`, `build/` (if present), and platform-specific generated files.

---

**Registration screens do not create Firebase Auth accounts** — `lib/features/auth/presentation/screens/customer_registration_screen.dart:119-124` and `helper_registration_screen.dart:170-186`
Both registration screens validate the form and then immediately navigate to the home/dashboard with `context.go()`. No `FirebaseAuth.instance.createUserWithEmailAndPassword()` call, no Firestore user document creation, no email verification. The helper registration "upload" button just toggles a boolean (`_idUploaded = true`) — no actual file upload to Firebase Storage.

**Fix:** Wire registration to Firebase Auth, then write the user profile to Firestore `users/{uid}` and `helpers/{uid}` as appropriate. Implement actual image picking and upload to Firebase Storage using `ImagePicker` + `FirebaseStorage.instance.ref()`.

---

**No state management for business logic** — pervasive
Riverpod is only used for the `appRouterProvider`. There are no providers for:
- Current user / auth state
- Booking data / helper data
- Form state (everything is local `StatefulWidget` state)
- Loading / error states for async operations

This means every screen will need to be rewritten to add real data flow. The dev plan specifies Riverpod for state management, but it is not being used for state.

**Fix:** Introduce a `lib/core/providers/` or `lib/features/*/providers/` structure with:
- `authProvider` (stream of `User?` from `FirebaseAuth.instance.authStateChanges()`)
- `bookingsProvider`, `helpersProvider`, `userProfileProvider` (family/stream notifiers wrapping Firestore)

### Medium

**Duplicate UI helper logic across screens** — `lib/features/customer/presentation/screens/booking_history_screen.dart:120-158` and `lib/features/helper/presentation/screens/job_history_screen.dart:120-151`
Both `_formatDate` and `_buildMiniBadge` (with nearly identical switch logic) are copy-pasted between the customer booking history and helper job history screens. The `_BookingHistoryItem` and `_JobHistoryItem` private classes are structurally identical. This is a real maintenance risk — a design change to the badge or date format requires editing two files.

**Fix:** Move `_formatDate`, `_buildMiniBadge`, and a shared `HistoryItem` model into a shared `lib/core/utils/` or `lib/core/widgets/` location. Use the same widget in both screens.

---

**Firestore security rules use `get()` in subcollection rules without performance consideration** — `firestore.rules:42-49`
The `statusLog` subcollection read rule uses `get(/databases/$(database)/documents/bookings/$(bookingId))` to check ownership. This is functionally correct, but each `get()` in a rule counts as an additional read operation. If the timeline component loads many statusLog entries, the rule overhead could become significant. The dev plan also notes `firestore.indexes.json` should be kept in sync with queries, but no `firestore.indexes.json` file exists in the repo.

**Fix:** Consider denormalizing `customerId` and `helperId` into each `statusLog` document so the rule can check `resource.data.customerId` directly without a `get()`. Create `firestore.indexes.json` and add the composite indexes the dev plan calls out: `(customerId, createdAt)`, `(helperId, status)`, `(bookingId, statusLog.createdAt)`.

---

**No Firestore composite indexes configured** — missing `firestore.indexes.json`
The dev plan (Milestone 7) explicitly lists required composite indexes. Without them, queries like `bookings.where('customerId', isEqualTo: uid).orderBy('createdAt', descending: true)` will throw a Firestore error at runtime.

**Fix:** Create `firestore.indexes.json` in the repo root and deploy it with `firebase deploy --only firestore:indexes`.

---

**`firebase.json` is missing hosting, functions, and app hosting configuration** — `firebase.json:1-8`
The file only references `firestore.rules` and `storage.rules`. There is no `hosting` section (even though `apphosting.yaml` exists), no `functions` section, and no `firestore.indexes` reference. This is fine for a prototype, but it means the dev plan's Firebase Functions and Hosting setup are not reflected in config.

**Fix:** Add the appropriate sections to `firebase.json` as backend features (Functions, Hosting) are implemented.

### Low

**Accessibility: `GestureDetector` used for interactive elements instead of buttons** — `lib/core/widgets/glass/glass_nav.dart:44-69` and `lib/features/customer/presentation/screens/customer_home_screen.dart:113-136`
`GlassNav` uses `GestureDetector` for nav items, which means no ripple feedback, no focus highlight, and poor screen-reader semantics. Similarly, category cards and helper cards in the home screen use `GestureDetector` instead of `InkWell` or `ElevatedButton`.

**Fix:** Replace `GestureDetector` with `InkWell` (for custom widgets) or wrap in a `Material` + `InkWell` combo to get ripple and focus semantics. For nav items, consider using `NavigationBar` or ensuring each item is a `TextButton`/`IconButton`.

---

**Helper profile screen does not use the app's design system** — `lib/features/helper/presentation/screens/helper_profile_screen.dart:9-103`
The profile screen uses default `TextStyle` and `Colors.grey` instead of `AppColors`. It does not wrap with `PageBackground`, so the glass theme is inconsistent. The hardcoded username `janedoe_helper` in the AppBar is a leftover mock value.

**Fix:** Apply `PageBackground`, use `AppColors` for all text, and make the profile data-driven from a provider or route parameter.

---

**No meaningful test coverage** — `test/widget_test.dart:1-13`
Only one smoke test exists, asserting that `find.text('Sign In')` finds 2 widgets. There are no tests for form validation, navigation, auth logic, or Firestore integration.

**Fix:** Add widget tests for the registration flow (validation triggers), router tests for redirects, and integration tests for the booking flow once Firestore is wired up.

---

**Single commit in git history** — `git log`
Only one commit: `chore: initialize HELPER MVP project workspace`. No incremental history makes it hard to track what was added when, and it suggests the entire codebase was generated in one shot.

**Fix:** Start making atomic commits as new features are implemented (e.g., `feat: wire Firebase Auth`, `feat: add Firestore booking repository`).

## Docs vs Reality

The development plan (`HELPER — MVP Prototype Development Plan.md`) is extensive and well-structured, but it describes a **Next.js** implementation (tRPC, Zustand, `src/app/`, `middleware.ts`, `src/components/`, `src/server/`, `src/hooks/`, `src/store/`, `src/types/`) that was explicitly replaced by Flutter per the README. The README correctly notes the switch, but the Flutter codebase does not come close to meeting the plan's Definition of Done. Key drift points:

| Claim in Plan | Reality |
|---|---|
| Firebase Auth client + `useAuth` hook | No auth integration; login is a string check |
| Middleware for role-based route protection | No route guards in GoRouter |
| Real-time `onSnapshot` timeline subscriptions | Static mock lists in `initState` |
| PayMongo payment flow | No payment code exists |
| Cloud Functions for statusLog + FCM | No `functions/` directory, no FCM code |
| Admin dashboard | No admin screens exist |
| 27 screens | 20 Flutter screens exist, but all are static UI shells |
| Firestore composite indexes | No `firestore.indexes.json` file |
| Error boundaries per route | No error boundaries |
| Skeleton loading states | No skeletons; some screens have no loading UX at all |

In short: the docs describe a production-ready MVP; the code is a high-fidelity UI prototype. The gap is not a small drift — it's a full architecture layer missing.

## Dependency Health

Dependency scanning was skipped because the environment does not have `flutter` CLI available for `flutter pub audit` or `dart pub audit`. However, a manual review of `pubspec.yaml` shows:

- `flutter_riverpod: ^3.0.0` — This is a pre-release / dev version. The stable Flutter Riverpod 2.x line is widely used. Using `^3.0.0` may introduce breaking API changes compared to 2.x documentation and tutorials. Verify this is intentional.
- `go_router: ^17.0.0` — Also very recent; ensure compatibility with Riverpod 3.x.
- `firebase_core: ^4.11.0`, `firebase_auth: ^6.5.4`, `cloud_firestore: ^6.6.0`, `firebase_storage: ^13.4.3` — These are all current stable versions, but they are **unused** in the code. They are not a risk, but they are dead weight until integrated.

**No known vulnerable packages were identified** in the manifest itself, but without running a registry audit this cannot be confirmed. Run `flutter pub audit` (or `dart pub audit` if available) once the Flutter toolchain is set up.

## What's Working Well

- **Design system consistency:** `GlassCard`, `GlassNav`, `PageBackground`, and `AppColors` are consistently applied across the customer and helper screens. The glass aesthetic is polished and readable.
- **Timeline widget architecture:** `BookingTimeline`, `TimelineEntry`, `TimelineEntryWidget`, and `TimelineEntryStatus` are well-modeled and reusable. The sort-and-render logic in `BookingTimeline` is clean.
- **Folder structure:** The `lib/features/<domain>/presentation/screens/` layout is a solid, scalable Flutter architecture. It will be easy to add `data/` and `domain/` layers underneath without reorganization.
- **Theme setup:** `AppTheme` correctly uses `GoogleFonts` and Material 3, with a coherent light/dark pair.
- **Widget disposal:** `TextEditingController` instances are properly disposed in `StatefulWidget` overrides. This is a basic hygiene point that is often missed, but it's done correctly here.

## Recommended Next Steps

1. **Wire Firebase Auth end-to-end.** Start with `firebase_auth` in login and registration, add an `authProvider` in Riverpod, and implement `GoRouter.redirect` for role-based access control. This is the foundation everything else depends on.
2. **Fix `.gitignore` and clean committed artifacts.** Remove `.dart_tool/`, `.idea/`, `.flutter-plugins-dependencies`, and platform build directories from git. Use a standard Flutter `.gitignore`.
3. **Configure Firebase for all target platforms.** Run `flutterfire configure` so Android/iOS/desktop builds don't crash on startup. If the MVP is web-only, remove the unused platform directories to reduce confusion.
4. **Create a Firestore repository layer.** Start with `BookingsRepository` and `UsersRepository`. Replace the mock data in `CustomerHomeScreen` and `BookingTrackerScreen` with `StreamBuilder`/`AsyncValue` wrappers. Write the first booking document when the user confirms Step 3.
5. **Add composite indexes.** Create `firestore.indexes.json` with the indexes from the dev plan and deploy them.
6. **Deduplicate history-list logic.** Extract `_formatDate`, `_buildMiniBadge`, and a shared history-item model into a common location, then refactor `BookingHistoryScreen` and `JobHistoryScreen` to use them.
7. **Add tests as you integrate.** Once auth and Firestore are wired, write widget tests for registration validation and integration tests for the core booking loop.

