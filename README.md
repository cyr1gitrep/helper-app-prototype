# Helper App — Cross-Platform MVPs

This project implements the Helper and Customer Apps using **The Cross-Platform Stack**, maximizing code reuse across Android, iOS, and Web (PWA).

## 🚀 Tech Stack

- **Primary Framework:** [Flutter](https://flutter.dev)
- **Language:** Dart
- **State Management:** [Riverpod](https://riverpod.dev)
- **Routing:** [GoRouter](https://pub.dev/packages/go_router)
- **UI Components:** Material 3 + Cupertino
- **Backend / Database:** Firebase Authentication, Cloud Firestore, Firebase Storage

## 🛠️ Getting Started

### Prerequisites

Ensure you have the following installed on your machine:

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (must be added to your system PATH)
- Android Studio / Xcode (for mobile emulators/simulators)
- Google Chrome (for Flutter Web target)

### Running the App

Once Flutter is installed and configured, you can run the app using:

```bash
flutter run -d chrome
```

## Architecture

This project replaces the initial Next.js MVP with a pure Flutter codebase. All legacy Next.js code has been preserved securely in the `_archive_nextjs/` folder for reference.
