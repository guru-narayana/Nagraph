"""
Nagraph Backend – Pydantic Data Models

All models match the Dart domain model (lib/ai/models/memory.dart) exactly.
The JSON schema for MemoryMetadata matches the system prompt contract:
  { people, places, activities, topics, emotion, importance, summary, keywords }
"""

from typing import Optional
from pydantic import BaseModel, Field


# ── MemoryMetadata ────────────────────────────────────────────────────────────

class MemoryMetadata(BaseModel):
    """AI-extracted structured metadata from a raw memory entry."""

    people: list[str] = Field(default_factory=list, description="People mentioned or implied.")
    places: list[str] = Field(default_factory=list, description="Locations mentioned.")
    activities: list[str] = Field(default_factory=list, description="Things the person did.")
    topics: list[str] = Field(default_factory=list, description="High-level life themes.")
    emotion: str = Field(default="", description="Primary emotional tone.")
    importance: str = Field(default="", description="One sentence why this memory matters.")
    summary: str = Field(default="", description="1-2 sentence AI summary.")
    keywords: list[str] = Field(default_factory=list, description="Search keywords.")


# ── Memory ────────────────────────────────────────────────────────────────────

class Memory(BaseModel):
    """A single captured memory with optional AI metadata and photo."""

    id: str = Field(..., description="UUID v4 primary key.")
    raw_text: str = Field(..., description="The user's original free-form text.")
    created_at: int = Field(..., description="Unix milliseconds UTC.")
    updated_at: Optional[int] = Field(default=None, description="Last edit time in Unix ms.")
    metadata: Optional[MemoryMetadata] = Field(default=None, description="AI-generated metadata.")
    photo_path: Optional[str] = Field(default=None, description="Local filesystem path to photo.")


# ── Request / Response Schemas ────────────────────────────────────────────────

class CreateMemoryRequest(BaseModel):
    """Request body for POST /memories."""
    id: str = Field(..., description="UUID v4 provided by the client.")
    raw_text: str = Field(..., min_length=1, description="Memory text (required).")
    created_at: int = Field(..., description="Unix milliseconds UTC.")
    updated_at: Optional[int] = Field(default=None)
    photo_path: Optional[str] = Field(default=None, description="Photo path if provided.")


class UpdateMetadataRequest(BaseModel):
    """Request body for PUT /memories/{id}/metadata."""
    metadata: MemoryMetadata


class AttachPhotoRequest(BaseModel):
    """Request body for POST /memories/{id}/photo."""
    file_path: str = Field(..., description="Absolute path to the photo file.")


class SettingsRequest(BaseModel):
    """Request body for PUT /settings."""
    provider_type: Optional[str] = Field(default=None, description="'gemini' or 'openai'.")
    gemini_api_key: Optional[str] = Field(default=None, description="Google Gemini API key.")
    openai_api_key: Optional[str] = Field(default=None, description="OpenAI API key.")


class SettingsResponse(BaseModel):
    """Response for GET /settings."""
    provider_type: str
    has_gemini_key: bool
    has_openai_key: bool
