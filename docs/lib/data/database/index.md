# Database (`lib/data/database/`)

This directory houses the Drift database setup, utilizing SQLCipher for transparent AES-256 encryption at rest.

## Files

- [`app_database.dart`](file:///home/guru/Projects/Nagraph/lib/data/database/app_database.dart): Defines the `AppDatabase` class which extends the Drift-generated `_$AppDatabase`. 
  - Uses a schema version of 1.
  - Implements an `open(KeyVault vault)` factory method which generates a random 32-byte hex key on first launch, stores it in the `KeyVault`, and subsequently applies it using `PRAGMA key` before Drift opens the database. This guarantees that all user memories and metadata are encrypted and unreadable outside the app.
- `app_database.g.dart`: The Drift-generated boilerplate code for database operations and data classes.

## Subdirectories

- [`tables/`](file:///home/guru/Projects/Nagraph/docs/lib/data/database/tables/index.md): Defines the schema for the SQLite tables.
