"""
Nagraph Backend – AI Provider Tests

Tests for the AI provider JSON parsing and metadata extraction logic.
No real API calls are made — tests inject mock responses directly.
"""

import json
import pytest

from app.ai.base import AIProvider, AIProviderError
from app.models import MemoryMetadata

# ── Valid sample response matching the MemoryMetadata schema ──────────────────

VALID_JSON = json.dumps({
    "people": ["Rahul"],
    "places": ["Downtown", "Beach"],
    "activities": ["Dinner", "Walking"],
    "topics": ["Career", "Relationships"],
    "emotion": "Happy",
    "importance": "Celebration after receiving promotion news.",
    "summary": "Had dinner with Rahul and walked by the beach after discussing a promotion.",
    "keywords": ["Rahul", "dinner", "ramen", "promotion", "beach"],
})

VALID_JSON_WITH_FENCES = f"```json\n{VALID_JSON}\n```"

MINIMAL_JSON = json.dumps({
    "people": [],
    "places": [],
    "activities": [],
    "topics": [],
    "emotion": "",
    "importance": "",
    "summary": "",
    "keywords": [],
})


# ── Concrete stub to access the base class parsing ────────────────────────────

class _StubProvider(AIProvider):
    """Minimal concrete provider to expose the base class _parse_metadata."""

    @property
    def provider_type(self) -> str:
        return "stub"

    async def process_memory(self, raw_text: str) -> MemoryMetadata:
        raise NotImplementedError


_stub = _StubProvider()


# ── Tests ─────────────────────────────────────────────────────────────────────

class TestAIProviderParsing:
    def test_parse_valid_json(self):
        meta = _stub._parse_metadata(VALID_JSON)
        assert meta.people == ["Rahul"]
        assert "Downtown" in meta.places
        assert "Beach" in meta.places
        assert meta.emotion == "Happy"
        assert meta.importance != ""
        assert len(meta.keywords) == 5

    def test_parse_strips_markdown_fences(self):
        meta = _stub._parse_metadata(VALID_JSON_WITH_FENCES)
        assert meta.emotion == "Happy"

    def test_parse_minimal_json(self):
        meta = _stub._parse_metadata(MINIMAL_JSON)
        assert meta.people == []
        assert meta.emotion == ""
        assert meta.keywords == []

    def test_parse_raises_on_malformed_json(self):
        with pytest.raises(AIProviderError) as exc_info:
            _stub._parse_metadata("not valid json {{{")
        assert "Malformed JSON" in str(exc_info.value)

    def test_parse_handles_missing_fields_gracefully(self):
        # Only some fields present — should default missing ones.
        partial = json.dumps({"emotion": "Sad"})
        meta = _stub._parse_metadata(partial)
        assert meta.emotion == "Sad"
        assert meta.people == []
        assert meta.keywords == []

    def test_parse_handles_non_list_values_gracefully(self):
        # If 'people' is accidentally a string, _to_string_list returns [].
        bad = json.dumps({"people": "Rahul", "emotion": "Happy"})
        meta = _stub._parse_metadata(bad)
        assert meta.people == []
        assert meta.emotion == "Happy"

    def test_parse_extra_fields_are_ignored(self):
        extra = json.dumps({
            "people": ["Bob"],
            "extra_field": "should be ignored",
            "emotion": "Calm",
        })
        meta = _stub._parse_metadata(extra)
        assert meta.people == ["Bob"]
        assert meta.emotion == "Calm"


class TestAIProviderError:
    def test_error_string_format(self):
        err = AIProviderError("Something went wrong", provider_name="Gemini")
        assert "Gemini" in str(err)
        assert "Something went wrong" in str(err)

    def test_error_with_cause(self):
        cause = ValueError("network timeout")
        err = AIProviderError("Request failed", provider_name="OpenAI", cause=cause)
        assert "network timeout" in str(err)
