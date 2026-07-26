"""
Nagraph Backend – Memories Router

REST endpoints for all memory CRUD and search operations.
AI enrichment is triggered asynchronously using FastAPI BackgroundTasks
so POST /memories returns immediately while AI processing runs in the background.

Endpoints:
  GET    /memories               – List all memories, newest first
  POST   /memories               – Create a new memory
  GET    /memories/search        – Full-text search (query param: q)
  GET    /memories/{id}          – Get a single memory
  DELETE /memories/{id}          – Delete a memory
  DELETE /memories               – Delete all memories
  PUT    /memories/{id}/metadata – Update AI metadata
  POST   /memories/{id}/photo    – Attach a photo path
"""

import logging

from fastapi import APIRouter, BackgroundTasks, HTTPException

from ..models import (
    AttachPhotoRequest,
    CreateMemoryRequest,
    Memory,
    UpdateMetadataRequest,
)
from .. import repository
from ..ai.factory import build_provider
from ..ai.base import AIProviderError

logger = logging.getLogger(__name__)
router = APIRouter(prefix="/memories", tags=["memories"])


# ── Background AI Processing ──────────────────────────────────────────────────

async def _process_memory_background(memory_id: str, raw_text: str) -> None:
    """
    Background task: send raw text to the AI provider, save metadata.
    Errors are caught and logged — processing failures must not crash the app.
    Privacy: raw_text is NOT logged.
    """
    try:
        provider = build_provider()
        metadata = await provider.process_memory(raw_text)
        repository.save_metadata(memory_id, metadata)
        logger.debug("AI processing complete for memory %s", memory_id)
    except AIProviderError as e:
        logger.warning("AI processing skipped for memory %s: %s", memory_id, e.message)
    except Exception as e:  # noqa: BLE001
        logger.error("Unexpected error during AI processing for %s: %s", memory_id, e)


# ── Endpoints ─────────────────────────────────────────────────────────────────

@router.get("", response_model=list[Memory])
async def list_memories() -> list[Memory]:
    """Return all memories, newest first."""
    return repository.get_all_memories()


@router.get("/search", response_model=list[Memory])
async def search_memories(q: str = "") -> list[Memory]:
    """
    Full-text search across raw text and all metadata fields.
    Returns all memories if q is empty.
    """
    if not q.strip():
        return repository.get_all_memories()
    return repository.search_memories(q)


@router.post("", response_model=Memory, status_code=201)
async def create_memory(
    req: CreateMemoryRequest,
    background_tasks: BackgroundTasks,
) -> Memory:
    """
    Create a new memory and schedule background AI processing.
    The memory is saved immediately; metadata arrives later.
    """
    memory = Memory(
        id=req.id,
        raw_text=req.raw_text,
        created_at=req.created_at,
        updated_at=req.updated_at,
        photo_path=req.photo_path,
    )
    repository.save_memory(memory)

    if req.photo_path:
        repository.save_photo(req.id, req.photo_path)

    # Fire-and-forget AI enrichment.
    background_tasks.add_task(_process_memory_background, req.id, req.raw_text)

    return memory


@router.get("/{memory_id}", response_model=Memory)
async def get_memory(memory_id: str) -> Memory:
    """Get a single memory by ID."""
    memory = repository.get_memory(memory_id)
    if memory is None:
        raise HTTPException(status_code=404, detail=f"Memory '{memory_id}' not found.")
    return memory


@router.delete("/{memory_id}", status_code=204)
async def delete_memory(memory_id: str) -> None:
    """Permanently delete a memory and all associated data."""
    deleted = repository.delete_memory(memory_id)
    if not deleted:
        raise HTTPException(status_code=404, detail=f"Memory '{memory_id}' not found.")


@router.delete("", status_code=204)
async def delete_all_memories() -> None:
    """Delete all memories, metadata, and photos. Used for account wipe."""
    repository.delete_all()


@router.put("/{memory_id}/metadata", response_model=Memory)
async def update_metadata(memory_id: str, req: UpdateMetadataRequest) -> Memory:
    """Update the AI-extracted metadata for an existing memory."""
    memory = repository.get_memory(memory_id)
    if memory is None:
        raise HTTPException(status_code=404, detail=f"Memory '{memory_id}' not found.")
    repository.save_metadata(memory_id, req.metadata)
    # Return the updated memory.
    updated = repository.get_memory(memory_id)
    return updated  # type: ignore[return-value]


@router.post("/{memory_id}/photo", response_model=Memory)
async def attach_photo(memory_id: str, req: AttachPhotoRequest) -> Memory:
    """Attach a photo file path to a memory."""
    memory = repository.get_memory(memory_id)
    if memory is None:
        raise HTTPException(status_code=404, detail=f"Memory '{memory_id}' not found.")
    repository.save_photo(memory_id, req.file_path)
    updated = repository.get_memory(memory_id)
    return updated  # type: ignore[return-value]
