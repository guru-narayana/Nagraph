"""
Nagraph Backend – AI Provider Factory

Reads the active provider type and API key from settings (environment variables)
and instantiates the correct AIProvider implementation.

Python equivalent of lib/ai/ai_provider_factory.dart.

To add a new provider:
  1. Create a class subclassing AIProvider.
  2. Add a case to build().
"""

from ..config import get_settings
from .base import AIProvider, AIProviderError
from .gemini_provider import GeminiProvider
from .openai_provider import OpenAIProvider


def build_provider(
    provider_type: str | None = None,
    api_key: str | None = None,
) -> AIProvider:
    """
    Build the active AIProvider from settings.

    Args:
        provider_type: Override the provider type. Defaults to settings value.
        api_key: Override the API key. Defaults to settings value.

    Raises:
        AIProviderError: If the API key for the selected provider is not configured.
    """
    settings = get_settings()
    ptype = provider_type or settings.nagraph_provider_type

    key = api_key or settings.get_api_key(ptype)
    if not key:
        raise AIProviderError(
            f"API key for '{ptype}' is not configured. "
            "Please add your key via Settings → AI Provider.",
            provider_name=ptype,
        )

    if ptype == "gemini":
        return GeminiProvider(api_key=key)
    if ptype == "openai":
        return OpenAIProvider(api_key=key)

    raise AIProviderError(
        f"Unknown provider type: '{ptype}'. Must be 'gemini' or 'openai'.",
        provider_name=ptype,
    )
