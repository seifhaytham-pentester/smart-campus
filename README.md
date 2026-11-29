# Smart Campus

A Flutter mobile app that helps students manage their class schedule (even offline), follow live campus announcements, check current weather information, and manage their profile securely.

Built for the **Mobile Computing** course final project (Fall 2026).

## Features

| Requirement | Technology | Where in the app |
|---|---|---|
| Authentication | Firebase Authentication (email/password) | Login and Register screens |
| User profile | Cloud Firestore (`users` collection) | Profile screen |
| Live announcements | Firebase Realtime Database | News screen |
| Offline schedule | Hive | Schedule screen |
| App settings | SharedPreferences | Theme toggle (light/dark) |
| Live data | REST API (Open-Meteo) via `http` | Campus screen |

## Screens

1. Login
2. Register
3. Schedule
4. Announcements (News)
5. Campus Info (Weather)
6. Profile

Navigation is done with a bottom navigation bar.

## Screenshots

| Login | Register | Schedule |
|---|---|---|
| ![Login](screenshots/01_login.jpeg) | ![Register](screenshots/02_register.jpeg) | ![Schedule](screenshots/03_schedule.jpeg) |

| Announcements | Weather | Offline error |
|---|---|---|
| ![Announcements](screenshots/04_announcements.jpeg) | ![Weather](screenshots/05_campus_weather.jpeg) | ![Offline](screenshots/06_campus_offline.jpeg) |

| Profile (initials fallback) | Profile (photo) |
|---|---|
| ![Initials](screenshots/07_profile_initials.jpeg) | ![Photo](screenshots/08_profile_photo.jpeg) |

## How each requirement is implemented

- **Authentication:** registration, login and logout with email/password. The session persists after the app is closed, using `authStateChanges()`. Clear error messages are shown for wrong password, email already in use, weak password and no connection.
- **Firestore:** on registration a document is created in `users/{uid}` with `name`, `email`, `photoUrl` and `createdAt`. The profile picture is stored as a URL (no Firebase Storage). If the URL is empty or fails to load, the user's initials are shown.
- **Realtime Database:** announcements (`title`, `body`, `timestamp`) are streamed with `onValue`, so the list updates instantly when an item is added, edited or deleted, from the app or the Firebase console.
- **Hive:** the schedule (course, day, time, room) is stored locally with add, edit and delete. It works fully in airplane mode.
- **SharedPreferences:** the theme mode (light/dark) is saved and restored on restart.
- **REST API:** current weather for Cairo is fetched from Open-Meteo with the `http` package and parsed into a Dart `Weather` model. A loading indicator is shown while fetching, and a clear error message with a Retry button when the request fails or there is no internet.

## Tech stack

Flutter, Dart, Firebase Auth, Cloud Firestore, Firebase Realtime Database, Hive, SharedPreferences, http.

## Getting started

1. Install [Flutter](https://docs.flutter.dev/get-started/install).
2. Clone the repository:
   ```bash
   git clone https://github.com/seifhaytham-pentester/smart-campus.git
   cd smart-campus
   ```
3. Install dependencies:
   ```bash
   flutter pub get
   ```
4. Connect an Android device or start an emulator, then run:
   ```bash
   flutter run
   ```

The Firebase configuration (`lib/firebase_options.dart` and `android/app/google-services.json`) is already included in the repository.

## Project structure

```
lib/
├── main.dart
├── firebase_options.dart
├── models/        (class_item, weather)
├── services/      (auth, schedule, settings, api)
└── screens/       (login, register, home, schedule, announcements, campus_info, profile)
screenshots/
```

## Team

- Seif ElDin Haytham
- Ziad Ramy Fekry
- Ahmed Hatem
- Abdelrahman Ahmed Mohammed
- Ahmed Adel ElSayed
- Hazem Ahmed Hamed