<p align="center">
  <img src="docs/logo.png" alt="CenterNet logo" width="180">
</p>

<h1 align="center">CenterNet</h1>

<p align="center"><b>One app to run a private tutoring center: groups, QR attendance, payments and exam results, for admins, teachers, assistants, students and guardians.</b></p>

<p align="center">
  <a href="https://github.com/omar2242005/CenterNet/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/omar2242005/CenterNet/actions/workflows/ci.yml/badge.svg"></a>
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter&logoColor=white">
  <img alt="Dart" src="https://img.shields.io/badge/Dart-3.13-0175C2?logo=dart&logoColor=white">
  <img alt="Firebase" src="https://img.shields.io/badge/Firebase-Auth%20%2B%20Firestore-FFCA28?logo=firebase&logoColor=black">
  <img alt="Platform" src="https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white">
  <img alt="Languages" src="https://img.shields.io/badge/UI-Arabic%20%2B%20English-blue">
</p>

CenterNet is an Android app for running private tutoring centers ("سناتر"). One center can have an admin, teachers, assistants, students and guardians. The UI is in Arabic (RTL) with a full English translation, and supports light and dark themes.

This is a team graduation project (Cross-Platform Mobile Development, Flutter).

## Highlights

- **QR attendance that works offline.** Assistants scan student QR cards. Scans are queued on the phone and synced when the connection is back.
- **Groups and sessions.** Weekly slots generate the sessions. Students enroll only in groups of their own school year.
- **Payments.** Monthly payments per student and group, with a paid flag shown at scan time and a CSV export.
- **Exams and results.** Teachers create exams and enter scores. Students and guardians see published results only.
- **Invite codes.** Staff, students and guardians join with codes created by the admin. One account can belong to several centers.
- **Security first.** Access control is enforced by Firestore security rules, with 13 rules test suites.

<!--
Screenshots: add the images to docs/screenshots/ and uncomment this table.

| Admin home | Scan | Attendance | Payments |
|---|---|---|---|
| <img src="docs/screenshots/admin-home.png" width="200"> | <img src="docs/screenshots/scan.png" width="200"> | <img src="docs/screenshots/attendance.png" width="200"> | <img src="docs/screenshots/payments.png" width="200"> |

| Teacher | Student | Guardian | Dark mode |
|---|---|---|---|
| <img src="docs/screenshots/teacher.png" width="200"> | <img src="docs/screenshots/student.png" width="200"> | <img src="docs/screenshots/guardian.png" width="200"> | <img src="docs/screenshots/dark.png" width="200"> |
-->

## Features by role

| Role | What they can do |
|---|---|
| **Admin** | Create the center and its settings. Create groups and generate sessions. Enroll students in groups. Invite staff (teacher or assistant codes) and manage the staff list. See and edit students. Record, cancel and export payments. Create exams and enter scores. See attendance for every session. |
| **Teacher** | See own groups and their students. Follow attendance and absence details. Create exams, enter scores and see results for own groups. |
| **Assistant** | Run the session: scan QR codes, enter a student by number, mark attendance manually, cancel or transfer a record. See a paid or unpaid flag for each student. Works offline, with a pending tab that syncs later. |
| **Student** | Own QR card, weekly schedule, monthly attendance history, payments, published exam results, class groups (join or leave), updates feed and profile. |
| **Guardian** | The same views for each linked child, with a child switcher. A student can have up to 4 guardians. |

Everyone can sign up, verify their email, reset a password, switch language and theme, edit contact details and delete their own account.

## Tech stack

- Flutter, Dart `^3.13.3` (CI uses Flutter 3.47.4). Android only.
- Firebase: Authentication (email and password) and Cloud Firestore, with offline persistence on. No Cloud Functions, Storage or push notifications.
- State: `flutter_bloc` (Cubits). Routing: `go_router` with role-based guards. Dependency injection: `get_it`.
- Other packages: `mobile_scanner` (QR scan), `qr_flutter` (QR card), `connectivity_plus`, `shared_preferences` (offline scan queue), `share_plus` (CSV export), `url_launcher` (WhatsApp), `timezone` (Cairo time), `intl` and `flutter_localizations` (Arabic and English), `flutter_native_splash`.
- Backend rules and tests: Firestore security rules, tested on the Firebase emulator with Node.

## Architecture

<p align="center"><img src="docs/architecture.svg" alt="Architecture: Screen, Cubit, Repository, Firestore with security rules" width="900"></p>

The code is split by feature, and each feature is a vertical slice: `Screen -> Cubit -> Repository -> Firestore (+ security rules)`.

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

| Member | Area |
|---|---|
| Omar | Admin role and repository owner |
| Kareem Ayman | Teacher area, English translation |
| Ahmed Magdy | Student and guardian area, account linking |
| Abdelrahman Ramadan Eid | Assistant role (QR scan, attendance, offline sync) |

Branches are merged into `main` through pull requests (normal merge, one commit per step). Commit messages follow the conventional format, for example `feat(assistant): ...`.

The project spec and planning documents are in `plan/`.
