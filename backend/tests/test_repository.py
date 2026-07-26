"""
Nagraph Backend – Repository CRUD Tests

Tests for all repository operations against an in-memory SQLite database
(unencrypted, for test simplicity). The repository functions are tested
directly without going through FastAPI.
"""

import sqlite3
import pytest

import app.repository as repo
import app.database as db_module
from app.models import Memory, MemoryMetadata


# ── Fixtures ──────────────────────────────────────────────────────────────────

@pytest.fixture(autouse=True)
def in_memory_db():
    """
    Set up a fresh in-memory SQLite database for each test.
    Patches the database module's connection so repository functions
    use the in-memory DB, not the real on-disk database.
    """
    conn = sqlite3.connect(":memory:", check_same_thread=False)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys = ON;")

    # Create tables.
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

    # Patch the module-level connection.
    db_module._db_connection = conn
    yield conn

    conn.close()
    db_module._db_connection = None


def _make_memory(
    id: str = "mem-1",
    raw_text: str = "Had dinner with Rahul.",
    created_at: int = 1_700_000_000_000,
) -> Memory:
    return Memory(id=id, raw_text=raw_text, created_at=created_at)


# ── Save & Retrieve ───────────────────────────────────────────────────────────

class TestSaveAndRetrieve:
    def test_save_then_get_memory(self):
        mem = _make_memory()
        repo.save_memory(mem)

        result = repo.get_memory("mem-1")
        assert result is not None
        assert result.id == "mem-1"
        assert result.metadata is None
        assert result.photo_path is None

    def test_get_nonexistent_memory_returns_none(self):
        result = repo.get_memory("does-not-exist")
        assert result is None

    def test_get_all_memories_empty(self):
        assert repo.get_all_memories() == []

    def test_get_all_memories_returns_newest_first(self):
        repo.save_memory(_make_memory(id="old", created_at=1_000))
        repo.save_memory(_make_memory(id="new", created_at=2_000))

        results = repo.get_all_memories()
        assert len(results) == 2
        assert results[0].id == "new"
        assert results[1].id == "old"

    def test_save_memory_upserts(self):
        mem = _make_memory()
        repo.save_memory(mem)
        # Update the same memory.
        updated = Memory(id="mem-1", raw_text="Updated text.", created_at=1_700_000_000_000)
        repo.save_memory(updated)

        result = repo.get_memory("mem-1")
        assert result is not None
        assert result.raw_text == "Updated text."


# ── Metadata ──────────────────────────────────────────────────────────────────

class TestMetadata:
    def test_save_and_retrieve_metadata(self):
        repo.save_memory(_make_memory())
        meta = MemoryMetadata(
            people=["Rahul"],
            places=["Beach"],
            emotion="Happy",
            summary="Great evening.",
        )
        repo.save_metadata("mem-1", meta)

        result = repo.get_memory("mem-1")
        assert result is not None
        assert result.metadata is not None
        assert result.metadata.people == ["Rahul"]
        assert result.metadata.emotion == "Happy"

    def test_metadata_upsert_replaces_existing(self):
        repo.save_memory(_make_memory())
        repo.save_metadata("mem-1", MemoryMetadata(emotion="Happy"))
        repo.save_metadata("mem-1", MemoryMetadata(emotion="Sad"))

        result = repo.get_memory("mem-1")
        assert result is not None
        assert result.metadata is not None
        assert result.metadata.emotion == "Sad"


# ── Photos ────────────────────────────────────────────────────────────────────

class TestPhotos:
    def test_attach_and_retrieve_photo(self):
        repo.save_memory(_make_memory())
        repo.save_photo("mem-1", "/photos/img.jpg")

        result = repo.get_memory("mem-1")
        assert result is not None
        assert result.photo_path == "/photos/img.jpg"

    def test_attach_photo_replaces_existing(self):
        repo.save_memory(_make_memory())
        repo.save_photo("mem-1", "/photos/old.jpg")
        repo.save_photo("mem-1", "/photos/new.jpg")

        result = repo.get_memory("mem-1")
        assert result is not None
        assert result.photo_path == "/photos/new.jpg"


# ── Search ────────────────────────────────────────────────────────────────────

class TestSearch:
    def test_search_by_raw_text(self):
        repo.save_memory(_make_memory(id="m1", raw_text="Had ramen with Rahul."))
        repo.save_memory(_make_memory(id="m2", raw_text="Went hiking alone."))

        results = repo.search_memories("ramen")
        assert len(results) == 1
        assert results[0].id == "m1"

    def test_search_by_metadata_field(self):
        repo.save_memory(_make_memory(id="m1", raw_text="Sunny day."))
        repo.save_metadata("m1", MemoryMetadata(places=["San Diego"]))

        results = repo.search_memories("san diego")
        assert len(results) == 1

    def test_search_empty_query_returns_all(self):
        repo.save_memory(_make_memory(id="m1"))
        repo.save_memory(_make_memory(id="m2"))

        # An empty query to search_memories uses LIKE %% which matches everything.
        # The router handles empty-string filtering before calling this.
        results = repo.search_memories("")
        assert len(results) == 2  # LIKE %% matches all rows


# ── Delete ────────────────────────────────────────────────────────────────────

class TestDelete:
    def test_delete_memory(self):
        repo.save_memory(_make_memory())
        deleted = repo.delete_memory("mem-1")
        assert deleted is True
        assert repo.get_memory("mem-1") is None

    def test_delete_nonexistent_returns_false(self):
        deleted = repo.delete_memory("ghost-id")
        assert deleted is False

    def test_delete_all(self):
        repo.save_memory(_make_memory(id="m1"))
        repo.save_memory(_make_memory(id="m2"))
        repo.delete_all()
        assert repo.get_all_memories() == []
