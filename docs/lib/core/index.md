# Core Application Logic (`lib/core/`)

The `core/` directory acts as the central hub for the application state and background services.

## Files

- [`providers.dart`](file:///home/guru/Projects/Nagraph/lib/core/providers.dart): The single source of truth for all app-level state, powered by Riverpod.
  - **Infrastructure Providers**: `keyVaultProvider`, `appDatabaseProvider`, `memoryRepositoryProvider`.
  - **AI Providers**: `selectedProviderTypeProvider`, `aiProviderFactoryProvider`, `aiProcessingServiceProvider`.
  - **Data Providers**: `memoriesProvider` (fetches all memories), `singleMemoryProvider`, and `searchResultsProvider` (handles search queries).
  - The UI exclusively listens to these providers, ensuring complete decoupling from Drift and HTTP.
- [`ai_processing_service.dart`](file:///home/guru/Projects/Nagraph/lib/core/ai_processing_service.dart): A background service (`AIProcessingService`) that takes a captured memory, instantiates the active `AIProvider`, requests metadata extraction, and persists the resulting metadata via the `MemoryRepository`. It employs a fire-and-forget strategy, silently swallowing network errors so the UI remains responsive, with the intention of adding retry logic in the future.
