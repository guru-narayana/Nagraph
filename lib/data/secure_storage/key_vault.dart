/// Nagraph – Key Vault
///
/// Thin wrapper around [FlutterSecureStorage] for all sensitive values:
///   - Database encryption key
///   - LLM provider API keys
///   - Selected AI provider type
///
/// Security model:
///   - On Android: EncryptedSharedPreferences (AES-256-GCM).
///   - On iOS: iOS Keychain Services.
///   - Keys are never hard-coded or logged.
///
/// GDPR note: API keys are stored per the user's explicit action in Settings.
library;

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Vault storage keys – use constants to avoid typos.
class _K {
  static const dbEncryptionKey = 'nagraph_db_key';
  static const providerType    = 'nagraph_provider_type';
  static String apiKey(String provider) => 'nagraph_api_key_$provider';
}

class KeyVault {
  // Use AES encryption option on Android (requires API 23+).
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  // ── Database Encryption Key ───────────────────────────────────────────

  /// Read the SQLCipher database key.
  /// Returns null if no key has been stored yet (first launch).
  Future<String?> getDbKey() => _storage.read(key: _K.dbEncryptionKey);

  /// Persist the SQLCipher database key. Called once on first launch.
  Future<void> saveDbKey(String key) =>
      _storage.write(key: _K.dbEncryptionKey, value: key);

  // ── AI Provider Selection ─────────────────────────────────────────────

  /// Read the persisted provider type string (e.g. "gemini", "openai").
  Future<String?> getProviderType() => _storage.read(key: _K.providerType);

  /// Persist the selected provider type.
  Future<void> saveProviderType(String providerKey) =>
      _storage.write(key: _K.providerType, value: providerKey);

  // ── API Keys ──────────────────────────────────────────────────────────

  /// Read the API key for a given provider (by its storage key string).
  Future<String?> getApiKey(String providerKey) =>
      _storage.read(key: _K.apiKey(providerKey));

  /// Persist the API key for a given provider.
  Future<void> saveApiKey(String providerKey, String apiKey) =>
      _storage.write(key: _K.apiKey(providerKey), value: apiKey);

  /// Delete the API key for a given provider (e.g., when user removes it).
  Future<void> deleteApiKey(String providerKey) =>
      _storage.delete(key: _K.apiKey(providerKey));

  // ── Wipe All ──────────────────────────────────────────────────────────

  /// Delete all secure storage entries. Called during account deletion.
  Future<void> deleteAll() => _storage.deleteAll();
}
