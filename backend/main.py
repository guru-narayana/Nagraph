"""
Nagraph Backend – FastAPI Application Entry Point

Starts the FastAPI server with:
  - Database initialization (SQLCipher encrypted SQLite)
  - CORS middleware (allows Flutter client on same device)
  - Memory and settings routers
  - Health check endpoint
  - Graceful shutdown

Run with:
  uvicorn main:app --reload --host 127.0.0.1 --port 8000
"""

import logging
from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.config import get_settings
from app.database import init_db, close_db
from app.routers import memories, settings as settings_router

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s  %(levelname)-8s  %(name)s  %(message)s",
)
logger = logging.getLogger(__name__)


@asynccontextmanager
async def lifespan(application: FastAPI):
    """Application lifespan: initialize DB on startup, close on shutdown."""
    logger.info("Nagraph backend starting up…")
    init_db()
    logger.info("Database initialized.")
    yield
    close_db()
    logger.info("Nagraph backend shut down cleanly.")


app = FastAPI(
    title="Nagraph Backend API",
    description=(
        "Python FastAPI backend for the Nagraph personal memory app. "
        "Handles encrypted storage, AI enrichment, and REST API for the Flutter client."
    ),
    version="1.0.0",
    lifespan=lifespan,
    docs_url="/docs",
    redoc_url="/redoc",
)

# ── CORS ──────────────────────────────────────────────────────────────────────
# Allow all localhost origins so the Flutter client can connect from any port.
app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "http://localhost",
        "http://127.0.0.1",
        "http://10.0.2.2",  # Android emulator host
    ],
    allow_origin_regex=r"http://(localhost|127\.0\.0\.1|10\.0\.2\.2)(:\d+)?",
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ── Routers ───────────────────────────────────────────────────────────────────
app.include_router(memories.router)
app.include_router(settings_router.router)


# ── Health Check ──────────────────────────────────────────────────────────────

@app.get("/health", tags=["health"])
async def health_check() -> dict:
    """Simple liveness probe. Returns OK if the server is running."""
    return {"status": "ok", "service": "nagraph-backend"}


# ── Dev Entry Point ───────────────────────────────────────────────────────────

if __name__ == "__main__":
    import uvicorn

    cfg = get_settings()
    uvicorn.run(
        "main:app",
        host=cfg.nagraph_host,
        port=cfg.nagraph_port,
        reload=True,
        log_level="info",
    )
