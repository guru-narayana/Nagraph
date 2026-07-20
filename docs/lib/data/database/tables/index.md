# Database Tables (`lib/data/database/tables/`)

Defines the SQL table schemas for Drift.

## Files

- [`tables.dart`](file:///home/guru/Projects/Nagraph/lib/data/database/tables/tables.dart): Defines three tables that model the application's data.
  - **`Memories`**: Stores the raw memory data. Columns include `id` (UUID v4), `rawText`, `createdAt`, and `updatedAt`.
  - **`MemoryMetas`**: Stores AI-extracted metadata in a 1-to-1 relationship with `Memories`. Uses a foreign key (`memoryId`) with cascade deletes. List properties (like `people`, `places`, `activities`) are stored as JSON strings.
  - **`Photos`**: Stores local file paths for attached photos. Also links to `Memories` via `memoryId` with a cascade delete. This is kept separate to allow future multi-photo support.
