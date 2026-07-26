# Nagraph – Architecture Documentation

> **For AI Agents & Developers**  
> This document is designed for downstream AI consumption and code generation.  
> Every component is described with its purpose, interfaces, and dependencies.

---

## 1. Overall Architecture

```
┌─────────────────────────────────────────────────┐
│                  Flutter Client                 │
│                                                 │
│  ┌─────────────┐   ┌───────────────────────┐   │
│  │   UI Layer  │──▶│  Riverpod Providers   │   │
│  │  (Screens)  │   │  (core/providers.dart)│   │
│  └─────────────┘   └──────────┬────────────┘   │
│                               │                 │
│              ┌────────────────┴────────────┐    │
│              ▼                             ▼    │
│  ┌───────────────────┐   ┌──────────────────┐  │
│  │   HTTP Client     │   │  Data Layer      │  │
│  │                   │   │  (lib/data/)     │  │
│  │                   │   │                  │  │
│  │ • HttpMemoryRepo  │   │ • KeyVault       │  │
│  └────────┬──────────┘   └──────────────────┘  │
└───────────┼─────────────────────────────────────┘
            │ HTTP (REST API)
┌───────────▼─────────────────────────────────────┐
│                  Python Backend                 │
│                  (FastAPI)                      │
│                                                 │
│  ┌─────────────┐   ┌───────────────────────┐   │
│  │   Routers   │──▶│  Background Tasks     │   │
│  │ (memories,  │   │  (AI Processing)      │   │
│  │  settings)  │   └──────────┬────────────┘   │
│  └──────┬──────┘              │                 │
│         │                     ▼                 │
│         │          ┌───────────────────────┐   │
│         │          │  AI Providers (SDK)   │   │
│         │          │  (Gemini, OpenAI)     │   │
│         │          └──────────┬────────────┘   │
│         ▼                     │                 │
│  ┌──────────────────┐         │                 │
│  │  Repository      │◀────────┘                 │
│  │  (CRUD layer)    │                           │
│  └──────┬───────────┘                           │
│         │                                       │
│         ▼                                       │
│  ┌──────────────────────────────┐               │
│  │  SQLCipher (pysqlcipher3)    │               │
│  │  Encrypted local SQLite DB   │               │
│  └──────────────────────────────┘               │
└─────────────────────────────────────────────────┘
```

**Key principles:**
- **Client-Server Split:** The Flutter client handles UI, while the Python backend handles database and AI processing.
- **UI Integrity:** The Flutter UI depends only on Riverpod state; the backend integration was dropped in seamlessly via `HttpMemoryRepository`.
- **Non-Blocking AI:** AI processing is fired-and-forgotten on the backend using FastAPI `BackgroundTasks`. The client receives the memory immediately and metadata populates asynchronously.
- **Privacy First:** Data is encrypted at rest via SQLCipher. Raw user input is never logged to disk in Python or Dart.

---

## 2. Flutter UI Modules

### Navigation Routes (`lib/ui/app_router.dart`)

| Route | Widget | Description |
|---|---|---|
| `/` | `HomeScreen` | Ribbon timeline |
| `/capture` | `CaptureModal` | Memory capture sheet (slide-up) |
| `/memory/:id` | `MemoryDetailPage` | Immersive memory view (fade) |
| `/library` | `LibraryScreen` | Photo grid |
| `/account` | `AccountScreen` | Profile + settings hub |
| `/account/settings` | `ProviderSettingsPage` | LLM provider + API key config (syncs to backend) |

### Key UI Widgets

*(UI widgets remain untouched and functionally identical to the previous architecture.)*

| File | Widget | Purpose |
|---|---|---|
| `shell/app_shell.dart` | `AppShell` | Bottom nav + FAB scaffold |
| `home/home_screen.dart` | `HomeScreen` | Ribbon list with date rail overlay |
| `home/memory_ribbon_item.dart` | `MemoryRibbonItem` | Single alternating ribbon node |
| `capture/capture_modal.dart` | `CaptureModal` | Chat-style text input + photo picker |
| `memory_detail/memory_detail_page.dart` | `MemoryDetailPage` | Hero photo + all metadata chips |

---

## 3. Python Backend — Data Layer & SQLite Schema

