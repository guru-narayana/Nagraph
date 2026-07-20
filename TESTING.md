# Nagraph – Testing Strategy

> [!NOTE]
> This document defines the strategic testing direction for the Nagraph MVP.
> Unit test implementations for the AI prompt parsing are in `test/ai/`.

---

## Testing Areas

### 1. Prompt Validation ✅

Verify that each AI provider correctly parses the strict JSON schema.

**Test file:** `test/ai/prompt_validation_test.dart`

| Check | Description |
|---|---|
| Valid JSON parsing | All fields populated correctly from a well-formed response |
| Markdown fence stripping | `\`\`\`json` fences are stripped before parsing |
| Malformed JSON | `AIProviderException` thrown on invalid JSON |
| Empty field handling | Missing/empty fields return empty arrays/strings, not nulls |
| Cross-provider consistency | Same input → same schema shape from both OpenAI and Gemini |

**Run:**
```bash
flutter test test/ai/
```

---

### 2. Integration Tests (Pipeline)

Simulate the full memory pipeline:

```
Capture → AI Processing → Storage → Search
```

**Pseudo-code:**
```dart
// 1. Create a mock memory
final memory = Memory(id: 'test-1', rawText: 'Had dinner with Rahul...');

// 2. Save to database
await repo.saveMemory(memory);

// 3. Mock AI provider returns fixed metadata
final meta = MemoryMetadata(people: ['Rahul'], emotion: 'Happy', ...);
await repo.saveMetadata(memory.id, meta);

// 4. Search and verify
final results = await repo.searchMemories('Rahul');
expect(results.first.id, equals('test-1'));
```

**Run:**
```bash
flutter test integration_test/
```

---

### 3. Security & Privacy Checks ✅

| Check | How to Verify |
|---|---|
| No raw text in logs | Confirm no `debugPrint`, `log()`, or `print()` of user text in production code |
| API keys via secure storage | Grep: `getApiKey` → only `KeyVault`, never `SharedPreferences` |
| SQLite encrypted | Open the `.db` file in a hex editor — first bytes must be `53 51 4C 69 74 65` cipher header, not readable text |
| API key never in source | Grep all Dart files for `AIza` or `sk-` — should return nothing |

```bash
# Check for raw key strings in code
grep -r "AIza\|sk-proj" lib/ --include="*.dart"
# Check for unguarded prints
grep -r "print\|debugPrint" lib/ --include="*.dart"
```

---

### 4. Cross-Provider Consistency

Run the same memory text through both providers (using mock HTTP) and assert:
- JSON schema shape is identical
- All required fields are present
- No provider-specific keys appear in the output

```bash
flutter test test/ai/prompt_validation_test.dart
```

---

### 5. Performance Benchmarks

| Metric | Target |
|---|---|
| AI processing latency | < 2 seconds (typical input, good network) |
| Database save (single memory) | < 50ms |
| Search query (1000 memories) | < 200ms |
| App cold start | < 1.5 seconds |

Measure using Flutter DevTools → Performance tab and the `Timeline` profiler.

---

## Extending Tests

When adding a new AI provider:
1. Add a new test group in `test/ai/prompt_validation_test.dart`
2. Mock the HTTP response with a valid JSON body
3. Assert the `MemoryMetadata` fields match the expected schema
4. Run cross-provider consistency tests

When adding a new database table:
1. Add CRUD tests in `test/data/`
2. Verify cascade deletes work correctly
3. Verify encrypted DB cannot be read without the key

---

## Test Commands Summary

```bash
# Unit tests (no device required)
flutter test test/

# Static analysis
flutter analyze

# Format check
dart format --output=none --set-exit-if-changed lib/

# Build check (Android debug)
flutter build apk --debug
```
