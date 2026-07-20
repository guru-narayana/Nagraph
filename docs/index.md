# Nagraph - Project Overview

This is the root directory of the Nagraph project. Nagraph is a Flutter application that serves as a personal memory processing assistant, allowing users to capture free-form memories and using AI (Gemini or OpenAI) to extract structured metadata (people, places, emotions, etc.) automatically.

## Key Files

- `pubspec.yaml`: Contains the Flutter dependencies, assets, and project configuration.
- `main.dart`: (Located in `lib/`) The entry point of the Flutter application. It initializes the app, forces a dark status bar for a cohesive dark theme, locks the app to portrait mode for the MVP, and launches the `NagraphApp` utilizing `flutter_riverpod` for state management and `go_router` for navigation.
- `README.md`: General overview and setup instructions for the repository.
- `TESTING.md`: Documentation on how to test the application.

## Subdirectories

- `lib/`: The core application logic, UI, data layer, and AI processing layer. This is where most of the codebase resides.
- `docs/`: Comprehensive documentation reflecting the folder structure of the application.
- `test/`: Contains unit, widget, and integration tests for the application.
- `android/`, `ios/`, `macos/`, `linux/`, `windows/`, `web/`: Platform-specific build configurations and runners for the Flutter application.

For detailed information about the application's implementation, navigate into the `lib/` directory documentation.
