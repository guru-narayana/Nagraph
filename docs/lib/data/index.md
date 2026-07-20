# Data Layer (`lib/data/`)

The `data/` directory is responsible for all persistence and secure storage operations. It acts as the boundary between the application logic and the local device file system.

## Directory Structure

- [`database/`](file:///home/guru/Projects/Nagraph/docs/lib/data/database/index.md): Contains the Drift local database implementation, handling raw SQLite operations with SQLCipher encryption.
- [`repositories/`](file:///home/guru/Projects/Nagraph/docs/lib/data/repositories/index.md): Contains the abstract interfaces for data access (e.g., `MemoryRepository`) and their concrete implementations, isolating the rest of the app from database specifics.
- [`secure_storage/`](file:///home/guru/Projects/Nagraph/docs/lib/data/secure_storage/index.md): Contains the `KeyVault` which securely stores sensitive items like API keys and database encryption keys using `flutter_secure_storage`.
