# MiawKu

MiawKu is a smart cat feeder companion app built with Flutter and Firebase.
It helps you monitor feeding status, manage schedules, track history, and send
low-food alerts for your feeder device.

## Overview

The app uses Firebase Authentication for Google Sign-In and Firebase Realtime
Database for user data, feeder state, schedules, and feeding history. It also
includes background checks that can trigger local notifications when the food
level gets low.
<img width="200" height="480" alt="photo_2026-07-08 21 05 43" src="https://github.com/user-attachments/assets/fb07c352-1b63-46a4-964c-b3ab0977a4c8" /> <img width="200" height="480" alt="photo_2026-07-08 21 05 48" src="https://github.com/user-attachments/assets/a06140fd-86fd-4693-85d9-cd01ca2d33dc" /> <img width="200" height="480" alt="photo_2026-07-08 21 05 49" src="https://github.com/user-attachments/assets/56b80bfa-8264-418a-999a-4826b5a64f6b" /> <img width="200" height="480" alt="photo_2026-07-08 21 00 03" src="https://github.com/user-attachments/assets/1ec058f6-42bd-4fa3-aea3-8e33f67ccd26" /> <img width="200" height="480" alt="WhatsApp Image 2026-06-16 at 18 52 42" src="https://github.com/user-attachments/assets/2b8ee9f2-50df-4f91-914e-147d050c0c6a" /> <img width="200" height="480" alt="Screenshot_2026-07-06-17-49-13-434_com example myapp" src="https://github.com/user-attachments/assets/35b48be8-070a-4d4d-8a75-5a417be17203" /> <img width="200" height="480" alt="Screenshot_2026-07-06-17-49-59-331_com example myapp" src="https://github.com/user-attachments/assets/0691098b-7594-46a1-86bf-9e7e0a5d91d8" /> <img width="200" height="480" alt="photo_2026-07-08 21 05 56" src="https://github.com/user-attachments/assets/4b174e95-c261-4fb0-a4d4-be1fe2691864" /> <img width="200" height="480" alt="Screenshot_2026-07-08-21-08-32-996_com example myapp" src="https://github.com/user-attachments/assets/6f8a05bb-e452-4faa-9a2e-79b72448c392" /> <img width="200" height="480" alt="Screenshot_2026-07-08-21-08-40-145_com example myapp" src="https://github.com/user-attachments/assets/43c9fc54-21b6-4d99-956c-f3079f201d14" />


## Features

- Real-time dashboard for feeder status and cat data
- Cat onboarding and profile management
- Feeding schedule management
- Feeding history tracking
- Google Sign-In authentication
- Low-food notifications in the foreground and background
- Background polling with `workmanager`
- Theme support with `provider`
- Localization helpers for Indonesian date formatting

## Tech Stack

- Flutter / Dart
- Firebase Authentication
- Firebase Realtime Database
- `google_sign_in`
- `flutter_local_notifications`
- `shared_preferences`
- `workmanager`
- `provider`
- `google_fonts`

## Requirements

- Flutter SDK 3.9 or newer
- Dart SDK compatible with the Flutter SDK
- Firebase project with Authentication and Realtime Database enabled
- Android Studio for Android builds
- Xcode for iOS builds on macOS

## Setup

1. Clone the repository.
2. Make sure the Firebase config files are present:
	 - `android/app/google-services.json`
	 - `lib/firebase_options.dart`
3. Install dependencies:

```bash
flutter pub get
```

4. If you changed Firebase projects, regenerate the Firebase options and Android
	 config for the new project.
5. Run the app:

```bash
flutter run
```

## Firebase Configuration

The app expects these Firebase services to be available:

- Firebase Authentication with Google Sign-In enabled
- Firebase Realtime Database with the feeder data structure used by the app

The app reads and writes user data under the authenticated user node.
Background food checks read the dispenser distance from:

`users/{userId}/dispenser/distanceCm`

## Background Notifications

The background service uses `workmanager` to check the feeder level
periodically and shows local notifications when:

- food level is at or below 20% for a warning
- food level is at or below 10% for a critical alert

The background task is initialized from the app bootstrap and the notification
state is stored in `shared_preferences` to avoid duplicate alerts.

## App Flow

1. App starts and initializes Firebase, notifications, fonts, and date
	 formatting.
2. Authentication state is checked.
3. If the user is logged in, the app checks whether onboarding is complete.
4. If onboarding is incomplete, the app opens cat onboarding.
5. If onboarding is complete, the app opens the home dashboard.

## Project Structure

- `lib/main.dart` - app bootstrap and route selection
- `lib/login_screen.dart` - login flow
- `lib/cat_onboarding_screen.dart` - onboarding flow
- `lib/home_screen.dart` - main dashboard
- `lib/profile_screen.dart` - user and account settings
- `lib/services/auth_service.dart` - Google/Firebase auth logic
- `lib/services/background_task_service.dart` - background checks and
	notifications
- `lib/services/database_service.dart` - Firebase RTDB operations
- `lib/services/notification_service.dart` - local notification setup
- `lib/models/` - app data models
- `lib/utils/` - shared UI and utility helpers

## Run Commands

```bash
flutter analyze
flutter test
flutter run
```

## Notes

- The project is mobile-first and is primarily meant for Android and iOS.
- Background notification timing on mobile can be affected by OS battery
	restrictions.
- If Google Sign-In stops working after a Firebase project change, verify the
	OAuth client IDs in the Firebase console and the generated config files.

## Troubleshooting

- If the app cannot start, run `flutter pub get` again.
- If Firebase auth fails, confirm Google Sign-In is enabled in Firebase.
- If the app shows no background alerts, check notification permissions and
	background task restrictions on the device.

## License

No license has been specified in this repository.
