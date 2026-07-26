/// Nagraph – Core Riverpod Providers
///
/// Single source of truth for all app-level state.
/// The UI depends only on these providers — never on Drift or HTTP directly.
///
/// Architecture (post-Python migration):
///   The local Drift database has been replaced by a Python FastAPI backend.
///   All memory storage and AI processing happens in the backend service.
///   The Flutter client communicates via [HttpMemoryRepository].
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'dart:io' show Platform;

import '../ai/models/memory.dart';
import '../data/repositories/http_memory_repository.dart';
import '../data/repositories/memory_repository.dart';
import '../data/secure_storage/key_vault.dart';

// ── Infrastructure ────────────────────────────────────────────────────────────

/// Secure key/value vault (still used to store backend URL and provider prefs).
final keyVaultProvider = Provider<KeyVault>((ref) => KeyVault());

/// The base URL of the Python backend service.
///
/// Defaults to localhost. Override for Android emulators (10.0.2.2)
/// or remote hosts via KeyVault settings.
final backendUrlProvider = Provider<String>((ref) {
  // Use the special 10.0.2.2 alias for Android emulators to reach the host.
  if (Platform.isAndroid) {
    return 'http://10.0.2.2:8000';
  }
  return 'http://127.0.0.1:8000';
});

/// Memory repository backed by the Python FastAPI backend.
final memoryRepositoryProvider = Provider<MemoryRepository>((ref) {
  final url = ref.watch(backendUrlProvider);
  return HttpMemoryRepository(backendUrl: url);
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
