# Secure Storage (`lib/data/secure_storage/`)

Handles the secure persistence of sensitive configuration values.

## Files

- [`key_vault.dart`](file:///home/guru/Projects/Nagraph/lib/data/secure_storage/key_vault.dart): Contains the `KeyVault` class, which wraps the `flutter_secure_storage` package.
  - It securely stores and retrieves the SQLCipher database encryption key (`nagraph_db_key`), the selected AI provider type (`nagraph_provider_type`), and API keys for the respective LLM providers (`nagraph_api_key_gemini`, `nagraph_api_key_openai`).
  - Utilizes `EncryptedSharedPreferences` on Android and `Keychain Services` on iOS.
  - Provides a `deleteAll` method utilized during an account wipe.
