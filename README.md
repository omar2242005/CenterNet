# CenterNet

CenterNet is an Android app for running private tutoring centers ("سناتر"). One center can have an admin, teachers, assistants, students and guardians. The app handles groups and weekly sessions, QR attendance (also offline), monthly payments, exams and scores, and account linking between students, guardians and the center.

The UI is in Arabic (RTL) with a full English translation, and supports light and dark themes.

This is a team graduation project (Cross-Platform Mobile Development, Flutter).

## Roles

| Role | What they do |
|---|---|
| Admin | Creates the center, groups and sessions. Manages staff and students, records payments, creates exams, approves account links. Owns the center. |
| Teacher | Sees their own groups and students, attendance and absence details, exams and scores. |
| Assistant | Runs the session: scans student QR codes, marks attendance manually, sees the payment flag for each student. Scanning works offline and syncs later. |
| Student | Own QR card, weekly schedule, monthly attendance, published exam results, group enrollment (same school year only). |
| Guardian | Same views as the student, for each linked child, with a child switcher. A student can have up to 4 guardians. |

Staff, students and guardians join with invite codes created by the admin, so nobody is added to a center by hand. One account can belong to more than one center.

## Tech stack

- Flutter, Dart `^3.13.3` (CI uses Flutter 3.47.4). Android only.
- Firebase: Authentication (email and password) and Cloud Firestore, with offline persistence on. No Cloud Functions, Storage or push notifications.
- State: `flutter_bloc` (Cubits). Routing: `go_router` with role-based guards. Dependency injection: `get_it`.
- Other packages: `mobile_scanner` (QR scan), `qr_flutter` (QR card), `connectivity_plus`, `shared_preferences` (offline scan queue), `share_plus` (CSV export), `url_launcher` (WhatsApp), `timezone` (Cairo time), `intl` and `flutter_localizations` (Arabic and English), `flutter_native_splash`.
- Backend rules and tests: Firestore security rules, tested on the Firebase emulator with Node.

## Architecture

The code is split by feature, and each feature is a vertical slice:

```
Screen  ->  Cubit  ->  Repository  ->  Firestore (+ security rules)
```

- Every repository has a Firestore implementation and, where tests need it, a mock one.
- Screens only talk to Cubits. Pure business logic (absence calculator, session generator, scan validator, average calculator, CSV builder) lives in `rules/` folders and has plain unit tests.
- Scan is the single write gate for attendance. Unsynced scans are stored locally and sync later, and sign-out is blocked while scans are pending.
- Firestore security rules are the real access control. The app routing guards are only for navigation.

```
lib/
  main.dart            startup, Firebase init, emulator switch
  app/                 router, route guard, dependency injection
  core/                theme, shared widgets, services, utils, Firestore paths
  features/<name>/     admin, assistant, teacher, student_area, guardian, attendance,
                       scan, groups, sessions, students, payments, grades, linking,
                       centers, staff, auth, home, splash
  l10n/                app_ar.arb (template) and app_en.arb
test/                  app tests, mirrors lib/
firebase/
  rules-test/          Firestore rules tests (emulator)
  tools/               one-off admin scripts (grade migration), not part of the app
firestore.rules        security rules
firestore.indexes.json composite indexes
plan/                  project spec and planning PDFs
```

Size at the time of writing: 59 screens, 18 feature folders, 123 test files, 13 rules test suites, 605 strings per language.

## Firestore structure

Top level collections:

- `users/{uid}`: profile, account type, current center and the list of centers.
- `centers/{centerId}`: the center itself.
- `inviteCodes/{code}`: invite codes for staff, students and guardians. Each code holds its `centerId`.

Under `centers/{centerId}/` there are 14 collections: `members`, `students`, `counters`, `groups`, `sessions`, `attendance`, `payments`, `paymentStatus`, `exams`, `scores`, `studentLinks`, `linkedUsers`, `guardianCounts` and `updateReads`.

Ids are deterministic so writes are idempotent. For example, a session is `groupId_yyyyMMdd_HHmm`, attendance is `sessionId_studentId`, and a payment is `studentId_groupId_yyyyMM`. The helpers are in `lib/core/firestore_paths.dart`.

Money is stored in piasters (450 EGP = 45000).

## Run the app

The app uses the real Firebase project (`centernet-cbf40`) by default. The Firebase config is in `android/app/google-services.json` and `lib/firebase_options.dart`. The data on that project is shared by the whole team.

```bash
flutter pub get
flutter run
```

### Optional: run against the local Firebase emulator

To try the app without touching the real project, start the emulator and pass a flag. The emulator starts empty, so you create an admin account and a center from the app first.

You need Node.js, JDK 21 or newer, and the Firebase CLI (`npm install -g firebase-tools`).

```bash
# Terminal 1: Auth + Firestore emulator (ports are in firebase.json: 9099 and 8080)
firebase emulators:start --project centernet-cbf40

# Terminal 2
flutter run --dart-define=USE_EMULATOR=true
```

On an Android emulator the app reaches the PC through `10.0.2.2`. For a real phone, pass the PC address with `--dart-define=EMULATOR_HOST=<PC IP>` and make the emulator listen on all interfaces.

## Firebase rules and indexes

Security rules live in `firestore.rules`. After a rules change, publish them to the project (Firebase console, or `firebase deploy --only firestore:rules`). The version in the repo and the published one must match. Some session queries need the composite indexes in `firestore.indexes.json`.

## Tests

```bash
# App tests and static analysis
flutter pub get
flutter analyze
flutter test

# Firestore rules tests (starts the emulator by itself)
cd firebase/rules-test
npm ci
npm test

# Grade tools tests
cd firebase/tools && node --test grade-mapper.test.js grades.parity.test.js
```

UI text lives in `lib/l10n/app_ar.arb` (the template) and `app_en.arb`. Every key must exist in both. Generated localization files are rebuilt by `flutter pub get` / `flutter run`.

## CI

`.github/workflows/ci.yml` runs on every pull request and on pushes to `main`:

- `build`: `flutter pub get`, `flutter analyze`, `flutter test` (Flutter 3.47.4). Any analyzer warning fails the build.
- `rules`: Firestore rules tests on the emulator (Node 24, Java 21, firebase-tools 15.36.0) and the grade mapper tests.

## Build status

There is no published release. A release APK can be built with `flutter build apk --release`, but it is currently signed with the debug key (see the TODO in `android/app/build.gradle.kts`). Add a real signing config before publishing anywhere.

## Team

- Abdelrahman Ramadan Eid: assistant role, most of the admin work, tests, rules, tooling.
- Omar: admin role, repository owner.
- Kareem Ayman: teacher area, English translation.
- Ahmed Magdy: student and guardian area, linking.

Branches are merged into `main` through pull requests (normal merge, one commit per step). Commit messages follow the conventional format, for example `feat(assistant): ...`.

The project spec and planning documents are in `plan/`.
