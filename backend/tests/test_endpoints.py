"""
Nagraph Backend – Endpoint Integration Tests

Tests all FastAPI REST endpoints using the TestClient.
Uses an in-memory SQLite database so no real disk I/O occurs.
No real AI API calls are made — the AI processing background task is mocked.
"""

import json
import sqlite3
import os
os.environ["NAGRAPH_DB_PATH"] = ":memory:"

import pytest
from unittest.mock import AsyncMock, patch
from fastapi.testclient import TestClient

import app.database as db_module
from main import app

# ── Setup ──────────────────────────────────────────────────────────────────────

@pytest.fixture
def client():
    """
    FastAPI test client.
    Since NAGRAPH_DB_PATH is ':memory:', each TestClient context triggers
    the lifespan to init a completely fresh, isolated in-memory DB.
    """
    with TestClient(app, raise_server_exceptions=True) as c:
        yield c


def _sample_memory_payload(memory_id: str = "test-id-1") -> dict:
    return {
        "id": memory_id,
        "raw_text": "Had dinner with Rahul at the beach.",
        "created_at": 1_700_000_000_000,
    }


# ── Health ────────────────────────────────────────────────────────────────────

class TestHealth:
    def test_health_check(self, client):
        resp = client.get("/health")
        assert resp.status_code == 200
        assert resp.json()["status"] == "ok"


# ── POST /memories ────────────────────────────────────────────────────────────

class TestCreateMemory:
    def test_create_memory_returns_201(self, client):
        with patch(
            "app.routers.memories._process_memory_background",
            new_callable=AsyncMock,
        ):
            resp = client.post("/memories", json=_sample_memory_payload())
        assert resp.status_code == 201
        data = resp.json()
        assert data["id"] == "test-id-1"
        assert data["raw_text"] == "Had dinner with Rahul at the beach."
        assert data["metadata"] is None

    def test_create_memory_missing_raw_text_returns_422(self, client):
        resp = client.post("/memories", json={"id": "x", "created_at": 123})
        assert resp.status_code == 422

    def test_create_memory_empty_raw_text_returns_422(self, client):
        resp = client.post("/memories", json={
            "id": "x", "raw_text": "", "created_at": 123
        })
        assert resp.status_code == 422


# ── GET /memories ─────────────────────────────────────────────────────────────

class TestListMemories:
    def test_empty_list(self, client):
        resp = client.get("/memories")
        assert resp.status_code == 200
        assert resp.json() == []

    def test_returns_created_memory(self, client):
        with patch("app.routers.memories._process_memory_background", new_callable=AsyncMock):
            client.post("/memories", json=_sample_memory_payload())
        resp = client.get("/memories")
        assert resp.status_code == 200
        assert len(resp.json()) == 1

    def test_returns_newest_first(self, client):
        with patch("app.routers.memories._process_memory_background", new_callable=AsyncMock):
            client.post("/memories", json={**_sample_memory_payload("old"), "created_at": 1_000})
            client.post("/memories", json={**_sample_memory_payload("new"), "created_at": 2_000})
        resp = client.get("/memories")
        ids = [m["id"] for m in resp.json()]
        assert ids == ["new", "old"]


# ── GET /memories/{id} ────────────────────────────────────────────────────────

class TestGetMemory:
    def test_get_existing_memory(self, client):
        with patch("app.routers.memories._process_memory_background", new_callable=AsyncMock):
            client.post("/memories", json=_sample_memory_payload())
        resp = client.get("/memories/test-id-1")
        assert resp.status_code == 200
        assert resp.json()["id"] == "test-id-1"

    def test_get_nonexistent_returns_404(self, client):
        resp = client.get("/memories/ghost")
        assert resp.status_code == 404


# ── DELETE /memories/{id} ─────────────────────────────────────────────────────

class TestDeleteMemory:
    def test_delete_existing_memory(self, client):
        with patch("app.routers.memories._process_memory_background", new_callable=AsyncMock):
            client.post("/memories", json=_sample_memory_payload())
        resp = client.delete("/memories/test-id-1")
        assert resp.status_code == 204
        assert client.get("/memories/test-id-1").status_code == 404

    def test_delete_nonexistent_returns_404(self, client):
        resp = client.delete("/memories/ghost")
        assert resp.status_code == 404


# ── DELETE /memories ──────────────────────────────────────────────────────────

class TestDeleteAllMemories:
    def test_delete_all(self, client):
        with patch("app.routers.memories._process_memory_background", new_callable=AsyncMock):
            client.post("/memories", json=_sample_memory_payload("m1"))
            client.post("/memories", json=_sample_memory_payload("m2"))
        client.delete("/memories")
        resp = client.get("/memories")
        assert resp.json() == []


# ── GET /memories/search ──────────────────────────────────────────────────────

class TestSearchMemories:
    def test_search_finds_by_raw_text(self, client):
        with patch("app.routers.memories._process_memory_background", new_callable=AsyncMock):
            client.post("/memories", json={**_sample_memory_payload("m1"), "raw_text": "Ramen with Rahul"})
            client.post("/memories", json={**_sample_memory_payload("m2"), "raw_text": "Hiking alone"})
        resp = client.get("/memories/search?q=ramen")
        assert resp.status_code == 200
        results = resp.json()
        assert len(results) == 1
        assert results[0]["id"] == "m1"

    def test_search_empty_query_returns_all(self, client):
        with patch("app.routers.memories._process_memory_background", new_callable=AsyncMock):
            client.post("/memories", json=_sample_memory_payload("m1"))
            client.post("/memories", json=_sample_memory_payload("m2"))
        resp = client.get("/memories/search?q=")
        assert resp.status_code == 200
        assert len(resp.json()) == 2


# ── PUT /memories/{id}/metadata ──────────────────────────────────────────────

class TestUpdateMetadata:
    def test_update_metadata(self, client):
        with patch("app.routers.memories._process_memory_background", new_callable=AsyncMock):
            client.post("/memories", json=_sample_memory_payload())

        meta_payload = {
            "metadata": {
                "people": ["Rahul"],
                "places": ["Beach"],
                "activities": ["Dinner"],
                "topics": ["Relationships"],
                "emotion": "Happy",
                "importance": "Celebrated a promotion.",
                "summary": "Great evening.",
                "keywords": ["Rahul", "beach"],
            }
        }
        resp = client.put("/memories/test-id-1/metadata", json=meta_payload)
        assert resp.status_code == 200
        data = resp.json()
        assert data["metadata"]["emotion"] == "Happy"
        assert "Rahul" in data["metadata"]["people"]


# ── Settings Endpoints ────────────────────────────────────────────────────────

class TestSettings:
    def test_get_settings(self, client):
        resp = client.get("/settings")
        assert resp.status_code == 200
        data = resp.json()
        assert "provider_type" in data
        assert "has_gemini_key" in data
        assert "has_openai_key" in data

    def test_update_settings_provider_type(self, client):
        resp = client.put("/settings", json={"provider_type": "openai"})
        assert resp.status_code == 200
        assert resp.json()["provider_type"] == "openai"

    def test_update_settings_gemini_key(self, client):
        resp = client.put("/settings", json={"gemini_api_key": "AIza-test-key"})
        assert resp.status_code == 200
        assert resp.json()["has_gemini_key"] is True

    def test_delete_settings(self, client):
        client.put("/settings", json={"gemini_api_key": "AIza-test"})
        resp = client.delete("/settings")
        assert resp.status_code == 204
        status = client.get("/settings").json()
        assert status["has_gemini_key"] is False
