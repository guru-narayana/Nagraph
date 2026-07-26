"""
Nagraph Backend – Application Configuration

Reads settings from environment variables (or a .env file via python-dotenv).
All sensitive values (DB key, API keys) are read at runtime — never hard-coded.
"""

import os
import secrets
from pathlib import Path
from functools import lru_cache

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        extra="ignore",
    )

    # ── Database ──────────────────────────────────────────────────────────────
    nagraph_db_key: str = ""
    """SQLCipher AES-256 encryption key (32-byte hex). Auto-generated if empty."""

    nagraph_db_path: str = "nagraph.db"
    """Filesystem path to the SQLite/SQLCipher database file."""

    # ── AI Provider ───────────────────────────────────────────────────────────
    nagraph_provider_type: str = "gemini"
    """Active AI provider: 'gemini' or 'openai'."""

    nagraph_api_key_gemini: str = ""
    """Google Gemini API key."""

    nagraph_api_key_openai: str = ""
    """OpenAI API key."""

    # ── Server ────────────────────────────────────────────────────────────────
    nagraph_host: str = "127.0.0.1"
    nagraph_port: int = 8000

    # ── Derived helpers ───────────────────────────────────────────────────────

    def get_db_key(self) -> str:
        """Return the DB key, generating a random one if not set."""
        if self.nagraph_db_key:
            return self.nagraph_db_key
        # Auto-generate a 32-byte hex key and warn that it should be persisted.
        key = secrets.token_hex(32)
        print(
            "[WARNING] NAGRAPH_DB_KEY is not set. "
            f"A temporary key has been generated: {key}\n"
            "Set this in your .env file to avoid losing access to the database."
        )
        return key

    def get_api_key(self, provider: str) -> str:
        """Return the API key for the given provider slug ('gemini' or 'openai')."""
        if provider == "gemini":
            return self.nagraph_api_key_gemini
        if provider == "openai":
            return self.nagraph_api_key_openai
        raise ValueError(f"Unknown provider: {provider}")

    def set_api_key(self, provider: str, key: str) -> None:
        """Update an API key in-memory (used by the settings endpoint)."""
        if provider == "gemini":
            self.nagraph_api_key_gemini = key
        elif provider == "openai":
            self.nagraph_api_key_openai = key
        else:
            raise ValueError(f"Unknown provider: {provider}")

    def set_provider_type(self, provider: str) -> None:
        """Update the active provider type in-memory."""
        self.nagraph_provider_type = provider


@lru_cache(maxsize=1)
def get_settings() -> Settings:
    """Singleton settings instance (cached after first call)."""
    return Settings()