**Database:** `nagraph.db` (SQLCipher AES-256) managed entirely by the Python backend (`app/database.py`).

### Table: `memories`

```sql
CREATE TABLE memories (
  id         TEXT PRIMARY KEY,       -- UUID v4
  raw_text   TEXT NOT NULL,          -- User's original free-form text
  created_at INTEGER NOT NULL,       -- Unix ms UTC
  updated_at INTEGER                 -- Null until user edits
);
```

### Table: `memory_metadata`

```sql
CREATE TABLE memory_metadata (
  memory_id  TEXT PRIMARY KEY REFERENCES memories(id) ON DELETE CASCADE,
  people     TEXT,   -- JSON: ["Rahul", "Mom"]
  places     TEXT,   -- JSON: ["San Diego", "Beach"]
  activities TEXT,   -- JSON: ["Dinner", "Walking"]
  topics     TEXT,   -- JSON: ["Career", "Relationships"]
  emotion    TEXT,   -- "Happy"
  importance TEXT,   -- "Celebration after promotion news."
  summary    TEXT,   -- "Had dinner with Rahul..."
  keywords   TEXT    -- JSON: ["Rahul", "ramen", "promotion"]
);
```

### Table: `photos`

```sql
CREATE TABLE photos (
  id         TEXT PRIMARY KEY,       -- UUID v4
  memory_id  TEXT NOT NULL REFERENCES memories(id) ON DELETE CASCADE,
  file_path  TEXT NOT NULL           -- Absolute local filesystem path
);
```

---

## 4. Python Backend — AI Provider Layer

### Abstract Contract (`app/ai/base.py`)

```python
class BaseAIProvider(ABC):
    @abstractmethod
    async def process_memory(self, raw_text: str) -> MemoryMetadata:
        pass
```

### Concrete Implementations

| Class | File | SDK | Model |
|---|---|---|---|
| `GeminiProvider` | `app/ai/gemini_provider.py` | `google-genai` | Gemini 1.5 Flash |
| `OpenAIProvider` | `app/ai/openai_provider.py` | `openai` | GPT-4o mini |

### System Prompt (all providers)

All providers receive `SYSTEM_PROMPT` from `app/ai/system_prompts.py`.  
Output is strictly validated via Pydantic `MemoryMetadata` schema.

---

## 5. Provider Configuration

### Secure Storage Keys

The Flutter client stores the API keys securely in the device Keychain using `KeyVault` (`flutter_secure_storage`).
When the user configures a key in the Flutter app, the app transmits it to the Python backend via the `PUT /settings` endpoint. The Python backend securely holds these keys in its environment/memory for processing.

---

## 6. Privacy & Security

| Area | Mechanism |
|---|---|
| Database encryption | SQLCipher AES-256 via Python `pysqlcipher3` |
| Encryption key generation | Auto-generated by backend if missing |
| API key storage | `flutter_secure_storage` (client side) |
| No raw input logging | No `logger.info()` or `print()` of user text in production |
| API transmission | Localhost HTTP (can be upgraded to HTTPS for remote servers) |

---

## 7. Testing Strategy Summary

- **Flutter Client:** Mocked unit tests (`test/data/http_repository_test.dart`) and Widget Smoke tests.
- **Python Backend:** Comprehensive `pytest` suite testing all routers, AI parser Pydantic schema validation, and SQLCipher database CRUD operations.

---

## 8. Build & Deployment

### Prerequisites

- **Flutter 3.22+**
- **Dart 3.4+**
- **Python 3.10+**
- (Optional) `sqlcipher` libraries for encrypted DB

### Run Locally (Terminal 1: Python Backend)

```bash
cd backend
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
uvicorn main:app --reload --host 127.0.0.1 --port 8000
```

### Run Locally (Terminal 2: Flutter App)

```bash
flutter pub get
flutter run
```

---

## 9. Glossary

| Term | Definition |
|---|---|
| **Memory** | A single captured moment — raw text + AI metadata + optional photo |
| **Ribbon** | The flowing organic timeline on the Home screen |
| **Metadata** | AI-extracted structured data: people, places, activities, topics, emotion, importance, summary, keywords |
| **Provider** | An AI backend (Gemini or OpenAI) |
| **Processing** | The background step where raw text is sent to the AI and metadata is saved |
