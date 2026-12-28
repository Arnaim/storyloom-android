# Milestone 2 — Unified AI provider gateway

Status: implemented; verification requires the final commit's CI and subsequent device/provider testing.

## Architecture

- Application port: lib/v2/application/ai_gateway.dart. Immutable provider profiles, message/request limits, tasks, typed stream events (draft delta vs final), usage, typed failure, cancellation and secret-store contracts. The selected profile controls routing; a model name cannot change the provider.
- HTTP infrastructure: lib/v2/infrastructure/ai/ai_transport.dart. A dedicated abortable HTTP client per request, explicit redirect denial, bounded response sizes, UTF-8/SSE framing with support for split chunks, CRLF, comments and multiline data.
- Provider protocol: lib/v2/infrastructure/ai/provider_protocol.dart. Gemini native REST streamGenerateContent with header API key; OpenRouter/Groq/DeepSeek/custom OpenAI-compatible chat/completions. No provider SDK dependency added. Exact model IDs (including openrouter/free). Streaming terminal signals required. Reasoning/thought data excluded from narration. Structured JSON mode is opt-in per profile and checks the final object shape, not the story domain schema.
- Gateway implementation: lib/v2/infrastructure/ai/provider_gateway.dart. One explicit profile per request; no silent fallback, hidden paid calls or policy bypass. Whole-request deadline; cancel aborts transport and provisional output never becomes a completion. Default one attempt to conserve quota; optional same-provider retry (maximum 3 attempts) before any emitted delta only. Honor Retry-After (including HTTP dates), do not auto-wait more than 10 seconds. HTTP, protocol, policy, truncated, empty, authentication, quota and network errors are typed and sanitized.
- Credential and profile infrastructure: lib/v2/infrastructure/ai/secure_ai_settings.dart. Android-backed FlutterSecureStorage with v2 namespace, endpoint-bound provider/profile keys, metadata-only SharedPreferences. No key prefix inference, no raw prompt/credential logging or export. Built-in endpoints cannot be overridden. Custom HTTPS endpoints require explicit configuration; unauthenticated HTTP is allowed only for loopback at the gateway boundary. No Android cleartext policy changes yet. No v1 credential read or automatic migration.
- Model discovery: Gemini text-generation model pages (bounded pagination); OpenAI-compatible /models list; known OpenRouter free IDs first and optional free-only filter. Manual model IDs remain supported. Metadata is advisory: live provider model availability, pricing and capabilities may change. No claim that every provider/model is free.
- Per-request budget uses a UTF-8 byte-based token estimate and configured output limit, not exact model tokenization. No additional token-count API call. Provider-reported token counts are nullable. Usage is exposed on completion; historical usage aggregation and UI arrive later.

## Safety and request lifecycle

Only a successfully completed response may reach the future orchestrator. A delta is never an accepted turn. On cancellation, refusal, transport error, invalid JSON or incomplete finish, the gateway emits a typed failure; M3 must discard drafts and avoid any state commit. Provider policies are not overridden, including for mature-rated adventures. A cancelled request may already have incurred provider quota/charges. No requests go to a different provider on error. The caller must retain and signal AiCancellation when leaving a screen, not rely solely on dropping a stream subscription.

Provider and endpoint binding protects against sending a saved credential to another destination. The UI must explicitly obtain confirmation when setting a custom URL, distinguish local persistence from remote AI processing, and delete obsolete secrets on profile removal/endpoint replacement. Secure storage failures are surfaced, not silently treated as success.

## Verification

M1's CI run 52226995570 passed repository-wide analysis, strict v2 analysis and all unit/widget tests. Android debug build failed because Flutter 3.50.4 requires Android Gradle Plugin >= 9.1.1; v2 branch upgrades 9.1.0 to 9.1.1 only. The original main branch remains unchanged.

test/v2/ai_gateway_test.dart contains deterministic fake-transport tests for Gemini/OpenAI-compatible wire formats, free-router IDs, all provider destinations, endpoint safety and scoped keys, multiple saved profile metadata, budget/auth/capability rejection before network, retry limits, partial stream failures, policy and malformed/truncated responses, cancellation and deadlines, model discovery, and a real loopback HTTP redirect test. No live API keys are required.

Run:
    flutter analyze --fatal-infos lib/v2
    flutter analyze --fatal-infos test/v2
    flutter test test/v2
    flutter test
    flutter build apk --debug

## Remaining work / explicit limits

- M3 connects the gateway to the transaction-backed timeline repository and adds request ownership, safe regeneration, cancellation-before-commit and idempotent turn semantics. No UI or story behavior has been switched over.
- M4 implements relevance-aware prompt assembly, real budget selection and memory retrieval. Domain proposal schema validation belongs to M3. JSON object mode is a transport feature only.
- No automatic fallback, auto-purchasing, hidden background simulation, or separate calls to paid models. User selects a profile/model per task.
- Streaming support and provider protocol compatibility must be verified against real chosen models in M13, including free-model quirks, quota behavior, Android key storage and custom/local device networking. Manual model selection remains available when discovery is unavailable. Secure store/device behavior is not established by the in-memory fake.
- No release APK or production merge. Existing stories, artwork, themes, and legacy engine are unchanged. CI success must be observed before claiming this milestone verified.
