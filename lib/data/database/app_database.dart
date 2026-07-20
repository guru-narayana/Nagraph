/// Nagraph – App Database
///
/// Drift database root. Uses SQLCipher for AES-256 encryption at rest.
/// The encryption key is retrieved from [KeyVault] (flutter_secure_storage)
/// at startup – never stored in plaintext or hard-coded.
///
/// Why SQLCipher:
///   Privacy is a core product value. All memories, metadata, and photo
///   paths are encrypted transparently. The user's memories are visible
///   only to the app on their device.
library;

import 'dart:ffi';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:sqlcipher_flutter_libs/sqlcipher_flutter_libs.dart';
import 'package:sqlite3/open.dart' as sqlite_open;

import '../secure_storage/key_vault.dart';
import 'tables/tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Memories, MemoryMetas, Photos])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      // Future: seed any default data here.
    },
    onUpgrade: (m, from, to) async {
      // Future migrations go here.
    },
  );

  // ── Factory ───────────────────────────────────────────────────────────

  /// Open (or create) the encrypted Nagraph database.
  ///
  /// On first launch a random 32-byte hex key is generated and saved to
  /// [KeyVault]. On subsequent launches the stored key is used.
  static Future<AppDatabase> open(KeyVault vault) async {
    // Ensure SQLCipher native libs are loaded.
    await applyWorkaroundToOpenSqlCipherOnOldAndroidVersions();
    sqlite_open.open.overrideFor(sqlite_open.OperatingSystem.android, () => DynamicLibrary.open('libsqlcipher.so'));

    String? dbKey = await vault.getDbKey();
    if (dbKey == null) {
      // First launch: generate a cryptographically random key.
      final rng = Random.secure();
      final bytes = List<int>.generate(32, (_) => rng.nextInt(256));
      dbKey = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
      await vault.saveDbKey(dbKey);
    }

    final dir = await getApplicationDocumentsDirectory();
    final dbPath = p.join(dir.path, 'nagraph.db');

    return AppDatabase(
      NativeDatabase.createInBackground(
        File(dbPath),
        isolateSetup: () async {
          sqlite_open.open.overrideFor(sqlite_open.OperatingSystem.android, () => DynamicLibrary.open('libsqlcipher.so'));
        },
        setup: (db) {
          // Apply the SQLCipher passphrase before Drift opens the database.
          db.execute("PRAGMA key = '$dbKey';");
          db.execute('PRAGMA journal_mode = WAL;');
          db.execute('PRAGMA foreign_keys = ON;');
        },
      ),
    );
  }
}
