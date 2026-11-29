# Smart Campus: Project Report

**Course:** Mobile Computing, Fall 2026
**Team:** Seif ElDin Haytham, Ziad Ramy Fekry, Ahmed Hatem, Abdelrahman Ahmed Mohammed, Ahmed Adel ElSayed, Hazem Ahmed Hamed
**Repository:** https://github.com/seifhaytham-pentester/smart-campus

---

## 1. Introduction

Smart Campus is a Flutter mobile application that helps university students manage their academic day. It lets a student:

- create an account and sign in securely,
- manage a personal class schedule that works fully offline,
- follow live campus announcements that update instantly,
- view current weather information for the campus area,
- view and edit a personal profile with a profile picture.

The app combines six technologies covered in the course: Flutter UI and navigation, Firebase Authentication, Cloud Firestore, Firebase Realtime Database, local storage (Hive and SharedPreferences), and an external REST API.

The app has six screens (Login, Register, Schedule, Announcements, Campus Info, Profile). Navigation between the four main screens uses a Material 3 bottom navigation bar. Login and Register are reached through an authentication gate that decides which screen to show based on the sign-in state.

---

## 2. Implementation Details

### 2.1 Flutter UI and Navigation

- The app is built with Flutter (Material 3) and uses a light and a dark theme.
- `AuthGate` (in `main.dart`) listens to the authentication state and shows either the Login screen or the Home screen.
- `HomeScreen` contains a `NavigationBar` with four destinations: Schedule, News, Campus and Profile. An `IndexedStack` keeps each screen's state while switching tabs.
- Accessibility: layouts use `SingleChildScrollView`, `ListView` and flexible widgets, so nothing overflows when the device font size is increased. This was tested with the largest system font size, and no text was clipped. Colors come from the Material 3 color scheme, which provides good contrast in both light and dark modes.

### 2.2 Firebase Authentication

- Implemented in `lib/services/auth_service.dart` using `firebase_auth`.
- Registration uses `createUserWithEmailAndPassword`, login uses `signInWithEmailAndPassword`, and logout uses `signOut`.
- **Session persistence:** Firebase stores the session on the device. `AuthGate` listens to `authStateChanges()`, so a signed-in user opens directly on the Home screen after the app is closed and reopened.
- **Error handling:** Firebase error codes are mapped to clear messages, for example `Wrong email or password.`, `This email is already registered.`, `Password is too weak (use at least 6 characters).` and `No internet connection.`

### 2.3 Cloud Firestore (User Profile)

- When a user registers, a document is created at `users/{uid}`, where the document ID is the user's `uid`.
- Fields: `name`, `email`, `photoUrl` and `createdAt` (a server timestamp).
- The profile picture is stored as an **image URL** in `photoUrl`, and displayed with `NetworkImage` inside a `CircleAvatar`. No images are uploaded to Firebase Storage.
- **Fallback:** if `photoUrl` is empty or the image fails to load, the avatar shows the user's initials.
- The Profile screen (`profile_screen.dart`) loads the document, and lets the user edit the name and photo URL and save them with `update`.
- Security rules allow each user to read and write only their own document.

### 2.4 Firebase Realtime Database (Campus Announcements)

- Announcements are stored under `/announcements` with the fields `title`, `body` and `timestamp`.
- The Announcements screen uses a `StreamBuilder` on `onValue`, so the list updates instantly, without refreshing, when an announcement is added, edited or deleted. This was verified by changing data from the Firebase console while watching the phone.
- Announcements can also be added, edited and deleted from inside the app. The list is sorted with the newest first.
- Security rules allow only signed-in users to read and write announcements.

### 2.5 Offline Schedule (Hive and SharedPreferences)

- **Hive:** the schedule is stored in a local box named `schedule`. Each class has a course name, day, time and room. Users can add, edit and delete classes. `ValueListenableBuilder` rebuilds the list automatically when the box changes.
- The schedule works fully without internet. This was tested in airplane mode: adding, editing and deleting classes works, and the data is still there after closing and reopening the app.
- **SharedPreferences:** the theme mode (light or dark) is saved under the key `dark_mode`, and restored when the app starts.

### 2.6 External REST API (Current Information)

- The app fetches current weather for Cairo from the public **Open-Meteo** API using the `http` package.
- The JSON response is parsed into a Dart model class (`Weather.fromJson`).
- A loading indicator is shown while fetching.
- If the request fails, a clear error message is shown with a Retry button: `No internet connection.`, a timeout message, a server error message, or an invalid data message. Pull-to-refresh is also supported.

---

## 3. Justification of Technology Choices

| Technology | Why it was chosen |
|---|---|
| **Flutter** | One codebase, fast UI development, and rich Material 3 widgets. |
| **Firebase Authentication** | Secure, ready-made email/password sign-in with automatic session persistence, so there is no need to build and host our own password system. |
| **Cloud Firestore** | Good for structured per-user documents. Each user has one document keyed by their `uid`, which makes reads, updates and security rules simple. |
| **Firebase Realtime Database** | Designed for low-latency, real-time synchronization. It suits announcements that must appear on every device instantly. |
| **Hive** | A fast, lightweight, pure-Dart local database that works offline with no setup. It is ideal for the schedule, which belongs to one device and must always be available. |
| **SharedPreferences** | A simple key-value store, the right size for small settings such as the theme mode. |
| **Open-Meteo API** | Free, needs no API key, and returns clean JSON. This makes it easy to use and avoids exposing secret keys in a public repository. |
| **http package** | The standard lightweight package for REST calls in Dart. |

**Why both Firestore and Realtime Database?** Each is used where it fits best. Firestore holds structured, per-user profile documents, while the Realtime Database streams frequently changing data to all users instantly.

---

## 4. Security Notes

- The Firebase configuration files are included in the public repository so the project runs after cloning. Firebase client keys identify the project and are not secrets, so access is controlled by security rules.
- Firestore rules: only the signed-in owner can read or write `users/{uid}`.
- Realtime Database rules: only signed-in users can read or write `/announcements`.

---

## 5. Screenshots

| Login | Register |
|---|---|
| ![Login](screenshots/01_login.jpeg) | ![Register](screenshots/02_register.jpeg) |

| Schedule (offline, Hive) | Announcements (Realtime Database) |
|---|---|
| ![Schedule](screenshots/03_schedule.jpeg) | ![Announcements](screenshots/04_announcements.jpeg) |

| Campus Info (REST API) | API error (airplane mode) |
|---|---|
| ![Weather](screenshots/05_campus_weather.jpeg) | ![Offline](screenshots/06_campus_offline.jpeg) |

| Profile (initials fallback) | Profile (photo from URL) |
|---|---|
| ![Initials](screenshots/07_profile_initials.jpeg) | ![Photo](screenshots/08_profile_photo.jpeg) |