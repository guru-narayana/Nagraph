"""
Nagraph Backend – Google Gemini AI Provider

Concrete AIProvider implementation using the google-genai Python SDK.
Sends the memory text with MEMORY_SYSTEM_PROMPT and parses the JSON response
into MemoryMetadata.

Privacy: Raw user text is sent to Google only during this call.
No raw input is logged. The API key is read from settings at call time.

GDPR note: API requests to Gemini are transient — no retention on provider servers.
"""

import google.genai as genai
import google.genai.types as genai_types

from ..models import MemoryMetadata
from .base import AIProvider, AIProviderError
from .system_prompts import MEMORY_SYSTEM_PROMPT

# Default model — same as the Dart GeminiProvider.
_DEFAULT_MODEL = "gemini-2.0-flash"


class GeminiProvider(AIProvider):
    """AI provider backed by Google Gemini."""

    def __init__(self, api_key: str, model: str = _DEFAULT_MODEL):
        if not api_key:
            raise AIProviderError(
                "Gemini API key is missing. Configure it in Settings.",
                provider_name="Gemini",
            )
        self._api_key = api_key
        self._model = model
        self._client = genai.Client(api_key=api_key)

    @property
    def provider_type(self) -> str:
        return "gemini"

    async def process_memory(self, raw_text: str) -> MemoryMetadata:
        """
        Send raw_text to Gemini and return structured MemoryMetadata.
        Enforces JSON output via response MIME type.
        """
        try:
            response = await self._client.aio.models.generate_content(
                model=self._model,
                contents=raw_text,
                config=genai_types.GenerateContentConfig(
                    system_instruction=MEMORY_SYSTEM_PROMPT,
                    response_mime_type="application/json",
                    temperature=0.2,
                    max_output_tokens=512,
                ),
            )
        except Exception as e:
            raise AIProviderError(
                "Gemini API request failed",
                provider_name="Gemini",
                cause=e,
            )

        # Extract the text content from the response.
        content: str | None = None
        try:
            content = response.text
        except Exception:
            pass

        if not content:
            raise AIProviderError(
                "Empty content in Gemini response",
                provider_name="Gemini",
            )

        return self._parse_metadata(content)
