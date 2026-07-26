"""
Nagraph Backend – Settings Router

Endpoints for managing AI provider configuration (type + API keys).
Keys are stored in-memory within the settings singleton for the lifetime
of the server process.

For production use, consider persisting keys to a local encrypted file.

Endpoints:
  GET    /settings – Get current configuration (without exposing key values)
  PUT    /settings – Update provider type and/or API keys
  DELETE /settings – Wipe all keys (account reset)
"""

from fastapi import APIRouter

from ..config import get_settings
from ..models import SettingsRequest, SettingsResponse

router = APIRouter(prefix="/settings", tags=["settings"])


@router.get("", response_model=SettingsResponse)
async def get_settings_endpoint() -> SettingsResponse:
    """
    Return current settings.
    API key values are never returned — only whether they are set.
    """
    settings = get_settings()
    return SettingsResponse(
        provider_type=settings.nagraph_provider_type,
        has_gemini_key=bool(settings.nagraph_api_key_gemini),
        has_openai_key=bool(settings.nagraph_api_key_openai),
    )


@router.put("", response_model=SettingsResponse)
async def update_settings(req: SettingsRequest) -> SettingsResponse:
    """
    Update provider type and/or API keys.
    Only non-empty values overwrite existing settings.
    """
    settings = get_settings()

    if req.provider_type:
        settings.set_provider_type(req.provider_type)

    if req.gemini_api_key:
        settings.set_api_key("gemini", req.gemini_api_key)

    if req.openai_api_key:
        settings.set_api_key("openai", req.openai_api_key)

    return SettingsResponse(
        provider_type=settings.nagraph_provider_type,
        has_gemini_key=bool(settings.nagraph_api_key_gemini),
        has_openai_key=bool(settings.nagraph_api_key_openai),
    )


@router.delete("", status_code=204)
async def delete_settings() -> None:
    """Clear all API keys. Called during account deletion."""
    settings = get_settings()
    settings.nagraph_api_key_gemini = ""
    settings.nagraph_api_key_openai = ""
