# Nagraph - Project Overview

This is the root directory of the Nagraph project. Nagraph is a client-server application that serves as a personal memory processing assistant, allowing users to capture free-form memories and using AI (Gemini or OpenAI) to extract structured metadata (people, places, emotions, etc.) automatically.

The project is split into two major components:
- **`backend/`**: A Python FastAPI server that handles secure encrypted database storage (SQLCipher) and background AI processing.
- **`lib/`**: A Flutter client that provides a beautiful, fluid UI and communicates with the backend via REST API.

## Key Files

- `pubspec.yaml`: Contains the Flutter dependencies, assets, and frontend project configuration.
- `backend/requirements.txt`: Contains the Python backend dependencies (FastAPI, Pydantic, OpenAI, etc.).
- `backend/main.py`: The entry point for the Python backend API.
- `lib/main.dart`: The entry point of the Flutter application. It initializes the app, forces a dark status bar for a cohesive dark theme, locks the app to portrait mode for the MVP, and launches the `NagraphApp` utilizing `flutter_riverpod` for state management and `go_router` for navigation.
- `README.md`: General overview and setup instructions for running both the backend and frontend.

## Subdirectories

- `backend/`: The FastAPI python server. Contains routers, Pydantic schemas, SQLCipher connection logic, and AI prompt handlers.
- `lib/`: The core Flutter application logic, UI, and HTTP data layer. This is where the frontend UI codebase resides.
- `docs/`: Comprehensive documentation reflecting the architecture of the application.
- `test/`: Contains unit, widget, and integration tests for the Flutter application.
- `backend/tests/`: Contains the pytest suite for the Python backend.
- `android/`, `ios/`, `macos/`, `linux/`: Platform-specific build configurations and runners for the Flutter application.

For detailed information about the application's implementation, please see `docs/ARCHITECTURE.md`.
