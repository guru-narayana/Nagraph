/// Nagraph – Core Riverpod Providers
///
/// Single source of truth for all app-level state.
/// The UI depends only on these providers — never on Drift or HTTP directly.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ai/ai_provider.dart';
import '../ai/ai_provider_factory.dart';
import '../ai/models/memory.dart';
import '../data/database/app_database.dart' hide Memory;
import '../data/repositories/drift_memory_repository.dart';
import '../data/repositories/memory_repository.dart';
import '../data/secure_storage/key_vault.dart';
import 'ai_processing_service.dart';

// ── Infrastructure ────────────────────────────────────────────────────────────

/// Secure key/value vault.
final keyVaultProvider = Provider<KeyVault>((ref) => KeyVault());

/// Encrypted Drift database (opened asynchronously on first use).
final appDatabaseProvider = FutureProvider<AppDatabase>((ref) async {
  final vault = ref.read(keyVaultProvider);
  return AppDatabase.open(vault);
});

/// Memory repository backed by Drift.
final memoryRepositoryProvider = Provider<MemoryRepository>((ref) {
  final dbAsync = ref.watch(appDatabaseProvider);
  return dbAsync.when(
    data: (db) => DriftMemoryRepository(db),
    loading: () => throw StateError('Database not ready'),
    error: (e, _) => throw StateError('Database error: $e'),
  );
});

// ── AI ────────────────────────────────────────────────────────────────────────

/// Currently selected AI provider type (persisted to KeyVault on save).
final selectedProviderTypeProvider =
    StateProvider<AIProviderType>((ref) => AIProviderType.gemini);

/// AI provider factory — reads KeyVault to build the right provider.
final aiProviderFactoryProvider = Provider<AIProviderFactory>((ref) {
  final vault = ref.read(keyVaultProvider);
  return AIProviderFactory(vault);
});

/// The AI processing service that runs in the background.
final aiProcessingServiceProvider = Provider<AIProcessingService>((ref) {
  final factory = ref.read(aiProviderFactoryProvider);
  final repo = ref.read(memoryRepositoryProvider);
  return AIProcessingService(factory: factory, repository: repo);
});

// ── Memory Data ───────────────────────────────────────────────────────────────

/// All memories, newest first.
final memoriesProvider = FutureProvider<List<Memory>>((ref) async {
  final repo = ref.watch(memoryRepositoryProvider);
  return repo.getAllMemories();
});

/// Single memory by ID.
final singleMemoryProvider =
    FutureProvider.family<Memory?, String>((ref, id) async {
  final repo = ref.watch(memoryRepositoryProvider);
  return repo.getMemory(id);
});

/// Search results.
final searchResultsProvider =
    FutureProvider.family<List<Memory>, String>((ref, query) async {
  if (query.trim().isEmpty) return ref.watch(memoriesProvider).valueOrNull ?? [];
  final repo = ref.watch(memoryRepositoryProvider);
  return repo.searchMemories(query);
});
