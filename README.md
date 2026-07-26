# Nagraph

**Nagraph** is a personal memory companion designed to preserve life's moments effortlessly. It is **not** a journaling app—it is a second brain that quietly captures, organizes, and helps you rediscover your memories through natural conversation and AI.

Instead of asking you to maintain a journal, Nagraph allows you to simply describe a moment from your day in natural language. Behind the scenes, an LLM (such as Gemini or OpenAI) transforms that moment into a rich, structured memory that can be searched, explored, and reflected upon years later. Every interaction is designed to feel conversational, calm, premium, and effortless.

## Architecture

Nagraph is a **client-server application**:
1. **Python FastAPI Backend (`backend/`)**: Securely handles AES-256 SQLCipher database storage and background AI processing.
2. **Flutter Client (`lib/`)**: The beautiful, fluid UI that connects to the backend over REST API.

## Getting Started

To run Nagraph locally, you need to spin up the Python backend first, and then run the Flutter application.

### 1. Start the Python Backend

Ensure you have Python 3.10+ installed.

```bash
cd backend
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
uvicorn main:app --reload --host 127.0.0.1 --port 8000
```

The backend API will be available at `http://127.0.0.1:8000`. 
API keys are handled via the Flutter app UI, so you don't strictly need a `.env` file to start.

### 2. Start the Flutter App

In a new terminal window, ensure you have the [Flutter SDK](https://docs.flutter.dev/get-started/install) installed. Then run the app on your preferred device:

```bash
flutter pub get
```

#### Running on Linux
```bash
flutter run -d linux
```

#### Running on Android
```bash
flutter run -d android
```
*(Note: If you run on an Android emulator, the app automatically maps `http://10.0.2.2:8000` to the host backend).*

#### Running on macOS
```bash
flutter run -d macos
```

## Documentation

For an in-depth look at the architecture, data structures, UI layer, and AI integrations, please see the [docs/](docs/) directory.
