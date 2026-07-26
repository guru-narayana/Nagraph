"""
Nagraph Backend – OpenAI AI Provider

Concrete AIProvider implementation using the openai Python SDK.
Sends the memory text with MEMORY_SYSTEM_PROMPT and parses the JSON response
into MemoryMetadata.

Privacy: Raw user text is sent to OpenAI only during this call.
No raw input is logged. The API key is read from settings at call time.

GDPR note: API requests to OpenAI are transient — no retention on provider servers.
"""

from openai import AsyncOpenAI

from ..models import MemoryMetadata
from .base import AIProvider, AIProviderError
from .system_prompts import MEMORY_SYSTEM_PROMPT

# Default model — same as the Dart OpenAIProvider.
_DEFAULT_MODEL = "gpt-4o-mini"


class OpenAIProvider(AIProvider):
    """AI provider backed by OpenAI GPT models."""

    def __init__(self, api_key: str, model: str = _DEFAULT_MODEL):
        if not api_key:
            raise AIProviderError(
                "OpenAI API key is missing. Configure it in Settings.",
                provider_name="OpenAI",
            )
        self._api_key = api_key
        self._model = model
        self._client = AsyncOpenAI(api_key=api_key)

    @property
    def provider_type(self) -> str:
        return "openai"

    async def process_memory(self, raw_text: str) -> MemoryMetadata:
        """
        Send raw_text to OpenAI and return structured MemoryMetadata.
        Enforces JSON output via response_format.
        """
        try:
            response = await self._client.chat.completions.create(
                model=self._model,
                response_format={"type": "json_object"},
                messages=[
                    {"role": "system", "content": MEMORY_SYSTEM_PROMPT},
                    {"role": "user", "content": raw_text},
                ],
                temperature=0.2,
                max_tokens=512,
            )
        except Exception as e:
            raise AIProviderError(
                "OpenAI API request failed",
                provider_name="OpenAI",
                cause=e,
            )

        content = response.choices[0].message.content if response.choices else None

        if not content:
            raise AIProviderError(
                "Empty content in OpenAI response",
                provider_name="OpenAI",
            )

        return self._parse_metadata(content)
