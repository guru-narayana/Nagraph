"""
Nagraph Backend – Database Layer

Manages an AES-256 encrypted SQLite database via SQLCipher.
Falls back to standard sqlite3 with a warning if SQLCipher is not available
(useful for development environments without native SQLCipher libs).

Schema (identical to the Dart Drift schema):
  - memories         – raw user text entries
  - memory_metadata  – AI-extracted structured fields (1-to-1 with memories)
  - photos           – local file paths (1 photo per memory in MVP)

Privacy: The encryption key is read from settings/environment — never hardcoded.
"""

import sqlite3
import threading
from contextlib import contextmanager
from typing import Generator

from .config import get_settings

# Try to import pysqlcipher3; fall back to standard sqlite3 with a warning.
try:
    from pysqlcipher3 import dbapi2 as sqlcipher
    _SQLCIPHER_AVAILABLE = True
except ImportError:
    sqlcipher = None
    _SQLCIPHER_AVAILABLE = False
    print(
        "[WARNING] pysqlcipher3 is not installed. "
        "The database will NOT be encrypted. "
        "Install SQLCipher native libs and pysqlcipher3 for production use."
    )

_lock = threading.Lock()
_db_connection: sqlite3.Connection | None = None
_db_key: str | None = None


def _get_module():
    """Return the sqlite module to use (sqlcipher or stdlib sqlite3)."""
    return sqlcipher if _SQLCIPHER_AVAILABLE else sqlite3


def init_db() -> None:
    """
    Open (or create) the database, apply the SQLCipher key, and create tables.
    Must be called once at application startup before any queries.
    """
    global _db_connection, _db_key

    settings = get_settings()
    _db_key = settings.get_db_key()
    db_path = settings.nagraph_db_path

    mod = _get_module()
    conn = mod.connect(db_path, check_same_thread=False)

    if _SQLCIPHER_AVAILABLE:
        # Apply the SQLCipher passphrase before any other queries.
        conn.execute(f"PRAGMA key = '{_db_key}';")

    conn.execute("PRAGMA journal_mode = WAL;")
    conn.execute("PRAGMA foreign_keys = ON;")
    conn.row_factory = sqlite3.Row

    _db_connection = conn
    _create_tables(conn)


def _create_tables(conn: sqlite3.Connection) -> None:
    """Create all tables if they do not already exist."""
    conn.executescript("""
        CREATE TABLE IF NOT EXISTS memories (
            id         TEXT PRIMARY KEY,
            raw_text   TEXT NOT NULL,
            created_at INTEGER NOT NULL,
            updated_at INTEGER
        );

        CREATE TABLE IF NOT EXISTS memory_metadata (
            memory_id  TEXT PRIMARY KEY REFERENCES memories(id) ON DELETE CASCADE,
            people     TEXT,
            places     TEXT,
            activities TEXT,
            topics     TEXT,
            emotion    TEXT,
            importance TEXT,
            summary    TEXT,
            keywords   TEXT
        );

        CREATE TABLE IF NOT EXISTS photos (
            id         TEXT PRIMARY KEY,
            memory_id  TEXT NOT NULL REFERENCES memories(id) ON DELETE CASCADE,
            file_path  TEXT NOT NULL
        );
    """)
    conn.commit()


def get_db() -> sqlite3.Connection:
    """
    Return the active database connection.
    Raises RuntimeError if init_db() has not been called.
    """
    if _db_connection is None:
        raise RuntimeError("Database not initialized. Call init_db() at startup.")
    return _db_connection


@contextmanager
def db_transaction() -> Generator[sqlite3.Connection, None, None]:
    """
    Context manager for a database transaction.
    Commits on success, rolls back on exception.
    Thread-safe via a module-level lock.
    """
    conn = get_db()
    with _lock:
        try:
            yield conn
            conn.commit()
        except Exception:
            conn.rollback()
            raise


def close_db() -> None:
    """Close the database connection. Called on application shutdown."""
    global _db_connection
    if _db_connection is not None:
        _db_connection.close()
        _db_connection = None
