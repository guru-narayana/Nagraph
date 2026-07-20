# AI Providers (`lib/ai/providers/`)

This directory contains the concrete implementations of the `AIProvider` interface, responsible for executing network calls to the respective LLM APIs.

## Implementations

### Gemini Provider
- [`gemini_provider.dart`](file:///home/guru/Projects/Nagraph/lib/ai/providers/gemini_provider.dart): Implements `AIProvider` using Google's Gemini API (`gemini-1.5-flash`). It configures the request to enforce a JSON MIME type (`application/json`) and uses a low temperature (0.2) for deterministic output. It includes robust error handling for network timeouts, non-200 status codes, and malformed JSON responses. The response is parsed by stripping any markdown backticks before decoding.

### OpenAI Provider
- [`openai_provider.dart`](file:///home/guru/Projects/Nagraph/lib/ai/providers/openai_provider.dart): Implements `AIProvider` using OpenAI's GPT API (`gpt-4o-mini`). It enforces JSON output using `response_format: { 'type': 'json_object' }`. Similar to the Gemini provider, it cleans the response of markdown syntax, decodes the JSON, and maps it to a `MemoryMetadata` object.

Both providers share the same strict prompt from `system_prompts.dart` and ensure that the API keys (fetched securely at runtime) are never logged or exposed.
