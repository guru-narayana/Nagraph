"""
Nagraph Backend – Pydantic Model Validation Tests

Verify that MemoryMetadata and Memory models enforce correct schemas,
default values, and serialization behaviour.
"""

import pytest
from pydantic import ValidationError

from app.models import (
    CreateMemoryRequest,
    Memory,
    MemoryMetadata,
    SettingsRequest,
    SettingsResponse,
)


# ── MemoryMetadata ────────────────────────────────────────────────────────────

class TestMemoryMetadata:
    def test_default_values(self):
        meta = MemoryMetadata()
        assert meta.people == []
        assert meta.places == []
        assert meta.activities == []
        assert meta.topics == []
        assert meta.emotion == ""
        assert meta.importance == ""
        assert meta.summary == ""
        assert meta.keywords == []

    def test_full_population(self):
        meta = MemoryMetadata(
            people=["Rahul", "Mom"],
            places=["San Diego", "Beach"],
            activities=["Dinner", "Walking"],
            topics=["Career", "Family"],
            emotion="Happy",
            importance="Celebrated a promotion.",
            summary="Had dinner with Rahul at the beach.",
            keywords=["Rahul", "dinner", "beach", "promotion"],
        )
        assert "Rahul" in meta.people
        assert "Beach" in meta.places
        assert meta.emotion == "Happy"
        assert len(meta.keywords) == 4

    def test_json_round_trip(self):
        meta = MemoryMetadata(
            people=["Alice"],
            emotion="Nostalgic",
        )
        data = meta.model_dump()
        restored = MemoryMetadata(**data)
        assert restored.people == ["Alice"]
        assert restored.emotion == "Nostalgic"

    def test_all_fields_are_optional(self):
        # Should not raise with empty dict.
        meta = MemoryMetadata(**{})
        assert meta.people == []


# ── Memory ────────────────────────────────────────────────────────────────────

class TestMemory:
    def test_required_fields(self):
        memory = Memory(
            id="test-uuid",
            raw_text="Had a great dinner.",
            created_at=1_700_000_000_000,
        )
        assert memory.id == "test-uuid"
        assert memory.metadata is None
        assert memory.photo_path is None
        assert memory.updated_at is None

    def test_with_metadata_and_photo(self):
        meta = MemoryMetadata(emotion="Happy")
        memory = Memory(
            id="test-uuid",
            raw_text="Test.",
            created_at=1_700_000_000_000,
            metadata=meta,
            photo_path="/data/photos/img.jpg",
        )
        assert memory.metadata is not None
        assert memory.metadata.emotion == "Happy"
        assert memory.photo_path == "/data/photos/img.jpg"

    def test_missing_required_fields_raises(self):
        with pytest.raises(ValidationError):
            Memory(id="x")  # missing raw_text and created_at


# ── CreateMemoryRequest ───────────────────────────────────────────────────────

class TestCreateMemoryRequest:
    def test_valid_request(self):
        req = CreateMemoryRequest(
            id="abc-123",
            raw_text="Captured a sunset.",
            created_at=1_700_000_000_000,
        )
        assert req.raw_text == "Captured a sunset."

    def test_empty_raw_text_raises(self):
        with pytest.raises(ValidationError):
            CreateMemoryRequest(id="x", raw_text="", created_at=123)


# ── SettingsRequest / SettingsResponse ────────────────────────────────────────

class TestSettingsModels:
    def test_settings_request_all_optional(self):
        req = SettingsRequest()
        assert req.provider_type is None
        assert req.gemini_api_key is None
        assert req.openai_api_key is None

    def test_settings_response(self):
        resp = SettingsResponse(
            provider_type="gemini",
            has_gemini_key=True,
            has_openai_key=False,
        )
        assert resp.provider_type == "gemini"
        assert resp.has_gemini_key is True
        assert resp.has_openai_key is False
