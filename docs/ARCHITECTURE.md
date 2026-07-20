# Nagraph – Architecture Documentation

> **For AI Agents & Developers**  
> This document is designed for downstream AI consumption and code generation.  
> Every component is described with its purpose, interfaces, and dependencies.

---

## 1. Overall Architecture

```
┌─────────────────────────────────────────────────┐
│                  Flutter App                    │
│                                                 │
│  ┌─────────────┐   ┌───────────────────────┐   │
│  │   UI Layer  │──▶│  Riverpod Providers   │   │
│  │  (Screens)  │   │  (core/providers.dart)│   │
│  └─────────────┘   └──────────┬────────────┘   │
│                               │                 │
│              ┌────────────────┴────────────┐    │
│              ▼                             ▼    │
│  ┌───────────────────┐   ┌──────────────────┐  │
│  │   AI Layer        │   │  Data Layer      │  │
│  │  (lib/ai/)        │   │  (lib/data/)     │  │
│  │                   │   │                  │  │
│  │ • AIProvider      │   │ • AppDatabase    │  │
│  │ • GeminiProvider  │   │ • MemoryRepo     │  │
│  │ • OpenAIProvider  │   │ • KeyVault       │  │
│  │ • Factory         │   │                  │  │
│  └────────┬──────────┘   └────────┬─────────┘  │
│           │                       │             │
│           ▼                       ▼             │
│  ┌──────────────┐     ┌──────────────────────┐  │
│  │ Cloud LLM    │     │ SQLCipher (encrypted) │  │
│  │ API (HTTPS)  │     │ local SQLite DB       │  │
│  └──────────────┘     └──────────────────────┘  │
└─────────────────────────────────────────────────┘
```

**Key principles:**
- UI never imports `drift` or `http` directly.
- All dependencies flow through Riverpod providers.
- AI processing is fire-and-forget (non-blocking).
- All data is encrypted at rest.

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
| `/account/settings` | `ProviderSettingsPage` | LLM provider + API key config |

### Key UI Widgets

| File | Widget | Purpose |
|---|---|---|
| `shell/app_shell.dart` | `AppShell` | Bottom nav + FAB scaffold |
| `home/home_screen.dart` | `HomeScreen` | Ribbon list with date rail overlay |
| `home/memory_ribbon_item.dart` | `MemoryRibbonItem` | Single alternating ribbon node |
| `home/date_rail.dart` | `DateRail` | Fixed left-edge timeline scale |
| `capture/capture_modal.dart` | `CaptureModal` | Chat-style text input + photo picker |
| `memory_detail/memory_detail_page.dart` | `MemoryDetailPage` | Hero photo + all metadata chips |
| `library/library_screen.dart` | `LibraryScreen` | 3-column photo grid |
| `account/account_screen.dart` | `AccountScreen` | Stats + settings list |
| `settings/provider_settings_page.dart` | `ProviderSettingsPage` | Provider selector + masked API key |
| `shared/frosted_glass.dart` | `FrostedGlass` | Reusable `BackdropFilter` container |
| `shared/animated_fab.dart` | `AnimatedFAB` | Breathing amber "+" button |

### Design System (`lib/ui/theme.dart`)

| Token | Value |
|---|---|
| Background | `#000000` (pure black) |
| Surface | `#0F0F0F` |
| Accent | `#FFB347` (warm amber) |
| Typography | DM Sans (Google Fonts) |
| Border radius | 14–20px |
| Animation | `flutter_animate`, 120 FPS target |

---

## 3. Data Layer — SQLite Schema

**Database:** `nagraph.db` (SQLCipher AES-256, stored in app documents directory)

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

**Data-retention policy:** Memories are retained indefinitely unless the user explicitly deletes them via `MemoryRepository.deleteMemory()`.

---

## 4. AI Provider Interface

### Abstract Contract (`lib/ai/ai_provider.dart`)

```dart
abstract class AIProvider {
  Future<MemoryMetadata> processMemory(String rawText);
  AIProviderType get type;
}

enum AIProviderType { gemini, openai }
```

### Concrete Implementations

