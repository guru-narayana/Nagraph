"""
Nagraph Backend – Abstract AI Provider Base Class

Defines the contract every LLM provider must fulfil.
Python equivalent of lib/ai/ai_provider.dart.

Adding a new provider requires:
  1. Creating a class that subclasses AIProvider.
  2. Implementing process_memory().
  3. Registering it in AIProviderFactory.
"""

import json
import re
from abc import ABC, abstractmethod

from ..models import MemoryMetadata


class AIProviderError(Exception):
    """Typed exception for AI provider failures."""

    def __init__(
        self,
        message: str,
        provider_name: str | None = None,
        cause: Exception | None = None,
    ):
        self.message = message
        self.provider_name = provider_name
        self.cause = cause
        super().__init__(str(self))

    def __str__(self) -> str:
        parts = [f"AIProviderError[{self.provider_name}]: {self.message}"]
        if self.cause:
            parts.append(f"(caused by: {self.cause})")
        return " ".join(parts)


class AIProvider(ABC):
    """Abstract base class for all LLM AI providers."""

    @abstractmethod
    async def process_memory(self, raw_text: str) -> MemoryMetadata:
        """
        Process a raw memory text and return structured MemoryMetadata.

        Raises AIProviderError on network failures, malformed JSON,
        or provider-specific API failures.
        """

    @property
    @abstractmethod
    def provider_type(self) -> str:
        """Slug for this provider: 'gemini' or 'openai'."""

    # ── Shared Helpers ────────────────────────────────────────────────────────

    def _parse_metadata(self, json_string: str) -> MemoryMetadata:
        """
        Parse a JSON string into MemoryMetadata.
        Strips accidental markdown fences the model may have added.
        """
        # Remove markdown code fences if present.
        cleaned = re.sub(r"^```json\s*", "", json_string, flags=re.MULTILINE)
        cleaned = re.sub(r"^```\s*", "", cleaned, flags=re.MULTILINE)
        cleaned = cleaned.strip()

        try:
            data = json.loads(cleaned)
        except json.JSONDecodeError as e:
            raise AIProviderError(
                f"Malformed JSON in response: {cleaned[:200]}",
                provider_name=self.provider_type,
                cause=e,
            )

        return MemoryMetadata(
            people=self._to_string_list(data.get("people")),
            places=self._to_string_list(data.get("places")),
            activities=self._to_string_list(data.get("activities")),
            topics=self._to_string_list(data.get("topics")),
            emotion=data.get("emotion") or "",
            importance=data.get("importance") or "",
            summary=data.get("summary") or "",
            keywords=self._to_string_list(data.get("keywords")),
        )

    @staticmethod
    def _to_string_list(value) -> list[str]:
        """Convert any value to a list of strings. Returns [] for non-lists."""
        if isinstance(value, list):
            return [str(x) for x in value]
        return []
