# Application Core (`lib/`)

The `lib/` directory contains the entirety of the Nagraph Flutter application's source code. The architecture is modularly separated by feature and concern.

## Key Files

- [`main.dart`](file:///home/guru/Projects/Nagraph/lib/main.dart): The root entry point of the application. Sets up `WidgetsFlutterBinding`, configures system UI overlays (dark theme enforcement), restricts orientation to portrait, and launches the app wrapped in a Riverpod `ProviderScope`.

## Directory Structure

- [`ai/`](file:///home/guru/Projects/Nagraph/docs/lib/ai/index.md): Contains the AI provider contracts, implementations, system prompts, and memory models. This layer handles communication with LLMs (Gemini/OpenAI) to process raw memory text into structured metadata.
- [`core/`](file:///home/guru/Projects/Nagraph/docs/lib/core/index.md): Core business logic, Riverpod state providers, and general utilities used across the application.
- [`data/`](file:///home/guru/Projects/Nagraph/docs/lib/data/index.md): The persistence layer. Includes the Drift local database implementation, repository pattern contracts, and secure storage for sensitive data like API keys.
- [`ui/`](file:///home/guru/Projects/Nagraph/docs/lib/ui/index.md): The presentation layer. Contains the UI components, screens, routing logic (`app_router.dart`), and global theming (`theme.dart`). Features are further subdivided within this directory (e.g., home, capture, settings).
