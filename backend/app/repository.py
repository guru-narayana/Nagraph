"""
Nagraph Backend – Memory Repository

CRUD layer for all memory-related database operations.
This is the Python equivalent of DriftMemoryRepository in Dart.

All public methods mirror the MemoryRepository interface exactly:
  save_memory, save_metadata, save_photo,
  get_all_memories, get_memory, search_memories,
  delete_memory, delete_all.

Privacy: Raw user text is never logged. Only IDs and timestamps are logged
for debugging (and even that only at DEBUG level).
"""

import json
import sqlite3
import uuid
from typing import Optional

from .database import db_transaction, get_db
from .models import Memory, MemoryMetadata


# ── Helpers ───────────────────────────────────────────────────────────────────

def _row_to_metadata(row: sqlite3.Row) -> MemoryMetadata:
    """Convert a memory_metadata DB row to a MemoryMetadata model."""
    def _decode_list(value: Optional[str]) -> list[str]:
        if not value:
            return []
        try:
            decoded = json.loads(value)
            if isinstance(decoded, list):
                return [str(x) for x in decoded]
        except (json.JSONDecodeError, TypeError):
            pass
        return []

    return MemoryMetadata(
        people=_decode_list(row["people"]),
        places=_decode_list(row["places"]),
        activities=_decode_list(row["activities"]),
        topics=_decode_list(row["topics"]),
        emotion=row["emotion"] or "",
        importance=row["importance"] or "",
        summary=row["summary"] or "",
        keywords=_decode_list(row["keywords"]),
    )


def _row_to_memory(
    mem_row: sqlite3.Row,
    meta_row: Optional[sqlite3.Row],
    photo_row: Optional[sqlite3.Row],
) -> Memory:
    """Assemble a Memory model from DB rows."""
    return Memory(
        id=mem_row["id"],
        raw_text=mem_row["raw_text"],
        created_at=mem_row["created_at"],
        updated_at=mem_row["updated_at"],
        metadata=_row_to_metadata(meta_row) if meta_row else None,
        photo_path=photo_row["file_path"] if photo_row else None,
    )


def _fetch_meta_and_photo(
    conn: sqlite3.Connection, memory_id: str
) -> tuple[Optional[sqlite3.Row], Optional[sqlite3.Row]]:
    """Fetch metadata and photo rows for a given memory ID."""
    meta_row = conn.execute(
        "SELECT * FROM memory_metadata WHERE memory_id = ?", (memory_id,)
    ).fetchone()

    photo_row = conn.execute(
        "SELECT * FROM photos WHERE memory_id = ?", (memory_id,)
    ).fetchone()

    return meta_row, photo_row


# ── Write Operations ──────────────────────────────────────────────────────────

def save_memory(memory: Memory) -> None:
    """
    Persist a new memory (upsert on conflict).
    Does NOT include metadata — AI processing runs in the background.
    """
    with db_transaction() as conn:
        conn.execute(
            """
            INSERT INTO memories (id, raw_text, created_at, updated_at)
            VALUES (?, ?, ?, ?)
            ON CONFLICT(id) DO UPDATE SET
                raw_text   = excluded.raw_text,
                updated_at = excluded.updated_at
            """,
            (memory.id, memory.raw_text, memory.created_at, memory.updated_at),
        )


def save_metadata(memory_id: str, metadata: MemoryMetadata) -> None:
    """
    Save or replace AI-extracted metadata for a memory.
    Called after background AI processing completes.
    """
    with db_transaction() as conn:
        conn.execute(
            """
            INSERT INTO memory_metadata
                (memory_id, people, places, activities, topics,
                 emotion, importance, summary, keywords)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
            ON CONFLICT(memory_id) DO UPDATE SET
                people     = excluded.people,
                places     = excluded.places,
                activities = excluded.activities,
                topics     = excluded.topics,
                emotion    = excluded.emotion,
                importance = excluded.importance,
                summary    = excluded.summary,
                keywords   = excluded.keywords
            """,
            (
                memory_id,
                json.dumps(metadata.people),
                json.dumps(metadata.places),
                json.dumps(metadata.activities),
                json.dumps(metadata.topics),
                metadata.emotion,
                metadata.importance,
                metadata.summary,
                json.dumps(metadata.keywords),
            ),
        )


def save_photo(memory_id: str, file_path: str) -> None:
    """Attach a photo path to a memory (replaces existing photo)."""
    with db_transaction() as conn:
        # Delete any existing photo for this memory (one photo per memory in MVP).
        conn.execute("DELETE FROM photos WHERE memory_id = ?", (memory_id,))
        conn.execute(
            "INSERT INTO photos (id, memory_id, file_path) VALUES (?, ?, ?)",
            (str(uuid.uuid4()), memory_id, file_path),
        )


# ── Read Operations ───────────────────────────────────────────────────────────

def get_all_memories() -> list[Memory]:
    """Fetch all memories, newest first."""
    conn = get_db()
    rows = conn.execute(
        "SELECT * FROM memories ORDER BY created_at DESC"
    ).fetchall()

    result = []
    for row in rows:
        meta_row, photo_row = _fetch_meta_and_photo(conn, row["id"])
        result.append(_row_to_memory(row, meta_row, photo_row))
    return result


def get_memory(memory_id: str) -> Optional[Memory]:
    """Fetch a single memory by ID. Returns None if not found."""
    conn = get_db()
    row = conn.execute(
        "SELECT * FROM memories WHERE id = ?", (memory_id,)
    ).fetchone()

    if row is None:
        return None

    meta_row, photo_row = _fetch_meta_and_photo(conn, memory_id)
    return _row_to_memory(row, meta_row, photo_row)


def search_memories(query: str) -> list[Memory]:
    """
    Full-text search across raw_text and all metadata fields.
    Uses LIKE for broad compatibility with SQLCipher.
    """
    conn = get_db()
    q = f"%{query.lower()}%"

    rows = conn.execute(
        """
        SELECT DISTINCT m.*
        FROM memories m
        LEFT JOIN memory_metadata mm ON m.id = mm.memory_id
        WHERE
            lower(m.raw_text)   LIKE ? OR
            lower(mm.people)    LIKE ? OR
            lower(mm.places)    LIKE ? OR
            lower(mm.activities)LIKE ? OR
            lower(mm.topics)    LIKE ? OR
            lower(mm.keywords)  LIKE ? OR
            lower(mm.summary)   LIKE ?
        ORDER BY m.created_at DESC
        """,
        (q, q, q, q, q, q, q),
    ).fetchall()

    result = []
    for row in rows:
        meta_row, photo_row = _fetch_meta_and_photo(conn, row["id"])
        result.append(_row_to_memory(row, meta_row, photo_row))
    return result


# ── Delete Operations ─────────────────────────────────────────────────────────

def delete_memory(memory_id: str) -> bool:
    """
    Permanently delete a memory and all associated metadata + photos.
    Returns True if a row was deleted, False if not found.
    """
    with db_transaction() as conn:
        cursor = conn.execute(
            "DELETE FROM memories WHERE id = ?", (memory_id,)
        )
        return cursor.rowcount > 0


def delete_all() -> None:
    """Delete all memories, metadata, and photos. Called during account wipe."""
    with db_transaction() as conn:
        conn.execute("DELETE FROM photos")
        conn.execute("DELETE FROM memory_metadata")
        conn.execute("DELETE FROM memories")
