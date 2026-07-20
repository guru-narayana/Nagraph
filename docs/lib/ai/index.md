# AI Layer (`lib/ai/`)

The `ai/` directory is responsible for managing the intelligence of the Nagraph application. It handles sending raw user memories to an LLM and parsing the response into a structured format.

## Key Files

- [`ai_provider.dart`](file:///home/guru/Projects/Nagraph/lib/ai/ai_provider.dart): Defines the `AIProvider` abstract interface that all LLM implementations must fulfill. It includes the `processMemory` contract and defines the `AIProviderType` enum (currently `gemini` and `openai`). It also provides the `AIProviderException` class for standardized error handling.
- [`ai_provider_factory.dart`](file:///home/guru/Projects/Nagraph/lib/ai/ai_provider_factory.dart): Implements the factory pattern to instantiate the correct `AIProvider` based on user settings stored in the `KeyVault`. It reads the selected provider and the corresponding API key, throwing an exception if the key is missing.
- [`system_prompts.dart`](file:///home/guru/Projects/Nagraph/lib/ai/system_prompts.dart): Centralizes the system prompts used by the AI providers. It contains `kMemorySystemPrompt`, which enforces strict JSON output matching the `MemoryMetadata` schema. This includes instructions on extracting people, places, activities, topics, emotions, importance, summaries, and keywords.

## Subdirectories

- [`models/`](file:///home/guru/Projects/Nagraph/docs/lib/ai/models/index.md): Contains the data models (`Memory`, `MemoryMetadata`) representing the data before and after AI processing.
- [`providers/`](file:///home/guru/Projects/Nagraph/docs/lib/ai/providers/index.md): Contains the concrete implementations of the `AIProvider` interface (e.g., `GeminiProvider`, `OpenAIProvider`).
