/// Nagraph – AI Provider Factory
///
/// Reads the persisted provider selection and API key from [KeyVault]
/// and instantiates the correct [AIProvider] implementation.
///
/// To add a new provider in the future:
///   1. Add a value to [AIProviderType].
///   2. Create a class implementing [AIProvider].
///   3. Add a case to [_build] below.
library;

import '../data/secure_storage/key_vault.dart';
import 'ai_provider.dart';
import 'providers/gemini_provider.dart';
import 'providers/openai_provider.dart';

class AIProviderFactory {
  final KeyVault _vault;

  const AIProviderFactory(this._vault);

  /// Build the active [AIProvider] from persisted settings.
  ///
  /// Throws [AIProviderException] if the API key for the selected provider
  /// has not been set by the user.
  Future<AIProvider> build() async {
    final typeKey = await _vault.getProviderType();
    final providerType = AIProviderTypeX.fromStorageKey(typeKey ?? 'gemini');
    return _build(providerType);
  }

  /// Build a provider for a specific [AIProviderType].
  Future<AIProvider> buildForType(AIProviderType type) => _build(type);

  Future<AIProvider> _build(AIProviderType type) async {
    final apiKey = await _vault.getApiKey(type.storageKey);
    if (apiKey == null || apiKey.isEmpty) {
      throw AIProviderException(
        'API key for ${type.displayName} has not been configured. '
        'Please add your key in Settings → AI Provider.',
        providerName: type.displayName,
      );
    }

    switch (type) {
      case AIProviderType.gemini:
        return GeminiProvider(apiKey: apiKey);
      case AIProviderType.openai:
        return OpenAIProvider(apiKey: apiKey);
    }
  }
}