| Class | File | Model | Endpoint |
|---|---|---|---|
| `GeminiProvider` | `ai/providers/gemini_provider.dart` | Gemini 1.5 Flash | `generativelanguage.googleapis.com` |
| `OpenAIProvider` | `ai/providers/openai_provider.dart` | GPT-4o mini | `api.openai.com/v1/chat/completions` |

### Adding a Future Provider

1. Add a value to `AIProviderType` enum.
2. Create `lib/ai/providers/new_provider.dart` implementing `AIProvider`.
3. Add a `case` to `AIProviderFactory._build()`.
4. Add the provider to `ProviderSettingsPage` UI.

### System Prompt (all providers)

All providers receive `kMemorySystemPrompt` from `lib/ai/system_prompts.dart`.  
Output is always enforced as raw JSON matching `MemoryMetadata`:

```json
{
  "people": ["string"],
  "places": ["string"],
  "activities": ["string"],
  "topics": ["string"],
  "emotion": "string",
  "importance": "string",
  "summary": "string",
  "keywords": ["string"]
}
```

---

## 5. Provider Configuration

### Secure Storage Keys

| Key | Value | Description |
|---|---|---|
| `nagraph_db_key` | 32-byte hex string | SQLCipher encryption key |
| `nagraph_provider_type` | `"gemini"` or `"openai"` | Selected provider |
| `nagraph_api_key_gemini` | `AIza…` | Gemini API key |
| `nagraph_api_key_openai` | `sk-…` | OpenAI API key |

All accessed via `lib/data/secure_storage/key_vault.dart` → `FlutterSecureStorage`.

**Android:** `EncryptedSharedPreferences` (AES-256-GCM)  
**iOS:** Keychain Services

---

## 6. Privacy & Security

| Area | Mechanism |
|---|---|
| Database encryption | SQLCipher AES-256 via `sqlcipher_flutter_libs` |
| Encryption key storage | `flutter_secure_storage` (KeyVault) |
| API key storage | `flutter_secure_storage` (never in source) |
| No raw input logging | No `print()` or `debugPrint()` of user text in production |
| API transmission | HTTPS only, transient — no retention on provider servers |
| GDPR | Memories retained indefinitely until user-initiated deletion |
| Future local AI | Abstract `AIProvider` interface allows dropping cloud with local model |

---

## 7. Testing Strategy Summary

See [TESTING.md](./TESTING.md) for full details.

- **Unit tests:** `test/ai/` — provider JSON parsing validation
- **Integration tests:** `integration_test/` — full pipeline
- **Security checks:** grep-based + manual DB inspection
- **Performance:** Flutter DevTools → Timeline profiler

---

## 8. Build & Deployment

### Prerequisites

```bash
flutter --version   # Requires Flutter 3.22+
dart --version      # Requires Dart 3.4+
```

### Run Locally

```bash
cd /home/guru/Projects/Nagraph
flutter pub get
dart run build_runner build --delete-conflicting-outputs  # Regenerate code if needed
flutter run   # Connects to attached device or emulator
```

### Configure an AI Provider

1. Open the app → **Account → AI Provider**
2. Select **Google Gemini** or **OpenAI (ChatGPT)**
3. Enter your API key (stored securely, never logged)
4. Tap **Save Settings**

### Switch Providers

Navigate to Account → AI Provider and select a different provider.  
No code changes required — the factory reads the setting at runtime.

### Build for Release

```bash
flutter build apk --release              # Android
flutter build ipa --release              # iOS (requires macOS + Xcode)
```

---

## 9. Glossary

| Term | Definition |
|---|---|
| **Memory** | A single captured moment — raw text + AI metadata + optional photo |
| **Ribbon** | The flowing organic timeline on the Home screen |
| **Node** | A single memory bubble on the ribbon |
| **Date Rail** | The thin vertical timeline scale on the left edge of the Home screen |
| **Metadata** | AI-extracted structured data: people, places, activities, topics, emotion, importance, summary, keywords |
| **Provider** | An AI backend (Gemini or OpenAI) implementing the `AIProvider` interface |
| **KeyVault** | The secure storage wrapper (`flutter_secure_storage`) for keys and secrets |
| **Processing** | The background step where raw text is sent to the AI and metadata is saved |
| **Thread** | Synonym for "Ribbon" in early product specs |
| **FAB** | Floating Action Button — the amber "+" capture button |
